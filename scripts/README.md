# Phase 1: Linux System Monitor (`scripts/`)

## What It Does
`system_monitor.sh` collects a snapshot of CPU, memory and disk usage and appends it with a timestamp to `${HOME}/logs/system_monitor.log`. Cron runs it every 15 minutes.

## How It Works
1. Creates `${HOME}/logs` if it does not already exist.
2. Captures:
   - **Timestamp**: `date '+%Y-%m-%d %H:%M:%S'`
   - **CPU Usage**: `100 - idle%` from `top -bn1`
   - **Memory Usage**: used / total (MiB) and percentage from `free -m`
   - **Disk Usage (`/`)**: used / total and percentage from `df -h /`
3. Appends the formatted block to the log file.

## Run Manually
From the project root:
```bash
chmod +x scripts/system_monitor.sh
./scripts/system_monitor.sh
cat ~/logs/system_monitor.log
```

## Schedule with Cron
Open the crontab:
```bash
crontab -e
```
Add this line, using the absolute path to your clone:
```cron
*/15 * * * * /absolute/path/to/interview/scripts/system_monitor.sh
```
Verify the schedule:
```bash
crontab -l
```
On WSL, start the cron service if it is not running:
```bash
sudo service cron start
```