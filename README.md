# ASUS CLI

> A modern command-line utility for ASUS laptops running Linux.

`asus-cli` provides an easy and consistent interface for controlling and monitoring ASUS laptop features directly from the terminal.

Instead of remembering long commands or manually editing files under `/sys`, simply use:

```bash
asus battery 80
asus mode performance
asus doctor
asus monitor
```

The CLI is designed to work with the Linux kernel's built-in interfaces such as:

* ASUS WMI
* Platform Profile
* AMD P-State
* power-profiles-daemon
* Battery Charge Threshold
* ACPI Battery Information

---

# Features

## Battery

Display battery information.

```bash
asus battery
```

Set charging limit.

```bash
asus battery 60
asus battery 80
asus battery 100
```

Aliases:

```bash
asus battery desk
asus battery balanced
asus battery travel
```

---

## Power Mode

Display current power mode.

```bash
asus mode
```

Switch power profile.

```bash
asus mode quiet
asus mode balanced
asus mode performance
```

---

## Status

Display current system status.

```bash
asus status
```

Example output:

```text
Battery       : 83%
Battery State : Charging
Threshold     : 80%
Mode          : Balanced
Health        : 97%
CPU Driver    : amd_pstate
Temperature   : 54°C
```

---

## Live Monitor

Real-time monitoring.

```bash
asus monitor
```

Compact mode.

```bash
asus monitor --compact
```

Custom refresh interval.

```bash
asus monitor --interval 2
```

---

## System Information

```bash
asus info
```

Displays:

* Laptop Model
* Vendor
* BIOS Version
* Kernel Version
* CPU
* Platform Profile
* Battery Device

---

## Battery Health

```bash
asus health
```

Displays:

* Health Percentage
* Wear Percentage
* Full Capacity
* Design Capacity

---

## CPU

```bash
asus cpu
```

Displays:

* Scaling Driver
* Governor
* Current Frequency
* CPU Boost

---

## Firmware

```bash
asus firmware
```

Displays:

* BIOS Version
* BIOS Date
* Motherboard
* Vendor

---

## Doctor

Run diagnostics.

```bash
asus doctor
```

JSON output.

```bash
asus doctor --json
```

Attempt automatic fixes.

```bash
asus doctor --fix
```

Doctor checks:

* ASUS WMI
* Battery Threshold
* Platform Profile
* power-profiles-daemon
* AC Adapter
* Battery Health
* CPU Scaling Driver

---

## Capabilities

Show all supported hardware features.

```bash
asus capabilities
```

Example:

```text
Battery Threshold : Yes
Platform Profile  : Yes
Power Profiles    : Yes
Battery Health    : Yes
CPU Driver        : Yes
```

---

# Help

Global help.

```bash
asus help
```

or

```bash
asus --help
```

Command-specific help.

```bash
asus battery --help
asus mode --help
asus doctor --help
```

---

# Installation

## Manual

Clone the repository.

```bash
git clone https://github.com/mafkers/asus-cli.git
cd asus-cli
```

Make scripts executable.

```bash
chmod +x asus
chmod +x install.sh
chmod +x uninstall.sh
chmod +x lib/*.sh
```

Install.

```bash
sudo ./install.sh
```

Verify installation.

```bash
asus version
```

---

# Uninstall

```bash
sudo ./uninstall.sh
```

---

# Project Structure

```text
asus-cli/
├── asus
├── install.sh
├── uninstall.sh
├── README.md
├── LICENSE
├── completions/
│   ├── asus.bash
│   └── _asus
├── lib/
│   ├── battery.sh
│   ├── capabilities.sh
│   ├── colors.sh
│   ├── common.sh
│   ├── cpu.sh
│   ├── doctor.sh
│   ├── firmware.sh
│   ├── health.sh
│   ├── info.sh
│   ├── mode.sh
│   ├── monitor.sh
│   └── status.sh
└── systemd/
    └── asus-battery-threshold.service
```
