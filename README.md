<h1 align="center">Redo Rescue Pro - Disk Imaging and Bare-Metal Recovery on Windows 10/11</h1>

<p align="center"><i>Redo Rescue Pro is a bootable USB imaging environment plus a Windows-side helper suite for backing up, restoring, and cloning whole disks or individual partitions. It is aimed at system administrators, repair technicians, and power users who recover unbootable machines or migrate an installed OS to new hardware. This page documents requirements, configuration paths, CLI flags, shortcuts, and field-tested fixes.</i></p>

<p align="center"><img src="https://img.shields.io/badge/Status-Working-166534?style=flat" alt="Status Working">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Windows-10%20%7C%2011-1f6feb?style=flat&logo=windows&logoColor=white" alt="Windows 10 | 11">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Type-Reference-6366f1?style=flat" alt="Type Reference">&nbsp;&nbsp;<img src="https://img.shields.io/badge/License-MIT-0a65c2?style=flat" alt="License MIT">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Version-2026.1-0a65c2?style=flat" alt="Version 2026.1"></p>

<p align="center"><img src="./assets/cover.png" alt="Redo Rescue Pro on Windows, reference page banner" width="100%"></p>

<p align="center">
  <a href="https://zhen-reed.github.io/redo-rescue-pro/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="./assets/Click-dark.svg">
      <img src="./assets/Click-light.svg" alt="Open reference page" width="300">
    </picture>
  </a>
</p>

<p align="center"><a href="#overview">Overview</a> &nbsp;|&nbsp; <a href="#requirements">Requirements</a> &nbsp;|&nbsp; <a href="#key-features">Key Features</a> &nbsp;|&nbsp; <a href="#configuration">Configuration</a> &nbsp;|&nbsp; <a href="#mode-comparison">Mode Comparison</a> &nbsp;|&nbsp; <a href="#keyboard-shortcuts">Keyboard Shortcuts</a> &nbsp;|&nbsp; <a href="#command-line-options">Command-Line Options</a> &nbsp;|&nbsp; <a href="#troubleshooting">Troubleshooting</a> &nbsp;|&nbsp; <a href="#faq">FAQ</a> &nbsp;|&nbsp; <a href="#notes">Notes</a></p>

## Overview

Redo Rescue Pro boots a minimal Linux rescue environment from USB and exposes a Windows-friendly imaging engine alongside a host-side CLI (`redo-cli.exe`) for scripted backups from a running system.

### What It Does

Captures raw block-level images of entire disks or selected partitions, writes them to local, USB, or network targets, and restores or clones them to dissimilar hardware with automatic driver injection during the restore pass.

### Who It Is For

Technicians performing bare-metal rollouts, admins scripting scheduled partition snapshots, and users recovering data from machines that no longer reach the Windows login screen. No Linux knowledge is required to operate the GUI, but the CLI assumes basic shell familiarity.

### What Ships in the Build

The ISO contains the rescue environment, the imaging engine, a partition editor, a file browser for extracting data without a full restore, and a driver injector. The Windows installer deploys `redo-cli.exe`, the USB writer, and the tray agent used to queue offline jobs.

## Requirements

| Spec | Minimum | Recommended |
|------|---------|-------------|
| OS | Windows 10 21H2 (host tooling only) | Windows 11 23H2 |
| CPU | 1.5 GHz dual-core x86-64 | 3.0 GHz quad-core |
| RAM | 2 GB (rescue env) / 4 GB (host) | 8 GB or more |
| Display | 1024x768, VGA-compatible | 1920x1080 |
| Storage | 2 GB free for tooling plus USB media of 2 GB or larger | 16 GB USB 3.x plus external target disk |
| Target hardware | UEFI or BIOS with USB boot | UEFI with Secure Boot disabled for rescue media |

## Key Features

* **Sector-Level Imaging** , captures used sectors only by default and falls back to full raw mode when the filesystem is unrecognized.
* **Hardware Migration** , injects storage and chipset drivers into a restored Windows image before first boot.
* **Partition Cloning** , resizes a source partition to fit a smaller or larger destination volume during the copy.
* **File Extraction** , mounts an image read-only and copies individual files without a full restore.
* **Network Targets** , writes images to SMB, NFS, and SFTP shares from inside the rescue environment.
* **Scheduled Jobs** , queues unattended snapshots through the tray agent on a running Windows install.
* **Image Verification** , recomputes SHA-256 hashes after every write and flags mismatch before the job is marked complete.
* **Compression** , applies zstd levels 1 through 19 per job, trading CPU time against image size.

## Configuration

