# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versioning is MAJOR.MINOR.PATCH. The history before 7.308.0 is condensed, so
not every release before it has an entry. A release that was not published by
itself has the date and the link of the next one. Until 7.189.0 this script
was part of the ry-install repository, and those releases link there.

## Unreleased

### Added

- Link the [verification and drift guide](README.pdf) from the README.
- Add a decision diagram for silent probe results and a table comparing
  the checks performed by each mode.

### Changed

- Clarify the sudo cache requirement, unsupported root layouts, the first
  reboot after installation and the effect of an incomplete probe.
- Document write boundaries, kernel token precedence, wireless regulatory
  settings and the ownership checks required before removing stray files.

## [7.312.0] - 2026-12-22

### Changed

- logging: STRAY_SWEEP_OWNER_UNREAD gives the cause its WARN names as reason=;
  it said only that the owners went unread
- readme: Usage names two more states in which fish itself writes to stderr
  under the silent --check: a start directory it cannot open, and one that is
  gone
- readme: Exit Codes names every coreutils program whose absence exits 3, and
  says that a run under nohup outlives its terminal while sudo's cached
  credential does not; it named only the programs probed one by one
- readme: Checks says that --check takes no owed live-apply for drift, a
  ruleset reload as well as a restart, unless it leaves an expected unit down
  or no ruleset live; it named restarts alone
- readme: the Boot configuration, System configuration, Packages, Syntax
  validation, Checksum verification, Kernel cmdline, Wi-Fi state, Environment
  state, and File permissions rows, the user-bus note, and the Read-only note
  follow the other changes of this release
- changelog: follows Keep a Changelog 1.1.0: each release has a dated section
  of its own, with its changes grouped by type and a link to its diff; the
  releases before 7.308.0 shared undated blocks

### Fixed

- configuration: under BLACKLIST_AMDXDNA=true, expect the corrected
  60-ry-modules.conf comment ry-install 7.312.0 deploys, which says the XDNA
  NPU needs the IOMMU, not that it probes -ENODEV (ret -19) without it; a copy
  from an earlier ry-install reads MISMATCH until it is re-deployed
- guard: under fish 3.0 to 3.5 a run prints one line that names the fish
  version and exits 3, and --check exits 3 without a word, as the version
  check comes before the first builtin option older fish lacks; under 3.0 to
  3.3 both printed 17 or more lines of fish errors first, and 3.0 blamed a
  missing id(1)
- guard: a function or alias of the user's that is named like a builtin, from
  config.fish or ~/.config/fish/functions, no longer runs in place of it; an
  exit function that detaches tmux made --check return 0 on drift and on a
  wrong CPU, and -h and -v go on into the whole --verify, and a path function
  that prints PATH filled the stderr of --check with fish errors
- signals: a Ctrl-C typed while a sudo probe runs ends the run, and what is
  typed during a run stays for the shell, as sudo no longer gets the terminal
  as its stdin; there its use_pty default handed each key to the command it
  ran, so the Ctrl-C was lost, or only killed the probe, whose row then read
  FAIL or sudo cache lapsed
- signals: a run started with SIGHUP ignored, as under nohup, goes on after
  its terminal closes, and so does the pacman read in progress; the run's
  handler undid nohup, so it ended with 129 in the middle of a group
- signals: a signal that lands as the JSONL footer is written waits for it,
  and a Ctrl-C no longer kills the tee(1) that writes it under --check, so the
  log ends in its footer; the log ended in the record before it, as after a
  SIGKILL
- preflight: the run moves from the directory it was started in to /; from one
  its user cannot return to, such as root's /root through sudo -u, it exited 3
  with find(1) lacks -maxdepth/-printf, though GNU find has both, and --check
  gave no reason, and from one root may not enter, such as the user's own
  sshfs or gocryptfs mount, --verify FAILed the boot entries as a read error
  and skipped the stray sweep, as root's find fails when it cannot return
  there
- preflight: a missing coreutils program that a run uses unprobed, such as mv,
  seq, or basename, exits 3 with one line that names it, and under --check
  without a word; fish printed its own unknown-command errors, under --check
  too, and without mv the run went on, unable to rename its log
- preflight: a run whose new log directories another run's early exit removes
  makes them again, up to 5 times; it exited 3 with Log tree directory mode is
  (expected 700), Cannot create log directory, or Log tree parent is not
  yours, or left an empty date directory
- preflight: under fish 3 a HOME that holds a UTF-8-shaped byte sequence past
  U+10FFFF gives way to the passwd home, and a passwd home that holds one
  exits 3, as under fish 4; the run used it and printed its raw bytes
- preflight: an ENV_VARS value with a byte that is not UTF-8, such as an
  accented letter saved as ISO-8859-1, or with a Unicode noncharacter, such as
  U+FFFE, exits 3, as does a private-use character fish cannot tell from such
  a byte; --check exited 0 on it, though systemd 262's environment.d generator
  aborts on such a file and sets none of its variables
- preflight: the sudo gate passes once sudo -n runs a command, so a user with
  a NOPASSWD rule beside the installer's %wheel password rule gets no prompt
  and may run --verify without a TTY; it asked sudo -v first, which wants a
  password unless every sudoers entry of the user is NOPASSWD, so that user
  was prompted, or exited 3 without a TTY
- check: systemd-resolved.service failed or stopped, and a live kernel option
  that an unmanaged value of its key follows, are drift, as --verify FAILs
  them; --check exited 0
- check: under a HOME below /boot, a user file whose mode is not 0600 counts
  as drift, as --verify FAILs it; the exemption for the vfat ESP took in every
  path below /boot, so --check exited 0
- verify: every row shows a control character or an invalid byte in a name or
  value as ?, only a tab stays; a boot entry's name and paths, the
  mkinitcpio.conf arrays, a preset's _config, a hook name, an fstab line, and
  the iw-regdomain country reached the terminal raw. Under fish 3.6 to 4.1 in
  a multibyte locale that is not UTF-8 only an ASCII control character is
  replaced
- verify: without systemctl, or without pacman while a stray file lies beside
  a managed one, only the WARN rows print, and the stray sweep WARNs Package
  ownership unread (pacman not found); fish printed an Unknown command trace
  for each such call, about 1,000 lines without systemctl, and no row said the
  ownership went unread
- verify: a sudo cache that lapses inside the ESP layout, managed file,
  mkinitcpio preset and hook, recovery-copy, stray, NetworkManager connection,
  or fstab check is named there; the refused call was taken for its answer, so
  presets and .ry.orig copies lost their rows, a kept original printed as
  Stray:, a hook only root can see read NOT FOUND, and an XBOOTLDR layout with
  no ESP read OK
- verify: the static rows take a NUL byte as the file's own reader does, and a
  comment runs on past a byte that is not UTF-8: bash and sdboot-manage drop
  the NUL, systemd ends the line there but ignores an environment file that
  holds one, and for the others it ends the value or the file; LINUX_OPTIONS=
  read line missing with either byte, and other keys read MISSING though set,
  or present though their reader never gets there
- verify: the ESP that the findmnt fallback finds is named by its resolved
  path, as bootctl prints it, so a /boot symlink to it reads OK; it FAILed as
  a bad ESP layout, and the kernel and initrd as paths that leave $BOOT
- verify: an sdboot-manage.conf bash cannot parse FAILs once with bash's own
  error and skips the section's other rows, and in one it can parse a key
  between two unclosed quotes reads MISSING, and a value before a semicolon
  present; the file was read line by line, so keys read present that
  sdboot-manage never gets
- verify: a mkinitcpio.conf bash cannot parse, such as one with an unclosed
  quote in HOOKS, FAILs once per section with bash's own error and skips that
  section's other mkinitcpio rows; they read present, while mkinitcpio refuses
  the whole file and builds no image
- verify: the mkinitcpio.conf arrays read as mkinitcpio gets them from bash: a
  list quoted inside its parentheses, a quote closed on a later line,
  MODULES=+(amdgpu) as the only MODULES line, and a += line with a CR LF end,
  a word behind its closing parenthesis, or no parentheses FAIL; they read
  present, though mkinitcpio finds no such hook or module. A hook bash
  expands, as from $(...), WARNs as unchecked, and a redirection behind an
  array passes; both FAILed
- verify: the FAIL for an empty HOOKS says mkinitcpio builds no image; it said
  the initramfs would carry no hooks
- verify: a mkinitcpio preset line is read word by word, as bash reads it, so
  a _config value ends where bash ends it, as before a semicolon, and each
  further assignment on the line counts; the rest of the line became part of
  the name, so /etc/mkinitcpio.conf WARNed as another config
- verify: a boot entry that systemd-boot drops, for no linux, uki, uki-url, or
  efi line, as in a file a power cut left empty, or for more than one of them,
  FAILs by name; it was counted as found and got no row, or two OK rows, so
  --verify could pass
