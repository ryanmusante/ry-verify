# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versions are MAJOR.MINOR.PATCH. The history before 7.308.0 is condensed: not
every release has an entry, and 7.99.1 covers all releases up to it. A release
that was not published on its own has the date and link of the next one. Until
7.189.0 this script was part of the ry-install repository, and those releases
link there. An entry on the profile itself, such as a package, a unit or a
kernel parameter, changes what the verifier expects.

## [7.314.0] - 2027-01-02

### Added

- Report `WARN` for GPU errors in this boot and for a second `amdgpu` graphics
  ring, and show the GPU's firmware and memory use.
- Report `FAIL` for a 64-bit or 32-bit Vulkan driver that lacks a library.
- Report `WARN` for a CPU frequency limit below the hardware maximum, an
  online CPU without a frequency policy, a clocksource other than `tsc` and a
  platform profile that can lower the power limits.
- Report `WARN` for a PCIe link that keeps ASPM on and for a cpuidle driver
  that `processor.max_cstate` does not limit.
- Report `WARN` for session graphics and Proton variables not in `ENV_VARS`.
- Report `WARN` for live kernel options outside the profile and for a live
  `root=` that does not name the mounted root.
- Report `WARN` for a CPU vulnerability without its mitigation and for a
  previous reset that the system did not ask for.
- Report `FAIL` when the default IOMMU domain type does not match `iommu=pt`.
- Report `WARN` when the live nftables forward policy is not `drop`.
- Name boot entries that `sdboot-manage` does not write and will delete.
- Name recovery copies that read as written by ry-install, and files without a
  copy, and report `WARN` for an unexpected `.ry.absent` marker.
- Log the boot, the running kernel, the SHA-256 of the script, the root device
  and the booted entry in one `RUN_IDENTITY` record.
- Document what each level means, what a clean result does not show, and how
  to compare the CPU policy while a game runs.
- List the repairs of common rows in the PDF guide, and draw how to tell a
  wrong file from one that is not in effect yet.

### Changed

- Exit `3` for a lone `--` in `KERNEL_PARAMS`.
- Exit `3` from `--verify` when `awk` cannot split text at NUL, as in BusyBox.
- Judge the last `root=` of a boot entry in any form, not only `root=UUID=`,
  with `WARN` if it is missing or an earlier one differs.
- Compare the last of several mounts on one target, and its device.
- Check power saving on every connected Wi-Fi device.
- Read pacman's records from the `DBPath` that `pacman.conf` names.
- Suggest `--install-file` or `systemctl mask --now` for one file or unit.

### Fixed

- Exit `3`, not `0`, from `--check` if `systemctl` or `stat` gives no answer.
- Report `FAIL` for a kernel image that differs from its package in any byte
  outside a Secure Boot signature, and for a boot file of only NUL bytes.
- Report `FAIL` for a token in `/etc/kernel/cmdline` or `LINUX_OPTIONS` that a
  later value overrides, and `WARN` for tokens that only bash can expand.
- Report a kernel parameter behind a lone `--` as missing, and `iommu=pt` as
  overridden by a later `iommu.passthrough=0`.
- Also report `FAIL` for a kernel without a boot entry whose preset sets an
  empty `default_uki=`.
- Report `FAIL` for a running unit whose unit file no longer loads, and `WARN`
  for a masked unit in the failed state.
- Report `WARN`, not a clean result, when `findmnt`, `journalctl`, `nft`,
  `lsmod` or `bash` fails, or when the root layout, the block devices, the
  masked units or the backup directory cannot be read.
- Report `WARN` when `/dev/ntsync` has no driver or cannot be opened.
- Report `WARN` for a `WIREPLUMBER_CONFIG_DIR` that hides the managed file,
  and for WirePlumber config that cannot be read.
- Report `WARN` for a wrong global country when one Wi-Fi card follows it and
  another manages its own.
- Also check live systemd-resolved settings if the managed drop-in is missing.
- Report a file as unread, not as empty, when `awk` fails on it.
- Show when a missing `nft`, `udevadm` or `nmcli` keeps a check from running.
- Stop listing package files as strays when `pacman -Qo` stops part way.
- Also detect without `realpath` a boot entry path that leads out of `$BOOT`.
- Accept an energy performance preference that was written as `0`.
- Also end the sudo renewal on a signal in the last moments of a run.
- Correct the README on `dynamic_epp`, which the 6.18 LTS kernel also has from
  6.18.52 on.

## [7.313.0] - 2026-12-30

### Added

- Report `WARN` for mkinitcpio preset options that override `mkinitcpio.conf`.
- Report `WARN` for an `/etc/MangoHud.conf`, which outranks the managed file.
- Add a [verification and drift guide](README.pdf) for print (PDF/X-4), in
  place of the PDF copy of the README.

### Changed

- Accept `:`, `/`, `@`, `+` and `%` in `KERNEL_PARAMS`.
- Rename rows of `--verify`, such as `io-sched` to `I/O scheduler` and
  `Masked services` to `Masked units`.
- Document that unified kernel images (UKIs) or `linux-cachyos-eac` alone are
  not supported.
- Document that boot repairs delete hand-added boot entries, and that EFI
  variables, which are not read, override `loader.conf`.
- Document the CPU governor for `amd_pstate=passive` and `guided`, the private
  data in the log and the console output, and how to trace a result.
- Clarify the README on the sudo cache, unsupported root layouts, incomplete
  probes and the removal of stray files, and move long lists to the guide.

### Fixed

- Report `FAIL` for a partly installed kernel or profile package, such as a
  kernel without `modules.dep.bin`, and for a kernel image in `/boot` that is
  cut short or of another release.
- Report `FAIL` for a boot entry without `rw`, or with a later `ro`.
- Report `FAIL` for `commit=` on an ext4 mount without a journal, and no
  longer ask for it there or while the disk is not attached.
- Suggest no reboot while a `commit=` in `/etc/fstab` could block a mount.
- Accept an `efi-next-boot` boot entry, as systemd-boot 263 does, and report
  `FAIL` for one that also has a `linux` line.
- Read single quotes and backslashes in boot entries, and single quotes in
  `loader.conf`, as the installed systemd-boot does.
- Suggest reinstalling an incomplete kernel, not `sdboot-manage gen`, which
  would only delete its boot entry.
- Suggest changing the preset first on a system that boots UKIs alone.
- Report `FAIL`, not `WARN`, when `nftables.service` or `nft` is missing;
  `--check` already exits `10` for both.
- Also report `FAIL` for a stopped `systemd-resolved.service` when its managed
  drop-in is missing.
- Report `FAIL` when boost is off on any CPU although the global switch is on.
- Report `WARN`, not `FAIL`, when the kernel rejected another value of a
  managed parameter.
- Judge live state by the last of several `KERNEL_PARAMS` tokens for one key.
- Report `INFO`, not `OK`, for a connected phone or PC whose PipeWire profile
  is the same with and without the hands-free roles (HFP/HSP).
- Also report `WARN` when a hung `nmcli` ignores its `SIGTERM` after 5 s.
- Check the Wi-Fi P2P device of every adapter, not only of the first.
- Read brace lists, escapes and other rare forms in managed files as bash,
  systemd, udev and MangoHud do, with `WARN` where only bash can tell.
