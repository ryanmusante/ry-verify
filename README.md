# ry-verify

**Version 7.313.0** · [Changelog](CHANGELOG.md) · [Verification and drift guide (PDF)](README.pdf) · [MIT license](LICENSE)

Check the CachyOS profile on a Beelink GTR9 Pro after rebooting. [ry-verify.fish](ry-verify.fish) regenerates the 18 files managed by [ry-install](https://github.com/ryanmusante/ry-install) in memory and compares them with the installed copies. It reports differences without repairing the system. The last page of the [PDF guide](README.pdf) shows how to trace a result through one log.

| Goal | Command | What to look for |
|---|---|---|
| Audit a fresh installation or diagnose a problem | `./ry-verify.fish --verify` | Two phase summaries and a combined result. Review warnings even on exit `0`. |
| Detect drift between audits | `./ry-verify.fish --check` | A silent result. `0` means the [tested subset](#checks) passed, `10` confirms drift and `3` means no verdict. |

[Quick start](#quick-start) · [Requirements](#requirements) · [Logs](#log-files) · [Exit codes](#exit-codes) · [Check coverage](#checks) · [Troubleshooting](#troubleshooting)

## Quick Start

> [!IMPORTANT]
> Reboot only after a successful installation. If ry-install reports a boot-critical failure, follow its [boot recovery steps](https://github.com/ryanmusante/ry-install#boot-failure) before restarting. Check the [requirements](#requirements) and use the same release of both scripts. Run the verifier as your regular user. Never launch the script itself with `sudo`.

If you downloaded the ZIP, extract it and open the folder containing `ry-verify.fish`. To get a fresh copy with Git, run these commands in fish.

```fish
git clone https://github.com/ryanmusante/ry-verify.git ~/src/ry-verify
and cd ~/src/ry-verify
```

Check the verifier version before caching sudo credentials. A fresh clone may be newer than the installer you used.

```fish
chmod u+x ry-verify.fish
./ry-verify.fish --version
```

For this release, the command prints the following version.

```text
v7.313.0
```

When the versions match, cache your sudo credential and run the full audit.

```fish
if sudo -v
    ./ry-verify.fish --verify
    set audit_status $status
    echo "Full audit exit code: $audit_status"
else
    echo 'Authorization failed. The audit did not start.' >&2
end
```

### Read the audit

Keep the terminal open until the audit returns. The static phase checks files and packages. The runtime phase checks the running system. Each completed phase ends with `VERIFICATION SUMMARY`. Its `Results:` line always includes `OK` and adds the other counts when nonzero.

| Result | What it means | Next step |
|---|---|---|
| `OK` | A check passed. | Check that both phases finished. |
| `WARN` | The verifier found a concern or skipped a check. | Read the reason. A warning alone allows exit `0`. |
| `FAIL` | A check failed. | Review the affected path, unit or setting and the accompanying hint. |
| `GEN_FAIL` | The verifier could not generate the expected bytes. The row says `FAIL` but counts toward `GEN_FAIL`. | Check the paired script versions and [embedded values](#embedded-values) before editing any installed file. |

Look for `Combined (static + runtime):` or `Combined (startup + static + runtime):` at the end. Only the latter includes startup warnings. Neither phase total includes them.

**Missing a summary?** Check the [JSONL records](#inspect-one-run) for `STDERR_WRITE_FAIL` first. A closed output stream can hide a completed phase. A failed prerequisite can stop the audit before either phase. If sudo authentication fails at a phase boundary, that phase and the combined total are missing. A static failure still returns `1` if runtime never starts. Otherwise this interruption returns `3`. See [Diagnose exit 3](#diagnose-exit-3).

## Requirements

| Component | What the profile expects |
|---|---|
| OS and loader | CachyOS with systemd-boot and Boot Loader Specification (BLS) entries. Mount the EFI system partition (ESP) at `/boot` or link `/boot` to its mount point. XBOOTLDR is unsupported. |
| Kernel | At least one kernel other than `linux-cachyos-eac` with its own kernel image and non-fallback `linux` entry. Unified kernel images (UKIs) alone are insufficient. |
| CPU | A model name containing `Ryzen AI Max`, ignoring case. If the model is unreadable or differs, `--verify` warns and continues. The probe returns `3` unless you use the [hardware override](#environment-overrides). |
| Firmware | The recorded profile uses 85 W limits and a `TjMax` threshold of 90 °C. The verifier does not inspect the [BIOS](#bios). |
| Shell | fish 3.6 or newer with the default `regex-easyesc` feature enabled. |
| Both modes | A regular account with sudo rights, GNU coreutils, GNU `find` and `findmnt`. |
| Full audit | `awk` and `grep` are required. A missing `cmp`, `pacman` or `systemctl` produces warnings and limits coverage. |
| Silent probe | `systemctl`, a valid root UUID and noninteractive sudo access. |

**Root layout.** A Btrfs subvolume, ZFS, device-mapper or md RAID root triggers a warning during the full audit. The installer refuses a full installation on these layouts. A completed audit does not establish that the profile can boot on them.

**Sudo prompts.** The probe never prompts. The full audit can request a password only when both stdin and stderr are terminals. If authorization fails or `sudo -n true` still cannot run afterward, the phase cannot start. This can happen with `timestamp_timeout=0`.

## Usage

Run the script as a file. Omitting the option selects `--verify`. The full audit sends results to stderr. The `echo` in the quick start prints the saved exit code separately. Only `--help` (`-h`) and `--version` (`-v`) write to stdout. Both run before the root check.

Choose one audit mode. Mixing modes, passing positional arguments or using the installer's `--install-file` returns `2`. A standalone `--` ends option parsing. Positional arguments remain invalid after it.

### Capture a silent result

Run the probe after rebooting, with a valid sudo credential. Use `sudo -v` first in an interactive terminal if needed. In fish, save [`$status`](https://fishshell.com/docs/3.6/language.html#the-status-variable) immediately after the script returns.

```fish
./ry-verify.fish --check
set probe_status $status
echo $probe_status
```

Use `$probe_status` for decisions. After `echo`, `$status` belongs to `echo`. On `10`, run `./ry-verify.fish --verify` to see individual findings. On `3`, [check the prerequisites](#diagnose-exit-3). Fish itself can still print diagnostics about the starting directory or its own files, and a configured `fish_exit` hook can print on exit.

### Log files

Each audit or probe normally creates a private JSON Lines file with mode `0600`. The full audit prints `[INFO] Log file:` followed by the actual path. Help and version requests create no log.

```text
~/ry-install/logs/YYYY-MM-DD/MODE-YYYYMMDD-HHMMSS±ZZZZ-PID.jsonl
```

`MODE` is `verify` or `check`. If both renaming and copying fail, the log can keep its initial `preflight-` name. Match the header’s `mode`, `ts`, `profile`, `version` and `argv` to the intended run. A filename alone cannot establish which checks ran.

### Inspect one run

Enter the absolute path of a specific log when prompted. For a silent probe, look under the date on which it started. This read-only example uses `grep` to select the header, footer, summaries and diagnostic records from the script’s JSONL format. Keep the output private.

```fish
if read -P 'Absolute JSONL path: ' run_log && test -f "$run_log"
    grep -E -e '"event":"(header|footer)"' \
        -e '"data":"(VERIFY_RESULT|VERIFY_STATIC_|CHECK_)' \
        -e '"data":"(STDERR_WRITE_FAIL|ROOT_UUID_UNAVAILABLE|HARDWARE_)' -- "$run_log"
end
```

| Question | Records to look for |
|---|---|
| Did the audit finish? | Look for `VERIFY_RESULT: scope=static` and `VERIFY_RESULT: scope=runtime`, then `VERIFY_RESULT_COMBINED`. The footer alone cannot establish that both phases ran. |
| Which file differed? | Read `VERIFY_STATIC_MISMATCH` or `VERIFY_STATIC_GEN_FAIL`. A mismatch can have equal content hashes if extra bytes follow a NUL. Check `expected_bytes` and `actual_bytes` when present. |
| Why did the probe return `10`? | Look for `CHECK_CONTENT_DRIFT`, `CHECK_SYMLINK_DRIFT`, `CHECK_MODE_DRIFT`, `CHECK_OWNER_DRIFT`, `CHECK_CMDLINE_DRIFT` or `CHECK_UNIT_DRIFT`. `CHECK_DRIFT_CONFIRMED_BEFORE_PREFLIGHT` means later checks were incomplete. |
| Why did the probe return `3`? | Look for `CHECK_PREFLIGHT`, `ROOT_UUID_UNAVAILABLE` or a hardware refusal. Some startup errors occur before the log exists. |

The footer records `exit_code`, `pass`, `fail`, `warn` and `gen_fail`. For a probe, read `exit_code`. Drift can leave `fail` at zero. A footer can carry `bail` or `interrupted`, or survive a failed earlier write. After `[WARN] Log writes failed`, check disk space and directory permissions, then rerun. The silent probe suppresses that warning.

For [GTR9 post-boot analysis](https://github.com/ryanmusante/gtr9-postboot-log-analysis), use the full audit log from the same boot as the CachyOS bug report. The report builder rejects a silent probe log. Review paths, usernames and UUIDs before sharing any log.

## Exit Codes

| Code | Full audit | Silent probe |
|---|---|---|
| `0` | Completed with no `FAIL` or `GEN_FAIL`. Warnings are possible. | No drift found in the tested subset. |
| `1` | A check or generator failed. This result stands if sudo then fails before runtime. | No ordinary probe verdict uses this code. |
| `2` | Invalid arguments or root invocation. | Invalid arguments. A valid probe run as root returns `3` silently. |
| `3` | A prerequisite failed before any phase failure. | A prerequisite or check failed before drift was confirmed. |
| `10` | Unused. | Drift confirmed. A later check failure in the same run cannot clear it. |
| `128+N` | Signal `N` ended the run. | Same behavior. |

Sourcing the script or feeding its contents through a pipe returns `1` before option parsing. Help and version requests also return `1` on a full or broken stdout, or a closed stdout under fish 3. Fish 4 reopens closed stdout on `/dev/null`.

### Diagnose Exit 3

1. **Check the shell and tools.** Compare them with [Requirements](#requirements). The [guide](README.pdf) lists the required coreutils programs. Fish must report a parsable version and have no universal variables named like internal script state.
2. **Check authorization.** Run `sudo -v` followed by `sudo -n true`. If the second command fails, resolve sudo access before retrying.
3. **Check startup state.** Inspect `HOME`, the [log directory](#safety-and-reliability) and any [embedded value](#embedded-values) errors.
4. **For a probe**, run `findmnt -f -n -o UUID /`. Expect a UUID in the form `8-4-4-4-12` hexadecimal digits. Also check for an unreadable CPU model, failed generator, expired credential, unreadable `/proc/cmdline` or failed unit query.

### Interruptions

HUP (`129`), INT (`130`), ABRT (`134`) and TERM (`143`) allow cleanup after the current command. Other fatal signals, including KILL (`137`) and USR1 (`138`), skip cleanup.

A run that starts with `SIGHUP` ignored can survive terminal closure. For example, use a new output file for a background audit.

```fish
nohup ./ry-verify.fish --verify >? verify.out 2>&1 &
```

Closing the terminal can invalidate a password-based sudo credential. Later privileged checks can report `sudo cache lapsed`, or the audit can stop at a phase boundary.

## Environment Overrides

| Setting | Effect |
|---|---|
| `RY_INSTALL_SKIP_HARDWARE_CHECK=1` | Lets the probe continue with an unreadable or mismatched CPU model. The full audit already warns and continues. |
| `NO_COLOR` | Any nonempty value [disables color](https://no-color.org). `TERM=dumb` does the same. |

The CPU override bypasses only the `EXPECTED_CPU_MATCH` model check. On other hardware the profile's kernel command line and initramfs `MODULES` can be inappropriate, making the result misleading.

## Managed Files

Both modes compare generated bytes and sizes and flag symlinks at managed destinations. See [ry-install's file list](https://github.com/ryanmusante/ry-install#managed-files) for all 18 paths in deployment order.

| Destinations | Expected mode and owner | Scope |
|---|---|---|
| 14 files under `/etc` | `0644`, `root:root` | Both modes check mode and ownership. |
| `/boot/loader/loader.conf` | `0644`, `root:root` where supported | The probe skips mode and ownership. The full audit skips both on VFAT or an unknown boot filesystem. |
| 3 files under `~/.config` | `0600`, invoking user | Both modes check mode. Only the full audit checks ownership. |

The full audit also checks the parent directories, including those on the ESP.

## Checks

A clean silent probe covers a subset of the full audit. For example, a missing profile package or stale fstab option can fail a full audit after a probe returned `0`.

| Area | `--check` | What `--verify` adds |
|---|---|---|
| Managed files | [Contents, modes and owners](#managed-files) | Configuration keys, syntax, recovery copies, parent directories and stray files |
| Boot | Live `/proc/cmdline` tokens, including `rw`, and later overrides | ESP layout, boot entries, images, initramfs configuration and kernel parser rejections |
| Units | Expected and masked system units, plus services implied by managed `conf.d` files | User units and live logind and resolved settings |
| Firewall | Enabled `nftables.service` and live `inet filter input` policy of `drop` in a non-dormant table | Ruleset syntax, IPv4 ping accept rule, `ufw.service` state and live nftables rule count |
| Other configuration | Logs unmanaged `60-ry-` modprobe files and extra administrator masks without counting them as drift | Reports these findings and looks for competing configuration |
| Packages and mounts | Skipped | Package sets, pacman settings, ext4 fstab entries and live mounts |
| Hardware and session | CPU model at startup | CPU, GPU, modules, Wi-Fi, Bluetooth, session variables, live sysctl values and swap |

A pending restart or reload in `~/ry-install/pending-apply` does not itself trigger drift. The probe can detect its consequences, such as a stopped unit or missing ruleset. A fresh install can show drift until reboot.

### Unit exceptions

- **Missing units.** Of the five expected units, only `nftables.service` has a base name in `PKGS_ADD`. Its absence causes drift and a full-audit failure. The probe logs other missing expected units without counting them as drift. The full audit warns.
- **Inactive units.** An enabled `nftables.service` can be inactive after loading the ruleset. The live policy must still pass. An enabled `bluetooth.service` can be inactive when `/sys/class/bluetooth` is absent.
- **Resolved.** If installed, `systemd-resolved.service` must be active. An active but disabled unit is logged by the probe and normally generates a full-audit warning.
- **Firewall scope.** The state of `ufw.service` alone cannot tell you whether UFW rules are filtering traffic. The rule count is informational.

### Static Checks

| Console group | What the verifier examines |
|---|---|
| Boot configuration | ESP layout, `loader.conf`, `sdboot-manage.conf`, `/etc/kernel/cmdline`, `mkinitcpio.conf`, their applicable drop-ins, preset `_config` values and [boot entries](#boot-entries). |
| System configuration | resolved, logind, NetworkManager, dispatcher logging, `iw-regdomain`, Bluetooth, `cpupower-service.conf`, sysctl, udev, modprobe, unmanaged `60-ry-` drop-ins and nftables syntax through `nft -c`. |
| User configuration | `environment.d` (`ENV_VARS`), MangoHud and WirePlumber `bluez5.roles`. Also `/etc/MangoHud.conf`, which takes priority, and settings that extend the roles or replace `monitor.bluez.properties`. |
| Packages | Missing required packages in `PKGS_ADD` or `EXPECTED_VULKAN_PKGS` and incomplete records fail the check. A remaining `PKGS_DEL` package causes a warning. The audit reports `IgnorePkg` and `ParallelDownloads` through `pacman-conf`. |
| Services | Persistent masks in `MASK` and any extra administrator masks. |
| Syntax validation | Shell syntax in `mkinitcpio.conf` and the existence of configured `HOOKS`. This check does not verify their order. |
| Checksum verification | Installed files against generator output, recovery copies in `~/ry-install/backups/` and files beside managed destinations. |

#### Boot entries

> [!WARNING]
> If the verifier reports `System may not boot`, confirm the ESP mount, kernel, initrd files and boot entries before restarting. Back up custom entries separately before any rebuild. Review the [recovery procedure](https://github.com/ryanmusante/ry-install#boot-failure) before following a repair hint.

- **Entry type.** The verifier expects one kind of boot target per applicable entry in `$BOOT/loader/entries`. It recognizes `linux`, `uki`, `uki-url` and `efi`, plus `efi-next-boot` from systemd 263. Missing or mixed kinds fail the check. systemd-boot drops mixed entries from version 258 onward.
- **Images.** Each `linux` entry needs a kernel and at least one `initrd`. Each must be a nonempty file under `$BOOT`. The per-kernel entry check exempts `linux-cachyos-eac` and presets declaring `_uki` or `_efi_image` targets. It does not validate those UKIs.
- **Options.** At least one non-fallback `linux` entry is required. The verifier combines repeated `options` lines in order. Each non-fallback entry must carry every `KERNEL_PARAMS` token without a later unmanaged override. If the final `root=` names a UUID and the mounted root UUID is known, they must match.
- **Package comparison.** For `vmlinuz-*` images it can match to installed packages, the verifier checks package records and module files, including `modules.dep.bin`. The byte comparison starts at offset 512 and ends at the packaged image's length to allow signing changes. It does not verify signatures.

If `findmnt` cannot resolve the root UUID, the audit warns and skips exact UUID checks. A generator can use the installed file's own UUID to compare the remaining bytes. A match in this case leaves the UUID unverified. The silent probe stops with `3`.

#### Overrides and limits

- [EFI variables](https://www.freedesktop.org/software/systemd/man/latest/loader.conf.html) set through the boot menu or `bootctl` can override `default`, `timeout` and `console-mode` in `loader.conf`.
- The verifier reports drop-ins in `sdboot-manage.conf.d` and `mkinitcpio.conf.d`. It also reports a preset's explicit `_config`, which skips the latter directory even if it names `/etc/mkinitcpio.conf`.
- It does not inspect preset `_options`. In [mkinitcpio](https://man.archlinux.org/man/mkinitcpio.8.en), `-c` selects a configuration file, `-z` selects compression and `-S` skips named hooks.

### Runtime Checks

| Console group | What the verifier examines |
|---|---|
| Kernel cmdline | Required tokens and `rw` in `/proc/cmdline`, overrides and kernel parser rejections. A final `ro` overrides an earlier `rw`. |
| Hardware state | GPU DPM level, CPU governor, energy performance preference (EPP), `EXPECTED_SCALING_DRIVER`, `amd_pstate` status, prefcore, `dynamic_epp` when exposed by sysfs, and CPU boost. |
| Module state | Module parameters, `nowatchdog` through `kernel.watchdog`, NVMe I/O scheduler and blacklists. |
| Service state | `EXPECTED_SERVICES`, services implied by `conf.d`, inactive `MASK` units, user units, firewall state, live nftables input policy and the IPv4 ping accept rule. Also logind's `Handle*Key*` values and resolved's mDNS and LLMNR settings. |
| Wi-Fi state | Interfaces and connections, NetworkManager backend, unmanaged Wi-Fi P2P devices and live power saving on a connected device. |
| Environment state | Session `ENV_VARS`, live sysctl values, ext4 fstab and mount options, swap devices, xswap with zswap disabled, `/dev/ntsync` and wireless regulatory domains. Also HFP/HSP profiles on connected Bluetooth cards unless `WP_BLUEZ_ROLES` includes them. |
| File permissions | NetworkManager connection files, managed files and their parent directories. |

**Kernel coverage.** A token in `/proc/cmdline` shows what the boot loader passed. The full audit also searches the current boot’s kernel log for rejected parameters. If the log lacks the boot-time lines, acceptance remains unverified. The checks do not test XDNA workloads or establish NPU availability.

**Skipped checks.** Without a user bus, the audit warns for each skipped check of session variables, user units and Bluetooth roles. Calls to `systemctl --user`, `pactl` and `nmcli` time out after five seconds. A failed call may leave a check incomplete. Review its warning before relying on a passing total.

## Safety and Reliability

- **System state.** Neither mode takes an installer lock or changes the managed configuration. Run the audit after installation finishes so both phases see a consistent system.
- **Log tree.** The verifier enforces `0700` on `~/ry-install/logs/` and the current run’s dated directory. It creates a missing `~/ry-install` at `0700`, preserves an existing parent's mode and writes no files in `/tmp`.
- **Access checks.** A group- or world-writable `~/ry-install` causes exit `3`. The same applies if another user owns the parent, either log directory, a link at those paths or its target.
- **Other programs.** Sudo can renew its cached credential. Fish can create missing directories under `HOME`. During a full audit, GnuPG can create `/run/user/UID/gnupg` for pacman.

## Embedded Values

> [!CAUTION]
> Keep the shared values and generators identical in both scripts. A mismatch can make a legitimate installation appear to have drifted.

| Change | Update in both scripts |
|---|---|
| Add or remove an array element | Update the matching `NAME:<n>` count in `_ir_validate_counts` wherever present. For example, `KERNEL_PARAMS:15` expects 15 tokens. The allowed sets `_RY_DPM_LEVELS`, `_RY_EPP_LEVELS` and `_RY_BLUEZ_ROLES` have no count. |
| Add or drop a file | Update `SYSTEM_DESTINATIONS` or `USER_DESTINATIONS`, its count and `_RY_MANAGED_FILE_COUNT`. Keep system paths under `/etc` or `/boot` so both scripts use privileged reads. |
| Add a file generator | Define the matching `_content_*` function. For a boot file, also add its path to `_RY_BOOT_CRITICAL_DSTS` and update the counts for this list and `_RY_BACKUP_TARGETS`. |
| Retire a managed file | Remove obsolete generators and boot references, adjust their counts and remove the corresponding checks from `ry-verify.fish`. |

Both scripts check the total first. A mismatched total returns `3` with `_RY_MANAGED_FILE_COUNT drift`. A mismatched array length returns `3` with `NAME count drift`.

See ry-install's [Embedded Values](https://github.com/ryanmusante/ry-install#embedded-values) for installer-specific steps and [Kernel Parameter Notes](https://github.com/ryanmusante/ry-install#kernel-parameter-notes) for tuning choices.

### Verify-Only Keys

Only the verifier defines `EXPECTED_SCALING_DRIVER`. For `amd_pstate=active` it expects `amd-pstate-epp`. When switching the profile to `amd_pstate=passive` or `amd_pstate=guided`, change the expected driver to `amd-pstate` and set `CPUPOWER_GOVERNOR` to `schedutil` in both scripts. The generic [`powersave` governor](https://www.kernel.org/doc/html/latest/admin-guide/pm/cpufreq.html#powersave) requests the lowest frequency within policy limits.

## BIOS

A clean verification result cannot confirm firmware settings. The [installer profile](https://github.com/ryanmusante/ry-install#bios) records 85 W for each of SPL, fast PPT and slow PPT. Check these limits and the 90 °C temperature threshold separately in Setup.

In GTRPRPI1001C, a displayed STAPM Boost Override of `1` and Boost of `0` both encode zero. The selectors alone do not prove the active policy. See the [GTR9 Pro BIOS reference](https://github.com/ryanmusante/gtr9-pro-bios-reference#companion-repositories) before interpreting the settings on your firmware revision.

## Troubleshooting

| Finding | What to do first |
|---|---|
| `MISMATCH` after an update | Compare the two script versions. A changed comment in the generated file changes the expected bytes. Check for local edits before redeploying anything. |
| `Package ownership unread` | Resolve the reported query error and rerun the full audit. Package files can appear as `Stray:` while ownership is unknown. |
| `Stray:` or an unmanaged `60-ry-` drop-in | Check package ownership as shown below. Keep `Package file:` entries. Back up local changes and confirm no configuration depends on an unowned file before removing it. |
| A mask outside `MASK` | Inspect the unit with `systemctl status` and check who masked it. Preserve distribution and manually applied masks. Only reverse a mask when you confirm its origin and intended state. |
| Other WirePlumber configuration sets `bluez5.roles` | Roles in other files can extend the list. A later `override.monitor.bluez.properties` replaces it. Review the conflicting configuration and back it up before editing. After correcting unintended settings, restart WirePlumber when a brief audio interruption is acceptable. |
| A `.pacnew` sibling | Compare the package default with the managed file. Carry wanted settings into both scripts' generators before retiring the extra file. The next install overwrites direct edits. |
| `sudo cache lapsed` | Refresh with `sudo -v` and rerun both phases. Review any skipped checks even if the previous audit returned `0`. |
| `Written to fstab but not live` | Compare the affected fstab row with `findmnt --target /` for the root mount or use the actual target. Resolve any journal or boot warnings before attempting a remount or reboot. |

### Check package ownership

Paste one absolute path from the finding, for example a reported file in `/etc/modprobe.d`. This [pacman query](https://man.archlinux.org/man/pacman.8) leaves the file in place.

```fish
read -P 'Reported file path: ' reported_file
and pacman -Qo -- "$reported_file"
```

Only an explicit `No package owns` response establishes that the package database has no owner for the path. A local service or user can still depend on it.

## Contributing

This profile targets a single host. Open a [GitHub issue](https://github.com/ryanmusante/ry-verify/issues) before submitting a pull request. For a bug report, include the script version, mode, exit code and relevant redacted lines.

## License

[MIT](LICENSE) · Ryan Musante
