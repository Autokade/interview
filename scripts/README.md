# Phase 1: Linux System Monitor (`scripts/`)

## What It Does
`system_monitor.sh` collects a snapshot of host resource usage and appends it to `${HOME}/logs/system_monitor.log`.

## How It Works
1. Creates `${HOME}/logs` if it does not already exist.
2. Captures:
   - **Timestamp**: `date '+%Y-%m-%d %H:%M:%S'`
   - **CPU Usage**: `100 - idle%` from `top -bn1`
   - **Memory Usage**: Used / total and percentage from `free -h`
   - **Disk Usage (`/`)**: Used / total and percentage from `df -h /`
3. Appends the formatted block to `${HOME}/logs/system_monitor.log`.

## Usage
```bash
./scripts/system_monitor.sh
```
In `run_phases.sh` (Phase 1), you can also add a cron job to run it every 15 minutes (`*/15 * * * *`).