- Exit `3` from `--verify` when `awk` or `grep` is missing.
- Exit `3` when `GPU_DPM_LEVEL` is `perf_determinism`, which this GPU refuses.
- Exit `3` when `NM_WIFI_POWERSAVE` is `0`, which NetworkManager refuses.
- Also exit `130` on a Ctrl-C in the first milliseconds.
- Keep `--check` silent without `/proc`, and on a signal while `LC_ALL` names
  a missing locale.
- Stop an inherited variable from causing a false `WARN` about the backups.
- Leave no `gnupg` directory below `/run/user` when `pacman` is queried.
- Ignore functions in your fish configuration that watch a variable, and keep
  `PATH` as set when `fish_add_path` runs in another shell.
- Stop runs from hanging on a FIFO in a kernel's module directory, or on a
  terminal under a umask such as `0277`.
- Run correctly in a directory with a non-ASCII name in locales such as
  `ja_JP.EUC-JP`, and under a small stack limit.
- Show that no ESP was found when `/boot` links to one that is not mounted.
- Correct the hints on redeploying a boot file, a missing user bus, a
  regulatory domain that an access point sets, a rejected kernel parameter,
  ping without an IPv4 `echo-request` rule and a failed `iw reg get`.
- Name sudo's own refusal, not the lecture or a warning that it prints first.
- Keep messages of `awk` and `grep` about invalid bytes off the terminal.
- Correct the CPU temperature comments in `MangoHud.conf`; the verifier
  reports `MISMATCH` until the file is redeployed.
- Correct the README on what sudo, fish and `fish_exit` hooks write in a run.

## [7.312.0] - 2026-12-22

### Changed

- Document how `--check` treats a pending restart or reload, and when fish
  itself writes to stderr.
- Document how to add or drop a managed file, and that the 85 W BIOS limits
  are the profile's own choice.

### Fixed

- Read boot entries as systemd-boot does, with `FAIL` for one that it drops.
- Report `FAIL` for an installed kernel without a boot entry, unless it is
  `linux-cachyos-eac` or built as a UKI.
- Report `FAIL` for a boot entry whose `root=UUID=` is not the mounted root.
- Report `FAIL` for a kernel parameter that a later value overrides, as from
  an `sdboot-manage.conf.d` drop-in.
- Report `FAIL` for an `nftables.conf` that `nft` would refuse at boot.
- Exit `10` from `--check` when `systemd-resolved.service` is down or a kernel
  parameter is overridden.
- Read config as bash, systemd and udev do, with `FAIL` for ignored settings.
- Cover a half-installed kernel, a lost `loader.conf` and a lost
  `/boot/loader/entries` in the recovery hints.
- Print boot repair commands that keep the last boot entry and work from any
  directory and in locales such as `ja_JP.EUC-JP`.
- Name a lapsed sudo cache in more checks, instead of false rows or none.
- Accept module parameters, `SYSCTL_VALUES` and `EPP_PREFERENCE=default` as
  the kernel reports them.
- Check `amdgpu` parameters and sysctls that only root can read, and report
  `FAIL` for a sysctl that reads empty.
- Judge `wifi.backend`, also in sections such as `[device-iwd]`, and
  connection files, also symlinks and stricter modes, as NetworkManager does.
- Hold user files in a home directory below `/boot` to mode `0600` too.
- Judge a self-managed Wi-Fi card, such as the MT7925 from kernel 7.3 on, by
  its own regulatory domain.
- Report `WARN` for PulseAudio's hands-free profiles too.
- Ignore comments and log prefixes when checking the firewall's ping rule.
- Refuse `ENV_VARS` values with invalid UTF-8, noncharacters or some
  private-use characters and, on fish 3, invalid home paths (exit `3`).
- Ignore your functions and aliases named like a fish builtin, such as an
  `exit` that could let a refused run end with exit `0`.
- End the run on a Ctrl-C typed during a sudo check.
- Let a `nohup` run outlive its terminal.
- Name a missing coreutils program (exit `3`), an unsupported fish version or
  a missing `systemctl` without fish errors.
- Accept a `NOPASSWD` rule beside a password rule, also without a terminal.
- Stop false errors from an inaccessible start directory, another run that is
  ending or a `/boot` symlink to the ESP.
- Find the session bus without an `XDG_RUNTIME_DIR`, as after `su - user`.
- Stop `--verify` from hanging on a FIFO at `pacman.conf` or at a
  NetworkManager file that only root can see.
- Also report `WARN` when NetworkManager or the user manager stops answering.
- Show what a masked or disabled unit does at the next boot, and the fix.
- Suggest `sudo eac-setup` for the `linux-cachyos-eac` boot entry and the
  installer for a missing Vulkan driver.
- Show that a `.ry.orig` can hold the installer's own content.
- Show control characters and invalid bytes in names and values as `?`.
- Keep JSONL logs valid after a signal, on a full disk and in every locale,
  with Gregorian dates, and at mode `0600` when `install` is missing.
- Correct a comment in `60-ry-modules.conf`; with `BLACKLIST_AMDXDNA=true` the
  verifier reports `MISMATCH` until the file is redeployed.

### Security

- Report a dormant `inet filter` table as `FAIL` or drift, not as a firewall.
- Refuse log directories in `~/ry-install` that another user owns or linked
  there (exit `3`), and report `WARN` for such a `~/ry-install/backups`.

## [7.311.0] - 2026-12-16

### Changed

- Exit `3` if `timeout` is missing or lacks `--foreground` or `--kill-after`.
- Document that `amd_pstate=passive` or `guided` needs `amd-pstate` as
  `EXPECTED_SCALING_DRIVER`.
- Document that `/boot` may be a symlink to the ESP's mount point.
- Clarify signal handling, what leads to exit `1` or `3`, and that `--check`
  skips fstab options, packages and boot entries.

### Fixed

- Ignore exported ESP overrides such as `SYSTEMD_ESP_PATH`.
- Report `FAIL` for a `mkinitcpio.conf` array that a CR LF line end or text
  after its `)` breaks.
- Report `FAIL`, not `WARN`, for an expected unit that is active but not
  enabled; `--verify` then exits `1`.
- Report `FAIL` when a VFAT ESP's mount options, such as `umask=0000`, let
  others write to `/boot/loader`.
- Also report `WARN` for a device-mapper or md RAID root when `realpath` fails
  or its `/dev/mapper` node is not a symlink.
- Stop listing linked directories as strays, or package files when only root
  can read `pacman.conf`.
- Stop counting a symlink in `~/ry-install/backups` as a copy; report `WARN`.
- Also report failed user units on a host without PowerDevil.
- Accept the `-` prefix of `sysctl.d` in `SYSCTL_VALUES` keys.
- Exit `3` for `ENV_VARS` values that are empty or hold quotes, backslashes,
  `$` or outer blanks, and for control characters there or in `SYSCTL_VALUES`.
- Exit `1` when another fish file runs the script through `eval`, or a FIFO
  feeds it under a very low `fish_read_limit`.
- Run correctly with `SYSTEMD_COLORS=1` or a trailing space in `HOME`.
- Wait at most 5 s for a user manager, PulseAudio or NetworkManager that does
  not answer, then report `WARN`.
- Stop `--verify` hanging on a FIFO at `/etc/fstab` or NetworkManager files.
- Stop waiting up to 10 s at exit while a pacman lock exists.
- Give the real cause when sudo refuses a user, package or systemd-resolved
  checks are skipped or the owners of stray files stay unknown.
- Correct the hints for missing kernel parameters, removed kernels, unmanaged
  drop-ins, a masked `nftables.service` and systemd-logind keys.
