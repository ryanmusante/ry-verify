# ry-verify

**Version 7.311.0** · [Changelog](CHANGELOG.md)

ry-verify is the standalone audit of the GTR9 Pro CachyOS profile that [ry-install](https://github.com/ryanmusante/ry-install) deploys. `ry-verify.fish` regenerates all 18 [Managed Files](#managed-files) in memory, compares them with the installed bytes, then reads live kernel-cmdline, hardware, module, sysctl, unit, logind, resolved, Wi-Fi, fstab, swap, and session state; `--verify` reports every check, and `--check` probes silently for drift.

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

Each section, static then runtime, ends with `VERIFICATION SUMMARY` and a `Results:` line counting its own `OK` and any `WARN`, `FAIL`, or `GEN_FAIL`; a `Combined (static + runtime):` line then totals both, or `Combined (startup + static + runtime):` when startup warnings count too, and the run closes with an `[INFO] Log file:` line naming the JSONL, or `[WARN] Log writes failed` when a log write failed. Under `--verify`, startup warnings — such as a root UUID `findmnt` cannot resolve, a root ry-install refuses to deploy on (a btrfs subvolume, ZFS, device-mapper, or md RAID), or a CPU model that does not match `EXPECTED_CPU_MATCH` or cannot be read — print before the static section and count in neither `Results:` line. A startup gate exits `3` before either section runs; sudo uncached at either section exits `3` (`1` when static checks already failed) before that section's summary and the Combined line — see [Exit Codes](#exit-codes).

## Requirements

| Requirement | Detail |
|---|---|
| OS | CachyOS (Arch-based), systemd-boot with BLS entries, the ESP mounted at `/boot`, or `/boot` a symlink to the ESP's mount point (no XBOOTLDR) |
| Shell | fish 3.6 or newer, with its default `regex-easyesc` feature on |
| Hardware | CPU matching `Ryzen AI Max` — on any other CPU `--verify` warns and continues; `--check` exits `3` unless overridden via [Environment Overrides](#environment-overrides) |
| BIOS | flat 85 W ceiling, `TjMax = 90 °C` — see [BIOS](#bios) |
| Privileges | normal user with sudo rights; `sudo -v` cached before the run — when no credential is cached, `--verify` prompts if stdin and stderr are both a TTY, and exits `3` if either is not, if the prompt fails, or if no credential ends up cached (`timestamp_timeout=0`); `--check` never prompts and exits `3` |
| Tools | GNU coreutils, `findmnt`, `awk`, `grep`, `find`, `pacman`, `systemctl` — without `pacman` or `systemctl`, `--verify` WARNs and skips those checks |

## Usage

The bare invocation equals `--verify`; `--check` is the silent drift probe of the subset under [Checks](#checks) (the two are mutually exclusive), though fish itself first warns on stderr when it cannot create its config, data, or cache directory under HOME, or save its universal variables there (a missing HOME it can create, fish creates without a word). `--install-file` belongs to [ry-install](https://github.com/ryanmusante/ry-install) and, like positional arguments, exits `2` here. `--help` (`-h`) and `--version` (`-v`) are the only stdout output — every result goes to stderr.

Each run that passes argument parsing, other than `--help` and `--version`, writes one JSONL log (`0600`) to `~/ry-install/logs/YYYY-MM-DD/MODE-YYYYMMDD-HHMMSS±ZZZZ-PID.jsonl`, where `MODE` is `verify` or `check`. A fresh install's `./ry-verify.fish --check` reports drift until reboot.

## Exit Codes

| Code | Meaning |
|---|---|
| `0` | OK — success, `WARN`-only runs, and a clean `--check` |
| `1` | a `--verify` `FAIL` or `GEN_FAIL` row; a sourced or piped run, refused before any option is read; or `-h`/`-v` output lost to a full or broken stdout, or under fish 3 a closed one (fish 4 reopens a closed stdout on `/dev/null`) |
| `2` | bad arguments or root misuse — except a valid `--check` run as root, which exits `3` silently |
| `3` | a missing GNU coreutils `id`, `true`, `test`, `stat`, `date`, `mktemp`, `mv -T`, or `timeout` with `--foreground` and `--kill-after`, GNU `find`, `findmnt`, or `sudo`, or under `--check` `systemctl`; uncached sudo that no TTY prompt resolved; a failed gate; a fish universal variable named like internal state; fish older than 3.6 or an unparsable fish version; fish's `regex-easyesc` feature turned off; failed config validation; an unusable HOME or log tree; under `--check`, a CPU model that does not match `EXPECTED_CPU_MATCH` or cannot be read, unless overridden via [Environment Overrides](#environment-overrides), a root for which `findmnt` reads no well-formed UUID, or a probe that reaches no verdict before any drift (a sudo lapse, an unreadable `/proc/cmdline`, a `systemctl` error); `--check` stays silent |
| `10` | drift — `--check` found drift from the managed baseline |
| `128+N` | ended by signal `N`: HUP, INT, ABRT, or TERM (`129`, `130`, `134`, `143`) once the running command ends — a terminal Ctrl-C reaches that command too, while a `kill` of the ry-verify process alone waits for it — after cleanup; any other fatal signal, such as KILL (`137`) or USR1 (`138`), ends the run without cleanup |

## Environment Overrides

Skipping the hardware check is the risky override — a wrong-CPU run compares against an incorrect kernel cmdline and initramfs `MODULES`.

- `RY_INSTALL_SKIP_HARDWARE_CHECK=1` — let `--check` probe a CPU that does not match `EXPECTED_CPU_MATCH`, or whose model cannot be read, instead of exiting `3`
- `NO_COLOR` — disable colored output when set to a non-empty value ([no-color.org](https://no-color.org)); `TERM=dumb` disables color too

## Managed Files

The 18 files are enumerated in [ry-install](https://github.com/ryanmusante/ry-install#managed-files)'s Managed Files, in deploy order. System files are checked against `0644` where the filesystem records modes, user files against `0600`.

## Checks

`--verify` runs the static groups first, then the runtime groups. `--check` runs the silent subset — managed file bytes, modes and symlinks, system file owners, live `/proc/cmdline` tokens, unit states, and the live nftables input policy — and reports drift only; fstab options, packages, and `$BOOT` entries are `--verify` only, and restarts ry-install still owes (`~/ry-install/pending-apply`) are not drift. The console prints each group name in capitals, `Wi-Fi state` as `WIFI STATE`.

| Group | Scope |
|---|---|
| Static › Boot configuration | the ESP layout (ESP at `/boot` or `/boot` linked to it, no XBOOTLDR), `loader.conf`, `sdboot-manage.conf`, `/etc/kernel/cmdline` (`KERNEL_PARAMS`, `root=UUID`, `rw`), `mkinitcpio.conf`, the `sdboot-manage.conf.d` and `mkinitcpio.conf.d` drop-ins that outrank them, a mkinitcpio preset `_config`, `$BOOT` entries, each non-fallback `linux` entry's `options` (`KERNEL_PARAMS`), and each `linux` entry's kernel and `initrd` files |
| Static › System configuration | resolved, logind, NetworkManager dispatcher logging, NetworkManager, `iw-regdomain`, Bluetooth, `cpupower-service.conf`, sysctl drop-in, udev, modprobe plus the unmanaged `60-ry-` sweep, nftables |
| Static › User configuration | `environment.d` (`ENV_VARS`), MangoHud, WirePlumber `bluez5.roles`, plus any other config in WirePlumber's search path that sets it or overrides `monitor.bluez.properties` |
| Static › Packages | `PKGS_ADD` and `EXPECTED_VULKAN_PKGS` present, `PKGS_DEL` absent, `pacman.conf` `IgnorePkg` and `ParallelDownloads` |
| Static › Services | `MASK` unit state, plus admin-scope masks not in `MASK` |
| Static › Syntax validation | live `mkinitcpio.conf` `HOOKS` presence — ordering is not re-checked here |
| Static › Checksum verification | installed bytes compared with generator output, a symlinked destination rejected rather than followed, root-UUID fallback compare, `.ry.bak` and `.ry.orig` copies in `~/ry-install/backups/` non-empty, except where an empty `.ry.orig` records a file that was empty before ry-install (listed), no directory or symlink at their names, `.ry.absent` markers listed, stray files beside managed files |
| Runtime › Kernel cmdline | live `/proc/cmdline`, kernel parser rejections |
| Runtime › Hardware state | GPU DPM level, CPU governor, EPP, `EXPECTED_SCALING_DRIVER`, `amd_pstate` status, prefcore, `dynamic_epp` (7.1 and 7.2 kernels), boost |
| Runtime › Module state | module parameters, `nowatchdog` via `kernel.watchdog`, NVMe I/O scheduler, blacklists |
| Runtime › Service state | `conf.d`-implied and `EXPECTED_SERVICES` units, live nftables input policy drop and IPv4 ping accept, `MASK` units inactive, live logind `Handle*Key*` settings and resolved mDNS and LLMNR (`busctl`), user-scope units, firewall posture |
| Runtime › Wi-Fi state | Wi-Fi interface and connection, NetworkManager effective backend (`NetworkManager --print-config`), live power save on a connected device (`iw`), unmanaged Wi-Fi P2P device |
| Runtime › Environment state | session `ENV_VARS`, live sysctl via `/proc/sys`, fstab ext4 entries, live ext4 mount options, active swap devices (`/proc/swaps`), xswap while zswap is off, `/dev/ntsync`, wireless regulatory domain, no HFP/HSP profile on a connected Bluetooth card (`pactl` on the per-user server socket, while a PulseAudio server runs) unless `WP_BLUEZ_ROLES` adds one |
| Runtime › File permissions | NetworkManager system-connections permissions, installed file modes, parent directories of managed files (a symlinked directory is checked at its target) |

With no user bus, `--verify` warns once for each check it skips — session `ENV_VARS`, user units, and Bluetooth roles; a failed `systemctl --user show-environment`, user-unit `systemctl --user show`, or Bluetooth-roles `systemctl --user is-active` warns once. Each `systemctl --user`, `pactl`, and `nmcli` call gives up after 5 s and counts as failed; the Wi-Fi state row WARNs when `nmcli` does not answer.

## Safety and Reliability

**Read-only** — no mode takes a lock or writes outside its log tree, `~/ry-install/logs/`, kept `0700`; nothing lands in `/tmp`. A missing `~/ry-install` is created `0700` to hold the log tree; an existing one keeps its mode — one another user owns (or a link another user owns), or a group- or world-writable one, stops the run with exit `3`.

**Unowned state** — `--verify` also reports state the profile does not own: orphaned admin-scope masks, unmanaged `60-ry-` drop-ins, the `sdboot-manage.conf.d` and `mkinitcpio.conf.d` drop-ins each tool reads, a mkinitcpio preset `_config`, other WirePlumber config that sets `bluez5.roles` or overrides `monitor.bluez.properties`, and stray files beside managed files.

## Embedded Values

> [!CAUTION]
> `ry-install.fish` and `ry-verify.fish` carry their shared tunables verbatim and ship in lockstep; clone both repos at the same version. A version mismatch leaves `ry-verify.fish` checking values `ry-install.fish` no longer deploys.

Both scripts pin each shared array's length in `_ir_validate_counts` as a drift tripwire; `KERNEL_PARAMS:15` is one. The accepted-value sets `_RY_DPM_LEVELS`, `_RY_EPP_LEVELS`, and `_RY_BLUEZ_ROLES` carry no pin. Adding or dropping an element also means updating that `NAME:<n>` in each script that pins it; otherwise that script refuses to run with `NAME count drift` and exits `3`. A kernel token is one such element — see [ry-install](https://github.com/ryanmusante/ry-install#kernel-parameter-notes)'s Kernel Parameter Notes.

Value lists, package and unit sets, and tuning rationale live in [ry-install](https://github.com/ryanmusante/ry-install); the key below exists only on the verify side.

### Verify-Only Keys

- `EXPECTED_SCALING_DRIVER` = `amd-pstate-epp` — live scaling driver under `amd_pstate=active` (Runtime › Hardware state); set it to `amd-pstate` when `KERNEL_PARAMS` carries `amd_pstate=passive` or `amd_pstate=guided`

## BIOS

Firmware is not checked — the assumed ceiling and its settings live in [ry-install](https://github.com/ryanmusante/ry-install#bios)'s BIOS section; the per-setting walkthrough lives in [gtr9pro-bios-reference](https://github.com/ryanmusante/gtr9pro-bios-reference).

## Troubleshooting

**Unmanaged `60-ry-` drop-in warned** — `pacman -Qo` each `/etc/modprobe.d` path the warning names to confirm ownership, then `sudo rm` the ones no package owns.

**Masked unit not in `MASK` reported** — `sudo systemctl unmask <unit>` if an earlier `MASK` masked it; leave distro and hand-made masks alone.

**Other WirePlumber config sets `bluez5.roles`** — WirePlumber merges it with the profile's drop-in: its roles add to the profile's, and a later `override.monitor.bluez.properties` replaces them; drop the key, or that `override.` prefix, from that file, then `systemctl --user restart wireplumber.service`.

**Stray file reported** — neither the profile nor a package owns it (package files print as `Package file:`; after a `Package ownership unread` warning, which names its cause, they print as `Stray:` too, so clear that cause and re-run before removing any). A `.pacnew` sibling is a package's newer default for a file the profile generates: delete it, and carry a wanted setting into the generator of both scripts — a merge into the managed file is drift the next install overwrites. Remove anything else once nothing uses it.

## Contributing

Questions and bug reports: [GitHub issues](https://github.com/ryanmusante/ry-verify/issues). Single-host scope — open an issue before a PR.

## License

MIT — see [LICENSE](LICENSE).
