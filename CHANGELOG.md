Changes for ry-verify
=====================

Newest first. Versioning is MAJOR.MINOR.PATCH. There is no entry for 7.253
or for 7.259.

7.311.0 (2026-12-16)
--------------------

  - configuration: expect the corrected nftables.conf ICMPv6 comment
    ry-install 7.311.0 deploys, which names inbound ping and calls the
    accepted types a desktop host's subset of RFC 4890 4.4.1, not its host
    minimum; a copy from an earlier ry-install reads MISMATCH until it is
    re-deployed
  - guard: a top-level eval of the script from another fish file exits 1 at
    the guard, as a sourced run does; it named the caller's file with an
    empty stack trace, so the run went on with the caller's argv, and its
    exit ended the caller
  - guard: under an inherited or universal fish_read_limit shorter than the
    script's path, a script read from a FIFO exits 1 and a file run prints
    no fish error; the guard's command substitutions failed, so the FIFO run
    went on and the file run printed Too much data emitted by command
    substitution at line 5
  - guard: every sudo call runs sudo(8), never a sudo function or alias from
    config.fish or ~/.config/fish/functions, and seq and isatty no longer
    resolve to a user's function either; such a sudo wrapper received every
    root read, so one that printed made every system file read MISMATCH, or
    drift under --check
  - guard: SYSTEMD_COLORS is pinned to 0, so an inherited or universal
    SYSTEMD_COLORS=1 no longer colors systemctl output in a pipe; the
    systemd version went unparsed, so a single-quoted loader.conf value read
    MISSING on systemd 260 and later, and the orphaned-mask scan missed each
    masked unit whose row systemctl underlined, the last of each unit type
    but the final one
  - cli: --help and the README call --check the drift probe of the managed
    files, the live /proc/cmdline, and units, and say fstab options,
    packages, and boot entries are --verify only; they called it the
    idempotency probe, though ry-install's next run also rewrites the fstab
    and installs a missing PKGS_ADD or Vulkan package
  - cli: --verify and --check run their checks with stdout on /dev/null, so
    sudo's pam_systemd writes no OSC 3008 session markers to the terminal;
    it wrote a start and an end marker for each sudo probe
  - preflight: a missing timeout(1), or one without --foreground or
    --kill-after, exits 3, as in ry-install, since the user-manager, pactl,
    and nmcli probes now run under it; ry-verify did not need it
  - preflight: a HOME that ends in a space keeps it, as only trailing
    slashes are trimmed; the space was trimmed too, so the log tree and the
    user-config checks moved to a sibling directory, or the run exited 3
  - preflight: a ~/ry-install another user owns, or one that is a link
    another user owns, exits 3 with Log tree parent is not yours before the
    log tree is made, silent under --check; only its mode was checked, so
    mkdir and chmod followed a logs link planted in it and wrote outside
    ~/ry-install/logs
  - preflight: the Dual-stack WARN says the shipped ruleset accepts only the
    ICMPv6 base set over IPv6, and that it repeats while KERNEL_PARAMS lacks
    ipv6.disable=1; it said the ruleset did, so once a service rule was
    added as it advised, every --verify repeated a claim no longer true
  - preflight: an ASCII control character in a SYSCTL_VALUES or ENV_VARS
    entry exits 3, its refusal printing the entry through string escape, a
    C1 control or an invalid byte it leaves raw as ?, as the GEN_FAIL row
    now prints each malformed entry it lists; that row and the sysctl and
    environment.d rows printed it raw
  - preflight: an ENV_VARS entry whose value is empty or holds a quote, a
    backslash, a $, or a leading or trailing blank exits 3; such a value,
    which environment.d drops or rewrites, was compared as written, so a
    correct install could FAIL or WARN
  - preflight: uncached sudo with stdin or stderr not a TTY prints and logs
    sudo's own reason after the pre-cache hint, such as a user not in
    sudoers; only the hint showed, which pre-caching cannot fix for that
    user
  - verify: --verify WARNs on a root on `/dev/mapper/<name>`, `/dev/dm-*`,
    or `/dev/md*` when realpath is absent or cannot resolve it, judged by
    the source findmnt names, and on a `/dev/mapper/<name>` node that is not
    a symlink, as ry-install refuses each; it gave no WARN
  - verify: the root-layout WARN says the boot configuration rows compare
    against a cmdline or HOOKS ry-install does not support on that root, and
    names the resolved node in parentheses only where it differs from the
    source; it said a cmdline and HOOKS the root cannot boot with, untrue of
    a btrfs subvolume under systemd-boot-manager 25, and a root on
    /dev/md127 read Root is on /dev/md127 (/dev/md127)
  - verify: the ESP-layout FAIL's hint reads Mount the ESP at /boot, or link
    /boot to it, as a /boot symlink to the ESP's mount point passes; it
    named the mount alone
  - verify: the ESP and $BOOT come from bootctl run without an exported
    SYSTEMD_ESP_PATH, SYSTEMD_XBOOTLDR_PATH, SYSTEMD_RELAX_ESP_CHECKS, or
    SYSTEMD_RELAX_XBOOTLDR_CHECKS, as sudo and sdboot-manage's pacman hooks
    run it; the caller's variables chose them, so a plain directory, or an
    ext4 /boot under a relaxed check, read as the ESP with no fallback WARN
  - verify: a mkinitcpio.conf array that bash reads otherwise, on a line
    ending in CR LF or with a word after its closing parenthesis, FAILs once
    per section and skips that section's other mkinitcpio rows; the CR was
    dropped and the word ignored, so the MODULES, BINARIES, FILES, HOOKS,
    and COMPRESSION rows read present while mkinitcpio looked for hook
    '(base', or found no hooks
  - verify: the missing-tokens hint leads with where systemd-boot-manager 23
    and later take the entries' options, /etc/kernel/cmdline and then
    LINUX_OPTIONS, and says ry-install --install-file rebuilds the entries
    itself; it led with LINUX_OPTIONS alone, the rule before 22
  - verify: a boot entry whose kernel no /usr/lib/modules/*/pkgbase names,
    as a removed kernel leaves it, hints sudo sdboot-manage gen, which drops
    it; it hinted reinstalling the removed kernel's package
  - verify: a SYSCTL_VALUES key with sysctl.d's - prefix is checked without
    it, as sysctl.d applies it; the static row read MISSING and the runtime
    row an absent knob
  - verify: the unmanaged 60-ry- drop-in WARN names each file by its
    /etc/modprobe.d path and says to confirm each with `pacman -Qo <path>`;
    it named bare file names, which pacman -Qo resolves against the current
    directory, so the check it suggested reported a package-owned drop-in as
    unowned
  - verify: a pacman -Qq or pacman-conf read that fails while the sudo cache
    has lapsed WARNs sudo cache lapsed, and the pacman -Qq WARN names an
    invalid pacman.conf too; they read unreadable or pacman-conf failed
  - verify: a symlink at a .ry.bak or .ry.orig name in ~/ry-install/backups
    WARNs as no copy, since restoring from it follows the link; one to the
    live file read as a present copy, one to an empty file listed that file
    as empty before ry-install, and a dangling one or one to a directory was
    skipped
  - verify: a stray sweep whose pacman -Qo cannot read pacman.conf or an
    Include= file only root reads asks through root's pacman-conf DBPath, as
    the package rows do, and WARNs Package ownership unread, naming the
    cause, when no owner read succeeds; every candidate read Stray:, package
    files included, and no row said ownership went unread
  - verify: the stray sweep skips a link to a directory, such as a linked
    sdboot-manage.conf.d, as it skips the directory itself; it read Stray:
  - verify: the names in the mode and owner, drop-in, unmanaged 60-ry-,
    WirePlumber, stray-file, NetworkManager conf, Bluetooth card, and
    parent-directory link rows show fish 3's code point past U+10FFFF as ?,
    as a C1 control; under fish 3.6 and 3.7 a UTF-8-shaped sequence past
    U+10FFFF in such a name reached stderr raw
  - verify: an EXPECTED_SERVICES unit that is active, or nftables.service
    with its ruleset live, but not enabled FAILs, as --check counts it as
    drift; it WARNed that it would not persist across boots, and --verify
    exited 0
  - verify: a masked nftables.service with no live policy-drop chain, or
    whose live chain lacks the IPv4 ping accept, names sudo systemctl
    unmask, then enable --now, as ry-install does; it named sudo systemctl
    restart, which systemd refuses for a masked unit
  - verify: with no /etc/systemd/resolved.conf.d, the runtime resolved check
    logs RESOLVED_RUNTIME_SKIP; under a lapsed sudo cache it WARNed sudo
    cache lapsed, cannot verify
  - verify: the logind live WARN names sudo systemctl kill -s HUP
    systemd-logind for a new 99-cachyos-logind.conf, as ry-install does, and
    the OK row names the keys `Handle*Key*`; it said to reboot, and
    `Handle*Key` missed the four LongPress keys
  - verify: each systemctl --user, pactl, and nmcli call gives up after 5 s,
    as the live logind and resolved reads give up after 3 s, and an nmcli
    Wi-Fi radio read that gives no answer WARNs radio, device, and P2P
    unverified; a hung user manager stalled --verify 90 s per
    systemctl --user call, a hung PulseAudio server 30 s, and a hung
    NetworkManager 25 s per nmcli call, after which the Wi-Fi state read
    INFO
  - verify: a user manager without plasma-powerdevil.service still WARNs
    other failed user units; the user units row returned before counting
    them
  - verify: a FIFO at /etc/NetworkManager/nm-system-settings.conf, or at a
    NetworkManager conf.d name that starts with a dot, no longer hangs
    --verify; NetworkManager --print-config opens both, and the
    non-regular-file check skipped them
  - verify: a FIFO or directory at /etc/fstab reads not a regular file in
    both fstab checks; awk waited on a FIFO for a writer, and a directory
    read No ext4 entries
  - verify: the Bluetooth roles check WARNs the HFP/HSP state unverified
    when systemctl --user is-active reaches no user manager or gets no
    answer, as the user-unit row does; it read no PulseAudio server running
    (INFO)
  - verify: the Bluetooth roles check keeps PULSE_COOKIE=/dev/zero unless
    PULSE_COOKIE is exported, and names the per-user socket unless
    PULSE_SERVER is exported; one set without -x, which pactl never sees,
    dropped the matching guard, and a PULSE_COOKIE set that way let libpulse
    create a missing ~/.config/pulse/cookie
  - verify: /boot/loader on a vfat ESP gets the parent-directory check,
    graded by the owner and mode the mount's uid=, gid=, and umask= give it,
    a FAIL there names the fstab fix, and the installed-files note for
    loader.conf, which stays unchecked there, says FAT takes its owner and
    mode from the mount options and points to that check; the directory was
    skipped as not verifiable, so an ESP mounted umask=0000 passed
  - verify: the parent-directory mode test reads a mode with a trailing
    newline as writable, as its fail-closed guard intends; the guard's $
    matched before that newline, so it read not writable (no caller passes
    one)
  - cleanup: the child reaper gives children 0.5 s after SIGTERM before
    SIGKILL; a pacman db.lck, which only another or a crashed pacman leaves
    during a run, stretched that to 10 s
  - logging: ROOT_LAYOUT_UNSUPPORTED's dev= falls back to the source findmnt
    names when realpath does not resolve it, so a ZFS root logs its dataset
    there; dev= was empty
  - logging: new STRAY_SWEEP_OWNER_UNREAD key; PARENT_DIR_VFAT_SKIPPED is
    gone with the vfat skip it logged
  - consistency: the RUNTIME INIT section header and _init_runtime's
    description name the root-layout warn, as ry-install's do, and the
    ESP-layout check's description names /boot linked to the ESP, as its
    hint does; they left out the warn and the link
  - consistency: the pre-dispatch exit helpers' descriptions say a bail
    before the JSONL header removes the empty log and dirs, and one after it
    appends a bail footer; they promised the removal on every path
  - consistency: the JSONL writer's description and footer comment name
    ry-verify --check as the mode that tees, worded as ry-install's; they
    said check mode
  - consistency: the _RY_DPM_LEVELS comment says amdgpu's write parser also
    takes profile_exit, which only leaves a `profile_*` level and is left
    out; it called the list the accepted set
  - readme: Quick Start says startup warnings, such as the root-layout WARN,
    print before the static section and count only in the Combined line, and
    that the Log file line, or the failed-log-write WARN, closes the run;
    the Boot configuration row listed the root-layout WARN, and the run was
    said to close with the Combined line
  - readme: Requirements and the Boot configuration row name a /boot symlink
    to the ESP's mount point as accepted; they named only the ESP mounted at
    /boot
  - readme: Usage says fish itself warns on stderr only when it cannot
    create its config, data, or cache directory under HOME, or save its
    universal variables there, and creates a missing HOME it can create
    without a word; it said fish warns when HOME names a missing or
    unwritable directory
  - readme: Exit Codes says any --verify FAIL or GEN_FAIL row exits 1; it
    said a --verify mismatch
  - readme: Exit Codes 3 lists the tools whose absence exits 3, timeout with
    --foreground and --kill-after among them, and, under --check, an
    unreadable CPU model and a root for which findmnt reads no well-formed
    UUID, and Requirements says --verify WARNs and skips its pacman and
    systemctl checks without those two; the row named a missing dependency
    and, under --check, only a CPU that does not match
  - readme: Exit Codes 128+N says only HUP, INT, ABRT, and TERM clean up,
    once the running command ends, so a kill of ry-verify alone waits for
    it, and that any other fatal signal, such as KILL or USR1, ends the run
    without cleanup; it read as cleanup after any signal
  - readme: Verify-Only Keys says EXPECTED_SCALING_DRIVER holds under
    amd_pstate=active and must read amd-pstate under passive or guided; it
    named no mode, so such a KERNEL_PARAMS change FAILed the scaling_driver
    row on every policy
  - readme: BIOS says the per-setting walkthrough lives in
    gtr9pro-bios-reference, which ry-install's BIOS section links; it placed
    the walkthrough in that section
  - readme: Troubleshooting says to pacman -Qo each /etc/modprobe.d path the
    unmanaged 60-ry- warning names, and that package files print as Stray:
    too after a Package ownership unread warning, so clear its cause and
    re-run before removing any; it said to pacman -Qo the bare names the
    warning gave, and that package files print as Package file:
  - readme: the Checksum and Service state rows, the user-bus note, and the
    Read-only note follow these changes
  - changelog: 7.310.0 says a script path that is no regular file is
    refused, while fish's plain psub runs, and that the boot configuration
    rows compare against a cmdline or HOOKS ry-install does not support on a
    refused root; it said any process substitution was refused, and that
    such a root could not boot with them
  - changelog: 7.310.0 gives the real reason a CR LF sdboot-manage.conf key
    reads MISSING, says a preset file with no one-line PRESETS=(...) or
    PRESETS+=(...) reports every _config and a keyfile whose name starts
    with a dot is skipped too, names the managed-path FIFO fix where it
    cited an internal key, moves the SUDO_CACHE_NONINTERACTIVE wording to a
    consistency: bullet, and names the Boot configuration row among its
    readme changes
  - changelog: 7.246.0 - 7.252.0 adds that an empty .ry.bak was a FAIL by
    7.309.0, and the history files kernel.nmi_watchdog=0 under sysctl and
    7.158.0's fsck.mode=force -> auto under kernel; they sat under kernel
    and boot

7.310.0 (2026-12-09)
--------------------

  - preflight: NM_WIFI_BACKEND, NM_LOG_LEVEL, NM_DISPATCHER_LOGLEVELMAX, and
    EXPECTED_SCALING_DRIVER must be one bare word, and LOGIND_IGNORE_KEYS
    entries letters only, or the run exits 3; a newline in one passed, and
    in a drop-in key it added lines that read as expected
  - preflight: a refused embedded value prints through string escape, on
    stderr and in the JSONL line, so a newline reads \n; it read as a space
  - preflight: a password prompt that fails after a verifypw let sudo -v
    pass unasked logs and prints sudo's own reason, such as 3 incorrect
    password attempts; it named timestamp_timeout=0 or verifypw
  - preflight: a dated log directory at mode 700 that the user cannot write,
    owned by another user or on a read-only mount, exits 3 with Cannot write
    to log directory; it failed the mv -T probe, which blamed mktemp and
    inode or space limits
  - guard: a sourced or piped run is refused whatever language fish 4.3+'s
    status language set picks, and a script path that is no regular file,
    such as bash's fish <(cat ry-verify.fish) or a psub -F FIFO, is refused
    as piped, while fish's plain psub hands fish a regular file, which runs;
    status language set outranks LC_ALL=C, so a sourced run went on in the
    calling shell and left its cleanup armed to end that shell at its next
    SIGINT, and bash's <(...) and psub -F ran in any language
  - guard: a sourced or piped run exits 1 at the guard, where it returned:
    in an interactive eval a top-level return only set $status, so the
    refusal printed and the script ran on, and fish 3.0 to 3.3 could not
    parse the file (exit 127)
  - verify: an empty .ry.orig, the whole copy of a boot file that was empty
    before ry-install first rewrote it, and an empty .ry.bak beside it list
    the file as INFO, as a .ry.absent marker does; any other empty copy
    WARNs, as one a release before 7.309.0 cut short; every empty copy
    FAILed as unusable for recovery, and such a .ry.orig, which no run
    replaces, on every --verify
  - verify: a .ry.orig from before 7.176.0 beside a managed file other than
    a boot file or the fstab reads as its only copy; it read as seeding
    backups/*.ry.orig, which ry-install does for those 5 alone
  - verify: the missing-tokens hint names where systemd-boot-manager 22, and
    23 and later, take the entries' options from
  - verify: a mkinitcpio.conf line ending in \ joins the next one when the \
    splits a word or sits in an open quote or (, as bash joins it before
    mkinitcpio reads HOOKS, MODULES, or COMPRESSION; a quoted value lost the
    tokens after the break, which read MISSING
  - verify: an sdboot-manage.conf key other than LINUX_OPTIONS whose line
    ends in CR LF reads MISSING, as bash keeps the CR in the value, and
    sdboot-manage takes a yes\r as no; it read present
  - verify: a preset _config is read as mkinitcpio -P reads it: ${p}_config,
    else ALL_config, an exported one included, for each preset in PRESETS as
    one-line PRESETS=(...) and PRESETS+=(...) lines set it, and every
    _config in a preset file with neither; a _config for a preset PRESETS
    does not build WARNed, and an exported ALL_config got no row
  - verify: a FIFO at a managed path reads unreadable in the checksum rows
    and is drift to --check; reading it waited for a writer, so neither
    --verify nor --check finished
  - verify: the kernel parameter scan reads only one-line kernel records,
    takes the boot marker only where a record starts with it, and FAILs a
    token only on the kernel's own command-line or module-parameter
    complaint naming it, skipping a filesystem's Unknown parameter line; any
    local user could FAIL working tokens with a tmpfs mount option, a file
    name holding a newline, or text standing in for the boot lines
  - verify: an Unknown kernel command line parameters line that lists
    split_lock_detect beside another token, as splash on a kernel before
    7.1, counts as an unrelated complaint; the row read No kernel parser
    rejections this boot
  - verify: Wi-Fi power save is read on the connected Wi-Fi device; with two
    adapters it read the first by name, which may be idle
  - verify: a user manager that does not answer while its bus socket
    remains, as after a crash, WARNs that user-unit health is unverified; it
    read the unit not present
  - verify: a missing /etc/fstab, or a dangling link at it, reads not found
    in both fstab checks, as ry-install says; it read not readable, or a
    sudo lapse
  - verify: the ESP layout FAIL for an XBOOTLDR $BOOT names the vfat ESP the
    findmnt fallback found, as ry-install's refusal does; it read no ESP
    found
  - verify: a file's mode and owner rows print control bytes in its name as
    ?, as the stray-file rows do; a NetworkManager keyfile named after an
    SSID with ESC bytes could erase its own FAIL row
  - verify: the live logind and resolved reads give up after 3 s, and no
    answer to the first logind key marks all unverified; a logind that held
    its bus name but never answered stalled --verify for 200 s
  - verify: the Bluetooth roles check runs pactl with PULSE_COOKIE set to
    /dev/zero unless one is set, so libpulse writes no cookie; it created
    ~/.config/pulse/cookie when none existed yet
  - verify: the root NetworkManager --print-config probe passes an empty
    --intern-config, so it writes nothing; as root, NetworkManager wrote a
    missing or stale /var/lib/NetworkManager/NetworkManager-intern.conf
  - verify: the Bluetooth roles check runs pactl only while
    pipewire-pulse.service or pulseaudio.service is active, and otherwise
    skips with INFO; on a --verify before any audio client had run, its
    pactl socket-activated pipewire-pulse, which started PipeWire,
    WirePlumber, rtkit, and polkit
  - verify: a FIFO or other non-regular file at /etc/mkinitcpio.conf, at a
    NetworkManager conf file, or named *.preset in /etc/mkinitcpio.d no
    longer hangs --verify; awk, NetworkManager --print-config, grep, and cat
    each waited on it for a writer, as the managed-path FIFO fix above
    covered only the checksum read
  - verify: --verify WARNs first when the root is a btrfs subvolume, ZFS,
    device-mapper, or md RAID, which ry-install refuses to deploy on, so the
    boot configuration rows compare against a cmdline or HOOKS ry-install
    does not support on that root; --check stays silent
  - verify: the Bluetooth roles check points pactl at the per-user server
    socket unless PULSE_SERVER is set, so libpulse creates no runtime
    directory; with no socket it WARNs the HFP/HSP state unverified
  - verify: the NetworkManager connections row counts a keyfile whose name
    holds a newline once, and skips a name only where it starts with a dot
    or ends in ~, a mkstemp suffix, .pem, or .der, as NetworkManager does
  - verify: a pacman -Qq that fails reading pacman.conf or an Include= file
    only root reads lists the local database through root's pacman-conf
    DBPath, read as the user with no config, and the WARN names pacman.conf,
    its Include= files, and the local database; the package rows were all
    skipped as a local-database read error; root's pacman is never run, as
    its gpg can rewrite the keyring's trustdb
  - configuration: expect the corrected 99-ry-perf.rules NVMe and
    nftables.conf ICMPv6 comments ry-install 7.310.0 deploys; a copy from an
    earlier ry-install reads MISMATCH until it is re-deployed
  - cli: --help and the README say a sourced or piped run exits 1, refused
    before any option is read
  - cli: a script path with a newline before its end stays whole in the
    Usage line, the JSONL header argv, and the --check override hint, and
    the argparse and root-guard messages give its whole file name, a control
    character or an invalid byte in it as ?; split at the newline, -h
    printed two Usage lines and the hint was logged twice, each with half
    the path
  - cli: --help says -h and -v are honored before the root guard; it said
    before all checks, though a sourced or piped run exits 1 first
  - cli: the argument errors and the root-guard refusal show fish 3's code
    point past U+10FFFF as ?, as a C1 control; under fish 3.6 and 3.7 a
    UTF-8-shaped sequence past U+10FFFF reached stderr raw
  - cleanup: the child reaper leaves the jobs fish's startup files started,
    such as a config.fish background job; it sent them SIGTERM, and SIGKILL
    to one that outlived the grace
  - logging: a value with a UTF-8-shaped sequence past U+10FFFF becomes
    U+FFFD under fish 3 too, so the JSONL line stays UTF-8
  - consistency: the SUDO_CACHE_NONINTERACTIVE line reads refusing to, as
    7.273.0 - 7.275.0 has every refusal read
  - readme: Exit Codes lists the 128+N signal exits that --help names and
    the sourced or piped exit 1, and Usage says fish itself first warns on
    stderr when HOME names a missing or unwritable directory; the Boot
    configuration, Checksum, and Environment state rows and the user-bus
    note follow these changes


7.309.0 (2026-12-05)
--------------------

  - cli: --help says -h and -v exit 1 when stdout is full or broken, or
    closed under fish 3, as fish 4 reopens a closed one on /dev/null; its
    Files lines name the .ry.orig copy and the .ry.absent marker
  - verify: an enabled bluetooth.service on a host with no Bluetooth
    controller WARNs that its start condition skips it, and --check reads
    only its enabled state; it FAILed and --check exited 10
  - verify: no NetworkManager keyfile, or a Wi-Fi device not connected,
    while a wired link is connected is INFO; both WARNed
  - verify: a failed dmesg while sudo is cached reads dmesg failed (rc=N),
    not journalctl and dmesg both empty
  - verify: a directory or other non-regular file at a managed path reads
    Not a regular file, not File NOT FOUND
  - verify: .ry.orig copies in ~/ry-install/backups are checked as the
    .ry.bak ones are, and BACKUP_SWEEP counts both; a .ry.absent marker
    is listed as a file ry-install created; a .ry.orig beside a managed
    file, from before 7.176.0, reads as the original
  - verify: the first boot entry missing KERNEL_PARAMS tokens is followed
    by one hint, which names the file the options come from and ends in
    sudo sdboot-manage gen
  - readme: the exit codes and the Checksum row follow these changes
  - changelog: dates its two newest entries, names the versions with no
    entry, and adds the 7.307.0 README clone path and the 7.251.0 -
    7.252.0 log keys HARDWARE_MATCH and ROOT_UUID_OK
  - license: SPDX and copyright lines head the script


7.308.0 (2026-12-03)
--------------------

  - verify: logind's live Handle*Key settings and resolved's live mDNS and
    LLMNR are read over the system bus; a difference WARNs
  - verify: on a connected Wi-Fi device, live power save is read with iw
    against NM_WIFI_POWERSAVE; a difference WARNs
  - readme: the Service state and Wi-Fi state rows name the live checks


7.260.0 - 7.307.0
-----------------

  - guard: 7.260.0 fish_read_limit is pinned to 1 GiB; 7.264.0 a few-byte
    inherited value no longer breaks startup
  - preflight: 7.269.0 a verifypw that lets sudo -v skip authentication
    prompts once instead of exiting 3
  - check: 7.260.0 an empty but readable /proc/cmdline is drift in every
    token; 7.267.0 a lapse at the ruleset read exits 3, not 10
  - verify: 7.260.0 an ESP not at /boot, an XBOOTLDR $BOOT, an entry with no
    initrd line or a path out of $BOOT FAILs; /boot is probed only as root
  - verify: 7.260.0 unlistable dirs name a sudo lapse or a read error; empty
    HOOKS=() FAILs; amd_pstate status is checked against KERNEL_PARAMS
  - verify: 7.266.0 processor.max_cstate is read back as root (0400 node);
    7.267.0 a lapse at the dmesg or ruleset read WARNs as a lapse
  - verify: 7.274.0 a GKeyFile key with a tab before its [locale] parses; a
    lapse in a permission loop says the rest went unchecked
  - verify: 7.304.0 without iw(8) the regulatory domain WARNs as not applied
  - verify: 7.305.0 a missing cpupower.service hints pacman -Syu cpupower;
    a missing kernel image hints pacman -Syu, not pacman -S
  - verify: 7.305.0 a missing iw(8) hints pacman -Syu iw, without --needed
  - verify: 7.306.0 active swap devices are read from /proc/swaps; zram is
    OK, no device WARNs, any other INFOs; xswap with zswap off WARNs
  - verify: 7.307.0 a missing EXPECTED_VULKAN_PKGS member hints pacman -Syu,
    without --needed
  - report: 7.264.0 --report is gone (exit 2) and exit 1 no longer means
    an unwritten report
  - logging: 7.260.0 new VERIFY_ESP_LAYOUT_FAIL and VERIFY_STATIC_READ_FAIL
    keys; 7.265.0 every run logs KERNEL_RELEASE
  - logging: 7.306.0 new SWAP_RUNTIME key (devices, zram)
  - consistency: 7.264.0 messages read user bus
  - consistency: 7.273.0 - 7.275.0 messages drop sentence periods and
    abbreviations; refusals read refusing to; --help groups its sections
  - consistency: 7.276.0 the preset-directory probe quotes its test operands;
    7.300.0 boot-entry hints are dash-joined fixes with no Run: label
  - consistency: 7.305.0 the checksum section header spells out versus
  - readme: 7.307.0 Quick Start clones into ~/src/ry-verify


7.256.0 - 7.258.0
-----------------

  - guard: 7.258.0 fish_read_limit is pinned to 100 MiB
  - signals: 7.258.0 a signal counts carried rows once in the JSONL footer
  - preflight: 7.256.0 WP_BLUEZ_ROLES entries must be PipeWire role names;
    7.257.1 an EXPECTED_VULKAN_PKGS member in PKGS_DEL is refused
  - check: 7.258.0 a lapsed mode or owner probe exits 3; a running MASK unit
    with no file is drift
  - verify: 7.256.0 check the bluez5.roles drop-in and WARN on other config
    that sets it or overrides monitor.bluez.properties
  - verify: 7.256.0 WARN when a connected Bluetooth card offers an HFP/HSP
    profile (pactl); 7.257.0 an `hfp_*/hsp_*` role in WP_BLUEZ_ROLES skips it
  - verify: 7.257.0 root=UUID= must be a whole token; an empty cmdline FAILs
  - verify: 7.257.0 each linux entry's kernel and initrd must exist non-empty
    in $BOOT, 7.258.0 and not as a directory
  - verify: 7.257.0 a lapse at the HOOKS check WARNs per hook; a multi-line
    HOOKS+=() or MODULES+=() appends
  - verify: 7.258.0 iw-regdomain, loader.conf, NetworkManager and BlueZ files
    are read as their parser reads them
  - verify: 7.258.0 udev lines ending in \ join and an unparsable rule drops;
    nftables.conf gains flush, table, drop, accept and policy rows
  - verify: 7.258.0 a dangling /etc/fstab .ry.bak or .ry.orig link is a stray;
    a lapsed probe WARNs, once per check
  - logging: 7.257.0 BLUEZ_ROLES_RUNTIME headset= counts cards;
    7.258.0 VERIFY_RESULT names its scope


7.254.0 - 7.255.0
-----------------

  - cli: 7.254.0 argument errors escape control characters, C1 and raw
    bytes; -h or -v ending in a newline exits 2
  - preflight: 7.254.0 a relative HOME, 7.255.0 or one with a control
    character, takes the passwd entry; such a passwd entry exits 3
  - preflight: 7.254.0 an embedded value ending in a newline is refused;
    7.255.0 uncached sudo with no TTY prints one ERR
  - check: 7.255.0 a masked MASK unit activating, reloading or refreshing is
    drift; an expected unit reloading is not
  - check: 7.255.0 a system file not owned by root:root is drift
  - verify: 7.254.0 HOOKS, MODULES and COMPRESSION values match whole tokens;
    a missing BINARIES= or FILES= line FAILs
  - verify: 7.254.0 a GPU DPM mismatch counts one FAIL per card; bool params
    take any kstrtobool spelling
  - verify: 7.254.0 - 7.255.0 LINUX_OPTIONS reads as bash does; unreadable
    cpufreq or amdgpu params WARN
  - verify: 7.254.0 - 7.255.0 a masked unit activating, reloading or
    refreshing FAILs as active; 7.255.0 a running one FAILs once, at runtime
  - verify: 7.254.0 - 7.255.0 fstab mount points decode and resolve as mount
    does; the live check reads a stacked target's first mount
  - verify: 7.255.0 key=value rows read keys as their parser does; HOOKS+=()
    appends; MangoHud lines end at #
  - verify: 7.255.0 loader entries list as systemd-boot lists them; IgnorePkg
    and ParallelDownloads come from pacman-conf
  - verify: 7.255.0 the parameter scan reads dmesg when the journal lacks the
    boot lines; a HOME under /etc or /boot is not read as system files


7.246.0 - 7.252.0
-----------------

  - env: 7.248.0 SDL_GAMECONTROLLER_IGNORE_DEVICES gains 0x3434/0x0b00 (Q0 HE)
  - configuration: 7.248.0 expect the Xbox Wireless Controller libinput ignore
  - guard: 7.250.0 inherited internal state (env, config.fish) is erased; a
    universal named like it, or regex-easyesc off, exits 3 (--check silent)
  - guard: 7.250.0 an early exit or a signal before the JSONL header removes
    only the empty dirs this run created and runs no user _do_cleanup
  - guard: 7.250.0 config.fish job control or IFS no longer steers a run;
    7.251.0 a universal _ROOT_UUID never steers the cmdline checks
  - signals: 7.250.0 a second startup signal no longer exits 0 or 1; one in an
    early exit's last step, 7.251.0 or before the main handler, keeps its code
  - preflight: 7.247.0 MODULES and HOOKS tokens are charset-checked;
    7.252.0 an empty or non-directory HOME names the value
  - check: 7.247.0 a masked MASK unit still running is drift;
    7.251.0 a RemainAfterExit nftables.service is probed for a live ruleset
  - verify: 7.247.0 a running MASK unit not masked is named; efi and chainload
    entries are skipped
  - verify: 7.247.0 a file in a root-only directory is checked with sudo;
    7.249.0 scaling driver, governor and EPP get one row each
  - verify: 7.250.0 report a preset _config, a WARN when it names another file
  - verify: 7.250.0 a dangling .ry.bak or .ry.orig link is a stray; a
    directory at a .ry.bak name WARNs, 7.252.0 as does an empty .ry.bak,
    a FAIL by 7.309.0
  - verify: 7.250.0 - 7.252.0 modprobe.d, initcpio/install, conf.d,
    mkinitcpio.d and NM dirs behind 0700 are read as root
  - verify: 7.252.0 a linux entry with no options line FAILs as missing
    every KERNEL_PARAMS token
  - logging: 7.247.0 a failed date leaves the header ts empty;
    7.250.0 the preflight log starts early; 7.251.0 - 7.252.0 new
    HARDWARE_MATCH and ROOT_UUID_OK keys


7.235.0 - 7.245.0
-----------------

  - guard: 7.243.0 TMPDIR is pinned to /tmp; 7.245.0 a missing findmnt exits 3
  - signals: 7.245.0 drop the PIPE handler
  - preflight: 7.240.0 iommu=off counts as no IOMMU for amdxdna;
    7.243.0 the dual-stack WARN names both nftables generators
  - preflight: 7.243.0 a sudo -v that caches nothing (timestamp_timeout=0),
    7.245.0 or a passing sudo -n -v with sudo -n unusable, exits 3
  - check: 7.243.0 --check stays silent when id(1) is missing or the disk is
    full; a lapse sizing a file or probing nftables exits 3
  - verify: 7.235.0 the missing Vulkan package hint reads
    pacman -Syu --needed; 7.245.0 each missing package gets its own hint
  - verify: 7.240.0 an ext4 row with nolazytime, 7.243.0 or several commit=,
    FAILs as a pending rewrite
  - verify: 7.241.0 the policy-drop FAIL, 7.245.0 and the IPv4 ping WARN,
    name systemctl restart
  - verify: 7.243.0 mkinitcpio.conf.d drop-ins and dotfiles warn as overrides;
    $'...'-quoted ENV_VARS are decoded
  - verify: 7.243.0 a killed run's temp file is a stray; stray and NM
    connection sweeps follow symlinked dirs
  - verify: 7.245.0 sysctl keys and values trim as the generator writes them;
    a symlinked loader/entries dir is listed
  - logging: 7.241.0 a signal before the header leaves no footer-only JSONL
  - logging: 7.243.0 a failed stderr write stops terminal output;
    7.245.0 STDERR_WRITE_FAIL logs once
  - consistency: 7.242.0 error text reads 'unparsable', not 'unparseable'


7.217.0 - 7.234.0
-----------------

  - kernel: 7.217.0 drop ttm.pages_limit=20971520
  - perf: 7.217.0 governor performance -> powersave, EPP performance kept
  - env: 7.217.0 RADV_PERFTEST=nggc -> nggc,nircache;
    7.220.0 expect SDL_GAMECONTROLLER_IGNORE_DEVICES
  - configuration: 7.229.0 MangoHud expects no_small_font and alpha=0.8, not
    text_outline; 7.232.0 text_outline=0
  - packages: 7.220.0 expect pipewire-jack installed
  - guard: 7.234.0 a sourced or piped run is refused under any locale; a
    startup signal exits 128+N silently
  - read-only: 7.233.0 no mode creates ~/ry-install/backups, chmods
    ~/ry-install or writes to /tmp; a group- or world-writable one exits 3
  - cli: 7.233.0 --h through --versio are honored before the root guard;
    7.234.0 -h and -v exit 1 on a full stdout (closed too, under fish 3)
  - check: 7.233.0 a signal before argument parsing prints no 'Caught
    SIGTERM'; 7.234.0 --check keeps fish's log write errors off stderr
  - verify: 7.218.0 a sysctl or environment.d generator failure names entries;
    7.219.0 an unreadable expected unit warns instead of failing
  - verify: 7.220.0 the WirePlumber rule is checked in file and via pactl;
    7.224.0 more parser rejections, live fstab
  - verify: 7.229.0 drop soft-mixer checks; list strays beside managed files
  - verify: 7.230.0 stray-sibling match drops the ? wildcard;
    7.231.0 an unreadable sdboot conf.d warns
  - verify: 7.233.0 startup WARNs count in the Combined line and footer; bytes
    after a NUL read MISMATCH
  - verify: 7.233.0 a duplicate HOOKS= line warns once; ESP autodetect reads
    the topmost non-autofs mount
  - verify: 7.234.0 a token only in a comment fails; BLS options lines combine
  - verify: 7.234.0 an active nftables unit without a live policy drop FAILs,
    a failed one warns; sudo lapses WARN, not FAIL; a /boot symlink is refused


7.190.0 - 7.216.0
-----------------

  - kernel: 7.195.0 fsck.mode=force; 7.199.0 add ttm.pages_limit=20971520;
    7.204.0 expect nowatchdog
  - perf: 7.204.0 expect governor powersave with EPP performance;
    7.211.0 expect governor performance again
  - env: 7.195.0 GSK_RENDERER ngl -> gl, drop PROTON_FSR4_INDICATOR=1;
    7.212.1 expect RADV_PERFTEST=nggc and MANGOHUD_DLSYM=1
  - sysctl: 7.195.0 expect vm.watermark_scale_factor=125
  - configuration: 7.195.0 expect MangoHud cpu_stats enabled;
    7.203.0 the managed-file header on every file but /etc/kernel/cmdline
  - configuration: 7.205.0 the cpupower header names EnvironmentFile=
  - cli: 7.211.0 glued short flags take only h and v; -Vh and -hV fail like -V
  - check: 7.195.1 - 7.195.2 silence every bootstrap gate; 7.200.1 log
    CHECK_*_DRIFT with the cause; 7.202.0 record CHECK_SYMLINK_DRIFT
  - verify: 7.195.1 module params derive from KERNEL_PARAMS; 7.197.0 exact
    integer compare; 7.198.0 read back every token; 7.200.0 connectivity off
  - verify: 7.202.0 - 7.207.0 a symlinked destination fails once at checksum,
    its perms row INFO; 7.206.0 Bluetooth keys in emission order
  - verify: 7.203.0 - 7.208.0 labels read Wi-Fi and kernel.watchdog; 7.207.0 a
    sudo bail closes its section; 7.211.0 unset ENV_VARS name daemon-reload
  - report: 7.214.0 --report runs --verify and writes an HTML report;
    7.215.0 states grade as the ledger
  - split: 7.190.0 move ry-verify.fish here


7.139.0 - 7.189.0
-----------------

  - kernel: 7.158.0 fsck.mode=force -> auto; 7.160.0 drop clearcpuid=umip;
    7.162.0 land on iommu=pt, drop the amdxdna blacklist;
    7.164.0 drop amd_iommu
  - network: 7.163.0 autoconnect-retries-default=0
  - dns: 7.148.0 drop pinned upstreams, DNSOverTLS= and DNSSEC=; link DNS wins
  - env: 7.154.0 PROTON_FSR4_UPGRADE -> FSR4_WATERMARK; 7.163.0 expect
    GSK_RENDERER=ngl; 7.181.0 FSR4_WATERMARK -> PROTON_FSR4_INDICATOR=1
  - sysctl: 7.157.0 drop both net.core.netdev_budget keys;
    7.171.0 drop vm.swappiness=150
  - configuration: 7.159.0 assert the nftables ICMPv6 base accept
  - packages: 7.173.0 add cachyos-benchmarker
  - preflight: 7.185.1 an NM_WIFI_POWERSAVE outside 0-3 exits 3
  - backup: 7.174.0 .ry.bak moves to ~/ry-install/backups;
    7.176.0 .ry.orig strays are INFO
  - boot: 7.140.0 drop -T0; 7.158.0 COMPRESSION_OPTIONS -1 -> -3
  - check: 7.171.0 mode drift sets drift; 7.186.1 - 7.187.0 take every --check
    abbreviation, silent rc 3
  - verify: 7.139.0 every cpufreq policy, non-fallback loader entries and
    resolved unit state
  - verify: 7.165.0 live ext4 opts, .ry.bak and parser complaints;
    7.180.0 MangoHud
  - split: 7.177.0 move verify and check to ry-verify.fish


7.100.0 - 7.138.0
-----------------

  - kernel: 7.123.0 - 7.129.0 add mt7925e.disable_aspm=1
  - perf: 7.130.0 - 7.131.1 governor and EPP performance, GPU DPM level high
  - dns: 7.123.0 - 7.129.0 pin upstreams in resolved and NM global-dns
  - env: 7.123.0 - 7.129.0 FSR4_UPGRADE -> PROTON_FSR4_UPGRADE;
    drop VKD3D_CONFIG
  - sysctl: 7.123.0 - 7.129.0 add kernel.nmi_watchdog=0
  - configuration: 7.137.0 - 7.138.0 drop the dormant
    RY_REMOTE_PLAY_PORTS nftables gate
  - services: 7.118.0 - 7.122.0 mask ufw instead of removing
  - check: 7.135.0 - 7.136.1 record 60-ry-* drop-ins, masks not in MASK
  - verify: 7.100.0 - 7.107.3 SHA-256 checksum, installed vs generated bytes


7.99.1 and earlier
------------------

  - profile: initial profile for the Beelink GTR9 Pro
