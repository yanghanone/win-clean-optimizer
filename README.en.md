# Windows Clean & Optimize Tool

![platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D6)
![license](https://img.shields.io/badge/license-MIT-green)
![ui](https://img.shields.io/badge/UI-Chinese-red)
![deps](https://img.shields.io/badge/dependencies-none-brightgreen)

English | [简体中文](README.md)

A Windows maintenance toolkit that ships as **one `.bat` file**. Double-click and run. No installer, no .NET, no runtime, no network access required.

It gathers the chores you actually do when repairing a Windows machine into a single menu: cleaning junk, fixing broken networking, hunting leftover registry entries, checking disk health, backing up and restoring drivers, unsticking the print queue, and clearing the Windows Update cache that eats your system drive.

Three rules shape every module: **read the current state first, verify after writing, and leave a way back**.

![main menu](docs/screenshots/main-menu.png)

## How it differs from other cleanup scripts

- **One file only.** Drop `系统清理优化工具.bat` on any Windows machine: no runtime, no .NET, no network, runs from a USB stick.
- **Driver backups are per-machine.** Backups land in `drivers\<computer-name>` next to the script, and restore asks which machine first, so several machines never mix. The older layout that dumped drivers straight into `drivers\` is still readable.
- **Runs inside WinPE.** When Windows will not boot, back up drivers offline with DISM; if PowerShell 5 is missing in PE the script detects it and degrades gracefully.
- **Look first, and a way back.** Most modules come as a pair, inspect and change; every step is written to `logs\` so you can trace what happened.
- **Chinese UI**, single keypress navigation, no commands to memorise.
## Features

| Key | Module | What it does |
|---|---|---|
| 1 | Scan C: for junk | Lists cleanable items and large files, then tunes file-read behavior |
| 2 | Clear caches | System caches, plus WeChat and QQ caches |
| 3 | Registry | Finds and removes leftovers from uninstalled software; network-related tweaks (proxy leftovers, network probing, Nagle algorithm) |
| 4 | Network inspect & repair | Health check, routine repair, NIC tuning, Winsock/TCP-IP reset, restore, LAN scan, boot connectivity timeline, log-based timeline, static IP assistant |
| 5 | Free memory | Releases working sets held by idle processes |
| 6 | Repair DLLs & system files | System file and component repair |
| 7 | Desktop cosmetics | Removes shortcut arrows and the "shortcut" suffix |
| 8 | System health check | Hardware, problem devices, error logs, orphaned services |
| 9 | Deep maintenance | Recycle bin, component cleanup, cache rebuild, hosts file |
| A | Time & Update repair | Time health check, re-register the time service and resync, clear the Windows Update download cache, cap event logs at 32 MB |
| B | Hangs & leftovers | Print queue fix, clear saved network shares, list scheduled tasks pointing at missing files, port/connection usage, failed-install repair |
| C | Disk space & health | Free space and drive health, top 15 directories on the system drive, hibernation file toggle, restore points, TRIM and drive optimization, online file-system scan, page file, drive telemetry (power-on hours, temperature, errors, wear) |
| D | Driver backup & restore | List third-party drivers, back up to `drivers\<machine name>`, restore from that backup |
| 0 | Exit | Writes the log and quits |

### Highlights

**Networking (module 4)** has nine entries. The health check covers link, connectivity, DNS, NIC power saving, Fast Startup, and boot timing in one pass. Routine repair flushes DNS, re-registers, clears ARP, and renews the lease. NIC tuning is reversible from the same menu (item 5). Deep repair resets Winsock and TCP/IP. There is also a LAN scan that tells you which IP, gateway, and DNS this machine should use and can write them in one click, a boot probe that records second by second when each layer comes up, a timeline rebuilt from system logs afterwards, and a static-IP assistant that scans the whole subnet for a free address.

**Driver backup (module D)** stores one folder per machine under `drivers\<computer name>` beside the script, so a USB stick can carry many machines without mixing them up. Restore can pick a machine, understands the older layout where drivers sat directly in `drivers`, and works in a PE environment (backup uses DISM offline export; in PE the dependency view switches to PowerShell automatically).

**Everything is logged.** Each action is appended to `logs\` next to the script, so you can walk back what happened.

## Requirements

- Windows 10 / 11 (Windows 7 untested)
- Administrator rights — the script asks for elevation itself
- Nothing else. One BAT file.

## Usage

1. Download `系统清理优化工具.bat`, or grab the zip from Releases
2. Double-click and accept the UAC prompt
3. Pick a number or letter from the menu; `0` goes back or exits

If you are new to the tool, run `[8]` and `[C]` first to see the overall state before cleaning anything.

## Warnings

- **Cleaning is not undoable.** Modules 2 and 3 really delete files and registry entries. Read the list before confirming.
- **Module 4, item 4 (Winsock / TCP-IP reset) needs a reboot** and networking may be unavailable until then.
- **Module 4, item 3 changes NIC and boot settings.** Use item 5 in the same module to undo it; do not edit the registry by hand.
- **Module C-3 disables hibernation and deletes `hiberfil.sys`.** Boot gets slightly slower; item 2 turns it back on.
- Some antivirus products flag batch files that touch the registry or call `fsutil` / `netsh`. That is expected; the source is fully readable.
- When restoring driver backups from several machines, make sure you pick the right machine folder.

## Layout

```
系统清理优化工具.bat     the whole program, a single file
logs\                    run logs (created on first run)
drivers\<computer name>\ driver backups (created by module D only)
```

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## License

MIT, see [LICENSE](LICENSE).

## Disclaimer

This tool changes system settings and deletes files. Review each list before you run it, and back up important data first. The author is not liable for damage caused by misuse.

The interface is Chinese; the script is plain batch, so every action is readable and auditable even if you do not read Chinese.
