# ry-verify

**Version 7.313.0** · [Changelog](CHANGELOG.md) · [Verification and drift guide (PDF)](README.pdf)

ry-verify audits the CachyOS profile that [ry-install](https://github.com/ryanmusante/ry-install) deploys on the Beelink GTR9 Pro. It regenerates all 18 [managed files](#managed-files) in memory and compares them with the installed copies. It also checks the live kernel command line, hardware, modules, sysctl, units, systemd-logind, systemd-resolved, Wi-Fi, fstab, swap and session state.

Use `--verify` for the full audit and `--check` for the silent [drift probe](#checks). The probe exits `0` if it finds no drift, `10` if it confirms drift and `3` if a prerequisite or check failed before it confirmed any. See [Exit Codes](#exit-codes) for other outcomes.

**Inside the PDF.** Use the decision diagram in section 4 to interpret a silent probe. Section 7 compares the scope of both modes. Section 11 explains how to check file ownership before cleanup, and section 14 how to trace a result through a log. The guide is a PDF/X-4 file for print, so page numbers and bookmarks take the place of links.

## Quick Start

> [!WARNING]
> Check the [requirements](#requirements) first. Reboot after a successful install, then verify. If ry-install exited `4` or printed `DO NOT REBOOT`, follow its recovery steps before you reboot.
>
> Run the script as your regular user. Never launch the script itself with `sudo`.

```fish
git clone https://github.com/ryanmusante/ry-verify.git ~/src/ry-verify
cd ~/src/ry-verify
chmod +x ry-verify.fish
sudo -v
./ry-verify.fish
```

**Read the totals.** The static and runtime phases each end with `VERIFICATION SUMMARY`. Each `Results:` line counts that phase's `OK`, `WARN`, `FAIL` and `GEN_FAIL` results. `GEN_FAIL` means the verifier could not generate a file's expected content. The overall line reads `Combined (static + runtime):` or, after startup warnings, `Combined (startup + static + runtime):`. The last line gives the JSONL path after `[INFO] Log file:` or reports `[WARN] Log writes failed`.

**Startup warnings.** `--verify` prints startup warnings before the static phase, and neither phase total includes them. Examples are a root UUID that `findmnt` cannot resolve, an unreadable CPU model and a mismatch with `EXPECTED_CPU_MATCH`. On a Btrfs subvolume, ZFS, device-mapper or md RAID root, ry-install refuses a full install while the verifier warns and continues.

**Early stops.** A failed prerequisite exits `3` before either phase. If sudo authentication fails at the start of a phase, the run ends without that phase's summary or the combined total. See [Exit Codes](#exit-codes).

## Requirements

| Requirement | Detail |
|---|---|
| OS | CachyOS (Arch-based) with systemd-boot and Boot Loader Specification (BLS) entries. |
| Boot partition | Mount the EFI system partition (ESP) at `/boot` or link `/boot` to its mount point. An extended boot loader partition (XBOOTLDR) is not supported. At least one kernel other than `linux-cachyos-eac` needs its own image and boot entry. Unified kernel images (UKIs) alone are not supported. |
| Shell | fish 3.6 or newer, with its default `regex-easyesc` feature on. |
| Hardware | CPU matching `Ryzen AI Max`. On any other CPU, `--verify` warns and continues. `--check` exits `3` unless you set the [hardware override](#environment-overrides). |
| BIOS | Flat 85 W ceiling and `TjMax = 90 °C`. See [BIOS](#bios). |
| Privileges | Run as a regular user with sudo rights and cache credentials with `sudo -v`. |
| Tools | GNU coreutils, `findmnt`, `awk`, `grep`, `find`, `cmp`, `pacman` and `systemctl`. Without `cmp`, `pacman` or `systemctl`, `--verify` warns and skips their checks. |

**Sudo prompts.** If sudo requires a password and no credential is cached, `--check` exits `3` without prompting, and `--verify` prompts only when stdin and stderr are both terminals. The run stops if it cannot prompt or the prompt fails. It also stops if the credential does not stay cached (`timestamp_timeout=0`). See [Exit Codes](#exit-codes).

## Usage

| Invocation | Behavior |
|---|---|
| `./ry-verify.fish` | Run the full audit, the same as `--verify`. Results go to stderr. |
| `./ry-verify.fish --check` | Run the silent [drift probe](#checks). The [exit code](#exit-codes) is the result. |
| `--help` (`-h`), `--version` (`-v`) | Print help or version. Only these write to stdout. |

The run exits `2` if you combine the modes, add a positional argument or use ry-install's `--install-file`.

Each run that passes argument parsing, other than `--help` and `--version`, writes one JSONL log (`0600`) to `~/ry-install/logs/YYYY-MM-DD/MODE-YYYYMMDD-HHMMSS±ZZZZ-PID.jsonl`, where `MODE` is `verify` or `check`. The log and the console output hold home paths and the root UUID, and a full audit adds the address of each connected Bluetooth audio device. Some findings also quote Wi-Fi names or fstab lines. Review both before you post them.

Even during a silent probe, fish itself or a `fish_exit` hook in your fish configuration may print. See section 3 of the [guide](README.pdf).

## Exit Codes

| Code | Meaning |
|---|---|
| `0` | Success, including runs with only `WARN` rows and a clean `--check`. |
| `1` | A `FAIL` or `GEN_FAIL` in `--verify`. A sourced or piped run, refused before it reads any option. Help or version output lost to a full or broken stdout. |
| `2` | Invalid arguments or a run as root. A valid `--check` run as root exits `3` silently instead. |
| `3` | A prerequisite failed or the probe stopped before a verdict. If static checks failed and sudo authentication then fails before runtime, the audit exits `1` instead. See [Diagnose Exit 3](#diagnose-exit-3). |
| `10` | `--check` confirmed drift. A check that fails later in the same run does not change this result. |
| `128+N` | Signal `N` ended the run. `SIGHUP` (`129`), `SIGINT` (`130`), `SIGABRT` (`134`) and `SIGTERM` (`143`) allow cleanup. Other fatal signals, including `SIGKILL` (`137`) and `SIGUSR1` (`138`), skip cleanup. |

### Diagnose Exit 3

- **Dependencies.** Check for `findmnt`, `sudo`, GNU `find` and GNU coreutils. `--verify` also needs `awk` and `grep`, and `--check` needs `systemctl`. See section 4 of the [guide](README.pdf) for the coreutils programs that the verifier needs.
- **Startup.** Check the fish version, `regex-easyesc`, conflicting universal variables, `HOME`, the [log tree](#safety-and-reliability), embedded values and the sudo cache.
- **Silent probe.** `findmnt` must report a well-formed root UUID. The [hardware override](#environment-overrides) bypasses only an unreadable or mismatched CPU model (`EXPECTED_CPU_MATCH`). A generator failure, lapsed sudo cache, unreadable `/proc/cmdline` or failed unit query before any confirmed drift leaves the probe without a verdict. It exits `3` silently.

### Interrupted Runs

**Detached runs.** A run started with `SIGHUP` ignored, such as `nohup ./ry-verify.fish > verify.out 2>&1 &`, survives terminal closure. If sudo requires a password, closing the terminal ends the cached credential. Later checks that need root show a `WARN` (`sudo cache lapsed`), or the run exits `3`. See section 4 of the [guide](README.pdf).

## Environment Overrides

Skipping the hardware check makes the result unreliable. On the wrong CPU, the probe expects a kernel command line and initramfs `MODULES` that do not fit that CPU.

| Variable | Effect |
|---|---|
| `RY_INSTALL_SKIP_HARDWARE_CHECK=1` | Let `--check` continue when the CPU model does not match `EXPECTED_CPU_MATCH` or cannot be read, instead of exiting `3`. |
| `NO_COLOR` | Disable colored output when set to a nonempty value ([no-color.org](https://no-color.org)). `TERM=dumb` disables color too. |

## Managed Files

[ry-install's managed file list](https://github.com/ryanmusante/ry-install#managed-files) names all 18 paths in deployment order. Both modes check the 15 boot and system files for mode `0644` and owner `root:root` and the three user files for mode `0600`. The full audit also checks the owner of the user files. Under `/boot`, the probe skips mode and owner, and the full audit skips both if the filesystem is VFAT or its type is unknown.

## Checks

The full audit runs static checks before runtime checks. Console headings show the group in capitals, such as `WIFI STATE`. After a fresh install, `--check` reports drift until you reboot.

| Mode | Scope | How to read the result |
|---|---|---|
| `--verify` | All applicable groups below, including fstab options, packages and boot entries. | Review warnings and failures in both phase summaries and the combined total. |
| `--check` | Bytes, modes and symlinks of the managed files, owners of the boot and system files, `KERNEL_PARAMS` and `rw` in the live `/proc/cmdline`, unit states and the live nftables input policy. | Read the exit code. |

A restart or ruleset reload pending in `~/ry-install/pending-apply` counts as drift only if it leaves an expected unit down or no ruleset live. See section 7 of the [guide](README.pdf) for the full scope.

### Static Checks

| Group | Scope |
|---|---|
| Boot configuration | The ESP layout, `loader.conf`, `sdboot-manage.conf`, `/etc/kernel/cmdline`, `mkinitcpio.conf` and the boot entries. Also settings that outrank those files: drop-ins in `sdboot-manage.conf.d` or `mkinitcpio.conf.d` and, in a mkinitcpio preset, `_config` and the flags `-c`, `-A`, `-z` and `-S` in `_options`. |
| System configuration | Settings for resolved, logind, NetworkManager and its dispatcher logging, `iw-regdomain`, Bluetooth, `cpupower-service.conf`, sysctl, udev, modprobe and nftables (`nft -c`). Also unmanaged `60-ry-` drop-ins in `/etc/modprobe.d`. |
| User configuration | `environment.d` (`ENV_VARS`), MangoHud and WirePlumber `bluez5.roles`. Also an `/etc/MangoHud.conf`, which outranks the managed file, and other WirePlumber config that sets `bluez5.roles` or overrides `monitor.bluez.properties`. |
| Packages | `PKGS_ADD` and `EXPECTED_VULKAN_PKGS` present with complete pacman records, `PKGS_DEL` absent. Also `IgnorePkg` and `ParallelDownloads` in `pacman.conf`. |
| Services | Mask state of the units in `MASK`. Also other units that are masked in `/etc` or `/run`. |
| Syntax validation | `mkinitcpio.conf` syntax (`bash -n`) and the presence of its live `HOOKS`, but not their order. |
| Checksum verification | Installed bytes against generator output, with no symlink at a managed path. Also recovery copies in `~/ry-install/backups/` and stray files beside managed files. |

**Boot entries.** The verifier reads boot entries as systemd-boot does, and an entry that systemd-boot would drop as malformed is a `FAIL`. A `linux` entry needs its kernel and `initrd` files. A non-fallback one must also carry `rw` and every `KERNEL_PARAMS` token and must not name another root UUID. Each installed kernel needs a `linux` entry for the image in its package. Back up hand-added entries before you follow any boot repair hint. `sdboot-manage gen` deletes all entries first. So do a kernel install or upgrade with pacman and `ry-install.fish --install-file` for a boot file. See section 7 of the [guide](README.pdf) for the exact rules and the exceptions.

**Not read.** The audit does not read the EFI variables that the systemd-boot menu or `bootctl` sets. They override `default`, `timeout` and `console-mode` in `loader.conf`.

**Unmanaged items.** See [Troubleshooting](#troubleshooting) for masks, drop-ins and files that the full audit reports but the profile does not manage.

### Runtime Checks

| Group | Scope |
|---|---|
| Kernel cmdline | `KERNEL_PARAMS` and `rw` in the live `/proc/cmdline`, none overridden by a later unmanaged value. Also kernel parser rejections. |
| Hardware state | GPU DPM level, `EXPECTED_SCALING_DRIVER`, CPU governor, EPP, `amd_pstate` status, prefcore, `dynamic_epp` (7.1 and 7.2 kernels) and boost. |
| Module state | Module parameters, `nowatchdog` via `kernel.watchdog`, NVMe I/O scheduler and blacklists. |
| Service state | `EXPECTED_SERVICES` units and `systemd-resolved.service`, inactive `MASK` units, user units and firewall posture. The live nftables input policy (drop) and IPv4 ping accept rule. The live `Handle*Key*` settings of logind and the mDNS and LLMNR settings of resolved. |
| Wi-Fi state | Interface, connection, effective NetworkManager backend and an unmanaged Wi-Fi P2P device. Live power saving on a connected device. |
| Environment state | Session `ENV_VARS`, live sysctl, fstab ext4 entries and live ext4 mount options. Active swap devices, xswap while zswap is off, `/dev/ntsync` and the wireless regulatory domain. No hands-free profile (HFP/HSP) on a connected Bluetooth card unless `WP_BLUEZ_ROLES` adds one. |
| File permissions | NetworkManager connection files, installed files and the parent directories of managed files. |

**Skipped checks and timeouts.** With no user bus, `--verify` shows one `WARN` for each check it skips: session `ENV_VARS`, user units and Bluetooth roles. A `systemctl --user`, `pactl` or `nmcli` call that takes over 5 seconds counts as failed.

## Safety and Reliability

**Read-only operation.** Neither mode takes a lock or writes outside the log tree at `~/ry-install/logs/`. The programs that a run uses do keep their own state. For example, sudo renews its cached credential and fish creates its missing directories under `HOME`. The verifier keeps the log directories at `0700` and writes nothing to `/tmp`. It creates a missing `~/ry-install` with mode `0700` and preserves the mode of an existing one.

**Log tree.** The verifier exits `3` if `~/ry-install` is group- or world-writable or if another user owns that directory, the log directory, a dated directory or a link at one of these paths.

## Embedded Values

> [!CAUTION]
> `ry-install.fish` and `ry-verify.fish` carry their shared tunables verbatim and ship in lockstep. Clone both repositories at the same version. If the versions differ, `ry-verify.fish` can check values that `ry-install.fish` does not deploy.

**Array lengths.** Both scripts pin each shared array's length in `_ir_validate_counts`, for example `KERNEL_PARAMS:15`. When you add or drop an element, update the `NAME:<n>` pin in each script that has one. Otherwise that script refuses to run with `NAME count drift` and exits `3`. The accepted-value sets `_RY_DPM_LEVELS`, `_RY_EPP_LEVELS` and `_RY_BLUEZ_ROLES` carry no pin. For a kernel token, see [ry-install's Kernel Parameter Notes](https://github.com/ryanmusante/ry-install#kernel-parameter-notes).

**Managed files.** To add or drop a managed file, follow [ry-install's Embedded Values](https://github.com/ryanmusante/ry-install#embedded-values), which lists the changes to both scripts. A wrong total exits `3` with `_RY_MANAGED_FILE_COUNT drift`.

**Shared values.** [ry-install's README](https://github.com/ryanmusante/ry-install#embedded-values) lists the shared values, packages and units and explains the tuning choices.

### Verify-Only Keys

- `EXPECTED_SCALING_DRIVER` = `amd-pstate-epp` — Live scaling driver under `amd_pstate=active`. Set it to `amd-pstate` when `KERNEL_PARAMS` carries `amd_pstate=passive` or `amd_pstate=guided`. Then also set `CPUPOWER_GOVERNOR` to `schedutil` in both scripts, because `powersave` holds the minimum frequency in these modes.

## BIOS

The verifier does not check firmware. See [ry-install's BIOS section](https://github.com/ryanmusante/ry-install#bios) for the settings that the profile assumes.

## Troubleshooting

**Unmanaged `60-ry-` drop-in.** Run `pacman -Qo` on each reported `/etc/modprobe.d` path. The answer `No package owns` confirms an unowned file. Resolve any other error first. Check an unowned file for local use and back up any edits before removing it with `sudo rm`.

**Masked unit not in `MASK`.** If an earlier `MASK` entry masked it, run `sudo systemctl unmask <unit>`. Leave distribution and hand-made masks alone.

**Other WirePlumber config sets `bluez5.roles`.** WirePlumber adds the roles in that file to the profile's. A later `override.monitor.bluez.properties` replaces them. Remove the key or the `override.` prefix from that file. Then run `systemctl --user restart wireplumber.service`.

**Stray files.** A `Stray:` label normally means neither the profile nor a package owns the file. Package-owned files appear as `Package file:`. If you see `Package ownership unread`, even package-owned files can appear as stray. Resolve the stated cause and rerun the verifier before deleting anything. Confirm that nothing uses a stray file before removing it.

**`.pacnew` sibling.** It contains a package's new default for a managed file. Review it and carry wanted settings into both scripts' generators. Then remove the extra file. Direct edits to a managed file create drift and the installer overwrites them.

## Contributing

Use [GitHub issues](https://github.com/ryanmusante/ry-verify/issues) for questions and bug reports. This profile targets a single host. Open an issue before submitting a pull request.

## License

MIT. See [LICENSE](LICENSE).
