# ry-verify

**Version 7.312.0** · [Changelog](CHANGELOG.md) · [Verification and drift guide (PDF)](README.pdf)

ry-verify audits the GTR9 Pro CachyOS profile deployed by [ry-install](https://github.com/ryanmusante/ry-install). It regenerates all 18 [managed files](#managed-files) in memory and compares the installed bytes. It also checks the live kernel command line, hardware, modules, sysctl, units, logind, resolved, Wi-Fi, fstab, swap and session state.

Use `--verify` for a full report. Use `--check` for a silent probe of the [drift subset](#checks). For that probe, `0` means clean, `10` means confirmed drift and `3` means a prerequisite or probe failed before drift was established. See [Exit Codes](#exit-codes) for other outcomes.

**Inside the PDF.** Use the decision diagram in section 4 to interpret a silent probe. Section 7 compares the scope of both modes. Section 11 explains how to check file ownership before cleanup.

## Quick Start

> [!WARNING]
> Run as your normal user — never run the script itself with `sudo`. Meet [Requirements](#requirements) first. Verify after a reboot.

```fish
git clone https://github.com/ryanmusante/ry-verify.git ~/src/ry-verify
cd ~/src/ry-verify
chmod +x ry-verify.fish
sudo -v
./ry-verify.fish
```

**Read the totals.** The static and runtime phases each end with `VERIFICATION SUMMARY`. Each `Results:` line counts that phase’s `OK`, `WARN`, `FAIL` and `GEN_FAIL` results. The overall line reads `Combined (static + runtime):` or `Combined (startup + static + runtime):` when startup warnings count. Look for `[INFO] Log file:` with the JSONL path or `[WARN] Log writes failed`.

**Startup warnings.** In `--verify`, warnings appear before the static phase. Neither phase total includes them. Examples include a root UUID that `findmnt` cannot resolve, an unreadable CPU model or a mismatch with `EXPECTED_CPU_MATCH`. On a Btrfs subvolume, ZFS, device-mapper or md RAID root, ry-install refuses a full deployment while the verifier warns and continues.

**Early stops.** A failed startup gate exits `3` before either phase. If sudo authentication fails at a phase boundary, the script exits `3` or, if static checks already failed, `1`. It omits the affected phase’s summary and the combined total. See [Exit Codes](#exit-codes).

## Requirements

| Requirement | Detail |
|---|---|
| OS | CachyOS (Arch-based), systemd-boot with BLS entries, the ESP mounted at `/boot`, or `/boot` a symlink to the ESP's mount point (no XBOOTLDR) |
| Shell | fish 3.6 or newer, with its default `regex-easyesc` feature on |
| Hardware | CPU matching `Ryzen AI Max` — on any other CPU `--verify` warns and continues; `--check` exits `3` unless overridden via [Environment Overrides](#environment-overrides) |
| BIOS | flat 85 W ceiling, `TjMax = 90 °C` — see [BIOS](#bios) |
| Privileges | Run as a regular user with sudo rights and cache credentials with `sudo -v`. If sudo requires a password and none is cached, `--check` exits `3` without prompting. In the same circumstances, `--verify` prompts only when stdin and stderr are both terminals. An unavailable or failed prompt, or an empty cache afterward (`timestamp_timeout=0`), stops the run with exit `3`, or `1` if static checks have already failed. |
| Tools | GNU coreutils, `findmnt`, `awk`, `grep`, `find`, `pacman`, `systemctl` — without `pacman` or `systemctl`, `--verify` WARNs and skips those checks |

## Usage

Run `./ry-verify.fish` or `./ry-verify.fish --verify` for a full audit. Use `--check` alone for the silent [drift probe](#checks). Combining modes, supplying positional arguments or using [ry-install](https://github.com/ryanmusante/ry-install)’s `--install-file` returns `2`. Only `--help` (`-h`) and `--version` (`-v`) use stdout. Full audit results go to stderr.

Even during a silent probe, fish may warn on stderr if it cannot open the starting directory, that directory has disappeared or it cannot create its config, data or cache directories or save universal variables under `HOME`. If fish can create a missing `HOME`, it does so silently.

Each run that passes argument parsing, other than `--help` and `--version`, writes one JSONL log (`0600`) to `~/ry-install/logs/YYYY-MM-DD/MODE-YYYYMMDD-HHMMSS±ZZZZ-PID.jsonl`, where `MODE` is `verify` or `check`. A fresh install's `./ry-verify.fish --check` reports drift until reboot.

## Exit Codes

| Code | Meaning |
|---|---|
| `0` | OK — success, `WARN`-only runs, and a clean `--check` |
| `1` | a `--verify` `FAIL` or `GEN_FAIL` row; a sourced or piped run, refused before any option is read; or `-h`/`-v` output lost to a full or broken stdout, or under fish 3 a closed one (fish 4 reopens a closed stdout on `/dev/null`) |
| `2` | bad arguments or root misuse — except a valid `--check` run as root, which exits `3` silently |
| `3` | A prerequisite failed or the probe stopped before a verdict. See [Diagnose exit 3](#diagnose-exit-3). If static checks failed and sudo authentication then fails before runtime, the audit returns `1`. |
| `10` | `--check` confirmed drift. A later probe failure leaves this result in effect. |
| `128+N` | HUP, INT, ABRT and TERM return `129`, `130`, `134` and `143` after the current command ends and cleanup runs. Terminal Ctrl-C reaches that command too. A `kill` targeting only ry-verify waits for it. Other fatal signals, including KILL (`137`) and USR1 (`138`), skip cleanup. |

A run started with `SIGHUP` ignored, as `nohup ./ry-verify.fish > verify.out 2>&1 &` does, goes on after its terminal closes. Its `pacman` reads then run in process groups of their own, so a Ctrl-C waits for them. Where sudo needs a password, its cached credential ends with the terminal: the later checks that need root WARN (`sudo cache lapsed`), or the run ends with exit `3`.

### Diagnose exit 3

- **Dependencies.** Check for GNU `find`, `findmnt`, `sudo` and, for `--check`, `systemctl`. GNU coreutils must provide `basename`, `cat`, `chmod`, `cp`, `date`, `dirname`, `env`, `head`, `id`, `mkdir`, `mktemp`, `mv -T`, `readlink`, `rm`, `rmdir`, `seq`, `sha256sum`, `sleep`, `stat`, `tail`, `tee`, `test`, `tr`, `true`, `truncate`, `uname`, `wc` and `timeout` with `--foreground` and `--kill-after`.
- **Startup.** Check the sudo cache, configuration validation, `HOME` and the [log tree](#safety-and-reliability). A failed startup check or an unresolved sudo prompt stops the run. Fish must report a parseable version of at least 3.6, have `regex-easyesc` enabled and have no universal variable named like internal script state.
- **Silent probe.** `findmnt` must report a well-formed root UUID. The [hardware override](#environment-overrides) bypasses only an unreadable or mismatched CPU model (`EXPECTED_CPU_MATCH`). A generator failure, expired sudo credential, unreadable `/proc/cmdline` or failed unit query before any confirmed drift leaves the probe without a verdict. It exits `3` silently.

## Environment Overrides

Skipping the hardware check is the risky override — a wrong-CPU run compares against an incorrect kernel cmdline and initramfs `MODULES`.

- `RY_INSTALL_SKIP_HARDWARE_CHECK=1` — let `--check` probe a CPU that does not match `EXPECTED_CPU_MATCH`, or whose model cannot be read, instead of exiting `3`
- `NO_COLOR` — disable colored output when set to a non-empty value ([no-color.org](https://no-color.org)); `TERM=dumb` disables color too

## Managed Files

[ry-install’s managed file list](https://github.com/ryanmusante/ry-install#managed-files) covers all 18 paths in deployment order. Both modes check `0644` and `root:root` for system files where supported. The silent probe skips mode and ownership under `/boot`. The full audit skips those attributes when the boot filesystem is VFAT or its type is unknown. Both modes check the three user files for `0600`. The full audit also checks their owner.

## Checks

The full audit runs static checks before runtime checks. Console headings use capitals, including `WIFI STATE`. After a fresh installation, reboot before interpreting drift.

| Mode | Scope | How to read the result |
|---|---|---|
| `--verify` | All applicable groups below, including fstab options, packages and `$BOOT` entries | Review warnings and failures in both phase summaries and the combined total. |
| `--check` | Managed bytes, modes, symlinks, system file owners, live `/proc/cmdline` tokens, unit states and the live nftables input policy | Read the exit code. A later probe failure does not erase drift that has already been confirmed. |

A restart or ruleset reload in `~/ry-install/pending-apply` counts as drift only if it leaves an expected unit down or no ruleset live.

| Group | Scope |
|---|---|
| Static › Boot configuration | the ESP layout (ESP at `/boot` or `/boot` linked to it, no XBOOTLDR), `loader.conf`, `sdboot-manage.conf`, `/etc/kernel/cmdline` (`KERNEL_PARAMS`, `root=UUID`, `rw`), `mkinitcpio.conf`, the `sdboot-manage.conf.d` and `mkinitcpio.conf.d` drop-ins that outrank them, a mkinitcpio preset `_config`, `$BOOT` entries as systemd-boot reads them (one it drops, for no `linux`, `uki`, `uki-url`, or `efi` line or more than one of them, FAILs), each non-fallback `linux` entry's `options` (`KERNEL_PARAMS`, none followed by an unmanaged value of its key, and `root=UUID`, where its last `root=` names one), each `linux` entry's kernel and `initrd` files, and a `linux` entry for each installed kernel but `linux-cachyos-eac`, for which `sdboot-manage` writes none, and one whose `mkinitcpio` preset builds a UKI, which `systemd-boot` lists without an entry |
| Static › System configuration | resolved, logind, NetworkManager dispatcher logging, NetworkManager, `iw-regdomain`, Bluetooth, `cpupower-service.conf`, sysctl drop-in, udev (a rule `udevadm verify` says udev ignores reads as missing), modprobe plus the unmanaged `60-ry-` sweep, nftables (`nft -c` included, for at most 5 s) |
| Static › User configuration | `environment.d` (`ENV_VARS`), MangoHud, WirePlumber `bluez5.roles`, plus any other config in WirePlumber's search path that sets it or overrides `monitor.bluez.properties` |
| Static › Packages | `PKGS_ADD` and `EXPECTED_VULKAN_PKGS` present, `PKGS_DEL` absent, `pacman.conf` `IgnorePkg` and `ParallelDownloads` — a `pacman` or `pacman-conf` read gives up after 30 s |
| Static › Services | `MASK` unit state, plus admin-scope masks not in `MASK` |
| Static › Syntax validation | `mkinitcpio.conf` bash syntax (`bash -n`), live `HOOKS` presence — ordering is not re-checked here |
| Static › Checksum verification | installed bytes compared with generator output, a symlinked destination rejected rather than followed, root-UUID fallback compare, `.ry.bak` and `.ry.orig` copies in the user's own `~/ry-install/backups/` non-empty, except where an empty `.ry.orig` records a file that was empty before ry-install (listed), no directory or symlink at their names, `.ry.absent` markers listed, stray files beside managed files |
| Runtime › Kernel cmdline | live `/proc/cmdline` (`KERNEL_PARAMS` and `rw`, none followed by an unmanaged value of its key), kernel parser rejections |
| Runtime › Hardware state | GPU DPM level, CPU governor, EPP, `EXPECTED_SCALING_DRIVER`, `amd_pstate` status, prefcore, `dynamic_epp` (7.1 and 7.2 kernels), boost |
| Runtime › Module state | module parameters, `nowatchdog` via `kernel.watchdog`, NVMe I/O scheduler, blacklists |
| Runtime › Service state | `conf.d`-implied and `EXPECTED_SERVICES` units, live nftables input policy drop and IPv4 ping accept, `MASK` units inactive, live logind `Handle*Key*` settings and resolved mDNS and LLMNR (`busctl`), user-scope units, firewall posture |
| Runtime › Wi-Fi state | Wi-Fi interface and connection, NetworkManager effective backend (`NetworkManager --print-config`, for at most 5 s), live power save on a connected device (`iw`), unmanaged Wi-Fi P2P device |
| Runtime › Environment state | session `ENV_VARS`, live sysctl via `/proc/sys`, fstab ext4 entries, live ext4 mount options, active swap devices (`/proc/swaps`), xswap while zswap is off, `/dev/ntsync`, wireless regulatory domain (a self-managed card's own, else the global one), no HFP/HSP profile on a connected Bluetooth card (`pactl` on the per-user server socket, while a PulseAudio server runs) unless `WP_BLUEZ_ROLES` adds one |
| Runtime › File permissions | NetworkManager system-connections permissions, installed file modes, parent directories of managed files (a symlinked connection file or directory is checked at its target) |

With no user bus, `--verify` warns once for each check it skips — session `ENV_VARS`, user units, and Bluetooth roles; a failed `systemctl --user show-environment`, user-unit `systemctl --user show` or `systemctl --user --failed`, or Bluetooth-roles `systemctl --user is-active` warns once. Each `systemctl --user`, `pactl`, and `nmcli` call gives up after 5 s and counts as failed; the Wi-Fi state row WARNs when `nmcli` does not answer, or fails after it answered the radio query.

## Safety and Reliability

**Read-only operation.** Neither mode takes a lock or writes outside the log tree at `~/ry-install/logs/`. The verifier keeps the log directories at `0700` and writes nothing to `/tmp`. It creates a missing `~/ry-install` with mode `0700` to hold the logs and preserves the mode of an existing directory.

The verifier exits `3` if the top directory is group- or world-writable, or if another user owns that directory, the log directory, a dated directory or a link at one of those paths.

**Unowned state** — `--verify` also reports state the profile does not own: orphaned admin-scope masks, unmanaged `60-ry-` drop-ins, the `sdboot-manage.conf.d` and `mkinitcpio.conf.d` drop-ins each tool reads, a mkinitcpio preset `_config`, other WirePlumber config that sets `bluez5.roles` or overrides `monitor.bluez.properties`, and stray files beside managed files.

## Embedded Values

> [!CAUTION]
> `ry-install.fish` and `ry-verify.fish` carry their shared tunables verbatim and ship in lockstep; clone both repos at the same version. A version mismatch leaves `ry-verify.fish` checking values `ry-install.fish` no longer deploys.

Both scripts pin each shared array's length in `_ir_validate_counts` as a drift tripwire; `KERNEL_PARAMS:15` is one. The accepted-value sets `_RY_DPM_LEVELS`, `_RY_EPP_LEVELS`, and `_RY_BLUEZ_ROLES` carry no pin. Adding or dropping an element also means updating that `NAME:<n>` in each script that pins it; otherwise that script refuses to run with `NAME count drift` and exits `3`. A kernel token is one such element — see [ry-install](https://github.com/ryanmusante/ry-install#kernel-parameter-notes)'s Kernel Parameter Notes.

A managed file is an element of `SYSTEM_DESTINATIONS` or `USER_DESTINATIONS`, and adding or dropping one takes more than that array's pin: `_RY_MANAGED_FILE_COUNT` in both scripts, which is checked first (`_RY_MANAGED_FILE_COUNT drift`, exit `3`). A new file also needs its `_content_*` generator in both scripts, and dropping one also means deleting its checks from `ry-verify.fish`; [ry-install](https://github.com/ryanmusante/ry-install#embedded-values)'s Embedded Values lists what `ry-install.fish` needs besides.

Value lists, package and unit sets, and tuning rationale live in [ry-install](https://github.com/ryanmusante/ry-install); the key below exists only on the verify side.

### Verify-Only Keys

- `EXPECTED_SCALING_DRIVER` = `amd-pstate-epp` — live scaling driver under `amd_pstate=active` (Runtime › Hardware state); set it to `amd-pstate` when `KERNEL_PARAMS` carries `amd_pstate=passive` or `amd_pstate=guided`

## BIOS

Firmware is not checked — the assumed ceiling and its settings live in [ry-install](https://github.com/ryanmusante/ry-install#bios)'s BIOS section. The 85 W limits are this profile's own choice: [gtr9pro-bios-reference](https://github.com/ryanmusante/gtr9pro-bios-reference), which lists each setting's options and codes, advises Auto for all of them but `TjMax`.

## Troubleshooting

**Unmanaged `60-ry-` drop-in.** Run `pacman -Qo` on each reported `/etc/modprobe.d` path. If the ownership check fails, resolve the error first. For a confirmed unowned file, check for local use and back up any edits before removing that specific file with `sudo rm`.

**Masked unit not in `MASK` reported** — `sudo systemctl unmask <unit>` if an earlier `MASK` masked it; leave distro and hand-made masks alone.

**Other WirePlumber config sets `bluez5.roles`** — WirePlumber merges it with the profile's drop-in: its roles add to the profile's, and a later `override.monitor.bluez.properties` replaces them; drop the key, or that `override.` prefix, from that file, then `systemctl --user restart wireplumber.service`.

**Stray files.** A `Stray:` label normally means neither the profile nor a package owns the file. Package-owned files appear as `Package file:`. If you see `Package ownership unread`, even package-owned files can appear as stray. Resolve the stated cause and rerun the verifier before deleting anything.

A `.pacnew` sibling contains a package’s new default for a managed file. Review it, carry wanted settings into both scripts’ generators and remove the extra file after review. Direct edits to a managed file create drift and the installer overwrites them. Confirm that nothing uses other stray files before removing them.

## Contributing

Questions and bug reports: [GitHub issues](https://github.com/ryanmusante/ry-verify/issues). Single-host scope — open an issue before a PR.

## License

MIT — see [LICENSE](LICENSE).
