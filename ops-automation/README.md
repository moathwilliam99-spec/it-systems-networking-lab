# IT Operations Automation and Asset Tracking

Linux Bash utilities, Python log analysis script, and SQL schema/queries for routine systems monitoring, log inspection, and IT asset/ticket management.

## Contents

- [`process_log_monitor.sh`](process_log_monitor.sh) - Captures host uptime, disk utilization alerts, top CPU processes, and optional log error counts (suitable for cron scheduling).
- [`service_uptime_check.sh`](service_uptime_check.sh) - Verifies TCP port reachability across `host:port` targets and returns a non-zero exit code on failure.
- [`linux_text_log_audit.sh`](linux_text_log_audit.sh) - Demonstrates Linux text/log inspection (`grep`, `tac`/`tail`, `strings`, `wc`, `dd`) inside a temporary workspace.
- [`log_parser.py`](log_parser.py) - Python 3 CLI parser that summarizes severity levels (`INFO`, `WARN`, `ERROR`, `CRITICAL`) and repeated failed authentication source IPs from log files such as [`sample_syslog.txt`](sample_syslog.txt).
- [`it_asset_ticket_schema.sql`](it_asset_ticket_schema.sql) - Relational schema (`employees`, `assets`, `tickets`, `ticket_updates`), seed data, and reporting queries for IT support operations.

## Usage Examples

```bash
# Make Bash scripts executable
chmod +x process_log_monitor.sh service_uptime_check.sh linux_text_log_audit.sh

# Run host health and log check
./process_log_monitor.sh sample_syslog.txt

# Check TCP services
./service_uptime_check.sh 127.0.0.1:22 127.0.0.1:80

# Parse a log file with Python
python3 log_parser.py sample_syslog.txt

# Test the SQL schema and queries with SQLite
sqlite3 :memory: < it_asset_ticket_schema.sql
```
