# LinuxGuard – Intelligent System Health & Incident Monitoring Platform

LinuxGuard is a Bash-based Linux system monitoring and incident detection platform developed as part of a Unix Shell Programming project. It monitors system health, collects resource utilization metrics, inspects running processes, analyzes log files, detects threshold-based incidents, and generates system health reports.

The project demonstrates practical Linux administration, shell scripting, process monitoring, log analysis, automation, and system health management.

## 🚀 Features

- **CPU Monitoring:** Collects CPU utilization using `/proc/stat`.
- **Memory Monitoring:** Tracks memory utilization using `/proc/meminfo`.
- **Disk Monitoring:** Checks disk usage using the `df` command.
- **Process Monitoring:** Inspects running processes using `ps`.
- **Log Analysis:** Analyzes accessible log files using `grep`, `awk`, `wc`, and `tail`.
- **Incident Detection:** Identifies WARNING and CRITICAL conditions based on configurable thresholds.
- **Metric History:** Stores timestamped system metrics in CSV format.
- **Health Reports:** Generates text-based system health reports.
- **Cron Scheduling:** Supports automated periodic monitoring.
- **Testing:** Includes a basic test script.

## 🛠️ Technologies Used

| Technology / Utility | Purpose |
|---|---|
| Bash Shell | Main scripting language |
| Linux / Ubuntu | Operating environment |
| `/proc` filesystem | CPU and memory information |
| `awk` and `grep` | Data processing and log analysis |
| `sed` and `sort` | Text processing |
| `ps` | Process inspection |
| `df` | Disk usage monitoring |
| `cron` | Scheduled monitoring |
| CSV | Metric history storage |
| ShellCheck | Optional shell script analysis |

## 📁 Project Structure

```text
LinuxGuard/
│
├── config/
│   └── config.conf
│
├── data/
│   └── metrics.csv
│
├── lib/
│   └── common.sh
│
├── logs/
│   ├── app.log
│   ├── incidents.log
│   └── linuxguard.log
│
├── modules/
│   ├── alert_manager.sh
│   ├── cpu_monitor.sh
│   ├── disk_monitor.sh
│   ├── log_analyzer.sh
│   ├── memory_monitor.sh
│   ├── process_monitor.sh
│   └── report_generator.sh
│
├── reports/
│
├── scheduler/
│   ├── cron_remove.sh
│   └── cron_setup.sh
│
├── tests/
│   └── run_tests.sh
│
├── main.sh
├── README.md
└── .gitignore
```

*Note: The `data/`, `logs/`, and `reports/` directories contain runtime-generated files. Their contents may not be included in the GitHub repository.*

## ⚙️ Requirements

- Linux operating system (Ubuntu recommended).
- Bash version 4 or above.
- WSL2 with Ubuntu (for Windows users).
- Standard Linux utilities:
  - `awk`
  - `grep`
  - `sed`
  - `ps`
  - `df`
  - `free`
  - `date`
  - `head`
  - `tail`
  - `sort`
- `cron` and `crontab` for scheduled monitoring (optional).
- ShellCheck for optional code analysis.

## 📥 Installation and Setup

### Step 1: Update the package list

```bash
sudo apt update
```

### Step 2: Install the required packages

```bash
sudo apt install -y bash coreutils procps gawk grep sed cron git
```

### Step 3: Navigate to the project directory

```bash
cd LinuxGuard
```

### Step 4: Give execution permissions

```bash
chmod +x main.sh
chmod +x lib/*.sh
chmod +x modules/*.sh
chmod +x scheduler/*.sh
chmod +x tests/*.sh
```

### Step 5: Run LinuxGuard

```bash
./main.sh
```

## 💻 Available Commands

LinuxGuard provides different commands to monitor and inspect the Linux system.

| Command | Description |
|---|---|
| `./main.sh help` | Displays available commands |
| `./main.sh status` | Displays the current system health |
| `./main.sh monitor` | Performs one monitoring cycle |
| `./main.sh monitor --watch` | Continuously monitors system health |
| `./main.sh processes` | Displays running process information |
| `./main.sh logs` | Analyzes the configured log file |
| `./main.sh logs /path/to/file.log` | Analyzes a specified log file |
| `./main.sh report` | Generates a system health report |
| `./main.sh test` | Runs the basic test script |