- Keep sudo's session markers (OSC 3008) from reaching the terminal.
- Correct the ICMPv6 comment in `nftables.conf`; the verifier reports
  `MISMATCH` until the file is redeployed.

### Security

- Ignore fish functions and aliases named `sudo`, `seq` or `isatty`.
- Exit `3` when another user owns `~/ry-install` or the link in its place.

## [7.310.0] - 2026-12-09

### Added

- Report `WARN` for a Btrfs subvolume, ZFS, device-mapper or md RAID root.

### Fixed

- Exit `3` unless `NM_WIFI_BACKEND`, `NM_LOG_LEVEL`,
  `NM_DISPATCHER_LOGLEVELMAX` and `EXPECTED_SCALING_DRIVER` are one word and
  `LOGIND_IGNORE_KEYS` all letters.
- Exit `1` on a sourced or piped run whatever language fish is set to, and on
  a script read from a FIFO such as bash's `<(...)`.
- Report `WARN`, not `FAIL`, for an empty backup copy; a file that was empty
  before ry-install reads `INFO`.
- Join lines of `mkinitcpio.conf` that end in a backslash, and find each
  preset's configuration file, as mkinitcpio does.
- Report `sdboot-manage.conf` keys other than `LINUX_OPTIONS` as `MISSING`
  when their line ends in CR LF.
- Report unknown kernel parameters listed next to `split_lock_detect`.
- Also check packages when only root can read `pacman.conf` or its includes.
- Read Wi-Fi power save on the connected device.
- Count connection files as NetworkManager does.
- Stop hanging on a FIFO at a managed path, NetworkManager file or preset.
- Start no service and write no file in Bluetooth and NetworkManager checks.
- Wait at most 3 s for systemd-logind and systemd-resolved, and report `WARN`
  when the user manager does not answer.
- Stop ending background jobs that `config.fish` started.
- Correct the hints on which file holds the kernel parameters under
  `systemd-boot-manager` 22 and later.
- Give the real reason when a sudo password fails, the log directory is not
  writable or `/boot` is an XBOOTLDR partition.
- Keep a newline or invalid bytes in the script's path, a setting or an
  argument from garbling messages and the log.
- Correct comments in `99-ry-perf.rules` and `nftables.conf`; the verifier
  reports `MISMATCH` until both are redeployed.

### Security

- Judge kernel parameters only by the kernel's own log records, so that no
  local user can make a working one read `FAIL`.
- Show control characters in filenames as `?`, so that a Wi-Fi name cannot
  erase its own `FAIL` row.

## [7.309.0] - 2026-12-05

### Added

- Check the `.ry.orig` copies in `~/ry-install/backups` and list the
  `.ry.absent` markers.
- Suggest `sudo sdboot-manage gen` and name the file that sets the options
  when a boot entry lacks kernel parameters.
- Add SPDX license and copyright lines to the script.

### Fixed

- Report `WARN`, not `FAIL`, for an enabled `bluetooth.service` on a host
  without a controller; `--check` then no longer exits `10`.
- Report `INFO`, not `WARN`, for missing connection files or an unconnected
  Wi-Fi device while a wired link is connected.
- Report a failed `dmesg` and a directory at a managed path as such.

## [7.308.0] - 2026-12-03

### Added

- Report `WARN` when the live `Handle*Key*` settings of systemd-logind, mDNS
  and LLMNR settings of systemd-resolved or Wi-Fi power save
  (`NM_WIFI_POWERSAVE`) differ from the profile.

## [7.307.0] - 2026-12-03

### Changed

- Suggest `pacman -Syu` without `--needed` for missing `EXPECTED_VULKAN_PKGS`.

## [7.306.0] - 2026-12-02

### Added

- Check and log the active swap devices, with `OK` for zram, `INFO` for any
  other device and `WARN` for none.
- Report `WARN` when xswap is present but zswap is off.

## [7.305.0] - 2026-12-01

### Changed

- Suggest `pacman -Syu iw` without `--needed` when `iw` is missing.

### Fixed

- Suggest `pacman -Syu`, not `pacman -S`, for a missing kernel image, and give
  the command for a missing `cpupower.service` too.

## [7.304.0] - 2026-11-26

### Fixed

- Warn that the regulatory domain is not applied when `iw` is missing.

## [7.300.0] - 2026-11-20

### Changed

- Drop the `Run:` label from the hints about boot entries.

## [7.275.0] - 2026-11-19

### Changed

- Word all refusals the same way, with "refusing to".

## [7.274.0] - 2026-11-19

### Fixed

- Accept a tab before `[locale]` in NetworkManager and BlueZ keys.
- Show that file permissions went unchecked when the sudo cache lapses midway.

## [7.273.0] - 2026-11-19

### Changed

- Drop the period at the end of messages.

## [7.269.0] - 2026-11-16

### Fixed

- Prompt once instead of exiting `3` when the sudoers setting `verifypw` lets
  `sudo -v` skip authentication.

## [7.267.0] - 2026-11-14

### Fixed

- Exit `3` instead of `10` from `--check` when the sudo cache lapses while the
  firewall ruleset is read.
- Name a lapsed sudo cache in the `WARN` for an unread kernel log or ruleset.

## [7.266.0] - 2026-11-12

### Added

- Check the live value of `processor.max_cstate`, which only root can read.

## [7.265.0] - 2026-11-11

### Added

- Log the kernel release in every run.

## [7.264.0] - 2026-11-11

### Removed

- Remove the `--report` option (now exit `2`) and the use of exit `1` for an
  unwritten report.

### Fixed

- Start normally when the environment sets `fish_read_limit` to a few bytes.

## [7.260.0] - 2026-11-04

### Added

- Report `FAIL` when the ESP is not at `/boot` or `$BOOT` is XBOOTLDR.

### Changed

- Check the `amd_pstate` status against the value in `KERNEL_PARAMS`.
- Raise the pinned `fish_read_limit` from 100 MiB to 1 GiB.

### Fixed

- Report `FAIL` for a boot entry with no `initrd` or a path outside `$BOOT`.
- Report `FAIL` for an empty `HOOKS=()`.
- Count an empty `/proc/cmdline` as drift in every kernel parameter.
- Probe `/boot` only as root, and name why a directory cannot be listed.
- Also log a failed read of a managed file when the root UUID is unknown.

## [7.258.0] - 2026-10-29

### Added

- Check flush, table, drop, accept and policy lines of `/etc/nftables.conf`.

### Fixed

- Require the kernel and `initrd` of each `linux` boot entry to be files in
  `$BOOT`, not directories.
- Count a running `MASK` unit without a unit file as drift.
- Exit `3` from `--check` when sudo lapses before a mode or owner read.
- Read `iw-regdomain`, `loader.conf`, NetworkManager, BlueZ and udev rule
  files the way their own programs do.
- List a dangling `.ry.bak` or `.ry.orig` link of `/etc/fstab` as a stray.
- Pin `fish_read_limit` to 100 MiB.

## [7.257.1] - 2026-10-28

### Added

- Refuse to run when `EXPECTED_VULKAN_PKGS` and `PKGS_DEL` share a package.

## [7.257.0] - 2026-10-27

### Added

- Check that the kernel and `initrd` of each `linux` boot entry exist in
  `$BOOT` and are not empty.

### Fixed

- Report `FAIL` for an empty `/etc/kernel/cmdline` and for a `root=UUID=` that
  is only part of a token.
