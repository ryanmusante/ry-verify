# ry-verify

**Version 7.314.0** · [Changelog](CHANGELOG.md) · [Verification and drift guide (PDF)](README.pdf)

ry-verify audits the CachyOS profile that [ry-install](https://github.com/ryanmusante/ry-install) deploys on the Beelink GTR9 Pro. It works out what each of the 18 [managed files](#managed-files) should contain and compares that with the copy on disk, without changing any of them. It also checks the live kernel command line, hardware, modules, sysctl settings, units, systemd-logind, systemd-resolved, Wi-Fi, fstab, swap and session state.

Use `--verify` for the full audit and `--check` for the silent [drift probe](#checks). The probe exits `0` if it finds no drift, `10` if it confirms drift and `3` if a prerequisite or check failed before it confirmed any. See [Exit Codes](#exit-codes) for other outcomes.

**Inside the PDF.** Use the decision diagram in section 4 to interpret a silent probe. Section 7 compares the scope of both modes. Section 11 lists common `FAIL` and `WARN` rows with their repair, and section 14 shows how to trace a result through a log. The guide is a PDF/X-4 file for print, so page numbers and bookmarks take the place of links.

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

**Read the totals.** The static and runtime phases each end with `VERIFICATION SUMMARY`. Each `Results:` line counts that phase's `OK`, `WARN`, `FAIL` and `GEN_FAIL` results. `GEN_FAIL` means that the verifier could not work out what a file should contain. A `WARN` asks for a review but leaves the exit code at `0`, and `INFO` rows are not counted. The overall line reads `Combined (static + runtime):` or, after startup warnings, `Combined (startup + static + runtime):`. The last line gives the JSONL path after `[INFO] Log file:` or reports `[WARN] Log writes failed`.

**Startup warnings.** `--verify` prints startup warnings before the static phase, and neither phase total includes them. Examples are a root UUID that `findmnt` cannot resolve, an unreadable CPU model and a mismatch with `EXPECTED_CPU_MATCH`. If the root is on a Btrfs subvolume, ZFS, device-mapper or md RAID, or if `findmnt` cannot tell its layout, ry-install refuses a full install, while the verifier warns and continues.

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
| Tools | GNU coreutils, `findmnt`, GNU awk or mawk, `grep`, GNU `find`, `cmp`, `pacman` and `systemctl`. Without `cmp`, `pacman` or `systemctl`, `--verify` warns and skips their checks. |

**Sudo prompts.** If sudo requires a password and no credential is cached, `--check` exits `3` without prompting, and `--verify` prompts only when stdin and stderr are both terminals. The run stops if it cannot prompt or the prompt fails. It also stops if the credential does not stay cached (`timestamp_timeout=0`). See [Exit Codes](#exit-codes).

## Usage

| Invocation | Behavior |
|---|---|
| `./ry-verify.fish` | Run the full audit, the same as `--verify`. Results go to stderr. |
| `./ry-verify.fish --check` | Run the silent [drift probe](#checks). The [exit code](#exit-codes) is the result. |
| `--help` (`-h`), `--version` (`-v`) | Print help or version. Only these write to stdout. |

The run exits `2` if you combine the modes, add a positional argument or use ry-install's `--install-file`.

Each run that passes argument parsing, other than `--help` and `--version`, writes one JSONL log (`0600`) to `~/ry-install/logs/YYYY-MM-DD/MODE-YYYYMMDD-HHMMSS±ZZZZ-PID.jsonl`, where `MODE` is `verify` or `check`. The log's `RUN_IDENTITY` record names the boot, the running kernel, the SHA-256 of the script, the root device and the booted entry. The log and the console output hold home paths and the root UUID, and a full audit adds the address of each connected Bluetooth audio device. The log also holds the boot ID. Some findings quote Wi-Fi names, fstab lines or kernel messages. Review both before you post them.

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

- **Dependencies.** Check for `findmnt`, `sudo`, GNU `find` and GNU coreutils. `--verify` also needs `grep` and GNU awk or mawk, because BusyBox awk cannot split text at NUL bytes. `--check` needs `systemctl`. See section 4 of the [guide](README.pdf) for the coreutils programs that the verifier needs.
- **Startup.** Check the fish version, `regex-easyesc`, conflicting universal variables, `HOME`, the [log tree](#safety-and-reliability), embedded values and the sudo cache.
- **Silent probe.** `findmnt` must report a well-formed root UUID. The [hardware override](#environment-overrides) bypasses only an unreadable or mismatched CPU model (`EXPECTED_CPU_MATCH`). Before any confirmed drift, each of these leaves the probe without a verdict: a managed file whose expected content it cannot work out or whose mode or owner it cannot read, a lapsed sudo cache, an unreadable `/proc/cmdline` and a failed unit query. It then exits `3` silently.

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
| Boot configuration | The ESP layout, `loader.conf`, `sdboot-manage.conf`, `/etc/kernel/cmdline`, `mkinitcpio.conf`, the boot entries and the kernel images they name. Also settings that outrank those files: drop-ins in `sdboot-manage.conf.d` or `mkinitcpio.conf.d` and, in a mkinitcpio preset, `_config` and the flags `-c`, `-A`, `-z` and `-S` in `_options`. |
| System configuration | Settings for resolved, logind, NetworkManager and its dispatcher logging, `iw-regdomain`, Bluetooth, `cpupower-service.conf`, sysctl, udev, modprobe and nftables (`nft -c`). Also unmanaged `60-ry-` drop-ins in `/etc/modprobe.d`. |
| User configuration | `environment.d` (`ENV_VARS`), MangoHud and WirePlumber `bluez5.roles`. Also an `/etc/MangoHud.conf`, which outranks the managed file, other WirePlumber config that sets `bluez5.roles` or overrides `monitor.bluez.properties`, and a `WIREPLUMBER_CONFIG_DIR` that keeps WirePlumber from reading the managed file. |
| Packages | `PKGS_ADD` and `EXPECTED_VULKAN_PKGS` present with complete pacman records, `PKGS_DEL` absent. Every library that the 64-bit and the 32-bit Vulkan driver need. Also `IgnorePkg`, `ParallelDownloads` and a changed `DBPath` in `pacman.conf`. |
| Services | Mask state of the units in `MASK`. Also other units that are masked in `/etc` or `/run`. |
| Syntax validation | `mkinitcpio.conf` syntax (`bash -n`) and the presence of its live `HOOKS`, but not their order. |
| Checksum verification | Installed bytes against the expected content, with no symlink at a managed path. Also recovery copies and `.ry.absent` markers in `~/ry-install/backups/` and stray files beside managed files. |

**Boot entries.** The verifier reads boot entries as systemd-boot does, and an entry that systemd-boot would drop as malformed is a `FAIL`. A `linux` entry needs its kernel and `initrd` files. A non-fallback one must also carry `rw` and every `KERNEL_PARAMS` token, and its last `root=` must name the mounted root. An entry without `root=`, with an earlier one for another root or with one that the verifier cannot resolve is a `WARN`. Each installed kernel needs a `linux` entry, and its image must match the one in its package, apart from a Secure Boot signature. Before you follow any boot repair hint, copy hand-added entries to a place outside `/boot/loader/entries`. The audit names the entries that `sdboot-manage` does not write. `sdboot-manage gen` deletes all entries first. So do a kernel install or upgrade with pacman and `ry-install.fish --install-file` for a boot file. See section 7 of the [guide](README.pdf) for the exact rules and the exceptions.

**Options behind `--`.** The kernel hands whatever follows a lone `--` on its command line to init. In a boot entry and on the live command line, a token behind one therefore counts as missing. `rw` and the `fsck.` options are the exception, because systemd reads them from the whole line.

**Recovery copies.** An `INFO` row names each copy that reads as written by ry-install, not as the file before it. Another names the files without a copy or marker. A `.ry.absent` marker that ry-install would not leave that way, such as a linked or nonempty one, is a `WARN`.

**Unmanaged items.** See [Troubleshooting](#troubleshooting) for masks, drop-ins and files that the full audit reports but the profile does not manage.

### Runtime Checks

| Group | Scope |
|---|---|
| Kernel cmdline | `KERNEL_PARAMS` and `rw` in the live `/proc/cmdline`, none overridden by a later unmanaged value, options outside the profile and a `root=` that names the mounted root. Also kernel parser rejections. |
| Hardware state | GPU DPM level, a single `amdgpu` graphics ring and no GPU error in this boot. `EXPECTED_SCALING_DRIVER`, CPU governor, EPP, `amd_pstate` status, prefcore, `dynamic_epp` (kernels 7.1 and 7.2, and 6.18 LTS from 6.18.52) and boost. A frequency policy on every online CPU, with its ceiling at the hardware maximum, no platform profile that lowers the power limits and the `tsc` clocksource. No CPU vulnerability without its mitigation and no previous reset that the system did not ask for. |
| Module state | Module parameters, `nowatchdog` through `kernel.watchdog`, the cpuidle driver that `processor.max_cstate` limits, ASPM off on every PCIe link, the default IOMMU domain type behind `iommu=pt`, NVMe I/O scheduler and blacklists. |
| Service state | `systemd-resolved.service` and the `EXPECTED_SERVICES` units, with the live nftables input and forward policies (drop) and IPv4 ping accept rule. Inactive `MASK` units, the live `Handle*Key*` settings of logind, the live mDNS and LLMNR settings of resolved, user units and firewall posture. |
| Wi-Fi state | Interface, effective NetworkManager backend, connection, live power saving on each connected device and an unmanaged Wi-Fi P2P device. |
| Environment state | Session `ENV_VARS`, and other graphics or Proton variables in the session, by name only. Live sysctl settings, fstab ext4 entries and live ext4 mount options. Active swap devices, xswap while zswap is off, `/dev/ntsync` and the wireless regulatory domain. No hands-free profile (HFP/HSP) on a connected Bluetooth card unless `WP_BLUEZ_ROLES` adds one. |
| File permissions | NetworkManager connection files, installed files and the parent directories of managed files. |

**Skipped checks and timeouts.** With no user bus, `--verify` shows one `WARN` for each check it skips: session `ENV_VARS`, user units and Bluetooth roles. A `systemctl --user`, `pactl` or `nmcli` call that takes more than 5 seconds counts as failed.

**For information only.** `INFO` rows show the MES and KIQ firmware of the GPU, the use of VRAM and GTT, the platform profile, transparent huge pages, `vm.swappiness` and `vm.page-cluster`. The profile sets none of them.

**While a game runs.** A launcher or a power tool can change the CPU policy for a single game. Run `--verify` before launch, during play and after exit, then compare the rows under `HARDWARE STATE`.

### Limits

A clean audit does not show any of these:

- **Later failures.** The audit shows one moment, and a unit can fail after it. Run `systemctl --failed` and `systemctl --user --failed` a few minutes after the login.
- **Lost boot entries.** The audit cannot tell that an entry you added by hand is gone. Compare `sudo bootctl list` with your own copy.
- **EFI variables.** Those that the systemd-boot menu or `bootctl` sets override `default`, `timeout` and `console-mode` in `loader.conf`. The log records only the name of the booted entry.
- **Firmware settings.** See [BIOS](#bios).

## Safety and Reliability

**Read-only operation.** Neither mode takes a lock or writes outside the log tree at `~/ry-install/logs/`. The programs that a run uses do keep their own state. For example, sudo renews its cached credential and fish creates its missing directories under `HOME`. The verifier keeps the log directories at `0700` and writes nothing to `/tmp`. It creates a missing `~/ry-install` with mode `0700` and preserves the mode of an existing one.

**Log tree.** The verifier exits `3` if `~/ry-install` is group- or world-writable or if another user owns that directory, the log directory, a dated directory or a symlink at one of these paths.

## Embedded Values

> [!CAUTION]
> `ry-install.fish` and `ry-verify.fish` carry their shared tunables verbatim and ship in lockstep. Clone both repositories at the same version. If the versions differ, `ry-verify.fish` can check values that `ry-install.fish` does not deploy.

**Array lengths.** Both scripts pin each shared array's length in `_ir_validate_counts`, for example `KERNEL_PARAMS:15`. When you add or drop an element, update the `NAME:<n>` pin in each script that has one. Otherwise that script refuses to run with `NAME count drift` and exits `3`. The accepted-value sets `_RY_DPM_LEVELS`, `_RY_EPP_LEVELS` and `_RY_BLUEZ_ROLES` carry no pin. For a kernel token, see [ry-install's Kernel Parameter Notes](https://github.com/ryanmusante/ry-install#kernel-parameter-notes).

**Managed files.** To add or drop a managed file, follow [ry-install's Embedded Values](https://github.com/ryanmusante/ry-install#embedded-values), which lists the changes to both scripts. A wrong total exits `3` with `_RY_MANAGED_FILE_COUNT drift`.

**Shared values.** [ry-install's README](https://github.com/ryanmusante/ry-install#embedded-values) lists the shared values, packages and units and explains the tuning choices.

### Verify-Only Keys

- `EXPECTED_SCALING_DRIVER` = `amd-pstate-epp` — Live scaling driver under `amd_pstate=active`. Set it to `amd-pstate` when `KERNEL_PARAMS` carries `amd_pstate=passive` or `amd_pstate=guided`. Then also set `CPUPOWER_GOVERNOR` to `schedutil` in both scripts, because `powersave` holds the minimum frequency in these modes.

## BIOS

The verifier does not check firmware. See [ry-install's BIOS section](https://github.com/ryanmusante/ry-install#bios) for the settings that the profile assumes. A firmware update or a CMOS reset can restore the defaults, and a clean audit does not show it.

## Troubleshooting

Many rows name their own repair, in the text or in the `INFO` row below. The entries here follow the order of the audit's output, and section 11 of the [guide](README.pdf) has more. The repair of a boot file can delete boot entries that you [added by hand](#static-checks), so save them first.

**`System may not boot`.** Do not reboot yet. Follow the steps that the row names, then rerun the audit.

**Unmanaged `60-ry-` drop-in.** Run `pacman -Qo` on each reported `/etc/modprobe.d` path. The answer `No package owns` confirms an unowned file. Resolve any other error first. Check an unowned file for local use and back up any edits before removing it with `sudo rm`.

**Other WirePlumber config sets `bluez5.roles`.** WirePlumber adds the roles in that file to those of the profile. A later `override.monitor.bluez.properties` replaces them. Remove the key or the `override.` prefix from that file. Then run `systemctl --user restart wireplumber.service`.

**Masked unit not in `MASK`.** If it was in `MASK` before, run `sudo systemctl unmask <unit>`. Leave distribution and hand-made masks alone.

**A managed file reads `MISMATCH`.** To redeploy it, run `./ry-install.fish --install-file <path>` in ry-install's directory. To keep a local change, first carry it into the file's generator in both scripts.

**Stray files.** A `Stray:` label normally means neither the profile nor a package owns the file. Package-owned files appear as `Package file:`. If you see `Package ownership unread`, even package-owned files can appear as stray. Resolve the stated cause and rerun the verifier before deleting anything. Confirm that nothing uses a stray file before removing it.

**`.pacnew` sibling.** This file contains a package's new default for a managed file. Review it and carry wanted settings into both scripts' generators. Then remove the extra file. Direct edits to a managed file create drift, and the installer overwrites them.

**Runtime rows fail after a clean static phase.** The files are in place, but the running system does not use them yet. Reboot, then rerun the audit. If rows still read `NOT in cmdline`, another boot entry started. `sudo bootctl list` marks it as selected.

**Options outside the profile.** Look for the option in the drop-ins of `/etc/sdboot-manage.conf.d` and in the booted entry. If it is in neither, it was typed in the boot menu and is gone after a reboot. After you remove it from a drop-in, run `./ry-install.fish --install-file /etc/sdboot-manage.conf` in ry-install's directory to rebuild the entries, then reboot.

**Games or the desktop hang or stutter.** First read the rows `amdgpu gfx rings`, `GPU errors`, `CPU policies`, `scaling_max_freq`, `Platform profile`, `Clocksource` and `Session overrides`. A reboot clears a `scaling_max_freq` limit that a tool wrote. Move each session override to the launch options of the title that needs it. [ry-install's README](https://github.com/ryanmusante/ry-install#desktop-and-network-issues) covers hangs, resets and stutter and shows [how to measure a change](https://github.com/ryanmusante/ry-install#measuring-a-change).

**CPU vulnerabilities read `Vulnerable`.** The missing part comes with a BIOS or microcode update. Keep the mitigations on.

## Contributing

Use [GitHub issues](https://github.com/ryanmusante/ry-verify/issues) for questions and bug reports. This profile targets a single host. Open an issue before submitting a pull request.

## License

MIT. See [LICENSE](LICENSE).