**Continuous Monitoring:**

```bash
./main.sh monitor --watch
```

Press `Ctrl + C` to stop continuous monitoring.

The monitoring interval is controlled by `WATCH_INTERVAL` in the configuration file. The minimum supported interval is 5 seconds.

## 🔧 Configuration

LinuxGuard supports configurable monitoring thresholds.

Open the configuration file:

```bash
nano config/config.conf
```

Example configuration:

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

### Configuration Parameters

| Parameter | Description |
|---|---|
| `CPU_WARNING` | CPU warning threshold |
| `CPU_CRITICAL` | CPU critical threshold |
| `MEMORY_WARNING` | Memory warning threshold |
| `MEMORY_CRITICAL` | Memory critical threshold |
| `DISK_WARNING` | Disk warning threshold |
| `DISK_CRITICAL` | Disk critical threshold |
| `WATCH_INTERVAL` | Continuous monitoring interval in seconds |
| `LOG_FILE` | Log file used for analysis |

Threshold values represent percentages. These sample values can be adjusted according to system requirements and workload.

### Custom Configuration File

You can specify a different configuration file using:

```bash
LINUXGUARD_CONFIG=/path/to/custom.conf ./main.sh status
```

## 📊 Log Analysis

LinuxGuard analyzes the configured application log file by default.

It can also check common system log locations, such as:

- `/var/log/syslog`
- `/var/log/messages`

These system logs are used only when available and readable.

To analyze a specific log file:

```bash
./main.sh logs logs/app.log
```

**Permission Note:** Some system log files require elevated permissions. It is recommended to analyze log files that you own instead of running the entire project as root.

## ⏰ Automated Monitoring Using Cron

LinuxGuard supports automated monitoring through cron scheduling.

### Install a Five-Minute Monitoring Job

```bash
./scheduler/cron_setup.sh
```

### View Scheduled Jobs

```bash
crontab -l
```

### Remove the LinuxGuard Scheduled Job

```bash
./scheduler/cron_remove.sh
```

The removal script is designed to remove only the LinuxGuard job while preserving other crontab entries.

The scheduled job runs one monitoring cycle every five minutes and writes command output to:

```text
logs/cron.log
```

## 📂 Output and Generated Files

LinuxGuard stores monitoring information in the following locations:

| File / Directory | Purpose |
|---|---|
| `data/metrics.csv` | Stores timestamped system metrics |
| `logs/incidents.log` | Records threshold and log findings |
| `logs/linuxguard.log` | Stores application activity |
| `logs/app.log` | Default application log file |
| `reports/` | Stores generated text health reports |

These files are generated during project execution.

## 🧪 Testing

LinuxGuard includes a basic test script.

Run the tests using:

```bash
./main.sh test
```

The test script provides basic checks for the project functionality.

## 🔒 Safety and Limitations

- CPU utilization collection takes approximately one second because it compares two `/proc/stat` samples.
- LinuxGuard is a periodic monitoring tool, not a guaranteed real-time monitoring service.
- Log analysis is keyword-based and does not use machine-learning anomaly detection.
- Failed-login detection depends on the availability and readability of authentication logs.
- The application does not bypass Linux file permissions.
- Alerts are recorded locally; email and SMS notifications are not included.
- Process termination is intentionally not automated.
- Some metrics and log paths may differ across Linux distributions and containers.

## 🔮 Future Enhancements

1. Implement alert deduplication and recovery event tracking.
2. Add configurable mount-point monitoring.
3. Introduce JSON-based monitoring output.
4. Develop a web-based system health dashboard.
5. Integrate email and notification services.
6. Add systemd service support.
7. Improve test coverage.
8. Integrate ShellCheck into a CI workflow.

## 🎯 Concepts Demonstrated

This project demonstrates practical knowledge of:

- Bash scripting
- Variables and functions
- Conditional statements
- Loops and case statements
- File handling
- Pipes and input/output redirection
- Text processing using `grep`, `awk`, `sed`, and `sort`
- Linux process management
- CPU, memory, and disk monitoring
- Log file analysis
- Cron job scheduling
- Basic software testing

## 👩‍💻 Author

**Bhagya**

GitHub: [Bhagya002006](https://github.com/Bhagya002006)

---

⭐ If you find this project useful, feel free to explore the repository and its implementation.