- Read a multi-line `HOOKS+=()` or `MODULES+=()` as an addition to the array.
- Skip the HFP/HSP `WARN` when `WP_BLUEZ_ROLES` holds a hands-free role.
- Report `WARN` for each hook that a lapsed sudo cache left unchecked.

## [7.256.0] - 2026-10-24

### Added

- Check `51-ry-bluez-roles.conf` and report `WARN` for other config that sets
  `bluez5.roles` or overrides `monitor.bluez.properties`.
- Refuse `WP_BLUEZ_ROLES` entries that are not PipeWire role names.
- Report `WARN` when `pactl` lists a hands-free (HFP/HSP) profile on a card.

## [7.255.0] - 2026-10-21

### Fixed

- Use the passwd entry for a `HOME` with a control character, and exit `3` if
  that has one too.
- Read user files in a `HOME` under `/etc` or `/boot` without sudo.
- Count a managed system file not owned by `root:root` as drift.
- Stop counting an expected unit that is reloading as drift.
- Report one `FAIL` for a masked unit that activates, reloads or refreshes.
- Read boot entries, fstab, `pacman.conf`, `MangoHud.conf`, `LINUX_OPTIONS`,
  `HOOKS+=()` and key=value lines the way their own programs do.
- Look for rejected kernel parameters in `dmesg` when the journal lacks the
  boot messages.
- Compare only the first of several mounts on one target with `/etc/fstab`.
- Report `WARN` when `amdgpu` parameters cannot be read.

## [7.254.0] - 2026-10-20

### Fixed

- Use the passwd entry for a relative `HOME`; exit `3` if it is relative too.
- Exit `3` when a setting ends in a newline.
- Exit `2` for `-h` or `-v` with a trailing newline.
- Match whole words in `HOOKS`, `MODULES` and `COMPRESSION` and report `FAIL`
  for a missing `BINARIES=` or `FILES=` line.
- Report `FAIL` for a masked unit that is activating or reloading.
- Report a GPU DPM mismatch as one `FAIL` per card.
- Report `WARN` when CPU frequency settings cannot be read.
- Accept more spellings of a boolean module parameter, as `on` and `true`.

## [7.252.0] - 2026-10-19

### Fixed

- Report `FAIL` for each kernel parameter if a `linux` entry lacks `options`.
- Check only backups of boot files and fstab, with `FAIL` for an empty one.
- Read a root-only `/etc/mkinitcpio.d` as root.

## [7.251.0] - 2026-10-18

### Fixed

- Look for a live firewall ruleset in `--check` even when `RemainAfterExit`
  keeps `nftables.service` active.
- Keep the exit code when a signal arrives during an early exit.
- Read root-only `conf.d` directories as root.

### Security

- Never take the root UUID from a fish universal variable.

## [7.250.0] - 2026-10-18

### Added

- Report the `_config` of a mkinitcpio preset, with `WARN` for another file.

### Fixed

- Keep the exit code on a second signal at startup or one in an early exit.
- Exit `3` when fish's `regex-easyesc` feature is off, silently in `--check`.
- Ignore job control and `IFS` set in `config.fish`.
- Read root-only `modprobe.d`, `initcpio/install` and NetworkManager
  directories as root.
- List a dangling `.ry.bak` or `.ry.orig` link as a stray file, and report
  `WARN` for a directory with a `.ry.bak` name.
- On an early exit, remove only empty directories that the run itself created.

### Security

- Exit `3` when a fish universal variable is named like an internal one,
  silently in `--check`.
- Erase internal state inherited from the environment or `config.fish`, and
  run no user function in place of the script's own cleanup.

## [7.249.0] - 2026-10-17

### Changed

- Show the CPU scaling driver, governor and EPP in one row each.

## [7.248.0] - 2026-10-17

### Added

- Add the Keychron Q0 HE (`0x3434/0x0b00`) to
  `SDL_GAMECONTROLLER_IGNORE_DEVICES`.
- Have libinput ignore the Xbox Wireless Controller in `99-ry-perf.rules`.

## [7.247.0] - 2026-10-15

### Added

- Refuse invalid characters in `MKINITCPIO_MODULES` and `MKINITCPIO_HOOKS`.

### Fixed

- Count a masked unit that still runs as drift and name a running `MASK` unit
  that is not masked.
- Check files in root-only directories with sudo.
- Skip `efi` and chainload entries in the boot entry checks.

## [7.245.0] - 2026-10-14

### Removed

- Remove the `SIGPIPE` handler.

### Fixed

- Exit `3` when `sudo -v` succeeds but `sudo -n` still cannot be used.
- Exit `3` when `findmnt` is missing.
- Also check the boot entries when `loader/entries` is a symlink.
- Trim sysctl keys and values the way they are written to the file.
- Name `systemctl restart` in the `WARN` about the IPv4 ping rule.

## [7.243.0] - 2026-10-14

### Added

- Report `WARN` for `mkinitcpio.conf.d` drop-ins and dotfiles, which override
  `mkinitcpio.conf`.

### Fixed

- Exit `3` when `sudo -v` caches nothing (`timestamp_timeout=0`).
- Exit `3` from `--check` if sudo lapses before a file size or nftables read.
- Keep `--check` silent when `id` is missing or the disk is full.
- Report `FAIL` for an ext4 fstab row with several `commit=` options.
- Decode `ENV_VARS` values that the session reports in `$'...'` quotes.
- List a killed run's temporary file as a stray file, and follow symlinked
  directories in the stray file and NetworkManager checks.

### Security

- Pin `TMPDIR` to `/tmp`.

## [7.242.0] - 2026-10-13

### Changed

- Use the spelling "unparsable" in error texts.

## [7.241.0] - 2026-10-10

### Fixed

- Name `systemctl restart` in the `FAIL` about a missing default-drop policy.

## [7.240.0] - 2026-10-09

### Fixed

- Refuse `iommu=off` in `KERNEL_PARAMS` while `BLACKLIST_AMDXDNA` is `false`.
- Report `FAIL` for an ext4 fstab row with `nolazytime`.

## [7.235.0] - 2026-10-09

### Fixed

- Suggest `pacman -Syu --needed` for a missing Vulkan package.

## [7.234.0] - 2026-10-09

### Fixed

- Report `FAIL` when `nftables.service` is active without a live default-drop
  policy, and `WARN` when it failed but the policy is live.
- Read all `options` lines of a boot entry.
- Report `FAIL` for a `mkinitcpio.conf` value that is only in a comment.
- Report `FAIL` for a symlinked file under `/boot`.
- Refuse a sourced or piped run under any locale.
- Exit `128+N` without a message on a signal during startup.
- Exit `1` if `-h` or `-v` cannot write to a full or (fish 3) closed stdout.
- Report `WARN`, not `FAIL`, in more checks that a lapsed sudo cache prevents.
- Keep fish's log write errors off stderr in `--check`.

## [7.233.0] - 2026-10-08

### Fixed

- Stop creating `~/ry-install/backups`, changing the mode of an existing
  `~/ry-install` and writing to `/tmp`.
- Report `MISMATCH` for a managed file with bytes after a NUL.
- Check `/boot` and the ESP by the topmost mount that is not `autofs`.
- Accept abbreviations of `--help` and `--version`, such as `--hel`, as root.
- Keep `--check` silent when a signal arrives before the arguments are parsed.

### Security

- Exit `3` when `~/ry-install` is group- or world-writable.

## [7.232.0] - 2026-10-08

### Changed

