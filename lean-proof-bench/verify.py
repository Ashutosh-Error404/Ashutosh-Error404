"""Evaluate reviewed Lean proof terms. This runner is not a security sandbox."""
import argparse
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
TASKS = tuple(f"T{n:02d}" for n in range(1, 13))


def evaluate(task, term, *, timeout=30):
    """Use one fresh Lean process per proof. Never interpolate a candidate into code."""
    if task not in TASKS:
        raise ValueError("Unknown task")
    if len(term.encode("utf-8")) > 32768:
        return {"task": task, "status": "oversized"}
    with TemporaryDirectory(dir=ROOT) as dirname:
        tmp = Path(dirname)
        (tmp / "proof.txt").write_text(term, encoding="utf-8")
        driver = tmp / "Driver.lean"
        driver.write_text(
            "import Bench\nopen Tasks\nset_option Elab.async false\n"
            "set_option warningAsError true\nset_option maxHeartbeats 400000\n"
            f'#check_proof "{tmp.name}/proof.txt" against {task}\n',
            encoding="utf-8")
        try:
            run = subprocess.run(["lake", "env", "lean", str(driver.relative_to(ROOT))],
                                 cwd=ROOT, capture_output=True, text=True,
                                 timeout=timeout)
        except subprocess.TimeoutExpired:
            return {"task": task, "status": "timeout"}
        if run.returncode == 0 and f"ACCEPTED {task}" in run.stdout.splitlines():
            return {"task": task, "status": "pass"}
        return {"task": task, "status": "fail",
                "diagnostic": (run.stdout + run.stderr).replace(tmp.name, "<run>")[:2000]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--references", action="store_true")
    mode.add_argument("--baseline", action="store_true", help="run intros + omega")
    mode.add_argument("--task", choices=TASKS)
    parser.add_argument("--proof", type=Path)
    parser.add_argument("--json", type=Path)
    args = parser.parse_args()
    if bool(args.task) != bool(args.proof):
        parser.error("supply --task and --proof together")
    subprocess.run(["lake", "build"], cwd=ROOT, check=True)
    results = []
    for task in ([args.task] if args.task else TASKS):
        if args.baseline:
            term = f"by\n  unfold {task}\n  intros\n  omega\n"
        else:
            file = args.proof or ROOT / "solutions" / f"{task}.lean"
            term = file.read_text(encoding="utf-8")
        row = evaluate(task, term)
        print(task, row["status"], flush=True)
        if "diagnostic" in row and not args.baseline:
            print(row["diagnostic"])
        results.append(row)
    passed = sum(r["status"] == "pass" for r in results)
    print(f"{passed}/{len(results)} passed")
    if args.json:
        args.json.write_text(json.dumps({"passed": passed, "results": results},
                                        indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return 0 if args.baseline or passed == len(results) else 1


if __name__ == "__main__":
    raise SystemExit(main())
