#!/usr/bin/env python3
"""Re-run the archived 2026-12-09 balance audit without modifying the game checkout."""
import argparse
import io
import os
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile

BASE_COMMIT = "2fc7f4ea3e7b883b29e897c451492e1a67f29c8f"
HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
FIGHT_OLD = '\twhile not soldiers.is_empty() and not _live_enemies(party).is_empty():\n\t\tvar state := JSON.stringify([soldiers, party.units, taunters])'
FIGHT_NEW = '\tvar audit_fight_cycles := 0\n\twhile not soldiers.is_empty() and not _live_enemies(party).is_empty():\n\t\taudit_fight_cycles += 1\n\t\tif audit_fight_cycles > 3000:\n\t\t\tphase = "전투한도"\n\t\t\treturn\n\t\tvar state := JSON.stringify([soldiers, party.units, taunters])'
WAVE_OLD = '\t_log("=== %d라운드 웨이브 시작 ===" % round_number)\n\t_refresh()\n\twhile true:\n\t\tvar remaining := false'
WAVE_NEW = '\t_log("=== %d라운드 웨이브 시작 ===" % round_number)\n\t_refresh()\n\tvar audit_wave_cycles := 0\n\twhile true:\n\t\taudit_wave_cycles += 1\n\t\tif audit_wave_cycles > 1000:\n\t\t\tphase = "이동한도"\n\t\t\treturn\n\t\tvar remaining := false'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--count", type=int, default=30000)
    parser.add_argument("--start", type=int, default=0, help="First index into the recorded seed list")
    parser.add_argument("--jobs", type=int, default=3)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--duels", action="store_true", help="Also rerun the 120 fixed matchups")
    parser.add_argument("--output", type=Path, help="Output directory; defaults to a new temporary directory")
    args = parser.parse_args()
    if args.count < 1 or args.jobs < 1 or args.start < 0 or args.start + args.count > 30000:
        parser.error("count and jobs must be positive; the seed range must fit 0..29999")
    if not shutil.which(args.godot):
        parser.error("Godot executable not found")
    output = args.output.resolve() if args.output else Path(tempfile.mkdtemp(prefix="deck-audit-results-"))
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="deck-audit-project-") as tmp:
        project = Path(tmp)
        archive = subprocess.check_output(["git", "-C", str(REPO), "archive", BASE_COMMIT])
        with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
            tar.extractall(project, filter="data")
        main_path = project / "main.gd"
        source = main_path.read_text(encoding="utf-8")
        for old, new in ((FIGHT_OLD, FIGHT_NEW), (WAVE_OLD, WAVE_NEW)):
            if source.count(old) != 1:
                raise RuntimeError("Archived game differs from the audited baseline")
            source = source.replace(old, new, 1)
        main_path.write_text(source, encoding="utf-8")
        for name in ("balance_sim.gd", "simulation_game.gd", "audit_seeds.json", "duel_audit.gd"):
            shutil.copy2(HERE / name, project / name)
        jobs = min(args.jobs, args.count)
        children = []
        first = args.start
        for index in range(jobs):
            count = args.count // jobs + (index < args.count % jobs)
            env = os.environ.copy()
            for variable, dirname in (("XDG_DATA_HOME", "data"), ("XDG_CONFIG_HOME", "config"), ("XDG_CACHE_HOME", "cache")):
                env[variable] = str(project / f"{dirname}-{index}")
            result_name = f"results_{index}.json"
            log = (output / f"run_{index}.log").open("w", encoding="utf-8")
            command = [args.godot, "--headless", "--path", str(project), "--script", "res://balance_sim.gd", "--", str(count), str(first), result_name]
            children.append((subprocess.Popen(command, env=env, stdout=log, stderr=subprocess.STDOUT), log, result_name))
            first += count
        failed = False
        for process, log, result_name in children:
            code = process.wait()
            log.close()
            if code or not (project / result_name).exists():
                failed = True
            else:
                shutil.copy2(project / result_name, output / result_name)
        if failed:
            raise SystemExit(f"A simulation failed; inspect logs in {output}")
        if args.duels:
            with (output / "duels.log").open("w", encoding="utf-8") as log:
                code = subprocess.run(
                    [args.godot, "--headless", "--path", str(project), "--script", "res://duel_audit.gd"],
                    env=env, stdout=log, stderr=subprocess.STDOUT, check=False,
                ).returncode
            if code or not (project / "duel_results.json").exists():
                raise SystemExit(f"The fixed matchup test failed; inspect {output / 'duels.log'}")
            shutil.copy2(project / "duel_results.json", output / "duel_results.json")
    print(f"Results saved in {output}")


if __name__ == "__main__":
    main()