- Set `text_outline=0` in the MangoHud configuration.

## [7.231.0] - 2026-10-06

### Fixed

- Report `WARN` for an unreadable `sdboot-manage.conf.d`.

## [7.230.0] - 2026-10-06

### Fixed

- Also find stray files under fish 4, where `?` is no longer a wildcard.

## [7.229.0] - 2026-10-05

### Added

- List stray files beside managed files.

### Changed

- Set `no_small_font` and `alpha=0.8` in the MangoHud configuration and
  comment out `text_outline`.

### Removed

- Remove the WirePlumber soft-mixer rule and its checks.

## [7.224.0] - 2026-10-03

### Fixed

- Check live ext4 mounts only for the options that `/etc/fstab` sets.

## [7.223.0] - 2026-10-03

### Fixed

- Catch more kernel messages that reject a managed parameter.

## [7.220.0] - 2026-10-03

### Added

- Add the package `pipewire-jack`.
- Add the environment variable `SDL_GAMECONTROLLER_IGNORE_DEVICES` for the
  Keychron K2 HE and the Link receiver.
- Check the WirePlumber soft-mixer rule in its file and with `pactl`.

### Changed

- Leave the Wi-Fi P2P device unmanaged in NetworkManager.

## [7.219.0] - 2026-09-26

### Fixed

- Report `WARN`, not `FAIL`, for an expected unit whose state cannot be read.

## [7.218.0] - 2026-09-26

### Changed

- Name malformed entries when sysctl or `environment.d` content is invalid.

## [7.217.0] - 2026-09-25

### Changed

- Change the CPU governor to `powersave` and keep EPP at `performance`.
- Change the variable `RADV_PERFTEST` from `nggc` to `nggc,nircache`.

### Removed

- Remove the kernel parameter `ttm.pages_limit=20971520`.

## [7.215.0] - 2026-09-22

### Fixed

- Grade each state in the HTML report like the matching result row.

## [7.214.0] - 2026-09-22

### Added

- Add `--report`, which runs `--verify` and writes an HTML report.

## [7.212.1] - 2026-09-21

### Added

- Add the environment variables `RADV_PERFTEST=nggc` and `MANGOHUD_DLSYM=1`.

## [7.210.0] - 2026-09-21

### Fixed

- Refuse `-Vh` and `-hV` like `-V`, as only `-h` and `-v` can be combined.
- Suggest `systemctl --user daemon-reload` for a variable the session lacks.

## [7.209.0] - 2026-09-20

### Changed

- Change the CPU governor back to `performance`.

## [7.207.0] - 2026-09-20

### Fixed

- Report a symlinked managed file as one `FAIL`, with `INFO` for its mode.

## [7.206.0] - 2026-09-19

### Changed

- Name `kernel.watchdog` in the `nowatchdog` row.

## [7.205.0] - 2026-09-17

### Changed

- State in `cpupower-service.conf` that it is read via `EnvironmentFile=`.

## [7.204.0] - 2026-09-17

### Added

- Add the kernel parameter `nowatchdog`.

### Changed

- Change the CPU governor to `powersave` and keep EPP at `performance`.

## [7.203.0] - 2026-09-17

### Added

- Add a header to every managed file except `/etc/kernel/cmdline`.

## [7.202.0] - 2026-09-14

### Fixed

- Report a symlinked managed file as `FAIL` (`--verify`) or drift (`--check`).

## [7.200.1] - 2026-09-09

### Added

- Log the cause of each drift that `--check` finds.

## [7.200.0] - 2026-09-08

### Changed

- Disable the connectivity check of NetworkManager.

## [7.199.0] - 2026-09-06

### Added

- Add the kernel parameter `ttm.pages_limit=20971520`.

## [7.197.1] - 2026-09-06

### Added

- Check the live value of user-readable module parameters in `KERNEL_PARAMS`.

## [7.196.0] - 2026-09-05

### Changed

- Compare integer module parameters exactly.

## [7.195.2] - 2026-09-03

### Fixed

- Keep `--check` silent when a startup check fails after the options are read.

## [7.195.1] - 2026-09-01

### Changed

- Take the expected values of module parameters from `KERNEL_PARAMS`.

## [7.195.0] - 2026-08-29

### Added

- Add the sysctl setting `vm.watermark_scale_factor=125`.

### Changed

- Change the kernel parameter `fsck.mode` from `auto` to `force`.
- Change the environment variable `GSK_RENDERER` from `ngl` to `gl`.
- Enable `cpu_stats` in the MangoHud configuration.

### Removed

- Remove the environment variable `PROTON_FSR4_INDICATOR=1`.

## [7.190.0] - 2026-08-25

### Changed

- Move `ry-verify.fish` to a repository of its own.

## [7.187.0] - 2026-08-22

### Fixed

- Also exit `3` silently as root for abbreviations of `--check` such as `-ch`.

## [7.185.1] - 2026-08-22

### Fixed

- Exit `3` when `NM_WIFI_POWERSAVE` is not `0`, `1`, `2` or `3`.

## [7.181.0] - 2026-08-21

### Fixed

- Replace the variable `FSR4_WATERMARK` with `PROTON_FSR4_INDICATOR=1`.

## [7.180.0] - 2026-08-21

### Added

- Check the MangoHud configuration.

## [7.177.0] - 2026-08-20

### Changed

- Move `--verify` and `--check` from `ry-install.fish` to `ry-verify.fish`.

## [7.176.0] - 2026-08-20

### Changed

- Report leftover `.ry.orig` files as `INFO`.

## [7.174.0] - 2026-08-19

### Changed

- Keep `.ry.bak` copies in `~/ry-install/backups`, not beside each file.

## [7.173.0] - 2026-08-19

### Added

- Add the package `cachyos-benchmarker`.

## [7.171.0] - 2026-08-18

### Removed

- Remove the sysctl setting `vm.swappiness=150`.

### Fixed

- Count a wrong file mode as drift in `--check`.

## [7.165.0] - 2026-08-16

### Added

- Check live ext4 options, `.ry.bak` copies and rejected kernel parameters.

## [7.164.0] - 2026-08-16

### Removed

- Remove the kernel parameter `amd_iommu=on`.

## [7.163.0] - 2026-08-15

### Added

- Let NetworkManager retry without limit (`autoconnect-retries-default=0`).
- Add the environment variable `GSK_RENDERER=ngl`.

## [7.162.0] - 2026-08-14

### Changed

- Replace the parameter `amd_iommu=off` with `amd_iommu=on` and `iommu=pt`.

### Removed

- Stop blacklisting the `amdxdna` module, the driver of the NPU.

## [7.160.0] - 2026-08-08

### Removed

- Remove the kernel parameter `clearcpuid=umip`.

## [7.159.0] - 2026-08-08

### Added

- Accept the basic ICMPv6 types in the nftables ruleset.

## [7.158.0] - 2026-08-06

### Changed

- Change the kernel parameter `fsck.mode` from `force` to `auto`.
- Change the initramfs `COMPRESSION_OPTIONS` from `-1` to `-3`.

## [7.157.0] - 2026-08-06

### Removed

- Remove the sysctls `net.core.netdev_budget` and
  `net.core.netdev_budget_usecs`.

## [7.154.0] - 2026-08-04

### Added

- Add the environment variable `FSR4_WATERMARK=1`.

### Removed

- Remove the environment variable `PROTON_FSR4_UPGRADE=1`.

## [7.148.0] - 2026-07-31

### Removed

