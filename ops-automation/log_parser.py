"""Parse system or authentication logs and summarize severity and failure counts."""

import argparse
import re
from collections import Counter
from pathlib import Path

SEVERITY_RE = re.compile(r"\b(INFO|WARN|WARNING|ERROR|CRITICAL)\b", re.IGNORECASE)
FAILED_AUTH_RE = re.compile(
    r"(?:Failed password|authentication failure|Invalid user).*?(\b\d{1,3}(?:\.\d{1,3}){3}\b)",
    re.IGNORECASE,
)


def parse_log(path: Path) -> dict:
    """Read a log file line by line and aggregate severity levels and failed auth IPs."""
    severity_counts: Counter[str] = Counter()
    failed_ips: Counter[str] = Counter()
    error_lines: list[str] = []
    total_lines = 0

    with path.open("r", encoding="utf-8", errors="replace") as handle:
        for raw_line in handle:
            line = raw_line.strip()
            if not line:
                continue
            total_lines += 1

            sev_match = SEVERITY_RE.search(line)
            if sev_match:
                level = sev_match.group(1).upper()
                if level == "WARNING":
                    level = "WARN"
                severity_counts[level] += 1
                if level in ("ERROR", "CRITICAL"):
                    error_lines.append(line)

            auth_match = FAILED_AUTH_RE.search(line)
            if auth_match:
                failed_ips[auth_match.group(1)] += 1

    return {
        "total_lines": total_lines,
        "severity_counts": severity_counts,
        "failed_ips": failed_ips,
        "error_lines": error_lines,
    }


def print_report(path: Path, report: dict, max_errors: int) -> None:
    """Print a concise plain-text log summary."""
    print(f"Log File: {path}")
    print(f"Total Non-Empty Lines: {report['total_lines']}")

    print("\nSeverity Counts:")
    if not report["severity_counts"]:
        print("  (none detected)")
    else:
        for level, count in report["severity_counts"].most_common():
            print(f"  {level:<10} {count}")

    print("\nFailed Authentication Source IPs:")
    if not report["failed_ips"]:
        print("  (none detected)")
    else:
        for ip, count in report["failed_ips"].most_common():
            print(f"  {ip:<18} {count}")

    print(f"\nRecent Error/Critical Lines (up to {max_errors}):")
    if not report["error_lines"]:
        print("  (none detected)")
    else:
        for line in report["error_lines"][-max_errors:]:
            print(f"  {line}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Summarize system and auth log files.")
    parser.add_argument("logfile", type=Path, help="Path to the log file to inspect")
    parser.add_argument(
        "--max-errors",
        type=int,
        default=10,
        help="Maximum number of recent ERROR/CRITICAL lines to display",
    )
    args = parser.parse_args()

    if not args.logfile.is_file():
        parser.error(f"File not found: {args.logfile}")

    report = parse_log(args.logfile)
    print_report(args.logfile, report, args.max_errors)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