| Path | Purpose |
|------|---------|
| `%APPDATA%\RedoRescuePro\settings.ini` | User-scope engine defaults, compression level, verification toggle |
| `%LOCALAPPDATA%\RedoRescuePro\jobs\` | Queued and completed job manifests (JSON) |
| `%LOCALAPPDATA%\RedoRescuePro\logs\` | Rotating text logs for the tray agent and CLI |
| `%PROGRAMDATA%\RedoRescuePro\config\` | Machine-wide defaults pushed to all users and the rescue ISO builder |
| `%PROGRAMDATA%\RedoRescuePro\drivers\` | Driver repository consumed by the hardware migration step |
| `%PROGRAMDATA%\RedoRescuePro\usb\` | Cached USB media profiles and bootloader checksums |

| Setting | Default | Notes |
|---------|---------|-------|
| `compression_level` | 3 | zstd 1 to 19; higher values slow imaging noticeably |
| `verify_after_write` | true | Set false only on trusted local disks to save time |
| `image_split_mb` | 0 | 0 means single file; set 4096 for FAT32 targets |
| `auto_start_tray` | true | Toggles the tray agent at Windows sign-in |
| `update_channel` | stable | `stable` or `beta`; beta requires manual confirmation |
| `log_level` | info | `error`, `warn`, `info`, or `debug` |
| `driver_inject` | auto | `auto`, `always`, or `never` during restore |

## Mode Comparison

| Mode | Speed (typical) | Destination Flexibility | Best For |
|------|-----------------|-------------------------|----------|
| Full Disk Image | 90 to 220 MB/s | Any target, same or larger size | Complete machine backup before upgrades |
| Used-Sector Image | 150 to 400 MB/s | Any target sized to used data | Routine snapshots of a healthy system |
| Partition Clone | 120 to 300 MB/s | Resizable destination partition | Moving an OS to a smaller SSD |
| File Extraction | 40 to 120 MB/s | Local disk only | Pulling documents off a failed drive |
| Hardware Migration Restore | 70 to 180 MB/s | Must be equal or larger disk | Replacing a motherboard or platform |

## Keyboard Shortcuts

| Action | Shortcut |
|---------|----------|
| Open job queue in tray app | Ctrl+Shift+J |
| Start selected job | F5 |
| Pause running job | F6 |
| Cancel running job | F7 |
| Toggle verification for current job | Ctrl+Shift+V |
| Open log folder | Ctrl+L |
| Refresh attached disk list | F8 |
| Create USB rescue media | Ctrl+Shift+U |
| Copy image path of selected job to clipboard | Ctrl+Shift+C |
| Exit tray agent | Ctrl+Q |

## Command-Line Options

| Flag | Argument | Purpose |
|------|----------|---------|
| `--source` | `\\.\PhysicalDriveN` or drive letter | Selects the disk or partition to capture |
| `--target` | path or UNC share | Destination file, directory, or network path |
| `--mode` | `full`, `used`, `clone` | Imaging strategy to apply |
| `--compress` | `0` to `19` | zstd level passed to the engine |
| `--verify` | `on` or `off` | Post-write hash verification |
| `--split` | megabytes | Split image into fixed-size chunks |
| `--log-level` | `error` to `debug` | Overrides `settings.ini` log verbosity |
| `--inject-drivers` | `auto`, `always`, `never` | Controls driver injection during clone or restore |

```bash
redo-cli.exe --source \\.\PhysicalDrive0 --target \\nas01\images\ws-042.redo --mode used --compress 5 --verify on --log-level info
```

| Exit Code | Meaning |
|-----------|---------|
| 0 | Job completed and verified |
| 2 | Verification mismatch, image written but suspect |
| 3 | Target unreachable or insufficient space |
| 4 | Source disk locked or unreadable |
| 5 | Invalid argument or unsupported mode combination |

## Troubleshooting

### Rescue USB Does Not Appear in Boot Menu

The firmware boots straight to Windows despite the USB being inserted and written correctly.

1. Confirm the media was written by the ISO writer, not copied as a file.
2. Disable Secure Boot and enable Legacy or CSM boot, then retry.
3. Use a rear-panel USB 2.0 port; some UEFI builds ignore USB 3.x at POST.
4. Rebuild the media with GPT/UEFI selected explicitly in the writer.

### Image Job Fails at Verification

The job reports exit code 2 and a SHA-256 mismatch after writing to a network share.

1. Switch the target to a local USB disk to rule out the share path.
2. Lower `--compress` to 1 and rerun; high zstd levels can stress marginal RAM.
3. Check the log under `%LOCALAPPDATA%\RedoRescuePro\logs\` for the failing block offset.
4. Run a surface check on the target disk before retrying the job.

### Restored System Boots to a Black Screen

The clone completes but the migrated Windows install hangs before the login screen.

1. Reboot the rescue media and rerun the restore with `--inject-drivers always`.
2. Confirm the driver repository under `%PROGRAMDATA%\RedoRescuePro\drivers\` contains the new chipset package.
3. Boot the restored install in Safe Mode once to let Windows finalize driver binding.
4. Verify the destination disk uses the same partition scheme (GPT versus MBR) as the source.

### Tray Agent Will Not Start

The tray icon is missing and scheduled jobs do not fire.

1. Check `%LOCALAPPDATA%\RedoRescuePro\logs\` for a lock error on `jobs\`.
2. Delete stale `.lock` files in the jobs folder, then restart the agent.
3. Set `auto_start_tray` to true in `settings.ini` and sign out and back in.
4. Reinstall the host tooling if the agent binary is missing from Program Files.

## FAQ

### Can Redo Rescue Pro image a BitLocker-encrypted volume without the recovery key?

No. The engine copies sectors as-is, but a BitLocker volume is unreadable in the rescue environment unless you supply the recovery key during the mount step. Suspended BitLocker on the source machine avoids the prompt entirely.

### Does the driver injector work for Windows Server images, or only client builds?

It works for both, but the driver repository ships client-focused packages by default. Server chipset and storage drivers must be added manually under `%PROGRAMDATA%\RedoRescuePro\drivers\` before the restore pass.

### How does the engine handle a destination disk smaller than the source?

Used-sector mode and partition clone mode can shrink the destination as long as used data fits the target. Full disk mode requires an equal or larger destination and aborts at the argument validation stage with exit code 5.

## Notes

Redo Rescue Pro is distributed by its respective vendor. Windows, BitLocker, and Secure Boot are trademarks of Microsoft Corporation. Other product names are acknowledged as property of their owners. Feature availability varies by build; consult the vendor release notes for the exact version you deploy.