- Remove the pinned DNS servers, `DNSOverTLS=` and `DNSSEC=`, so each link
  uses its own DNS servers.

## [7.140.0] - 2026-07-26

### Removed

- Remove `-T0` from the initramfs `COMPRESSION_OPTIONS`.

## [7.139.0] - 2026-07-26

### Added

- Check every cpufreq policy, all non-fallback boot entries and the state of
  `systemd-resolved.service`.

## [7.137.0] - 2026-07-25

### Removed

- Remove the unused `RY_REMOTE_PLAY_PORTS`, which could open nftables ports.

## [7.135.0] - 2026-07-24

### Added

- Log unmanaged `60-ry-` drop-ins and masks outside `MASK` in `--check`.

## [7.128.0] - 2026-07-20

### Changed

- Set CPU governor and EPP to `performance` and the GPU DPM level to `high`.

## [7.125.0] - 2026-07-19

### Added

- Pin the DNS servers in systemd-resolved and in the `global-dns` section of
  NetworkManager.

## [7.123.0] - 2026-07-19

### Added

- Add the kernel parameter `mt7925e.disable_aspm=1`.
- Add the sysctl setting `kernel.nmi_watchdog=0`.

### Removed

- Remove the environment variable `VKD3D_CONFIG`.

### Fixed

- Replace the environment variable `FSR4_UPGRADE` with `PROTON_FSR4_UPGRADE`.

## [7.118.0] - 2026-07-18

### Changed

- Mask `ufw.service` instead of removing the `ufw` package.

## [7.99.1] - 2026-07-10

### Added

- Add the first profile for the Beelink GTR9 Pro.
- Compare installed files with their expected content by SHA256 checksum.

