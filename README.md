# ry-verify

**Version 7.313.0** · [Changelog](CHANGELOG.md) · [Verification and drift guide (PDF)](README.pdf)

ry-verify audits the GTR9 Pro CachyOS profile deployed by [ry-install](https://github.com/ryanmusante/ry-install). It regenerates all 18 [managed files](#managed-files) in memory and compares the installed bytes. It also checks the live kernel command line, hardware, modules, sysctl, units, logind, resolved, Wi-Fi, fstab, swap and session state.

Use `--verify` for a full report. Use `--check` for a silent probe of the [drift subset](#checks). For that probe, `0` means clean, `10` means confirmed drift and `3` means a prerequisite or check failed before drift was confirmed. See [Exit Codes](#exit-codes) for other outcomes.

**Inside the PDF.** Use the decision diagram in section 4 to interpret a silent probe. Section 7 compares the scope of both modes. Section 11 explains how to check file ownership before cleanup. The guide is a PDF/X-4 file for print, so page numbers and bookmarks take the place of links.

## Quick Start

> [!WARNING]
> Check the [requirements](#requirements) first. Reboot after installing the profile, then verify.
>
> Run the script as your regular user. Never launch the script itself with `sudo`.

```fish
git clone https://github.com/ryanmusante/ry-verify.git ~/src/ry-verify
cd ~/src/ry-verify
chmod +x ry-verify.fish
sudo -v
./ry-verify.fish
```

**Read the totals.** The static and runtime phases each end with `VERIFICATION SUMMARY`. Each `Results:` line counts that phase's `OK`, `WARN`, `FAIL` and `GEN_FAIL` results. `GEN_FAIL` means the verifier could not generate a file's expected content. The overall line reads `Combined (static + runtime):` or, after startup warnings, `Combined (startup + static + runtime):`. Look for `[INFO] Log file:` with the JSONL path or `[WARN] Log writes failed`.

**Startup warnings.** In `--verify`, warnings appear before the static phase. Neither phase total includes them. Examples include a root UUID that `findmnt` cannot resolve, an unreadable CPU model or a mismatch with `EXPECTED_CPU_MATCH`. On a Btrfs subvolume, ZFS, device-mapper or md RAID root, ry-install refuses a full install while the verifier warns and continues.

**Early stops.** A failed prerequisite exits `3` before either phase. If sudo authentication fails at the start of a phase, the run ends without that phase's summary or the combined total. See [Exit Codes](#exit-codes).

## Requirements

| Requirement | Detail |
|---|---|
| OS | CachyOS (Arch-based) with systemd-boot and BLS entries. Mount the ESP at `/boot` or link `/boot` to its mount point. XBOOTLDR is not supported. Neither are unified kernel images (UKIs) or `linux-cachyos-eac` alone: at least one other kernel needs its own image and boot entry. |
| Shell | fish 3.6 or newer, with its default `regex-easyesc` feature on. |
| Hardware | CPU matching `Ryzen AI Max`. On any other CPU, `--verify` warns and continues. `--check` exits `3` unless you set the [hardware override](#environment-overrides). |
| BIOS | Flat 85 W ceiling and `TjMax = 90 °C`. See [BIOS](#bios). |
| Privileges | Run as a regular user with sudo rights and cache credentials with `sudo -v`. |
| Tools | GNU coreutils, `findmnt`, `awk`, `grep`, `find`, `cmp`, `pacman` and `systemctl`. Without `cmp`, `pacman` or `systemctl`, `--verify` warns and skips their checks. |

**Sudo prompts.** If sudo requires a password and none is cached, `--check` exits `3` without prompting, while `--verify` prompts only when stdin and stderr are both terminals. The run stops if the prompt is unavailable or fails, or if the cache stays empty afterward (`timestamp_timeout=0`). See [Exit Codes](#exit-codes).

## Usage

| Invocation | Behavior |
|---|---|
| `./ry-verify.fish` | Run the full audit, the same as `--verify`. Results go to stderr. |
| `./ry-verify.fish --check` | Run the silent [drift probe](#checks). The [exit code](#exit-codes) is the result. |
| `--help` (`-h`), `--version` (`-v`) | Print help or version. Only these write to stdout. |

The run exits `2` if you combine the modes, add a positional argument or use ry-install's `--install-file`.

Each run that passes argument parsing, other than `--help` and `--version`, writes one JSONL log (`0600`) to `~/ry-install/logs/YYYY-MM-DD/MODE-YYYYMMDD-HHMMSS±ZZZZ-PID.jsonl`, where `MODE` is `verify` or `check`.

Even during a silent probe, fish itself may warn on stderr, for example when it cannot open the starting directory. A `fish_exit` hook in your fish configuration still runs and may print, too. See section 3 of the [guide](README.pdf).

## Exit Codes

| Code | Meaning |
|---|---|
| `0` | Success, including runs with only `WARN` rows and a clean `--check`. |
| `1` | A `FAIL` or `GEN_FAIL` in `--verify`. A sourced or piped run, refused before it reads any option. Help or version output lost to a full or broken stdout. |
| `2` | Invalid arguments or a run as root. A valid `--check` run as root exits `3` silently instead. |
| `3` | A prerequisite failed or the probe stopped before a verdict. If static checks failed and sudo authentication then fails before runtime, the audit exits `1` instead. See [Diagnose Exit 3](#diagnose-exit-3). |
| `10` | `--check` confirmed drift. A check that fails later in the same run does not change this result. |
| `128+N` | Signal `N` ended the run. HUP (`129`), INT (`130`), ABRT (`134`) and TERM (`143`) allow cleanup. Other fatal signals, including KILL (`137`) and USR1 (`138`), skip cleanup. |

A run started with `SIGHUP` ignored, such as `nohup ./ry-verify.fish > verify.out 2>&1 &`, survives terminal closure. If sudo requires a password, closing the terminal ends the cached credential. Later checks that need root show a `WARN` (`sudo cache lapsed`), or the run exits `3`. See section 4 of the [guide](README.pdf).

### Diagnose Exit 3

- **Dependencies.** Check for `findmnt`, `sudo`, GNU `find` and GNU coreutils. `--verify` also needs `awk` and `grep`, and `--check` needs `systemctl`. See section 4 of the [guide](README.pdf) for the coreutils programs that the verifier needs.
- **Startup.** Check the sudo cache, embedded values, `HOME` and the [log tree](#safety-and-reliability). Fish must report a parsable version of at least 3.6, have `regex-easyesc` enabled and have no universal variable named like internal script state.
- **Silent probe.** `findmnt` must report a well-formed root UUID. The [hardware override](#environment-overrides) bypasses only an unreadable or mismatched CPU model (`EXPECTED_CPU_MATCH`). A generator failure, expired sudo credential, unreadable `/proc/cmdline` or failed unit query before any confirmed drift leaves the probe without a verdict. It exits `3` silently.

## Environment Overrides

Skipping the hardware check is the risky override. A wrong-CPU run compares against an incorrect kernel command line and initramfs `MODULES`.

| Variable | Effect |
|---|---|
| `RY_INSTALL_SKIP_HARDWARE_CHECK=1` | Let `--check` continue when the CPU model does not match `EXPECTED_CPU_MATCH` or cannot be read, instead of exiting `3`. |
| `NO_COLOR` | Disable colored output when set to a nonempty value ([no-color.org](https://no-color.org)). `TERM=dumb` disables color too. |

## Managed Files

[ry-install's managed file list](https://github.com/ryanmusante/ry-install#managed-files) covers all 18 paths in deployment order. Both modes check `0644` and `root:root` for system files where supported. The silent probe skips mode and ownership under `/boot`. The full audit skips those attributes when the boot filesystem is VFAT or its type is unknown. Both modes check the 3 user files for `0600`. The full audit also checks their owner.

## Checks

The full audit runs static checks before runtime checks. Console headings show the group in capitals, such as `WIFI STATE`. After a fresh install, `--check` reports drift until you reboot.

| Mode | Scope | How to read the result |
|---|---|---|
| `--verify` | All applicable groups below, including fstab options, packages and `$BOOT` entries. | Review warnings and failures in both phase summaries and the combined total. |
| `--check` | Managed bytes, modes, symlinks, system file owners, live `/proc/cmdline` tokens, unit states and the live nftables input policy. | Read the exit code. |

A restart or ruleset reload pending in `~/ry-install/pending-apply` counts as drift only if it leaves an expected unit down or no ruleset live. See section 7 of the [guide](README.pdf) for the full scope.

### Static Checks

| Group | Scope |
|---|---|
| Boot configuration | The ESP layout, `loader.conf`, `sdboot-manage.conf`, `/etc/kernel/cmdline`, `mkinitcpio.conf` and the `$BOOT` entries. Also drop-ins in `sdboot-manage.conf.d` or `mkinitcpio.conf.d` and a mkinitcpio preset `_config`, which outrank those files. |
| System configuration | Settings for resolved, logind, NetworkManager and its dispatcher logging, `iw-regdomain`, Bluetooth, `cpupower-service.conf`, sysctl, udev, modprobe and nftables (`nft -c`). Also unmanaged `60-ry-` drop-ins. |
| User configuration | `environment.d` (`ENV_VARS`), MangoHud and WirePlumber `bluez5.roles`. Also an `/etc/MangoHud.conf`, which outranks the managed file, and other WirePlumber config that sets `bluez5.roles` or overrides `monitor.bluez.properties`. |
| Packages | `PKGS_ADD` and `EXPECTED_VULKAN_PKGS` present with complete pacman records, `PKGS_DEL` absent. Also `IgnorePkg` and `ParallelDownloads` in `pacman.conf`. |
| Services | Mask state of the units in `MASK`. Also admin-scope masks not in `MASK`. |
| Syntax validation | `mkinitcpio.conf` syntax (`bash -n`) and the presence of its live `HOOKS`, but not their order. |
| Checksum verification | Installed bytes against generator output, with no symlink at a managed path. Also recovery copies in `~/ry-install/backups/` and stray files beside managed files. |

**Boot entries.** The verifier reads `$BOOT` entries as systemd-boot does. An entry with no `linux`, `uki`, `uki-url`, `efi` or, from systemd 263 on, `efi-next-boot` line is a `FAIL` because systemd-boot drops it. So is an entry with more than one of these kinds, which systemd-boot drops from 258 on. A `linux` entry needs its kernel and `initrd` files. A non-fallback one must also carry every `KERNEL_PARAMS` token, none overridden by a later unmanaged value, and must not name another root UUID. Each installed kernel needs a `linux` entry, except `linux-cachyos-eac` and kernels whose preset builds a UKI. The image that entry names must match the one in the kernel's package, apart from a Secure Boot signature, and that package must be complete, including the `modules.dep.bin` that its pacman hooks generate.

**Not read.** Some settings outrank the boot files and get no row. EFI variables set in the systemd-boot menu or with `bootctl` override `default`, `timeout` and `console-mode` in `loader.conf`. A `-c` in a mkinitcpio preset's `_options` replaces `mkinitcpio.conf`, as its `_config` does. Other options there override parts of it, such as `-z` its `COMPRESSION` and `-S` its `HOOKS`.

### Runtime Checks

| Group | Scope |
|---|---|
| Kernel cmdline | `KERNEL_PARAMS` and `rw` in the live `/proc/cmdline`, none overridden by a later unmanaged value. Also kernel parser rejections. |
| Hardware state | GPU DPM level, CPU governor, EPP, `EXPECTED_SCALING_DRIVER`, `amd_pstate` status, prefcore, `dynamic_epp` (7.1 and 7.2 kernels) and boost. |
| Module state | Module parameters, `nowatchdog` via `kernel.watchdog`, NVMe I/O scheduler and blacklists. |
| Service state | `EXPECTED_SERVICES` units and those implied by `conf.d` files, inactive `MASK` units, user units and firewall posture. The live nftables input policy (drop) and IPv4 ping accept rule. The live `Handle*Key*` settings of logind and the mDNS and LLMNR settings of resolved. |
| Wi-Fi state | Interface, connection, effective NetworkManager backend and an unmanaged Wi-Fi P2P device. Live power save on a connected device. |
| Environment state | Session `ENV_VARS`, live sysctl, fstab ext4 entries and live ext4 mount options. Active swap devices, xswap while zswap is off, `/dev/ntsync` and the wireless regulatory domain. No HFP/HSP profile on a connected Bluetooth card unless `WP_BLUEZ_ROLES` adds one. |
| File permissions | NetworkManager connection files, installed files and the parent directories of managed files. |

**Skipped checks.** With no user bus, `--verify` shows one `WARN` for each check it skips: session `ENV_VARS`, user units and Bluetooth roles. A `systemctl --user`, `pactl` or `nmcli` call that takes over 5 seconds counts as failed.

## Safety and Reliability

**Read-only operation.** Neither mode takes a lock or writes outside the log tree at `~/ry-install/logs/`. The programs that a run uses do keep their own state. For example, sudo renews its cached credential, fish creates its missing directories under `HOME` and GnuPG creates a missing `/run/user/UID/gnupg` for `pacman` during `--verify`. The verifier keeps the log directories at `0700` and writes nothing to `/tmp`. It creates a missing `~/ry-install` with mode `0700` and preserves the mode of an existing one.

**Log tree.** The verifier exits `3` if `~/ry-install` is group- or world-writable. It also exits `3` if another user owns it, the log directory, a dated directory or a link at one of those paths.

**Unowned state.** `--verify` also reports masks, drop-ins and files the profile does not own. See [Troubleshooting](#troubleshooting).

## Embedded Values

> [!CAUTION]
> `ry-install.fish` and `ry-verify.fish` carry their shared tunables verbatim and ship in lockstep. Clone both repos at the same version. A version mismatch leaves `ry-verify.fish` checking values `ry-install.fish` no longer deploys.

**Array lengths.** Both scripts pin each shared array's length in `_ir_validate_counts`, for example `KERNEL_PARAMS:15`. When you add or drop an element, update the `NAME:<n>` pin in each script that has one. Otherwise that script refuses to run with `NAME count drift` and exits `3`. The accepted-value sets `_RY_DPM_LEVELS`, `_RY_EPP_LEVELS` and `_RY_BLUEZ_ROLES` carry no pin. For a kernel token, see [ry-install's Kernel Parameter Notes](https://github.com/ryanmusante/ry-install#kernel-parameter-notes).

**Managed files.** Each managed file is an element of `SYSTEM_DESTINATIONS` or `USER_DESTINATIONS`. When you add or drop one, update that array's pin and `_RY_MANAGED_FILE_COUNT` in both scripts. They check this total first. A wrong total exits `3` with `_RY_MANAGED_FILE_COUNT drift`. A new file also needs its `_content_*` generator in both scripts. For a boot file, add its path to `_RY_BOOT_CRITICAL_DSTS` in both scripts, too. Keep a new system file below `/etc` or `/boot`, because both scripts read any other path without root. When you drop a file, delete its checks from `ry-verify.fish`. [ry-install's Embedded Values](https://github.com/ryanmusante/ry-install#embedded-values) lists what else `ry-install.fish` needs.

Value lists, package and unit sets and tuning rationale live in [ry-install](https://github.com/ryanmusante/ry-install). The key below exists only in `ry-verify.fish`.

### Verify-Only Keys

- `EXPECTED_SCALING_DRIVER` = `amd-pstate-epp` — Live scaling driver under `amd_pstate=active`. Set it to `amd-pstate` when `KERNEL_PARAMS` carries `amd_pstate=passive` or `amd_pstate=guided`. Then also set `CPUPOWER_GOVERNOR` to `schedutil` in both scripts, because `powersave` holds the minimum frequency in these modes.

## BIOS

The verifier does not check firmware. The assumed ceiling and its settings live in [ry-install's BIOS section](https://github.com/ryanmusante/ry-install#bios). The 85 W limits are this profile's own choice. [gtr9pro-bios-reference](https://github.com/ryanmusante/gtr9pro-bios-reference) lists each setting's options and codes and advises Auto for all of them but `TjMax`.

## Troubleshooting

**Unmanaged `60-ry-` drop-in.** Run `pacman -Qo` on each reported `/etc/modprobe.d` path. The answer `No package owns` confirms an unowned file. Resolve any other error first. Check an unowned file for local use and back up any edits before removing it with `sudo rm`.

**Masked unit not in `MASK`.** If an earlier `MASK` entry masked it, run `sudo systemctl unmask <unit>`. Leave distribution and hand-made masks alone.

**Other WirePlumber config sets `bluez5.roles`.** WirePlumber adds the roles in that file to the profile's. A later `override.monitor.bluez.properties` replaces them. Remove the key or the `override.` prefix from that file. Then run `systemctl --user restart wireplumber.service`.

**Stray files.** A `Stray:` label normally means neither the profile nor a package owns the file. Package-owned files appear as `Package file:`. If you see `Package ownership unread`, even package-owned files can appear as stray. Resolve the stated cause and rerun the verifier before deleting anything. Confirm that nothing uses a stray file before removing it.

**`.pacnew` sibling.** It contains a package's new default for a managed file. Review it and carry wanted settings into both scripts' generators. Then remove the extra file. Direct edits to a managed file create drift and the installer overwrites them.

## Contributing

Use [GitHub issues](https://github.com/ryanmusante/ry-verify/issues) for questions and bug reports. This profile targets a single host. Open an issue before a pull request.

## License

MIT. See [LICENSE](LICENSE).