- verify: a boot entry is read as systemd-boot reads it, up to its first NUL,
  whatever bytes it holds, and without the quotes around a value, single ones
  from systemd 260 on; an entry with a NUL got no kernel and initrd row, so a
  missing initramfs went unreported, and a quoted value FAILed as a missing
  parameter or missing images
- verify: a managed kernel option that an unmanaged value of its key follows,
  as from an sdboot-manage.conf.d drop-in, FAILs in the boot entry and
  /proc/cmdline rows, which name that value, and so does a live rw before ro;
  they read present and active, though the last value counts
- verify: a linux entry whose last root=UUID= is not the mounted root's FAILs
  by name, and the WARN for a root UUID findmnt cannot resolve says that this
  goes unchecked too; only /etc/kernel/cmdline was compared, so --verify
  passed an entry whose next boot stops in the initramfs
- verify: an installed kernel that no linux entry starts FAILs by name, but
  for linux-cachyos-eac and a kernel whose mkinitcpio preset builds a UKI,
  which need none; a kernel lost to an upgrade cut short got no row once
  sdboot-manage gen had dropped its entry
- verify: the hint for missing or broken boot entries first brings back a lost
  loader/entries directory with sudo mkdir -p and a lost loader.conf with
  ry-install --install-file /boot/loader/loader.conf, and with no ESP found,
  or on an ESP layout ry-install refuses, names the ESP mount alone; it was
  sudo sdboot-manage gen, which refuses to run without that directory or file,
  and clears no row on such a layout
- verify: in a multibyte locale that is not UTF-8, such as ja_JP.EUC-JP, the
  pacman and sdboot-manage gen commands printed to be typed carry
  LC_ALL=C.UTF-8; typed there without it, they deleted the boot entries and
  wrote none, as the grep -P in sdboot-manage, which pacman's kernel hooks
  run, refuses such a locale
- verify: the hint for a lost kernel image is the command ry-install's DO NOT
  REBOOT steps name, which first removes what a pacman that died unpacking the
  package left behind, or waits for a package manager still at work, and sudo
  pacman -U with the package file for a kernel no repository has; it was sudo
  pacman -Syu with the package alone, which pacman refuses in each of these
  states
- verify: mkinitcpio -P is hinted for a lost initrd only where a preset builds
  it; a microcode image gets its package or its place in INITRD_ENTRIES, a
  leftover fallback entry sudo sdboot-manage gen, which drops it, and a kernel
  whose own initramfs no preset builds its package, once that preset is
  removed. It was hinted for every missing initrd
- verify: with an initramfs lost that a preset builds, every hint that has the
  boot entries rebuilt runs mkinitcpio -P before sdboot-manage gen; named
  alone, as for an entry without one of the kernel parameters or a removed
  kernel's, gen deleted the entry of the kernel without an initramfs and wrote
  none, so with one kernel no entry was left to boot
- verify: the lost-initramfs hint runs mkinitcpio -P through env -C /; typed
  in a directory root may not enter, such as the user's own sshfs or gocryptfs
  mount, mkinitcpio built no image and exited 1
- verify: the boot entry of a kernel just removed reads as stale, with the
  sudo sdboot-manage gen hint, also while kernel-modules-hook keeps its module
  tree until the reboot; the hint was to reinstall its package
- verify: the hint for the boot entry of linux-cachyos-eac, the kernel for
  Easy Anti-Cheat, is to make it again with sudo eac-setup, as CachyOS's guide
  does, and with that kernel installed every other hint that has the entries
  rebuilt names it too; it was sudo sdboot-manage gen, which deletes that
  entry and writes none
- verify: an unclosed quote in environment.d or cpupower-service.conf runs on
  over the lines after it, so the keys it swallows read MISSING; only the key
  with the quote did, while systemd sets none of them
- verify: the rows of a udev rule udev ignores, as for ACTION= in place of
  ACTION== or a misspelled key, read MISSING, and an INFO row gives udevadm
  verify's message, on systemd 254 and later; they read present
- verify: an nftables.conf that nft refuses to load on an empty ruleset, as at
  boot, FAILs with nft's own error, and WARNs unverified when nft gives no
  verdict: no answer within 5 s, a lapsed sudo cache, or a running kernel
  whose modules an upgrade removed; its rows read present, and nothing said
  that the next boot would load no ruleset
- verify: a FIFO at /etc/pacman.conf, or at a file it includes, no longer
  hangs --verify; each pacman and pacman-conf read gives up after 30 s, one
  stall fails the later ones at once, and the package and stray-owner rows
  WARN with that reason
- verify: a missing vulkan-radeon or lib32-vulkan-radeon hints a re-run of
  ry-install, which also replaces a build that conflicts with it; it hinted
  sudo pacman -Syu with the package, which pacman refuses on a mesa-git host
- verify: a ~/ry-install/backups directory another user owns, or another
  user's link there, WARNs with the owner, and no copy in it counts; its row
  read OK, though ry-install refuses that directory
- verify: the row for missing recovery copies names ~/ry-install/backups and,
  as one more reason, a release before 7.174.0, which kept the copies beside
  the files; on a host last deployed by one, none of its three reasons held
- verify: a .ry.orig beside a managed file is called the first copy kept,
  which can be ry-install's own content, and the .ry.absent row points to
  Uninstall step 3 in ry-install's README; the first was called the original,
  and the second said the uninstall removes the file, though step 5 stops
  without loader.conf or mkinitcpio.conf
- verify: under EPP_PREFERENCE=default the EPP row passes on one value across
  every policy and prints it, as the kernel reads back the level it chose,
  never default; it FAILed every policy of a correct install
- verify: the module-parameter rows take the enabled and disabled spellings a
  bool parameter accepts since kernel 6.16, compare a bool amdgpu parameter,
  such as amdgpu.no_system_mem_limit=1, with the Y or N it reads back, and
  expect 1 for processor.max_cstate=0, which the kernel raises to 1; each
  FAILed on a correct install
- verify: the amdgpu.* and sysctl rows read a value only root can read as root
  and compare it, as the other module rows do; amdgpu.gttsize and
  vm.mmap_rnd_bits WARNed unreadable on every run
- verify: the nftables.service rows and the IPv4 ping WARN name a command that
  loads the ruleset, with unmask for a mask, enable for a unit that is not
  enabled, running or not, and systemctl status first for a failed one; they
  named sudo systemctl restart, which systemd refuses for a masked unit, as
  the resolved live WARN did, and which leaves a disabled one disabled, or
  enable --now, which leaves an active one as it is
- verify: the row of a unit that is not running names a disabled or masked
  state too, and that of an active one says of a --runtime mask that it lasts
  until the next boot, and names sudo systemctl unmask --runtime; the first
  read inactive alone, and the second that the unit will not persist across
  boots, though that boot clears the mask and starts an enabled unit
- verify: an inet filter table made dormant, which filters nothing, FAILs the
  nftables.service row, and is drift under --check; both read it as a live
  default-deny ruleset, as the probe listed only the input chain, which does
  not show the flag
- verify: the live IPv4 ping check leaves out quoted text; a rule that drops
  ping read OK when its comment or log prefix held the word accept
- verify: the effective wifi.backend row judges every device section of
  NetworkManager --print-config in the order NetworkManager looks the key up,
  so another value in a named one, such as [device-iwd], FAILs, or WARNs where
  its match-device limits it, and so does an empty value, with which
  NetworkManager drives no Wi-Fi device; it read the first line alone, so iwd
  from a named section read OK wpa_supplicant
- verify: NetworkManager --print-config gives up after 5 s, and the effective
  wifi.backend row FAILs; a FIFO only root can see among its files hung the
  run for good
- verify: a file in NetworkManager's conf.d directories that is not a regular
  one no longer FAILs the effective wifi.backend row when one of the same name
  in /etc, or in /run, shadows it, as NetworkManager never opens it; the
  backend itself went unchecked
- verify: an nmcli device listing that fails or gives no answer WARNs device
  and P2P unverified, and the P2P device's state comes from that listing; when
  NetworkManager stopped or hung after the radio query, the Wi-Fi device row
  was missing and the P2P row read not listed by NetworkManager
- verify: the user-units rows take plasma-powerdevil.service's state from one
  systemctl --user show, and a systemctl --user --failed that gives no list
  WARNs other failed units unverified; when the user manager stopped answering
  after the first query, a failed powerdevil read OK not failed, and other
  failed units got no row
- verify: with XDG_RUNTIME_DIR unset or another user's, as after su - user,
  the user-unit, ENV_VARS, and Bluetooth-role checks find the user's bus in
  /run/user/UID; each WARNed no active user bus, and advised a login or a
  lingering session that was there already