[7.314.0]: https://github.com/ryanmusante/ry-verify/compare/b0182fec8079ea48c673cbf899b2df82d0ca8b38...HEAD
[7.313.0]: https://github.com/ryanmusante/ry-verify/compare/734bc3ab762d74edefd357aacc3ac568c2a3660d...b0182fec8079ea48c673cbf899b2df82d0ca8b38
[7.312.0]: https://github.com/ryanmusante/ry-verify/compare/373f440c1b13bb6f45f3b322ec27a4906115c5b5...734bc3ab762d74edefd357aacc3ac568c2a3660d
[7.311.0]: https://github.com/ryanmusante/ry-verify/compare/57c98411021caf0a59b699b1b350b20488fec06e...373f440c1b13bb6f45f3b322ec27a4906115c5b5
[7.310.0]: https://github.com/ryanmusante/ry-verify/compare/39caf4042bb16fd809f4f6ac4b010eb63b87f3b4...57c98411021caf0a59b699b1b350b20488fec06e
[7.309.0]: https://github.com/ryanmusante/ry-verify/compare/4265ab283916cad8a64c8fcd7faac6b2c4a9f32b...39caf4042bb16fd809f4f6ac4b010eb63b87f3b4
[7.308.0]: https://github.com/ryanmusante/ry-verify/compare/2e375a06d7d1db0411d05abf5c5975feb2c9aa17...4265ab283916cad8a64c8fcd7faac6b2c4a9f32b
[7.307.0]: https://github.com/ryanmusante/ry-verify/compare/67a74cbc45abefdf40aee0057ea2c3fb92e369f3...2e375a06d7d1db0411d05abf5c5975feb2c9aa17
[7.306.0]: https://github.com/ryanmusante/ry-verify/compare/16cee75a9c92685fc371f243dddd1b67b529f8d7...67a74cbc45abefdf40aee0057ea2c3fb92e369f3
[7.305.0]: https://github.com/ryanmusante/ry-verify/compare/c71ad352d1e5bf4b9f156f3f9532f39596c71141...16cee75a9c92685fc371f243dddd1b67b529f8d7
[7.304.0]: https://github.com/ryanmusante/ry-verify/compare/df7778970bb8c12b6b86b8bb4755f40012d2d26b...c71ad352d1e5bf4b9f156f3f9532f39596c71141
[7.300.0]: https://github.com/ryanmusante/ry-verify/compare/6e21b7da4f614405e0e7e99b26dd79cec7913eda...223866b90845ab26881cb5c56263d4ee60a6b7ad
[7.275.0]: https://github.com/ryanmusante/ry-verify/compare/29e7953f4e7e6ca262cab9efa5e5923090f6728c...520279a7f9726dce6286a3c78b7d891c75e4dc51
[7.274.0]: https://github.com/ryanmusante/ry-verify/compare/ea3ec71611f4ecea279739929b4c6f3eda83bb92...29e7953f4e7e6ca262cab9efa5e5923090f6728c
[7.273.0]: https://github.com/ryanmusante/ry-verify/compare/e8c4d1451c920cc6ddbb8b6e6fd5dc395e5824ae...ea3ec71611f4ecea279739929b4c6f3eda83bb92
[7.269.0]: https://github.com/ryanmusante/ry-verify/compare/a5fc51b23348577d5b0b5def5eed948f7b56c2ee...7a3b8001ec8664d98b2e283e80f04bc1f76d447a
[7.267.0]: https://github.com/ryanmusante/ry-verify/compare/39d60ea89e8ceb48cec8dfe032631c1393856469...e4b2e0fdf6edc20efdbeebaadf5a53640f90d4e0
[7.266.0]: https://github.com/ryanmusante/ry-verify/compare/9b447ba7e0472516dda8bfd0f6c6b4db51c7761b...39d60ea89e8ceb48cec8dfe032631c1393856469
[7.265.0]: https://github.com/ryanmusante/ry-verify/compare/4f799ca9be360e20b1aaf4654c94815bae7d5b7f...9b447ba7e0472516dda8bfd0f6c6b4db51c7761b
[7.264.0]: https://github.com/ryanmusante/ry-verify/compare/c7d94f7eb51fee67df53e36e92ff6909643b10cd...4f799ca9be360e20b1aaf4654c94815bae7d5b7f
[7.260.0]: https://github.com/ryanmusante/ry-verify/compare/619aa4ac0e71e2afa66ecf848a2bf1cbd2806985...5ec983a97c7b3e18c6008ca20a56106b318a600a
[7.258.0]: https://github.com/ryanmusante/ry-verify/compare/6b87697b52dfe2a2668c9743e48db176165cc11f...619aa4ac0e71e2afa66ecf848a2bf1cbd2806985
[7.257.1]: https://github.com/ryanmusante/ry-verify/compare/6e42c67923fc27ce4432343fdf105b9d8b8a756f...6b87697b52dfe2a2668c9743e48db176165cc11f
[7.257.0]: https://github.com/ryanmusante/ry-verify/compare/08d7141d74143f8d828713c9ea724c318e65949f...6e42c67923fc27ce4432343fdf105b9d8b8a756f
[7.256.0]: https://github.com/ryanmusante/ry-verify/compare/e75c7f7c3f7f5f52658ff7f136ff99c7e2a11a0f...08d7141d74143f8d828713c9ea724c318e65949f
[7.255.0]: https://github.com/ryanmusante/ry-verify/compare/571e65c0076fcc3c868dac5753224e8a4db1d19c...e75c7f7c3f7f5f52658ff7f136ff99c7e2a11a0f
[7.254.0]: https://github.com/ryanmusante/ry-verify/compare/dbf9eb67840ab4f099d7e8ae0697456439848d00...571e65c0076fcc3c868dac5753224e8a4db1d19c
[7.252.0]: https://github.com/ryanmusante/ry-verify/compare/66369fbd3ca4895d5048270784a4dc41a40ef86a...dbf9eb67840ab4f099d7e8ae0697456439848d00
[7.251.0]: https://github.com/ryanmusante/ry-verify/compare/1567da39b7ffa9f9ac07e5f7137699aab62b20a0...66369fbd3ca4895d5048270784a4dc41a40ef86a
[7.250.0]: https://github.com/ryanmusante/ry-verify/compare/8c326d63020b67e311a0a63aae61f4e1907afb7b...1567da39b7ffa9f9ac07e5f7137699aab62b20a0
[7.249.0]: https://github.com/ryanmusante/ry-verify/compare/4f1f1695802f8b77fe268895d05dac31a1b5cc49...8c326d63020b67e311a0a63aae61f4e1907afb7b
[7.248.0]: https://github.com/ryanmusante/ry-verify/compare/e5f8a9954feff4b8054663934c181f9d83e22e20...4f1f1695802f8b77fe268895d05dac31a1b5cc49
[7.247.0]: https://github.com/ryanmusante/ry-verify/compare/3bc66934fe31ccf7acbb1269990a5263111d3223...e5f8a9954feff4b8054663934c181f9d83e22e20
[7.245.0]: https://github.com/ryanmusante/ry-verify/compare/574b049281429b71ba8a0ef7b1769a8f7b074706...3bc66934fe31ccf7acbb1269990a5263111d3223
[7.243.0]: https://github.com/ryanmusante/ry-verify/compare/574b049281429b71ba8a0ef7b1769a8f7b074706...3bc66934fe31ccf7acbb1269990a5263111d3223
[7.242.0]: https://github.com/ryanmusante/ry-verify/compare/0546fd5f434cbf73ef127196b926d4b7658797d7...574b049281429b71ba8a0ef7b1769a8f7b074706
[7.241.0]: https://github.com/ryanmusante/ry-verify/compare/bc8a408681bd7c9b2326061df05f5a79707fc087...0546fd5f434cbf73ef127196b926d4b7658797d7
[7.240.0]: https://github.com/ryanmusante/ry-verify/compare/952380268613e10e89be71d56b9178649f821365...bc8a408681bd7c9b2326061df05f5a79707fc087
[7.235.0]: https://github.com/ryanmusante/ry-verify/compare/952380268613e10e89be71d56b9178649f821365...bc8a408681bd7c9b2326061df05f5a79707fc087
[7.234.0]: https://github.com/ryanmusante/ry-verify/compare/c0fca02c6a352ecdd728aff4e41a712e9c4cd8b8...952380268613e10e89be71d56b9178649f821365
[7.233.0]: https://github.com/ryanmusante/ry-verify/compare/6a07dfea910c26d54b58d0ed058b09aed32e044a...c0fca02c6a352ecdd728aff4e41a712e9c4cd8b8
[7.232.0]: https://github.com/ryanmusante/ry-verify/compare/6a07dfea910c26d54b58d0ed058b09aed32e044a...c0fca02c6a352ecdd728aff4e41a712e9c4cd8b8
[7.231.0]: https://github.com/ryanmusante/ry-verify/compare/0978a45f6e2c4381bbc96c2fe97d10224e7b792b...6a07dfea910c26d54b58d0ed058b09aed32e044a
[7.230.0]: https://github.com/ryanmusante/ry-verify/compare/385679528453246be19a2bbb4a1f111b68bd2cf9...0978a45f6e2c4381bbc96c2fe97d10224e7b792b
[7.229.0]: https://github.com/ryanmusante/ry-verify/compare/2c119c2db1a0bb9ccb2cdbbb1d0f79ab1a10b901...385679528453246be19a2bbb4a1f111b68bd2cf9
[7.224.0]: https://github.com/ryanmusante/ry-verify/compare/f8b7a85e929f85d1b501257c3a1296b074e03471...887415c89417b49225af87cdf7f025a5bcbe24d9
[7.223.0]: https://github.com/ryanmusante/ry-verify/compare/9d66d77454a8d52c4782703c6705ffc003d40bde...f8b7a85e929f85d1b501257c3a1296b074e03471
[7.220.0]: https://github.com/ryanmusante/ry-verify/compare/0feab1e9f7f533f890f8612bd806f6e0344a2d5c...9d66d77454a8d52c4782703c6705ffc003d40bde
[7.219.0]: https://github.com/ryanmusante/ry-verify/compare/15e0b0cdc16fff9a51262fa678a9d4671fe20e46...0feab1e9f7f533f890f8612bd806f6e0344a2d5c
[7.218.0]: https://github.com/ryanmusante/ry-verify/compare/47c6da7fa66d424f034967d044074d9f68c28f50...15e0b0cdc16fff9a51262fa678a9d4671fe20e46
[7.217.0]: https://github.com/ryanmusante/ry-verify/compare/629d19edb2e5a5886b9ecccc9ea94d85d67defe2...47c6da7fa66d424f034967d044074d9f68c28f50
[7.215.0]: https://github.com/ryanmusante/ry-verify/compare/93e381f14880d864efb1064a7a10f3a4ce669929...219bdd03a6ffdca88c88fc57a7933c11f8df0f49
[7.214.0]: https://github.com/ryanmusante/ry-verify/compare/219f6181b42ffae49fb2b51ab0f69decbf32681a...93e381f14880d864efb1064a7a10f3a4ce669929
[7.212.1]: https://github.com/ryanmusante/ry-verify/compare/44f3cb918b9f0e8d3472815e59855c9959dbc0a4...219f6181b42ffae49fb2b51ab0f69decbf32681a
[7.210.0]: https://github.com/ryanmusante/ry-verify/compare/d9befd1bf657b12d9cb8b18c358ac1fb796aae20...f1ca29ba78be2d3dc9feff0a953e8282fe37f330
[7.209.0]: https://github.com/ryanmusante/ry-verify/compare/97df50b9572247d24396c7f51434b10131ee7a65...d9befd1bf657b12d9cb8b18c358ac1fb796aae20
[7.207.0]: https://github.com/ryanmusante/ry-verify/compare/0d13e46ba3d475498b050dddd1e6efc9a8ce8182...2bc16cf87f6d99db2818357e4641fc011cfe928f
[7.206.0]: https://github.com/ryanmusante/ry-verify/compare/79de620d5c61cc6f4a6c1c017816293edac87b57...0d13e46ba3d475498b050dddd1e6efc9a8ce8182
[7.205.0]: https://github.com/ryanmusante/ry-verify/compare/a489d056770cdbecf6d78c6b2feb716292a2df97...79de620d5c61cc6f4a6c1c017816293edac87b57
[7.204.0]: https://github.com/ryanmusante/ry-verify/compare/a73911fd69f23c52b06820cdefbc1d6fe1648638...a489d056770cdbecf6d78c6b2feb716292a2df97
[7.203.0]: https://github.com/ryanmusante/ry-verify/compare/20f4decc4ceea76d312fff85ea182e89d4e7f1ef...a73911fd69f23c52b06820cdefbc1d6fe1648638
[7.202.0]: https://github.com/ryanmusante/ry-verify/compare/0c71c29e6416e0e78e33fccd5267b659e00eabaa...20f4decc4ceea76d312fff85ea182e89d4e7f1ef
[7.200.1]: https://github.com/ryanmusante/ry-verify/compare/26fd8539891ed2bfe6936fedb8b04731df9ddce5...5269af2b6ae980c2f6edab085c9eb654169132bc
[7.200.0]: https://github.com/ryanmusante/ry-verify/compare/8917141769bd2491a0c867865046901143a03558...26fd8539891ed2bfe6936fedb8b04731df9ddce5
[7.199.0]: https://github.com/ryanmusante/ry-verify/compare/e0ef40d797a16fe0739ec4eba59f20ba3f375729...8917141769bd2491a0c867865046901143a03558
[7.197.1]: https://github.com/ryanmusante/ry-verify/compare/bf804582fb8e67aa662e187b999633188e441ae1...1cede3d14f08538be6aae6b785eb9a84aad3bb09
[7.196.0]: https://github.com/ryanmusante/ry-verify/compare/fce994003f468b26571262ae5521646f17df2037...c0f4c5bc0845da8f07382162105b98fe1ef112d1
[7.195.2]: https://github.com/ryanmusante/ry-verify/compare/6fd2d58714d3bf97cb05a340951792a81bac36d4...fce994003f468b26571262ae5521646f17df2037
[7.195.1]: https://github.com/ryanmusante/ry-verify/compare/65063d29bf6f8f2a54bacb0662c5d7bc1ee83f8d...6fd2d58714d3bf97cb05a340951792a81bac36d4
[7.195.0]: https://github.com/ryanmusante/ry-verify/compare/d2052e60ccb8ac88b5830c6927c2ee83094a3080...65063d29bf6f8f2a54bacb0662c5d7bc1ee83f8d
[7.190.0]: https://github.com/ryanmusante/ry-verify/tree/90caa587a3b7d4a40b820d6fbfb97d46450bf3b8
[7.187.0]: https://github.com/ryanmusante/ry-install/compare/a9d48f86c45165773f9f5149241c1fa24ee785a4...6ee7d1473fa4b2aede6ecfff0d881d1e18661348
[7.185.1]: https://github.com/ryanmusante/ry-install/compare/d08997736359f90faae04be9f81de378811b31b7...4c8d2df5e4abd3dd6a4478906177fb7ccadae184
[7.181.0]: https://github.com/ryanmusante/ry-install/compare/f78c72795647de4905a20402259b0c572465fb2d...60978174a0aec43747d97e33bb1827192998906e
[7.180.0]: https://github.com/ryanmusante/ry-install/compare/a5d4397f111f464af167820aa4998dc32075cb96...f78c72795647de4905a20402259b0c572465fb2d
[7.177.0]: https://github.com/ryanmusante/ry-install/compare/7a678f51c7e46f34c6130a80fdce3722dfda197e...32530928c61cae0dd0b1c6440b07f5690d663450
[7.176.0]: https://github.com/ryanmusante/ry-install/compare/7a678f51c7e46f34c6130a80fdce3722dfda197e...32530928c61cae0dd0b1c6440b07f5690d663450
[7.174.0]: https://github.com/ryanmusante/ry-install/compare/238f62b6cc454230b5ddd771ba11d35f76fb4964...60c69755731d5bd98c62540d7e4b004750c77656
[7.173.0]: https://github.com/ryanmusante/ry-install/compare/238f62b6cc454230b5ddd771ba11d35f76fb4964...60c69755731d5bd98c62540d7e4b004750c77656
[7.171.0]: https://github.com/ryanmusante/ry-install/compare/02d653c07ac91c3144a38f583373048ba746b42e...238f62b6cc454230b5ddd771ba11d35f76fb4964
[7.165.0]: https://github.com/ryanmusante/ry-install/compare/1e956c37cc51fc033fc7077ae222ab3a27586eff...c4e8d3d4828265a3dc44a5bb8ee61ecfc65f4f9c
[7.164.0]: https://github.com/ryanmusante/ry-install/compare/087e48e8cd9339f2677150748e83a90f2c79c6ba...1e956c37cc51fc033fc7077ae222ab3a27586eff
[7.163.0]: https://github.com/ryanmusante/ry-install/compare/c2cc4a532c8515c06178f3c5ec7563fc46fe3ec5...087e48e8cd9339f2677150748e83a90f2c79c6ba
[7.162.0]: https://github.com/ryanmusante/ry-install/compare/976924bd776485cc206c61d0a40b5ec29f8ff6de...6e5ca722f3f15d03baa3beaf037370e4c8692bfe
[7.160.0]: https://github.com/ryanmusante/ry-install/compare/37dd7cba4d0ba2445bd04570b4842f3a2823d55c...baae70db5e41e30436255c8ac0465ce33f7f99c5
[7.159.0]: https://github.com/ryanmusante/ry-install/compare/70493934aaddadf9f618333b27183ed6004ac5dd...37dd7cba4d0ba2445bd04570b4842f3a2823d55c
[7.158.0]: https://github.com/ryanmusante/ry-install/compare/5cc77c0cabe95e2d03bc9d4cbf59c16ac4e1f14f...70493934aaddadf9f618333b27183ed6004ac5dd
[7.157.0]: https://github.com/ryanmusante/ry-install/compare/5cc77c0cabe95e2d03bc9d4cbf59c16ac4e1f14f...70493934aaddadf9f618333b27183ed6004ac5dd
[7.154.0]: https://github.com/ryanmusante/ry-install/compare/dd2be37a14c937172284fc364431f262b0c4c410...fc8c7957eb534acb4097b303f850b3259028703d
[7.148.0]: https://github.com/ryanmusante/ry-install/compare/5c43d7b7699bf5f7742a2b156b24923e5dd09873...e03eef5f3abc3d0e02d1bbda0183b9bb887048f6
[7.140.0]: https://github.com/ryanmusante/ry-install/compare/f5575fb25ab897bedda50bfdf7e8162ee147be82...7d08b80fe5b60a684a510f7e436a5717edf161e9
[7.139.0]: https://github.com/ryanmusante/ry-install/compare/d26537f67f63697d621fd86eeb29137a89b9ff71...f5575fb25ab897bedda50bfdf7e8162ee147be82
[7.137.0]: https://github.com/ryanmusante/ry-install/compare/45eba7f358e84e75d1b4ef3a9c2c17fb70f3dd65...cbe5e397b3c0612d2f40311e60c67dd23c7d0204
[7.135.0]: https://github.com/ryanmusante/ry-install/compare/53a6919e9a5936f8681ee5f86f273f1f58b4c238...acdc05b7bb56ecbde0e2d2caa2f2718c9e0a50d6
[7.128.0]: https://github.com/ryanmusante/ry-install/compare/e0003d4da2aa1e5d72c1b87bf754d22643cd540b...21fcfdc5b0ef3fcbcde33ff947c950064ee74b3f
[7.125.0]: https://github.com/ryanmusante/ry-install/compare/191496eca12f8bf9ab6e16e24db5cd2747005e02...d3e7302c6efa8cd49de2d7e10e5f819abd81edb8
[7.123.0]: https://github.com/ryanmusante/ry-install/compare/a23772cf3f2813528a996a9a8e72b820bbd77a71...191496eca12f8bf9ab6e16e24db5cd2747005e02
[7.118.0]: https://github.com/ryanmusante/ry-install/compare/f63af551f4e4e9e26e294a73a0350c520d5d5d4e...83d9e18eb8e5cdea18d7cc6c136a916af14009de
[7.99.1]: https://github.com/ryanmusante/ry-install/tree/6658f0f484753b6d701c3f51ff809ae366c35377
