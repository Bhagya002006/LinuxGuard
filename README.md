# LinuxGuard – Intelligent System Health & Incident Monitoring Platform

LinuxGuard is a Bash-based Linux monitoring project for a Unix Shell Programming lab. It collects system resource metrics, inspects running processes, analyzes accessible log files, records threshold-based incidents, and generates health reports.

## Features

- CPU utilization from `/proc/stat`
- Memory utilization from `/proc/meminfo`
- Disk utilization using `df`
- Process inspection using `ps`
- Log analysis using `grep`, `awk`, `wc`, and `tail`
- Configurable WARNING and CRITICAL thresholds
- CSV metric history and incident logs
- Text health reports
- Optional cron scheduling
- Basic test script

## Requirements

- Linux (Ubuntu recommended) or WSL2 with Ubuntu
- Bash 4+
- Standard Linux utilities: `awk`, `grep`, `sed`, `ps`, `df`, `free`, `date`, `head`, `tail`, `sort`
- `cron`/`crontab` only if you want scheduled monitoring
- Optional: ShellCheck

## Setup

```bash
sudo apt update
sudo apt install -y bash coreutils procps gawk grep sed cron git
```

Extract the project, then:

```bash
cd LinuxGuard
chmod +x main.sh lib/*.sh modules/*.sh scheduler/*.sh tests/*.sh
./main.sh
```

## Commands

```bash
./main.sh help
./main.sh status
./main.sh monitor
./main.sh monitor --watch
./main.sh processes
./main.sh logs
./main.sh logs /path/to/your/application.log
./main.sh report
./main.sh test
```

`monitor --watch` runs until you press Ctrl+C. The configured interval is `WATCH_INTERVAL` seconds (minimum 5).

## Configuration

Edit `config/config.conf`:

```bash
CPU_WARNING=80
CPU_CRITICAL=95
MEMORY_WARNING=85
MEMORY_CRITICAL=95
DISK_WARNING=85
DISK_CRITICAL=95
WATCH_INTERVAL=60
LOG_FILE="logs/app.log"
```

Thresholds are percentages. Warning and critical thresholds should be sensible for the machine and workload. The sample values are starting points, not universal operating limits.

You can override the configuration file:

```bash
LINUXGUARD_CONFIG=/path/to/custom.conf ./main.sh status
```

## Log analysis and permissions

By default, LinuxGuard analyzes the configured `logs/app.log`. It will use `/var/log/syslog` or `/var/log/messages` only when readable and available. Many system logs require elevated permissions. Prefer supplying a log file you own; do not run the entire project as root just to read logs.

For example:

```bash
./main.sh logs logs/app.log
```

## Schedule monitoring with cron

Install a five-minute monitoring job:

```bash
./scheduler/cron_setup.sh
crontab -l
```

Remove only the LinuxGuard job while preserving other crontab entries:

```bash
./scheduler/cron_remove.sh
```

The cron job runs a single monitoring cycle every five minutes and writes command output to `logs/cron.log`.

## Output directories

- `data/metrics.csv` – timestamped metric snapshots
- `logs/incidents.log` – threshold and log findings
- `logs/linuxguard.log` – application activity
- `reports/` – generated text health reports

These files are generated at runtime.

## Safety and limitations

- CPU collection takes approximately one second because it compares two `/proc/stat` samples.
- This is a periodic monitor, not a guaranteed real-time monitoring service.
- Log analysis is keyword-based; it is not machine-learning anomaly detection.
- Failed-login detection depends on which authentication logs exist and whether the current user can read them. The starter version does not attempt to bypass permissions.
- Alerts are recorded locally; email/SMS delivery is not included.
- Process termination is intentionally not automated.
- Run on a Linux environment. Some metrics and log paths differ across distributions and containers.

## Suggested future enhancements

1. Add alert deduplication and recovery events.
2. Add configurable mount-point monitoring.
3. Add JSON output and a small web dashboard.
4. Add notification integrations.
5. Add systemd service support.
6. Add richer test coverage and ShellCheck CI.

## USP concepts demonstrated

Bash scripting, variables, functions, conditions, loops, case statements, file handling, pipes, redirection, `grep`, `awk`, `sed`, `sort`, process commands, disk commands, and cron scheduling.