- verify: a SYSCTL_VALUES entry is compared as the kernel prints it: hex and
  octal in decimal, a port or CPU list sorted with its runs joined, a hex CPU
  mask or Fast Open key with its leading zeros, a set of names, such as
  net.ipv4.tcp_allowed_congestion_control, in the kernel's order, and a
  vector, such as kernel.printk, by the numbers given; each FAILed though it
  was applied, as did an integer module parameter given in hex or octal
- verify: a SYSCTL_VALUES key that reads back empty, as a reserved port list
  does after a refused write, FAILs; it WARNed unreadable
- verify: both fstab checks say that no complete ext4 entry, one with type
  ext4 and an options field, is in /etc/fstab; a mounted ext4 file system
  listed there with type auto or without options read absent from it
- verify: the regulatory-domain row judges a self-managed card, as the MT7925
  is from kernel 7.3 on, by its own country in iw reg get, names card and
  country in the WARN, and hints a reboot where iw reg set has already run;
  any country line that matched passed, so a card on 00, channels 1 to 11
  only, read active under a matching global domain
- verify: the Bluetooth roles check WARNs on PulseAudio's hands-free profiles,
  handsfree_head_unit and handsfree_audio_gateway, too, and for a card
  PulseAudio runs says that bluez5.roles is a WirePlumber setting; a headset
  on hands-free read no HFP/HSP profile offered, and one on headset_head_unit
  named a WirePlumber restart, which does nothing there
- verify: a symlink to a keyfile in system-connections counts as a connection
  file, and its target's mode and owner are checked, as NetworkManager reads
  them; it was skipped, so a link alone read no connection files, and one to a
  file every user can read passed
- verify: a NetworkManager keyfile of root's that gives group and others no
  access passes whatever its owner bits and its group, as NetworkManager takes
  it; one at 0400, or at 0600 with a group other than root, FAILed
- verify: the mode row of a user file names the owner and group a correct file
  has, the user's own group or that of a setgid parent directory; a file sudo
  had left to root read expected: 600 user:root
- logging: the log directory, the log name, and every JSONL ts keep Gregorian
  dates in every locale; under th_TH, fa_IR, or am_ET, date(1) from coreutils
  9.8 and later printed that country's calendar, such as logs/2569-12-22 or a
  ts of 1405-10-01
- logging: a JSONL record a full disk cuts short is dropped, so every line is
  one JSON object; the cut line stayed, and the footer landed on it once there
  was room again, so no reader saw the exit code
- logging: under fish 3.6 to 4.1 in a multibyte locale that is not UTF-8, such
  as ja_JP.EUC-JP or zh_CN.GB18030, every JSONL line is UTF-8, as under fish
  4.2 and later; a line with a dash or an arrow, for example, was not, so no
  JSON parser read it
- logging: without install(1) the JSONL log is still 0600, and fish prints no
  Unknown command trace, not even under --check; fish took the missing command
  for no failure, so the touch fallback was skipped and the log was 0644
- consistency: the CPUPOWER_GOVERNOR comment puts the CPPC floor under
  powersave at the lowest nonlinear level, where amd-pstate sets it from
  kernel 6.13 on, and the control-character check's comment says a ry-verify
  row label would show one as ?; they put the floor at the minimum and said a
  label prints it raw
- readme: Requirements says --verify prompts when sudo needs a password and
  none is cached; it said whenever no credential is cached
- readme: Embedded Values says that adding or dropping a managed file also
  takes _RY_MANAGED_FILE_COUNT in both scripts, which is checked first, a new
  file's generator, and the removal of a dropped file's checks; it named only
  the array's pin, with which the run still exited 3
- readme: the BIOS section calls the 85 W limits the profile's own choice and
  says gtr9pro-bios-reference, which lists each setting's options and codes,
  advises Auto for all of them but TjMax; it called that reference the
  per-setting walkthrough
- changelog: the 7.311.0 fish_read_limit bullet says the guard prints no fish
  error on a file run; it said a file run prints none, though fish's own
  startup files can print one under such a limit
- changelog: GitHub shows the 7.310.0 bullet on a mkinitcpio.conf line ending
  in a backslash as written; its second backslash ended a line, which GitHub
  takes for a line break, and was dropped
- changelog: the history calls only VERIFY_ESP_LAYOUT_FAIL a new key of
  7.260.0; it named VERIFY_STATIC_READ_FAIL as one too, which 7.190.0 already
  logged
- changelog: the history says that 7.252.0 checks only the .ry.bak names of
  the boot files and fstab, and that an empty copy there still FAILs; it said
  that an empty one WARNed from then on
- changelog: the history says that 7.234.0 refuses a symlinked file under
  /boot; it said that a /boot symlink is refused, though one to the ESP is
  accepted
- changelog: the history dates the governor's return to performance to
  7.209.0, and the refusal of -hV and the daemon-reload hint for unset
  ENV_VARS to 7.210.0; it dated all three to 7.211.0
- changelog: the history dates the exact integer compare of module parameters
  to 7.196.0, the read-back of every token to 7.197.1, and the wider check for
  parser rejections to 7.223.0; it dated them to 7.197.0, 7.198.0, and 7.224.0
- changelog: the history files the SHA-256 checksum of the installed against
  the generated bytes under 7.99.1; it dated it to 7.100.0 - 7.107.3
- changelog: the history dates governor and EPP performance and GPU DPM level
  high to 7.128.0; it dated them to 7.130.0 - 7.131.1

### Security

- preflight: a logs or dated log directory in ~/ry-install that another user
  owns, or another user's link there, exits 3, silent under --check, as
  ~/ry-install itself does, and the refusal reads Log tree is not yours for
  each of the three; chmod 700 and the log followed such a link, and the
  refusal read Log tree parent is not yours

## [7.311.0] - 2026-12-16

### Added

- logging: new STRAY_SWEEP_OWNER_UNREAD key

### Changed

- configuration: expect the corrected nftables.conf ICMPv6 comment ry-install
  7.311.0 deploys, which names inbound ping and calls the accepted types a
  desktop host's subset of RFC 4890 4.4.1, not its host minimum; a copy from
  an earlier ry-install reads MISMATCH until it is re-deployed
- preflight: a missing timeout(1), or one without --foreground or
  --kill-after, exits 3, as in ry-install, since the user-manager, pactl, and
  nmcli probes now run under it; ry-verify did not need it
- consistency: the JSONL writer's description and footer comment name
  ry-verify --check as the mode that tees, worded as ry-install's; they said
  check mode
- readme: Exit Codes 3 lists the tools whose absence exits 3, timeout with
  --foreground and --kill-after among them, and, under --check, an unreadable
  CPU model and a root for which findmnt reads no well-formed UUID, and
  Requirements says --verify WARNs and skips its pacman and systemctl checks
  without those two; the row named a missing dependency and, under --check,
  only a CPU that does not match
- readme: the Checksum and Service state rows, the user-bus note, and the
  Read-only note follow the other changes of this release

### Removed

- logging: the PARENT_DIR_VFAT_SKIPPED key is gone with the vfat skip it
  logged

### Fixed

- guard: a top-level eval of the script from another fish file exits 1 at the
  guard, as a sourced run does; it named the caller's file with an empty stack
  trace, so the run went on with the caller's argv, and its exit ended the
  caller
- guard: under an inherited or universal fish_read_limit shorter than the
  script's path, a script read from a FIFO exits 1 and the guard prints no
  fish error on a file run; the guard's command substitutions failed, so the
  FIFO run went on and the file run printed Too much data emitted by command
  substitution at line 5
- guard: SYSTEMD_COLORS is pinned to 0, so an inherited or universal
  SYSTEMD_COLORS=1 no longer colors systemctl output in a pipe; the systemd
  version went unparsed, so a single-quoted loader.conf value read MISSING on
  systemd 260 and later, and the orphaned-mask scan missed each masked unit
  whose row systemctl underlined, the last of each unit type but the final one
- cli: --help and the README call --check the drift probe of the managed
  files, the live /proc/cmdline, and units, and say fstab options, packages,
  and boot entries are --verify only; they called it the idempotency probe,
  though ry-install's next run also rewrites the fstab and installs a missing
  PKGS_ADD or Vulkan package
- cli: --verify and --check run their checks with stdout on /dev/null, so
  sudo's pam_systemd writes no OSC 3008 session markers to the terminal; it
  wrote a start and an end marker for each sudo probe
- preflight: a HOME that ends in a space keeps it, as only trailing slashes
  are trimmed; the space was trimmed too, so the log tree and the user-config
  checks moved to a sibling directory, or the run exited 3
- preflight: the Dual-stack WARN says the shipped ruleset accepts only the
  ICMPv6 base set over IPv6, and that it repeats while KERNEL_PARAMS lacks
  ipv6.disable=1; it said the ruleset did, so once a service rule was added as
  it advised, every --verify repeated a claim no longer true
- preflight: an ASCII control character in a SYSCTL_VALUES or ENV_VARS entry
  exits 3, its refusal printing the entry through string escape, a C1 control
  or an invalid byte it leaves raw as ?, as the GEN_FAIL row now prints each
  malformed entry it lists; that row and the sysctl and environment.d rows
  printed it raw
- preflight: an ENV_VARS entry whose value is empty or holds a quote, a
  backslash, a $, or a leading or trailing blank exits 3; such a value, which
  environment.d drops or rewrites, was compared as written, so a correct
  install could FAIL or WARN
- preflight: uncached sudo with stdin or stderr not a TTY prints and logs
  sudo's own reason after the pre-cache hint, such as a user not in sudoers;
  only the hint showed, which pre-caching cannot fix for that user
- verify: --verify WARNs on a root on `/dev/mapper/<name>`, `/dev/dm-*`, or
  `/dev/md*` when realpath is absent or cannot resolve it, judged by the
  source findmnt names, and on a `/dev/mapper/<name>` node that is not a
  symlink, as ry-install refuses each; it gave no WARN
- verify: the root-layout WARN says the boot configuration rows compare
  against a cmdline or HOOKS ry-install does not support on that root, and
  names the resolved node in parentheses only where it differs from the
  source; it said a cmdline and HOOKS the root cannot boot with, untrue of a
  btrfs subvolume under systemd-boot-manager 25, and a root on /dev/md127 read
  Root is on /dev/md127 (/dev/md127)
- verify: the ESP-layout FAIL's hint reads Mount the ESP at /boot, or link
  /boot to it, as a /boot symlink to the ESP's mount point passes; it named
  the mount alone
- verify: the ESP and $BOOT come from bootctl run without an exported
  SYSTEMD_ESP_PATH, SYSTEMD_XBOOTLDR_PATH, SYSTEMD_RELAX_ESP_CHECKS, or
  SYSTEMD_RELAX_XBOOTLDR_CHECKS, as sudo and sdboot-manage's pacman hooks run
  it; the caller's variables chose them, so a plain directory, or an ext4
  /boot under a relaxed check, read as the ESP with no fallback WARN
- verify: a mkinitcpio.conf array that bash reads otherwise, on a line ending
  in CR LF or with a word after its closing parenthesis, FAILs once per
  section and skips that section's other mkinitcpio rows; the CR was dropped
  and the word ignored, so the MODULES, BINARIES, FILES, HOOKS, and
  COMPRESSION rows read present while mkinitcpio looked for hook '(base', or
  found no hooks
- verify: the missing-tokens hint leads with where systemd-boot-manager 23 and
  later take the entries' options, /etc/kernel/cmdline and then LINUX_OPTIONS,
  and says ry-install --install-file rebuilds the entries itself; it led with
  LINUX_OPTIONS alone, the rule before 22
- verify: a boot entry whose kernel no /usr/lib/modules/*/pkgbase names, as a
  removed kernel leaves it, hints sudo sdboot-manage gen, which drops it; it
  hinted reinstalling the removed kernel's package
- verify: a SYSCTL_VALUES key with sysctl.d's - prefix is checked without it,
  as sysctl.d applies it; the static row read MISSING and the runtime row an
  absent knob
- verify: the unmanaged 60-ry- drop-in WARN names each file by its
  /etc/modprobe.d path and says to confirm each with `pacman -Qo <path>`; it
  named bare file names, which pacman -Qo resolves against the current
  directory, so the check it suggested reported a package-owned drop-in as
  unowned
- verify: a pacman -Qq or pacman-conf read that fails while the sudo cache has
  lapsed WARNs sudo cache lapsed, and the pacman -Qq WARN names an invalid
  pacman.conf too; they read unreadable or pacman-conf failed
- verify: a symlink at a .ry.bak or .ry.orig name in ~/ry-install/backups
  WARNs as no copy, since restoring from it follows the link; one to the live
  file read as a present copy, one to an empty file listed that file as empty
  before ry-install, and a dangling one or one to a directory was skipped
- verify: a stray sweep whose pacman -Qo cannot read pacman.conf or an
  Include= file only root reads asks through root's pacman-conf DBPath, as the
  package rows do, and WARNs Package ownership unread, naming the cause, when
  no owner read succeeds; every candidate read Stray:, package files included,
  and no row said ownership went unread
- verify: the stray sweep skips a link to a directory, such as a linked
  sdboot-manage.conf.d, as it skips the directory itself; it read Stray:
- verify: the names in the mode and owner, drop-in, unmanaged 60-ry-,
  WirePlumber, stray-file, NetworkManager conf, Bluetooth card, and
  parent-directory link rows show fish 3's code point past U+10FFFF as ?, as a
  C1 control; under fish 3.6 and 3.7 a UTF-8-shaped sequence past U+10FFFF in
  such a name reached stderr raw
- verify: an EXPECTED_SERVICES unit that is active, or nftables.service with
  its ruleset live, but not enabled FAILs, as --check counts it as drift; it
  WARNed that it would not persist across boots, and --verify exited 0
- verify: a masked nftables.service with no live policy-drop chain, or whose
  live chain lacks the IPv4 ping accept, names sudo systemctl unmask, then
  enable --now, as ry-install does; it named sudo systemctl restart, which
  systemd refuses for a masked unit
- verify: with no /etc/systemd/resolved.conf.d, the runtime resolved check
  logs RESOLVED_RUNTIME_SKIP; under a lapsed sudo cache it WARNed sudo cache
  lapsed, cannot verify
- verify: the logind live WARN names sudo systemctl kill -s HUP systemd-logind
  for a new 99-cachyos-logind.conf, as ry-install does, and the OK row names
  the keys `Handle*Key*`; it said to reboot, and `Handle*Key` missed the four
  LongPress keys
- verify: each systemctl --user, pactl, and nmcli call gives up after 5 s, as
  the live logind and resolved reads give up after 3 s, and an nmcli Wi-Fi
  radio read that gives no answer WARNs radio, device, and P2P unverified; a
  hung user manager stalled --verify 90 s per systemctl --user call, a hung
  PulseAudio server 30 s, and a hung NetworkManager 25 s per nmcli call, after
  which the Wi-Fi state read INFO
- verify: a user manager without plasma-powerdevil.service still WARNs other
  failed user units; the user units row returned before counting them
- verify: a FIFO at /etc/NetworkManager/nm-system-settings.conf, or at a
  NetworkManager conf.d name that starts with a dot, no longer hangs --verify;
  NetworkManager --print-config opens both, and the non-regular-file check
  skipped them
- verify: a FIFO or directory at /etc/fstab reads not a regular file in both
  fstab checks; awk waited on a FIFO for a writer, and a directory read No
  ext4 entries
- verify: the Bluetooth roles check WARNs the HFP/HSP state unverified when
  systemctl --user is-active reaches no user manager or gets no answer, as the
  user-unit row does; it read no PulseAudio server running (INFO)
- verify: the Bluetooth roles check keeps PULSE_COOKIE=/dev/zero unless
  PULSE_COOKIE is exported, and names the per-user socket unless PULSE_SERVER
  is exported; one set without -x, which pactl never sees, dropped the
  matching guard, and a PULSE_COOKIE set that way let libpulse create a
  missing ~/.config/pulse/cookie
- verify: /boot/loader on a vfat ESP gets the parent-directory check, graded
  by the owner and mode the mount's uid=, gid=, and umask= give it, a FAIL
  there names the fstab fix, and the installed-files note for loader.conf,
  which stays unchecked there, says FAT takes its owner and mode from the
  mount options and points to that check; the directory was skipped as not
  verifiable, so an ESP mounted umask=0000 passed
- verify: the parent-directory mode test reads a mode with a trailing newline
  as writable, as its fail-closed guard intends; the guard's $ matched before
  that newline, so it read not writable (no caller passes one)
- cleanup: the child reaper gives children 0.5 s after SIGTERM before SIGKILL;
  a pacman db.lck, which only another or a crashed pacman leaves during a run,
  stretched that to 10 s
- logging: ROOT_LAYOUT_UNSUPPORTED's dev= falls back to the source findmnt
  names when realpath does not resolve it, so a ZFS root logs its dataset
  there; dev= was empty
- consistency: the RUNTIME INIT section header and _init_runtime's description
  name the root-layout warn, as ry-install's do, and the ESP-layout check's
  description names /boot linked to the ESP, as its hint does; they left out
  the warn and the link
- consistency: the pre-dispatch exit helpers' descriptions say a bail before
  the JSONL header removes the empty log and dirs, and one after it appends a
  bail footer; they promised the removal on every path
- consistency: the _RY_DPM_LEVELS comment says amdgpu's write parser also
  takes profile_exit, which only leaves a `profile_*` level and is left out;
  it called the list the accepted set
- readme: Quick Start says startup warnings, such as the root-layout WARN,
  print before the static section and count only in the Combined line, and
  that the Log file line, or the failed-log-write WARN, closes the run; the
  Boot configuration row listed the root-layout WARN, and the run was said to
  close with the Combined line
- readme: Requirements and the Boot configuration row name a /boot symlink to
  the ESP's mount point as accepted; they named only the ESP mounted at /boot
- readme: Usage says fish itself warns on stderr only when it cannot create
  its config, data, or cache directory under HOME, or save its universal
  variables there, and creates a missing HOME it can create without a word; it
  said fish warns when HOME names a missing or unwritable directory
- readme: Exit Codes says any --verify FAIL or GEN_FAIL row exits 1; it said a
  --verify mismatch
- readme: Exit Codes 128+N says only HUP, INT, ABRT, and TERM clean up, once
  the running command ends, so a kill of ry-verify alone waits for it, and
  that any other fatal signal, such as KILL or USR1, ends the run without
  cleanup; it read as cleanup after any signal
- readme: Verify-Only Keys says EXPECTED_SCALING_DRIVER holds under
  amd_pstate=active and must read amd-pstate under passive or guided; it named
  no mode, so such a KERNEL_PARAMS change FAILed the scaling_driver row on
  every policy
- readme: BIOS says the per-setting walkthrough lives in
  gtr9pro-bios-reference, which ry-install's BIOS section links; it placed the
  walkthrough in that section
- readme: Troubleshooting says to pacman -Qo each /etc/modprobe.d path the
  unmanaged 60-ry- warning names, and that package files print as Stray: too
  after a Package ownership unread warning, so clear its cause and re-run
  before removing any; it said to pacman -Qo the bare names the warning gave,
  and that package files print as Package file:
- changelog: 7.310.0 says a script path that is no regular file is refused,
  while fish's plain psub runs, and that the boot configuration rows compare
  against a cmdline or HOOKS ry-install does not support on a refused root; it
  said any process substitution was refused, and that such a root could not
  boot with them
- changelog: 7.310.0 gives the real reason a CR LF sdboot-manage.conf key
  reads MISSING, says a preset file with no one-line PRESETS=(...) or
  PRESETS+=(...) reports every _config and a keyfile whose name starts with a
  dot is skipped too, names the managed-path FIFO fix where it cited an
  internal key, moves the SUDO_CACHE_NONINTERACTIVE wording to a consistency:
  bullet, and names the Boot configuration row among its readme changes
- changelog: the history adds that an empty .ry.bak was a FAIL by 7.309.0, and
  files kernel.nmi_watchdog=0 under sysctl and 7.158.0's fsck.mode=force ->
  auto under kernel; they sat under kernel and boot

### Security

- guard: every sudo call runs sudo(8), never a sudo function or alias from
  config.fish or ~/.config/fish/functions, and seq and isatty no longer
  resolve to a user's function either; such a sudo wrapper received every root
  read, so one that printed made every system file read MISMATCH, or drift
  under --check
- preflight: a ~/ry-install another user owns, or one that is a link another
  user owns, exits 3 with Log tree parent is not yours before the log tree is
  made, silent under --check; only its mode was checked, so mkdir and chmod
  followed a logs link planted in it and wrote outside ~/ry-install/logs

## [7.310.0] - 2026-12-09

### Added

- verify: --verify WARNs first when the root is a btrfs subvolume, ZFS,
  device-mapper, or md RAID, which ry-install refuses to deploy on, so the
  boot configuration rows compare against a cmdline or HOOKS ry-install does
  not support on that root; --check stays silent

### Changed

- verify: the missing-tokens hint names where systemd-boot-manager 22, and 23
  and later, take the entries' options from
- configuration: expect the corrected 99-ry-perf.rules NVMe and nftables.conf
  ICMPv6 comments ry-install 7.310.0 deploys; a copy from an earlier
  ry-install reads MISMATCH until it is re-deployed
- cli: --help and the README say a sourced or piped run exits 1, refused
  before any option is read
- consistency: the SUDO_CACHE_NONINTERACTIVE line reads refusing to, as
  7.273.0 - 7.275.0 has every refusal read
- readme: Exit Codes lists the 128+N signal exits that --help names and the
  sourced or piped exit 1, and Usage says fish itself first warns on stderr
  when HOME names a missing or unwritable directory; the Boot configuration,
  Checksum, and Environment state rows and the user-bus note follow the other
  changes of this release

### Fixed

- preflight: NM_WIFI_BACKEND, NM_LOG_LEVEL, NM_DISPATCHER_LOGLEVELMAX, and
  EXPECTED_SCALING_DRIVER must be one bare word, and LOGIND_IGNORE_KEYS
  entries letters only, or the run exits 3; a newline in one passed, and in a
  drop-in key it added lines that read as expected
- preflight: a refused embedded value prints through string escape, on stderr
  and in the JSONL line, so a newline reads \n; it read as a space
- preflight: a password prompt that fails after a verifypw let sudo -v pass
  unasked logs and prints sudo's own reason, such as 3 incorrect password
  attempts; it named timestamp_timeout=0 or verifypw
- preflight: a dated log directory at mode 700 that the user cannot write,
  owned by another user or on a read-only mount, exits 3 with Cannot write to
  log directory; it failed the mv -T probe, which blamed mktemp and inode or
  space limits
- guard: a sourced or piped run is refused whatever language fish 4.3+'s
  status language set picks, and a script path that is no regular file, such
  as bash's fish <(cat ry-verify.fish) or a psub -F FIFO, is refused as piped,
  while fish's plain psub hands fish a regular file, which runs; status
  language set outranks LC_ALL=C, so a sourced run went on in the calling
  shell and left its cleanup armed to end that shell at its next SIGINT, and
  bash's <(...) and psub -F ran in any language
- guard: a sourced or piped run exits 1 at the guard, where it returned: in an
  interactive eval a top-level return only set $status, so the refusal printed
  and the script ran on, and fish 3.0 to 3.3 could not parse the file
  (exit 127)
- verify: an empty .ry.orig, the whole copy of a boot file that was empty
  before ry-install first rewrote it, and an empty .ry.bak beside it list the
  file as INFO, as a .ry.absent marker does; any other empty copy WARNs, as
  one a release before 7.309.0 cut short; every empty copy FAILed as unusable
  for recovery, and such a .ry.orig, which no run replaces, on every --verify
- verify: a .ry.orig from before 7.176.0 beside a managed file other than a
  boot file or the fstab reads as its only copy; it read as seeding
  backups/*.ry.orig, which ry-install does for those 5 alone
- verify: a mkinitcpio.conf line ending in \ joins the next one when the
  \ splits a word or sits in an open quote or (, as bash joins it before
  mkinitcpio reads HOOKS, MODULES, or COMPRESSION; a quoted value lost the
  tokens after the break, which read MISSING
- verify: an sdboot-manage.conf key other than LINUX_OPTIONS whose line ends
  in CR LF reads MISSING, as bash keeps the CR in the value, and sdboot-manage
  takes a yes\r as no; it read present
- verify: a preset _config is read as mkinitcpio -P reads it: ${p}_config,
  else ALL_config, an exported one included, for each preset in PRESETS as
  one-line PRESETS=(...) and PRESETS+=(...) lines set it, and every _config in
  a preset file with neither; a _config for a preset PRESETS does not build
  WARNed, and an exported ALL_config got no row
- verify: a FIFO at a managed path reads unreadable in the checksum rows and
  is drift to --check; reading it waited for a writer, so neither --verify nor
  --check finished
- verify: an Unknown kernel command line parameters line that lists
  split_lock_detect beside another token, as splash on a kernel before 7.1,
  counts as an unrelated complaint; the row read No kernel parser rejections
  this boot
- verify: Wi-Fi power save is read on the connected Wi-Fi device; with two
  adapters it read the first by name, which may be idle
- verify: a user manager that does not answer while its bus socket remains, as
  after a crash, WARNs that user-unit health is unverified; it read the unit
  not present
- verify: a missing /etc/fstab, or a dangling link at it, reads not found in
  both fstab checks, as ry-install says; it read not readable, or a sudo lapse
- verify: the ESP layout FAIL for an XBOOTLDR $BOOT names the vfat ESP the
  findmnt fallback found, as ry-install's refusal does; it read no ESP found
- verify: the live logind and resolved reads give up after 3 s, and no answer
  to the first logind key marks all unverified; a logind that held its bus
  name but never answered stalled --verify for 200 s
- verify: the Bluetooth roles check runs pactl with PULSE_COOKIE set to
  /dev/zero unless one is set, so libpulse writes no cookie; it created
  ~/.config/pulse/cookie when none existed yet
- verify: the root NetworkManager --print-config probe passes an empty
  --intern-config, so it writes nothing; as root, NetworkManager wrote a
  missing or stale /var/lib/NetworkManager/NetworkManager-intern.conf
- verify: the Bluetooth roles check runs pactl only while
  pipewire-pulse.service or pulseaudio.service is active, and otherwise skips
  with INFO; on a --verify before any audio client had run, its pactl
  socket-activated pipewire-pulse, which started PipeWire, WirePlumber, rtkit,
  and polkit
- verify: a FIFO or other non-regular file at /etc/mkinitcpio.conf, at a
  NetworkManager conf file, or named *.preset in /etc/mkinitcpio.d no longer
  hangs --verify; awk, NetworkManager --print-config, grep, and cat each
  waited on it for a writer, as this release's managed-path FIFO fix covered
  only the checksum read
- verify: the Bluetooth roles check points pactl at the per-user server socket
  unless PULSE_SERVER is set, so libpulse creates no runtime directory; with
  no socket it WARNs the HFP/HSP state unverified
- verify: the NetworkManager connections row counts a keyfile whose name holds
  a newline once, and skips a name only where it starts with a dot or ends in
  ~, a mkstemp suffix, .pem, or .der, as NetworkManager does
- verify: a pacman -Qq that fails reading pacman.conf or an Include= file only
  root reads lists the local database through root's pacman-conf DBPath, read
  as the user with no config, and the WARN names pacman.conf, its Include=
  files, and the local database; the package rows were all skipped as a
  local-database read error; root's pacman is never run, as its gpg can
  rewrite the keyring's trustdb
- cli: a script path with a newline before its end stays whole in the Usage
  line, the JSONL header argv, and the --check override hint, and the argparse
  and root-guard messages give its whole file name, a control character or an
  invalid byte in it as ?; split at the newline, -h printed two Usage lines
  and the hint was logged twice, each with half the path
- cli: --help says -h and -v are honored before the root guard; it said before
  all checks, though a sourced or piped run exits 1 first
- cli: the argument errors and the root-guard refusal show fish 3's code point
  past U+10FFFF as ?, as a C1 control; under fish 3.6 and 3.7 a UTF-8-shaped
  sequence past U+10FFFF reached stderr raw
- cleanup: the child reaper leaves the jobs fish's startup files started, such
  as a config.fish background job; it sent them SIGTERM, and SIGKILL to one
  that outlived the grace
- logging: a value with a UTF-8-shaped sequence past U+10FFFF becomes U+FFFD
  under fish 3 too, so the JSONL line stays UTF-8

### Security

- verify: the kernel parameter scan reads only one-line kernel records, takes
  the boot marker only where a record starts with it, and FAILs a token only
  on the kernel's own command-line or module-parameter complaint naming it,
  skipping a filesystem's Unknown parameter line; any local user could FAIL
  working tokens with a tmpfs mount option, a file name holding a newline, or
  text standing in for the boot lines
- verify: a file's mode and owner rows print control bytes in its name as ?,
  as the stray-file rows do; a NetworkManager keyfile named after an SSID with
  ESC bytes could erase its own FAIL row

## [7.309.0] - 2026-12-05

### Added

- verify: .ry.orig copies in ~/ry-install/backups are checked as the .ry.bak
  ones are, and BACKUP_SWEEP counts both; a .ry.absent marker is listed as a
  file ry-install created; a .ry.orig beside a managed file, from before
  7.176.0, reads as the original
- verify: the first boot entry missing KERNEL_PARAMS tokens is followed by one
  hint, which names the file the options come from and ends in sudo
  sdboot-manage gen
- license: SPDX and copyright lines head the script

### Changed

- cli: --help says -h and -v exit 1 when stdout is full or broken, or closed
  under fish 3, as fish 4 reopens a closed one on /dev/null; its Files lines
  name the .ry.orig copy and the .ry.absent marker
- readme: the exit codes and the Checksum row follow the other changes of this
  release
- changelog: dates its two newest entries, names the versions with no entry,
  and adds the 7.307.0 README clone path and the 7.251.0 - 7.252.0 log keys
  HARDWARE_MATCH and ROOT_UUID_OK

### Fixed

- verify: an enabled bluetooth.service on a host with no Bluetooth controller
  WARNs that its start condition skips it, and --check reads only its enabled
  state; it FAILed and --check exited 10
- verify: no NetworkManager keyfile, or a Wi-Fi device not connected, while a
  wired link is connected is INFO; both WARNed
- verify: a failed dmesg while sudo is cached reads dmesg failed (rc=N), not
  journalctl and dmesg both empty
- verify: a directory or other non-regular file at a managed path reads Not a
  regular file, not File NOT FOUND

## [7.308.0] - 2026-12-03

### Added

- verify: logind's live Handle*Key settings and resolved's live mDNS and LLMNR
  are read over the system bus; a difference WARNs
- verify: on a connected Wi-Fi device, live power save is read with iw against
  NM_WIFI_POWERSAVE; a difference WARNs

### Changed

- readme: the Service state and Wi-Fi state rows name the live checks

## [7.307.0] - 2026-12-03

### Changed

- verify: a missing EXPECTED_VULKAN_PKGS member hints pacman -Syu, without
  --needed
- readme: Quick Start clones into ~/src/ry-verify

## [7.306.0] - 2026-12-02

### Added

- verify: active swap devices are read from /proc/swaps; zram is OK, no device
  WARNs, any other INFOs
- verify: xswap with zswap off WARNs
- logging: new SWAP_RUNTIME key (devices, zram)

## [7.305.0] - 2026-12-01

### Changed

- verify: a missing iw(8) hints pacman -Syu iw, without --needed
- consistency: the checksum section header spells out versus

### Fixed

- verify: a missing cpupower.service hints pacman -Syu cpupower
- verify: a missing kernel image hints pacman -Syu, not pacman -S

## [7.304.0] - 2026-11-26

### Fixed

- verify: without iw(8) the regulatory domain WARNs as not applied

## [7.300.0] - 2026-11-20

### Changed

- consistency: boot-entry hints are dash-joined fixes with no Run: label

## [7.276.0] - 2026-11-20

### Changed

- consistency: the preset-directory probe quotes its test operands

## [7.275.0] - 2026-11-19

### Changed

- consistency: refusals read refusing to

## [7.274.0] - 2026-11-19

### Changed

- consistency: messages drop abbreviations
- consistency: --help groups its sections

### Fixed

- verify: a GKeyFile key with a tab before its [locale] parses
- verify: a lapse in a permission loop says the rest went unchecked

## [7.273.0] - 2026-11-19

### Changed

- consistency: messages drop sentence periods

## [7.269.0] - 2026-11-16

### Fixed

- preflight: a verifypw that lets sudo -v skip authentication prompts once
  instead of exiting 3

## [7.267.0] - 2026-11-14

### Fixed

- check: a lapse at the ruleset read exits 3, not 10
- verify: a lapse at the dmesg or ruleset read WARNs as a lapse

## [7.266.0] - 2026-11-12

### Added

- verify: processor.max_cstate is read back as root (0400 node)

## [7.265.0] - 2026-11-11

### Added

- logging: every run logs KERNEL_RELEASE

## [7.264.0] - 2026-11-11

### Changed

- consistency: messages read user bus

### Removed

- report: --report is gone (exit 2) and exit 1 no longer means an unwritten
  report

### Fixed

- guard: a few-byte inherited fish_read_limit value no longer breaks startup

## [7.260.0] - 2026-11-04

### Added

- verify: an ESP not at /boot or an XBOOTLDR $BOOT FAILs
- logging: new VERIFY_ESP_LAYOUT_FAIL key

### Changed

- guard: fish_read_limit is pinned to 1 GiB
- verify: amd_pstate status is checked against KERNEL_PARAMS

### Fixed

- check: an empty but readable /proc/cmdline is drift in every token
- verify: an entry with no initrd line or a path out of $BOOT FAILs
- verify: /boot is probed only as root
- verify: unlistable dirs name a sudo lapse or a read error
- verify: empty HOOKS=() FAILs
- logging: VERIFY_STATIC_READ_FAIL also logs with no root UUID

## [7.258.0] - 2026-10-29

### Added

- verify: nftables.conf gains flush, table, drop, accept and policy rows

### Changed

- logging: VERIFY_RESULT names its scope

### Fixed

- guard: fish_read_limit is pinned to 100 MiB
- signals: a signal counts carried rows once in the JSONL footer
- check: a lapsed mode or owner probe exits 3
- check: a running MASK unit with no file is drift
- verify: each linux entry's kernel and initrd must exist in $BOOT, not as a
  directory
- verify: iw-regdomain, loader.conf, NetworkManager and BlueZ files are read
  as their parser reads them
- verify: udev lines ending in \ join and an unparsable rule drops
- verify: a dangling /etc/fstab .ry.bak or .ry.orig link is a stray
- verify: a lapsed probe WARNs, once per check

## [7.257.1] - 2026-10-28

### Added

- preflight: an EXPECTED_VULKAN_PKGS member in PKGS_DEL is refused

## [7.257.0] - 2026-10-27

### Added

- verify: each linux entry's kernel and initrd must exist non-empty in $BOOT

### Fixed

- verify: an `hfp_*/hsp_*` role in WP_BLUEZ_ROLES skips the HFP/HSP profile
  WARN
- verify: root=UUID= must be a whole token
- verify: an empty cmdline FAILs
- verify: a lapse at the HOOKS check WARNs per hook
- verify: a multi-line HOOKS+=() or MODULES+=() appends
- logging: BLUEZ_ROLES_RUNTIME headset= counts cards

## [7.256.0] - 2026-10-24

### Added

- preflight: WP_BLUEZ_ROLES entries must be PipeWire role names
- verify: check the bluez5.roles drop-in and WARN on other config that sets it
  or overrides monitor.bluez.properties
- verify: WARN when a connected Bluetooth card offers an HFP/HSP profile
  (pactl)

## [7.255.0] - 2026-10-21

### Fixed

- preflight: a HOME with a control character takes the passwd entry, and a
  passwd entry with one exits 3
- preflight: uncached sudo with no TTY prints one ERR
- check: a masked MASK unit activating, reloading or refreshing is drift
- check: an expected unit reloading is not drift
- check: a system file not owned by root:root is drift
- verify: LINUX_OPTIONS reads as bash does
- verify: unreadable amdgpu params WARN
- verify: a masked unit refreshing FAILs as active
- verify: a running masked unit FAILs once, at runtime
- verify: fstab mount points decode and resolve as mount does
- verify: the live fstab check reads a stacked target's first mount
- verify: key=value rows read keys as their parser does
- verify: HOOKS+=() appends
- verify: MangoHud lines end at #
- verify: loader entries list as systemd-boot lists them
- verify: IgnorePkg and ParallelDownloads come from pacman-conf
- verify: the parameter scan reads dmesg when the journal lacks the boot lines
- verify: a HOME under /etc or /boot is not read as system files

## [7.254.0] - 2026-10-20

### Fixed

- cli: argument errors escape control characters, C1 and raw bytes
- cli: -h or -v ending in a newline exits 2
- preflight: a relative HOME takes the passwd entry, and a relative passwd
  entry exits 3
- preflight: an embedded value ending in a newline is refused
- verify: HOOKS, MODULES and COMPRESSION values match whole tokens
- verify: a missing BINARIES= or FILES= line FAILs
- verify: a GPU DPM mismatch counts one FAIL per card
- verify: bool params take any kstrtobool spelling
- verify: unreadable cpufreq params WARN
- verify: a masked unit activating or reloading FAILs as active

## [7.252.0] - 2026-10-19

### Added

- logging: new ROOT_UUID_OK key

### Changed

- preflight: an empty or non-directory HOME names the value

### Fixed

- verify: only the .ry.bak names of the boot files and fstab are checked, and
  an empty copy there still FAILs
- verify: mkinitcpio.d behind 0700 is read as root
- verify: a linux entry with no options line FAILs as missing every
  KERNEL_PARAMS token

## [7.251.0] - 2026-10-18

### Added

- logging: new HARDWARE_MATCH key

### Fixed

- signals: a signal in an early exit before the main handler keeps its code
- check: a RemainAfterExit nftables.service is probed for a live ruleset
- verify: conf.d dirs behind 0700 are read as root

### Security

- guard: a universal _ROOT_UUID never steers the cmdline checks

## [7.250.0] - 2026-10-18

### Added

- verify: report a preset _config, a WARN when it names another file

### Fixed

- guard: regex-easyesc off exits 3 (--check silent)
- guard: an early exit or a signal before the JSONL header removes only the
  empty dirs this run created
- guard: config.fish job control or IFS no longer steers a run
- signals: a second startup signal no longer exits 0 or 1
- signals: a signal in an early exit's last step keeps its code
- verify: a dangling .ry.bak or .ry.orig link is a stray
- verify: a directory at a .ry.bak name WARNs
- verify: modprobe.d, initcpio/install and NM dirs behind 0700 are read as
  root
- logging: the preflight log starts early

### Security

- guard: inherited internal state (env, config.fish) is erased
- guard: a universal named like internal state exits 3 (--check silent)
- guard: an early exit or a signal before the JSONL header runs no user
  _do_cleanup

## [7.249.0] - 2026-10-17

### Changed

- verify: scaling driver, governor and EPP get one row each

## [7.248.0] - 2026-10-17

### Added

- env: SDL_GAMECONTROLLER_IGNORE_DEVICES gains 0x3434/0x0b00 (Q0 HE)
- configuration: expect the Xbox Wireless Controller libinput ignore

## [7.247.0] - 2026-10-15

### Added

- preflight: MODULES and HOOKS tokens are charset-checked

### Fixed

- check: a masked MASK unit still running is drift
- verify: a running MASK unit not masked is named
- verify: efi and chainload entries are skipped
- verify: a file in a root-only directory is checked with sudo
- logging: a failed date leaves the header ts empty

## [7.245.0] - 2026-10-14

### Changed

- verify: each missing Vulkan package gets its own hint

### Removed

- signals: drop the PIPE handler

### Fixed

- guard: a missing findmnt exits 3
- preflight: a passing sudo -n -v with sudo -n unusable exits 3
- verify: the IPv4 ping WARN names systemctl restart
- verify: sysctl keys and values trim as the generator writes them
- verify: a symlinked loader/entries dir is listed
- logging: STDERR_WRITE_FAIL logs once

## [7.243.0] - 2026-10-14

### Added

- verify: mkinitcpio.conf.d drop-ins and dotfiles warn as overrides

### Changed

- logging: a failed stderr write stops terminal output

### Fixed

- preflight: the dual-stack WARN names both nftables generators
- preflight: a sudo -v that caches nothing (timestamp_timeout=0) exits 3
- check: --check stays silent when id(1) is missing or the disk is full
- check: a lapse sizing a file or probing nftables exits 3
- verify: an ext4 row with several commit= FAILs as a pending rewrite
- verify: $'...'-quoted ENV_VARS are decoded
- verify: a killed run's temp file is a stray
- verify: stray and NM connection sweeps follow symlinked dirs

### Security

- guard: TMPDIR is pinned to /tmp

## [7.242.0] - 2026-10-13

### Changed

- consistency: error text reads 'unparsable', not 'unparseable'

## [7.241.0] - 2026-10-10

### Fixed

- verify: the policy-drop FAIL names systemctl restart
- logging: a signal before the header leaves no footer-only JSONL

## [7.240.0] - 2026-10-09

### Fixed

- preflight: iommu=off counts as no IOMMU for amdxdna
- verify: an ext4 row with nolazytime FAILs as a pending rewrite

## [7.235.0] - 2026-10-09

### Fixed

- verify: the missing Vulkan package hint reads pacman -Syu --needed

## [7.234.0] - 2026-10-09

### Fixed

- guard: a sourced or piped run is refused under any locale
- guard: a startup signal exits 128+N silently
- cli: -h and -v exit 1 on a full stdout (closed too, under fish 3)
- check: --check keeps fish's log write errors off stderr
- verify: a token only in a comment fails
- verify: BLS options lines combine
- verify: an active nftables unit without a live policy drop FAILs, a failed
  one warns
- verify: sudo lapses WARN, not FAIL
- verify: a symlinked file under /boot is refused

## [7.233.0] - 2026-10-08

### Fixed

- read-only: no mode creates ~/ry-install/backups, chmods ~/ry-install or
  writes to /tmp
- cli: --h through --versio are honored before the root guard
- check: a signal before argument parsing prints no 'Caught SIGTERM'
- verify: startup WARNs count in the Combined line and footer
- verify: bytes after a NUL read MISMATCH
- verify: a duplicate HOOKS= line warns once
- verify: ESP autodetect reads the topmost non-autofs mount

### Security

- read-only: a group- or world-writable ~/ry-install exits 3

## [7.232.0] - 2026-10-08

### Changed

- configuration: MangoHud expects text_outline=0

## [7.231.0] - 2026-10-06

### Fixed

- verify: an unreadable sdboot conf.d warns

## [7.230.0] - 2026-10-06

### Fixed

- verify: stray-sibling match drops the ? wildcard

## [7.229.0] - 2026-10-05

### Added

- verify: list strays beside managed files

### Changed

- configuration: MangoHud expects no_small_font and alpha=0.8, not
  text_outline

### Removed

- verify: drop soft-mixer checks

## [7.224.0] - 2026-10-03

### Fixed

- verify: live fstab is checked against the fstab options

## [7.223.0] - 2026-10-03

### Fixed

- verify: more parser rejections are caught

## [7.220.0] - 2026-10-03

### Added

- env: expect SDL_GAMECONTROLLER_IGNORE_DEVICES
- packages: expect pipewire-jack installed
- verify: the WirePlumber rule is checked in file and via pactl

## [7.219.0] - 2026-09-26

### Fixed

- verify: an unreadable expected unit warns instead of failing

## [7.218.0] - 2026-09-26

### Changed

- verify: a sysctl or environment.d generator failure names entries

## [7.217.0] - 2026-09-25

### Changed

- perf: governor performance -> powersave, EPP performance kept
- env: RADV_PERFTEST=nggc -> nggc,nircache

### Removed

- kernel: drop ttm.pages_limit=20971520

## [7.215.0] - 2026-09-22

### Fixed

- report: states grade as the ledger

## [7.214.0] - 2026-09-22

### Added

- report: --report runs --verify and writes an HTML report

## [7.212.1] - 2026-09-21

### Added

- env: expect RADV_PERFTEST=nggc and MANGOHUD_DLSYM=1

## [7.210.0] - 2026-09-21

### Fixed

- cli: glued short flags take only h and v; -Vh and -hV fail like -V
- verify: unset ENV_VARS name daemon-reload

## [7.209.0] - 2026-09-20

### Changed

- perf: expect governor performance again

## [7.207.0] - 2026-09-20

### Fixed

- verify: a symlinked destination fails once, its perms row INFO
- verify: a sudo bail closes its section

## [7.206.0] - 2026-09-19

### Changed

- verify: check Bluetooth keys in emission order
- verify: the nowatchdog label reads kernel.watchdog

## [7.205.0] - 2026-09-17

### Changed

- configuration: the cpupower header names EnvironmentFile=

## [7.204.0] - 2026-09-17

### Added

- kernel: expect nowatchdog

### Changed

- perf: expect governor powersave with EPP performance

## [7.203.0] - 2026-09-17

### Added

- configuration: expect the managed-file header on every file but
  /etc/kernel/cmdline

### Changed

- verify: labels read Wi-Fi

## [7.202.0] - 2026-09-14

### Added

- check: record CHECK_SYMLINK_DRIFT

### Fixed

- verify: a symlinked destination fails at checksum

## [7.200.1] - 2026-09-09

### Added

- check: log CHECK_*_DRIFT with the cause

## [7.200.0] - 2026-09-08

### Added

- verify: expect NetworkManager connectivity checking off

## [7.199.0] - 2026-09-06

### Added

- kernel: add ttm.pages_limit=20971520

## [7.197.1] - 2026-09-06

### Added

- verify: read back every module param token

## [7.196.0] - 2026-09-05

### Changed

- verify: module params get an exact integer compare

## [7.195.2] - 2026-09-03

### Fixed

- check: silence every bootstrap gate

## [7.195.1] - 2026-09-01

### Changed

- verify: module params derive from KERNEL_PARAMS

## [7.195.0] - 2026-08-29

### Added

- sysctl: expect vm.watermark_scale_factor=125

### Changed

- kernel: set fsck.mode=force
- env: GSK_RENDERER ngl -> gl
- configuration: expect MangoHud cpu_stats enabled

### Removed

- env: drop PROTON_FSR4_INDICATOR=1

## [7.190.0] - 2026-08-25

### Changed

- split: move ry-verify.fish here

## [7.187.0] - 2026-08-22

### Fixed

- check: take every --check abbreviation, silent rc 3

## [7.185.1] - 2026-08-22

### Fixed

- preflight: an NM_WIFI_POWERSAVE outside 0-3 exits 3

## [7.181.0] - 2026-08-21

### Fixed

- env: FSR4_WATERMARK -> PROTON_FSR4_INDICATOR=1

## [7.180.0] - 2026-08-21

### Added

- verify: check MangoHud

## [7.177.0] - 2026-08-20

### Changed

- split: move verify and check to ry-verify.fish

## [7.176.0] - 2026-08-20

### Changed

- backup: .ry.orig strays are INFO

## [7.174.0] - 2026-08-19

### Changed

- backup: .ry.bak moves to ~/ry-install/backups

## [7.173.0] - 2026-08-19

### Added

- packages: add cachyos-benchmarker

## [7.171.0] - 2026-08-18

### Removed

- sysctl: drop vm.swappiness=150

### Fixed

- check: mode drift sets drift

## [7.165.0] - 2026-08-16

### Added

- verify: check live ext4 opts, .ry.bak and parser complaints

## [7.164.0] - 2026-08-16

### Removed

- kernel: drop amd_iommu

## [7.163.0] - 2026-08-15

### Added

- network: set autoconnect-retries-default=0
- env: expect GSK_RENDERER=ngl

## [7.162.0] - 2026-08-14

### Changed

- kernel: land on iommu=pt

### Removed

- kernel: drop the amdxdna blacklist

## [7.160.0] - 2026-08-08

### Removed

- kernel: drop clearcpuid=umip

## [7.159.0] - 2026-08-08

### Added

- configuration: assert the nftables ICMPv6 base accept

## [7.158.0] - 2026-08-06

### Changed

- kernel: fsck.mode=force -> auto
- boot: COMPRESSION_OPTIONS -1 -> -3

## [7.157.0] - 2026-08-06

### Removed

- sysctl: drop both net.core.netdev_budget keys

## [7.154.0] - 2026-08-04

### Changed

- env: PROTON_FSR4_UPGRADE -> FSR4_WATERMARK

## [7.148.0] - 2026-07-31

### Removed

- dns: drop pinned upstreams, DNSOverTLS= and DNSSEC=; link DNS wins

## [7.140.0] - 2026-07-26

### Removed

- boot: drop -T0 from COMPRESSION_OPTIONS

## [7.139.0] - 2026-07-26

### Added

- verify: check every cpufreq policy, non-fallback loader entries and resolved
  unit state

## [7.137.0] - 2026-07-25

### Removed

- configuration: drop the dormant RY_REMOTE_PLAY_PORTS nftables gate

## [7.135.0] - 2026-07-24

### Added

- check: record 60-ry-* drop-ins, masks not in MASK

## [7.128.0] - 2026-07-20

### Changed

- perf: governor and EPP performance
- perf: GPU DPM level high

## [7.125.0] - 2026-07-19

### Added

- dns: pin upstreams in resolved and NM global-dns

## [7.123.0] - 2026-07-19

### Added

- kernel: add mt7925e.disable_aspm=1
- sysctl: add kernel.nmi_watchdog=0

### Removed

- env: drop VKD3D_CONFIG

### Fixed

- env: FSR4_UPGRADE -> PROTON_FSR4_UPGRADE

## [7.118.0] - 2026-07-18

### Changed

- services: mask ufw instead of removing

## [7.99.1] - 2026-07-10

### Added

- profile: initial profile for the Beelink GTR9 Pro
- verify: SHA-256 checksum, installed vs generated bytes

[7.312.0]: https://github.com/ryanmusante/ry-verify/compare/373f440c1b13bb6f45f3b322ec27a4906115c5b5...HEAD
[7.311.0]: https://github.com/ryanmusante/ry-verify/compare/57c98411021caf0a59b699b1b350b20488fec06e...373f440c1b13bb6f45f3b322ec27a4906115c5b5
[7.310.0]: https://github.com/ryanmusante/ry-verify/compare/39caf4042bb16fd809f4f6ac4b010eb63b87f3b4...57c98411021caf0a59b699b1b350b20488fec06e
[7.309.0]: https://github.com/ryanmusante/ry-verify/compare/4265ab283916cad8a64c8fcd7faac6b2c4a9f32b...39caf4042bb16fd809f4f6ac4b010eb63b87f3b4
[7.308.0]: https://github.com/ryanmusante/ry-verify/compare/2e375a06d7d1db0411d05abf5c5975feb2c9aa17...4265ab283916cad8a64c8fcd7faac6b2c4a9f32b
[7.307.0]: https://github.com/ryanmusante/ry-verify/compare/67a74cbc45abefdf40aee0057ea2c3fb92e369f3...2e375a06d7d1db0411d05abf5c5975feb2c9aa17
[7.306.0]: https://github.com/ryanmusante/ry-verify/compare/16cee75a9c92685fc371f243dddd1b67b529f8d7...67a74cbc45abefdf40aee0057ea2c3fb92e369f3
[7.305.0]: https://github.com/ryanmusante/ry-verify/compare/c71ad352d1e5bf4b9f156f3f9532f39596c71141...16cee75a9c92685fc371f243dddd1b67b529f8d7
[7.304.0]: https://github.com/ryanmusante/ry-verify/compare/df7778970bb8c12b6b86b8bb4755f40012d2d26b...c71ad352d1e5bf4b9f156f3f9532f39596c71141
[7.300.0]: https://github.com/ryanmusante/ry-verify/compare/6e21b7da4f614405e0e7e99b26dd79cec7913eda...223866b90845ab26881cb5c56263d4ee60a6b7ad
[7.276.0]: https://github.com/ryanmusante/ry-verify/compare/520279a7f9726dce6286a3c78b7d891c75e4dc51...6e21b7da4f614405e0e7e99b26dd79cec7913eda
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
