#!/usr/bin/env fish
# ry-verify v7.314.0 (2027-01-02) — CachyOS config verifier for the Beelink GTR9 Pro (gfx1151)
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Ryan Musante
function _ry_sigint --on-signal INT --description "Until the startup signal stub: re-raise, 130"; builtin status is-interactive; or exec /bin/sh -c 'kill -INT $$; exit 130'; end # the first statement: fish ends on a SIGINT with the last status (0 or 1) where no handler is set or one calls exit; a shell that sources this file goes on
if begin; set -l IFS; set -l fish_read_limit 1073741824; begin; set -lx LC_ALL C; status filename | string match -qr -- '^(-|Standard input|/dev/(stdin|fd/0)|/proc/self/fd/0)$'; end; or not test -f (builtin printf %s (status filename)); or status stack-trace | string length -q --; or not begin; read -l _g1; and read -l _g2; and string match -q -- '# ry-verify v*' "$_g2"; end < (builtin printf %s (status filename)); end; builtin functions -e _ry_sigint; builtin echo "[ERR] ry-verify: must be run as a file, not sourced or piped (use ./ry-verify.fish)" >&2; builtin exit 1; end # LC_ALL=C for the words Standard input alone: before 4.2, fish would then look for a path it decoded as EUC-JP under other bytes; status language set (fish 4.3+) outranks it: a sourced run's stack trace is never empty, a piped script names no regular file, and a top-level eval names its caller's file, whose line 2 is not this header; line 12's read limit: an inherited one shorter than the path would fail each substitution and let a FIFO through; an empty IFS and printf stand in for string collect --allow-empty, which fish before 3.4 lacks: one word, less a newline the path ends in (none for an empty name, but status filename always prints one); builtin: until line 13 a user's function named echo, exit, or printf would run in its place

# ── HEADER: VERSION + EXIT CODES + INHERITED STATE + PROFILE CONSTANTS ──
set -g VERSION "7.314.0"; set -g EXIT_OK 0; set -g EXIT_FAIL 1; set -g EXIT_USAGE 2; set -g EXIT_PREFLIGHT 3; set -g EXIT_DRIFT 10
set -g EXIT_GEN_NOFN 11; set -g EXIT_GEN_NOUUID 12; set -g EXIT_GEN_SYSCTL 13; set -g EXIT_GEN_ENVD 14 # internal gen-fail sentinels (fn return only)
set -g EXIT_AS_MISUSE 250 # internal sentinel (fn return only)
status job-control none; set -g IFS \n\ \t; set -g fish_read_limit 1073741824 # config.fish job control, IFS, or read limit would steer this run
builtin functions -e (builtin -n) # so would a user's function or alias named like a builtin (config.fish, autoload): it outranks the builtin, and an exit that detaches tmux ends no run; an erased name is never autoloaded
for _h in (functions --handlers-type variable | string replace -rf -- '^(?!Event variable$)\S+ (.+)' '$1'); functions -e -- $_h; end; set --erase _h # so would a hook on a variable: a user's on PWD, such as zoxide's, at the cd below, or fish's own on fish_user_paths, which puts a directory back in front of PATH when fish_add_path runs in another shell; string replace -f stands in for string match -g, which fish before 3.4 lacks
set -l _ry_irx '^_(?:(?:RY|PROG|KCONFIG)_[A-Z0-9_]*|flag_[A-Za-z0-9_]+|CLEANUP_DONE|FOOTER_WRITTEN|INTENDED_EXIT_CODE|TRACKED_TMPFILES|SYS_TMP_DIRS|USR_TMP_DIRS|ROOT_UUID|MY_UID|ORIG_ARGV)$' # internal names, argparse _flag_* included
for _iv in (set -g -n | string match -r -- $_ry_irx); set --erase -g $_iv; end; set --erase _iv # inherited internal state never steers a run
set -g QUIET true; set -g MODE bootstrap; set -gu LOG_FILE ""; set -gu LOG_DIR ""; set -gu _RY_HOME_NEW false; set -gu _RY_LOGROOT_NEW false; set -gu _RY_LOGDIR_NEW false # pinned pre-argparse (signal footers); inherited paths never ours
set -g _RY_TS_FMT '+%Y-%m-%dT%H:%M:%S.%3N%z'
set -g PROFILE_NAME gtr9_pro; set -g PROFILE_DESC "Beelink GTR9 Pro — Ryzen AI Max+ 395 / Radeon 8060S"; set -g _RY_MANAGED_FILE_COUNT 18
set -g -- _RY_ARGPARSE_SPEC --exclusive=verify,check h/help v/version verify check # single option-spec source (root guard + main argparse)

# ── STARTUP SIGNAL STUB (UNTIL _cleanup IS DEFINED) ──
set -gu _RY_MVPROBE_DIR "" # mv -T probe dir; pinned empty: inherited values are never swept
set -g _RY_ON_HUP --on-signal HUP; test -f /proc/self/status; and string match -qr -- '^SigIgn:\s*[0-9a-f]*[13579bdf]$' </proc/self/status; and set -g _RY_ON_HUP # ignored on entry, as nohup(1) leaves it: a handler would end that for this run and each command it starts; probe first: without /proc fish prints its own error
function _cleanup_startup --on-signal INT --on-signal TERM $_RY_ON_HUP --on-signal ABRT --description "Startup signal stub until _cleanup is defined: re-raise 128+N, silent" # no handler: fish ends on a SIGINT between commands with exit 0
    set -q -g _CLEANUP_DONE; and test "$_CLEANUP_DONE" = true; and return 0 # a bail in progress keeps its exit code
    set -l _n (string replace -r '^SIG' '' -- "$argv[1]"); set -l _x 130 # stays defined: an unobserved signal cuts it short
    for _sm in HUP:129 INT:130 TERM:143 ABRT:134; string match -q "$_n:*" -- $_sm; and set _x (string split ':' -- $_sm)[2]; end
    test -n "$_RY_MVPROBE_DIR"; and for _try in 1 2 3 4 5; set -l _ps $_RY_MVPROBE_DIR/.ry-mvprobe.$fish_pid.*; set -q _ps[1]; or break; command rm -f -- $_ps 2>/dev/null; end # a signal can beat the probe's rm; a killed rm is redone
    test -n "$LOG_DIR"; and _ry_rm_log # the claimed, still-empty log
    test -n "$LOG_DIR"; and _ry_rm_new_dirs # startup logs nothing: only its empty dirs go
    string match -qr '^[A-Z]+$' -- "$_n"; and exec /bin/sh -c "kill -$_n \$\$; exit $_x" 2>/dev/null # silent in every mode: --check must stay quiet
    functions -e _cleanup_startup; exit $_x # fallback: fish exits with the interrupted job's status, not 128+N
end
functions -e _ry_sigint # _cleanup_startup has taken over

# ── HELP TEXT ──
function _ry_show_help --description "Display usage information and available options"
    printf '%s\n' \
        "" \
        "ry-verify v$VERSION — CachyOS config verifier" \
        "Profile: $PROFILE_DESC" \
        "Paired with ry-install.fish; $_RY_MANAGED_FILE_COUNT embedded configs, no bundled dependencies" \
        "" \
        "Usage: "(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' (status filename | string collect))" [OPTIONS]" \
        "" \
        "Options:" \
        "  (none)                 Same as --verify" \
        "  --verify               Check the managed files and the live system state" \
        "  --check                Silent drift probe of managed files, the live" \
        "                         /proc/cmdline, and units (fstab, packages, boot" \
        "                         entries: --verify only): 0 clean, 3 preflight," \
        "                         10 drift; a fresh install reports drift until the" \
        "                         next reboot" \
        "  --                     End of options; positional arguments are rejected" \
        "  -h, --help             Show this help; honored before the root guard" \
        "  -v, --version          Show the version; honored before the root guard" \
        "" \
        "Exit codes:" \
        "  0 OK · 1 verification failure · 2 usage · 3 preflight · 10 drift (--check)" \
        "  Signals exit 128+N; -h and -v exit 1 when stdout is full or broken," \
        "  or closed under fish 3 (fish 4 reopens a closed stdout on /dev/null);" \
        "  a sourced or piped run exits 1 before any option is read" \
        "" \
        "Environment (details in README.md):" \
        "  RY_INSTALL_SKIP_HARDWARE_CHECK=1" \
        "      Let --check probe a CPU that does not match EXPECTED_CPU_MATCH," \
        "      or whose model cannot be read, instead of exiting 3;" \
        "      --verify warns and continues either way" \
        "  NO_COLOR" \
        "      Disable color when set to a non-empty value (no-color.org)" \
        "" \
        "Files:" \
        "  Log      ~/ry-install/logs/YYYY-MM-DD/MODE-YYYYMMDD-HHMMSS±ZZZZ-PID.jsonl" \
        "  Backups  ~/ry-install/backups/<slash-encoded path>.ry.bak (latest)," \
        "           .ry.orig (first), .ry.absent (no file before ry-install)" \
        ""
end

# ── EARLY ARG INTERCEPT: -h/-v + --check PRE-SCAN (BEFORE ROOT GUARD) ──
for _early_arg in $argv
    switch "$_early_arg"
        case --
            break
        case -h --h --he --hel --help # every unique prefix argparse accepts (fish 3.6-4.x)
            _ry_show_help; or exit $EXIT_FAIL # full stdout (fish 3: also closed): a lost write is not exit 0
            exit $EXIT_OK
        case -v --vers --versi --versio --version # --v/--ve/--ver are ambiguous with --verify: argparse exits 2
            echo "v$VERSION"; or exit $EXIT_FAIL
            exit $EXIT_OK
        case '-*'
            if string match -qr -- '^-[hv]+\z' "$_early_arg" # glued h/v only; first h/v wins (getopt order)
                for _early_ch in (string split '' -- (string sub -s 2 -- "$_early_arg"))
                    test "$_early_ch" = h; and begin; _ry_show_help; or exit $EXIT_FAIL; exit $EXIT_OK; end
                    test "$_early_ch" = v; and begin; echo "v$VERSION"; or exit $EXIT_FAIL; exit $EXIT_OK; end
                end
            end
    end
end
set -q _early_arg; and set --erase _early_arg
set -l _ry_root_silent_check false; set -l _rsc_other_mode false; set -l _rsc_after_dd false # --check stays silent from the fish version check on
for _rsc_a in $argv
    if test "$_rsc_after_dd" = true; set _rsc_other_mode true; break; end # positional after --: exit-2 parity
    switch "$_rsc_a"
        case --
            set _rsc_after_dd true
        case --check --chec --che --ch --c -check -chec -che -ch -c # argparse abbreviations keep the silent contract
            set _ry_root_silent_check true
        case '*'
            set _rsc_other_mode true # any other mode, flag, or positional: not the silent probe
    end
end
set -q _rsc_a; and set --erase _rsc_a
set -g _RY_ARGV_CHECK_ONLY false # pre-argparse hint: --check silence must hold before MODE is set
test "$_ry_root_silent_check" = true; and test "$_rsc_other_mode" = false; and set -g _RY_ARGV_CHECK_ONLY true
set --erase _rsc_after_dd; set --erase _ry_root_silent_check; set --erase _rsc_other_mode # one by one: fish before 3.2 erases a single name

# ── FISH VERSION CHECK (OLDER FISH LACKS BUILTIN OPTIONS USED BELOW) ──
set -l _fish_ver $FISH_VERSION; set -l _fish_parts (string split '.' -- "$_fish_ver"); set -l _fish_minor (string replace -r '[^0-9].*' '' -- "$_fish_parts[2]"); test -z "$_fish_minor"; and set _fish_minor 0
if not string match -qr '^\d+$' -- "$_fish_parts[1]"; or not string match -qr '^\d+$' -- "$_fish_minor"; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] fish version unparsable: '$_fish_ver'" >&2; exit $EXIT_PREFLIGHT; end
set -l _fish_ok 0
test "$_fish_parts[1]" -gt 3; and set _fish_ok 1
test "$_fish_parts[1]" -eq 3; and test "$_fish_minor" -ge 6; and set _fish_ok 1
if test "$_fish_ok" -eq 0; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] fish 3.6+ required (found: $_fish_ver)" >&2; exit $EXIT_PREFLIGHT; end
set --erase _fish_ver _fish_parts _fish_minor _fish_ok

# ── PATH HARDENING + SUDO WRAPPER (BEFORE FIRST EXTERNAL COMMAND: ID -u) ──
set -l _ry_path_new
for _ry_p in /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin $PATH
    string match -q -- '/*' $_ry_p; or continue # drop empty/relative PATH entries
    not contains -- $_ry_p $_ry_path_new; and set -a _ry_path_new $_ry_p
end
set -gx PATH $_ry_path_new
set --erase _ry_path_new _ry_p
function sudo --description "Pin sudo(8): a user's sudo function or alias (config.fish, autoload) never wraps a privileged call"; if test -t 0; command sudo $argv </dev/null; else; command sudo $argv; end; end # before any sudo call; a defined function is never autoloaded; sudo (use_pty) puts a terminal on its stdin in raw mode and hands each key, Ctrl-C included, to the command it runs; a password prompt reads /dev/tty
command -q id; or begin; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] GNU coreutils id(1) required (resolves UID before privilege checks)" >&2; exit $EXIT_PREFLIGHT; end # first external command
set -g _MY_UID (command id -u)

# ── BAIL PRIMITIVES: _ry_exit + _set_exit + HANDLER ERASE + LOG/DIR REMOVAL + ROOT USAGE ──
function _ry_erase_handlers --description "Erase signal/exit handler functions"; functions -e _cleanup_startup _cleanup _cleanup_on_exit 2>/dev/null; end
function _ry_rm_new_dirs --description "Remove the empty log dirs and ~/ry-install this run created"
    set -l _d # deepest first: rmdir takes its operands in order
    test "$_RY_LOGDIR_NEW" = true; and set -a _d "$LOG_DIR"
    test "$_RY_LOGROOT_NEW" = true; and set -a _d "$_RY_HOME_DIR/logs" # backups/ is ry-install's: never created or removed here
    test "$_RY_HOME_NEW" = true; and set -a _d "$_RY_HOME_DIR"; set -q _d[1]; or return 0
    for _try in 1 2 3 4 5; command rmdir -- $_d 2>/dev/null; test $status -lt 128; and break; end # a non-empty dir stays; a signal-killed try is redone
end
function _ry_rm_log --description "Remove this run's empty JSONL logs under any name, redone when a signal killed the rm"
    test -n "$LOG_DIR"; and test -n "$TIMESTAMP"; or return 0
    for _try in 1 2 3 4 5
        set -l _e; for _f in $LOG_DIR/*-$TIMESTAMP.jsonl; test -s "$_f"; or set -a _e "$_f"; end # PID-scoped: a rename leaves two names
        set -q _e[1]; or break; command rm -f -- $_e 2>/dev/null # a storm can kill an rm
    end
end
function _ry_exit --argument-names code --description "Set bail sentinel and exit"
    test -z "$code"; and set code 0
    string match -qr '^\d+$' -- "$code"; or set code $EXIT_FAIL # non-numeric breaks footer printf %d
    if set -q -g _RY_INSTALL_BAILING; and test "$_RY_INSTALL_BAILING" = true; exit $code; end
    set -g _CLEANUP_DONE true; set -g _RY_INSTALL_BAILING true
    if not set -q -g _RY_HEADER_WRITTEN; and not set -q -g _RY_LOG_WRITTEN # this run's globals: a universal must not pick the branch
        _ry_rm_log # nothing was written to it
        _ry_rm_new_dirs # only the empty dirs this run created
    else
        _dc_settle # its records precede the footer
        _write_footer "$code" bail
    end
    set -q -g _RY_DO_CLEANUP_OURS; and _do_cleanup # ours only: a probe would autoload a user's
    exit $code # handlers kept: a signal here keeps the exit code
end
function _set_exit --argument-names _code --description "Set both _RY_EXIT_CODE and _INTENDED_EXIT_CODE"; set -g _RY_EXIT_CODE $_code; set -g _INTENDED_EXIT_CODE $_code; end
function _ry_root_usage --description "Root-guard usage error: print help + msg to stderr, exit EXIT_USAGE"; _ry_show_help >&2; echo "[ERR] $argv" >&2; _ry_exit $EXIT_USAGE; end # msg last: the help alone fills a terminal of 24 rows

# ── ROOT GUARD + COLOR/TTY + FISH FEATURE CHECK + UNIVERSAL-STATE GUARD ──
if not string match -qr '^\d+$' -- "$_MY_UID"; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] id -u returned non-numeric value: '$_MY_UID' — cannot determine user identity" >&2; _ry_exit $EXIT_PREFLIGHT; end
if test "$_MY_UID" -eq 0
    if test "$_RY_ARGV_CHECK_ONLY" = true; _ry_exit $EXIT_PREFLIGHT; end # --check + valid mode: silent, 3 = cannot probe
    set -l _rg_msgout (begin; argparse --name=(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' (command basename -- (status filename | string collect) | string collect)) $_RY_ARGPARSE_SPEC -- (string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' $argv) 2>&1 >/dev/null; echo "@@RC@@$status"; end) # parity argparse in a cmdsub block; parent argv intact
    set -l _rg_prc 0; set -l _rg_msg ""
    for _rg_l in $_rg_msgout
        if string match -q '@@RC@@*' -- "$_rg_l"; set _rg_prc (string replace '@@RC@@' '' -- "$_rg_l"); else if test -z "$_rg_msg"; set _rg_msg (string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_rg_l" | string trim --); end
    end
    set -l _rg_state (begin; argparse --name=ry-verify $_RY_ARGPARSE_SPEC -- $argv 2>/dev/null; for _rg_p in $argv; echo "@@LEFT@@"(string escape -- $_rg_p); end; end) # one @@LEFT@@ per leftover; display-only
    set -l _rg_left
    for _rg_l in $_rg_state
        string match -q '@@LEFT@@*' -- "$_rg_l"; and set -a _rg_left "$_rg_l"
    end
    if test "$_rg_prc" -ne 0; test -n "$_rg_msg"; or set _rg_msg "Invalid arguments: "(string join ' ' -- (string escape -- $argv | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?')); _ry_root_usage "$_rg_msg"; end
    if test (count $_rg_left) -gt 0; set -l _rg_disp (string replace -r -- '^@@LEFT@@' '' $_rg_left | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?'); _ry_root_usage "Unexpected positional argument(s): "(string join ' ' -- $_rg_disp); end
    echo "[ERR] "(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' (command basename -- (status filename | string collect) | string collect))" must not run as root — run as your normal user; sudo is invoked internally" >&2
    _ry_exit $EXIT_USAGE
end
set -g _RY_NO_COLOR false
test "$TERM" = dumb; and set -g _RY_NO_COLOR true
set -q NO_COLOR; and test -n "$NO_COLOR"; and set -g _RY_NO_COLOR true # no-color.org: non-empty value disables color
if not status test-feature regex-easyesc; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] fish feature regex-easyesc is off — JSONL escaping needs it (drop no-regex-easyesc from fish_features)" >&2; _ry_exit $EXIT_PREFLIGHT; end
set -l _ry_iu (set -U -n | string match -r -- $_ry_irx); set --erase _ry_irx # set -q sees a universal: refuse it
if set -q _ry_iu[1]; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] fish universal variable(s) named like internal state: $_ry_iu — clear with: set --erase -U $_ry_iu" >&2; _ry_exit $EXIT_PREFLIGHT; end
set --erase _ry_iu

# ── TMP ROOT (PINNED /tmp) + COREUTILS + FINDMNT + AWK + GREP PROBES ──
set -gx TMPDIR /tmp # pin tmp to /tmp; shadows an inherited or universal TMPDIR
set -gx SYSTEMD_COLORS 0 # an exported SYSTEMD_COLORS=1 colors a pipe too: systemctl --version and list-unit-files would not parse
set -g _RY_SELF (string escape -- (string replace -r -- '^(?!.*/)' ./ (status filename | string collect) | string collect)); test -x (status filename | string collect); or set -g _RY_SELF "fish $_RY_SELF" # this script as a printed command names it: as invoked, and with fish where the execute bit is missing; set before the cd below, as the path can be relative
set -g _RY_SELF_PATH (path resolve -- (status filename | string collect) | string collect) # absolute, for the digest _ir_run_identity logs after that cd
if not command -q true; or not command -q test; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] GNU coreutils true(1) and test(1) required (every sudo -n probe runs them)" >&2; _ry_exit $EXIT_PREFLIGHT; end
if not command -q find; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] GNU findutils find(1) required (boot-entry, drop-in, and stray enumeration)" >&2; _ry_exit $EXIT_PREFLIGHT; end
builtin cd / # a command such as find fails when it cannot return to the directory it starts in: the user may not enter root's /root, nor root a FUSE mount of the user's own
if not command find /dev/null -maxdepth 0 -printf '' 2>/dev/null; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] find(1) lacks -maxdepth/-printf (need GNU findutils; busybox/uutils not supported)" >&2; _ry_exit $EXIT_PREFLIGHT; end
set -l _cu_missing; for _cu in basename cat chmod cp dirname env head mkdir mktemp mv readlink rm rmdir seq sha256sum sleep tail tee tr truncate uname wc; command -q $_cu; or set -a _cu_missing "$_cu(1)"; end
if set -q _cu_missing[1]; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] GNU coreutils $_cu_missing required (used by the JSONL log and the probes)" >&2; _ry_exit $EXIT_PREFLIGHT; end # gated here: fish skips the body of an if not whose command is missing, so the checks below would never fire; install(1) and touch(1) are probed where they run
set --erase _cu _cu_missing
if not command -q stat; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] GNU coreutils stat(1) required (used for mode/owner verification)" >&2; _ry_exit $EXIT_PREFLIGHT; end
if not command -q date; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] GNU coreutils date(1) required (used for log names and timestamps)" >&2; _ry_exit $EXIT_PREFLIGHT; end
if not string match -qr '^[+-]\d{4}$' -- (command date '+%z' 2>/dev/null); test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] date(1) lacks %z timezone offset support (need GNU coreutils ≥ 8.x; rejects empty or literal-%z output)" >&2; _ry_exit $EXIT_PREFLIGHT; end
if not command -q timeout; or not command timeout --foreground --kill-after=1 1 true 2>/dev/null; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] GNU coreutils timeout(1) with --foreground and --kill-after required (bounds the user-manager, pactl, nmcli, nft, and pacman probes)" >&2; _ry_exit $EXIT_PREFLIGHT; end
if not command -q findmnt; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] util-linux findmnt(8) required (root UUID, fstype, and mount-option probes)" >&2; _ry_exit $EXIT_PREFLIGHT; end
if test "$_RY_ARGV_CHECK_ONLY" != true; and begin; not command -q awk; or not command -q grep; end; echo "[ERR] awk(1) and grep(1) required (configuration, fstab, kernel-log, and module checks)" >&2; _ry_exit $EXIT_PREFLIGHT; end # not in --check: its verdict needs neither
if test "$_RY_ARGV_CHECK_ONLY" != true; printf 'a\0b\0' | command env LC_ALL=C awk 'BEGIN { RS = "\0" } END { exit NR != 2 }' 2>/dev/null; or begin; echo "[ERR] awk(1) cannot split text at NUL bytes, so settings would read as missing (need GNU awk or mawk; busybox not supported)" >&2; _ry_exit $EXIT_PREFLIGHT; end; end

# ── TIMESTAMPS + HOME + LOG_DIR + MV -T PROBE ──
set -l _ry_now (command env LC_ALL=C date '+%Y-%m-%d|%Y%m%d-%H%M%S%z'); set -l _ry_dt (string split -m1 '|' -- "$_ry_now"); set -g DATE_LABEL $_ry_dt[1]; set -g TIMESTAMP (string join -- '-' $_ry_dt[2] $fish_pid); set --erase _ry_now _ry_dt
if test -z "$HOME"; or not string match -q -- '/*' "$HOME"; or not test -d "$HOME"; or string match -qr -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' "$HOME" # a control character or a raw byte (fish 3's code point past U+10FFFF, too) would reach every printed path
    set -gx HOME (command getent passwd $_MY_UID 2>/dev/null | command head -n 1 | command awk -F: '{print $6}')
    if test -z "$HOME"; or not string match -q -- '/*' "$HOME"; or not test -d "$HOME"; or string match -qr -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' "$HOME"; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] Cannot determine HOME directory" >&2; _ry_exit $EXIT_PREFLIGHT; end
end
set -l _ry_home (string trim -r -c / -- "$HOME") # trailing slashes only: a trailing space is part of the path
if test -z "$_ry_home"; or not test -d "$_ry_home"; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] HOME '$HOME' resolves to empty/non-directory after normalization: '$_ry_home'" >&2; _ry_exit $EXIT_PREFLIGHT; end
set -gx HOME "$_ry_home"; set --erase _ry_home
set -g _RY_HOME_DIR "$HOME/ry-install"; set -g LOG_DIR "$_RY_HOME_DIR/logs/$DATE_LABEL"; set -g _RY_BACKUP_DIR "$_RY_HOME_DIR/backups"; set -g LOG_FILE "$LOG_DIR/preflight-$TIMESTAMP.jsonl" # backups/: read here, written only by ry-install
set -l _prev_mkdir_umask 022; set -q umask; and set _prev_mkdir_umask $umask # umask var directly; autoloaded umask(1) leaks to stderr
for _ld_try in 1 2 3 4 5 # all of it again while the log is unclaimed: until then a peer's bail can rmdir the new dirs
    for _ld_path in "$_RY_HOME_DIR" "$_RY_HOME_DIR/logs" "$LOG_DIR" # ours only: mkdir and chmod follow a link, so another user's link or directory would steer them; each is closed before the next is looked at, so none is planted behind the look
        test -d "$_ld_path"; or test -L "$_ld_path"; or continue # a link's target can appear later
        set -l _ld_own (command stat -c '%u' -- "$_ld_path" 2>/dev/null) (command stat -L -c '%u' -- "$_ld_path" 2>/dev/null) # the link and its target, as far as they are there: a link can dangle, and a peer's bail can remove the directory meanwhile
        for _ld_uid in $_ld_own; test "$_ld_uid" = "$_MY_UID"; and continue; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] Log tree is not yours (owner uid "(string join / -- $_ld_own)"): $_ld_path" >&2; _ry_exit $EXIT_PREFLIGHT; end
        set -l _pre (command stat -L -c '%a' -- "$_ld_path" 2>/dev/null) # -L: a symlinked directory is judged by its target
        if test "$_ld_path" != "$_RY_HOME_DIR"; test -n "$_pre"; and test "$_pre" != 700; and command chmod -- 00700 "$_ld_path" 2>/dev/null; and set -ga _RY_PERM_FIX_NOTICES "STATE_DIR_PERM_FIX: $_ld_path $_pre""→700"
        else if string match -qr -- '[2367].?$' "$_pre"; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] Log tree parent mode is $_pre (group/world-writable; chmod go-w): $_ld_path" >&2; _ry_exit $EXIT_PREFLIGHT; end
    end
    test -d "$_RY_HOME_DIR"; or set -g _RY_HOME_NEW true # created by this run: ours to chmod, and to rmdir on bail
    test -d "$_RY_HOME_DIR/logs"; or set -g _RY_LOGROOT_NEW true; test -d "$LOG_DIR"; or set -g _RY_LOGDIR_NEW true # likewise each log level
    set -g umask 0077; set -l _ld_made (command mkdir -pv -- "$LOG_DIR" 2>/dev/null); set -g umask $_prev_mkdir_umask # -v: a line per directory made
    set -q _ld_made[1]; and set -g _RY_LOGDIR_NEW true; set -q _ld_made[2]; and set -g _RY_LOGROOT_NEW true; set -q _ld_made[3]; and set -g _RY_HOME_NEW true # those a peer removed after the tests
    command -q install; and command install -m 0600 -- /dev/null "$LOG_FILE" 2>/dev/null; test -f "$LOG_FILE"; and break # claimed: a peer's bail cannot rmdir the dirs now
end
if not test -d "$LOG_DIR"; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] Cannot create log directory: $LOG_DIR" >&2; _ry_exit $EXIT_PREFLIGHT; end
for _ld_path in (test "$_RY_HOME_NEW" = true; and echo "$_RY_HOME_DIR") "$_RY_HOME_DIR/logs" "$LOG_DIR" # read-only contract: create + chmod the log tree only; a pre-existing ~/ry-install is not ours to chmod
    set -l _pre (command stat -L -c '%a' -- "$_ld_path" 2>/dev/null) # -L: chmod follows a symlinked dir, so read the mode it set
    command chmod -- 00700 "$_ld_path" 2>/dev/null # 5 digits: GNU chmod keeps a dir's setgid on '700'
    set -l _post (command stat -L -c '%a' -- "$_ld_path" 2>/dev/null)
    if test -n "$_pre"; and test "$_pre" != "$_post"; set -ga _RY_PERM_FIX_NOTICES "STATE_DIR_PERM_FIX: $_ld_path $_pre""→$_post"; end
    if test "$_post" != 700; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] Log tree directory mode is $_post (expected 700): $_ld_path" >&2; _ry_exit $EXIT_PREFLIGHT; end
end
set --erase _ld_path _ld_uid _ld_try _prev_mkdir_umask
if not test -w "$LOG_DIR"; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] Cannot write to log directory: $LOG_DIR" >&2; _ry_exit $EXIT_PREFLIGHT; end # a read-only mount: mode 700 alone passes the loop above
set -g _RY_MVPROBE_DIR "$LOG_DIR"; set -l _ry_mv_a (command mktemp -p "$LOG_DIR" ".ry-mvprobe.$fish_pid.XXXXXX" 2>/dev/null); set -l _ry_mv_b (command mktemp -p "$LOG_DIR" ".ry-mvprobe.$fish_pid.XXXXXX" 2>/dev/null) # log tree, not /tmp; PID-scoped
if test -z "$_ry_mv_a"; or test -z "$_ry_mv_b"
    command rm -f -- "$_ry_mv_a" "$_ry_mv_b" 2>/dev/null
    test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] mktemp(1) failed — cannot allocate probe files for the mv -T capability check (the log directory is writable; check inode/space limits)" >&2; _ry_exit $EXIT_PREFLIGHT
end
if not command mv -fT -- "$_ry_mv_a" "$_ry_mv_b" 2>/dev/null; command rm -f -- "$_ry_mv_a" "$_ry_mv_b" 2>/dev/null; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] mv(1) lacks -T no-target-directory (need GNU coreutils ≥ 8.x; busybox not supported)" >&2; _ry_exit $EXIT_PREFLIGHT; end # -f: under a umask such as 0277 the probe files are read-only, and on a terminal mv would ask, unseen
command rm -f -- "$_ry_mv_a" "$_ry_mv_b" 2>/dev/null; set --erase _ry_mv_a _ry_mv_b; set -g _RY_MVPROBE_DIR "" # probe done: nothing to sweep

# ── GLOBAL STATE: BOOT/BACKUP TARGETS + AWK FILTERS ──
set -g _RY_BOOT_CRITICAL_DSTS "/boot/loader/loader.conf" "/etc/kernel/cmdline" "/etc/sdboot-manage.conf" "/etc/mkinitcpio.conf"
set -g _RY_BACKUP_TARGETS $_RY_BOOT_CRITICAL_DSTS; set -g _RY_BACKUP_SUFFIX .ry.bak
set -g _RY_PROFILE_USES_WIFI_BACKEND false; set -g _RY_PAC_DIR /var/lib/pacman # pacman's default DBPath, until _ry_pac_dbp reads the one in force
set -g _RY_AWK_EXT4_FILTER '!/^[ \t]*#/ && NF >= 4 && $3 == "ext4" { print $0 }'
set -g _RY_AWK_EXT4_MALFORMED_FILTER '!/^[ \t]*#/ && NF < 4 && $0 ~ /(^|[ \t,])ext4([ \t,]|$)/ { print $0 }'

# ── KERNEL / SYSTEMD STATE PROBES ──
function _kconfig_cache --description "Load /proc/config.gz into _KCONFIG_DATA (lazy; empty when unavailable)"
    if not set -q -g _KCONFIG_LOADED
        if test -f /proc/config.gz; and command -q zcat
            set -g _KCONFIG_DATA (command zcat /proc/config.gz 2>/dev/null)
        else
            set -g _KCONFIG_DATA
        end
        set -g _KCONFIG_LOADED true
    end
    return 0
end
function _ntsync_state --description "Return: builtin|loaded|loaded_nodev|stale|missing"
    _kconfig_cache # list membership avoids a builtin→pipe SIGPIPE
    if contains -- CONFIG_NTSYNC=y $_KCONFIG_DATA
        printf '%s\n' builtin
    else if test -e /sys/class/misc/ntsync; or command grep -q -- '^ntsync ' /proc/modules 2>/dev/null
        test -c /dev/ntsync; and printf '%s\n' loaded; or printf '%s\n' loaded_nodev
    else if test -c /dev/ntsync # a node made by hand: the driver adds and removes its own
        printf '%s\n' stale
    else
        printf '%s\n' missing
    end
    return 0
end
function _unit_state_padded --argument-names unit --description "Return LoadState/ActiveState/UnitFileState as exactly 3 lines" # pads on systemctl error; keeps $rec[1..3] in-bounds
    set -l _v; set -l _rc 127; command -q systemctl; and begin; set _v (command systemctl show --value --property=LoadState,ActiveState,UnitFileState -- "$unit" 2>/dev/null); set _rc $status; end # probe first: fish prints its own not-found error past 2>/dev/null
    if test "$_rc" -ne 0; or test (count $_v) -lt 3; or test -z "$_v[1]"; or test -z "$_v[2]" # a failed call can still print lines; only UnitFileState can be blank, as for a unit without a file
        printf '%s\n' ERR_NO_DATA ERR_NO_DATA ERR_NO_DATA
    else
        printf '%s\n' $_v[1] $_v[2] $_v[3]
    end
end
function _resolve_systemd_ver --description "Cache systemd major version into _RY_SYSTEMD_VER"
    set -q -g _RY_SYSTEMD_VER_TRIED; and return 0
    set -l _v; command -q systemctl; and set _v (command systemctl --version 2>/dev/null | command head -n 1 | string match -rg -- '^systemd (\d+)(?: \(\d+\.(\d+))?')
    if test -n "$_v"
        set -g _RY_SYSTEMD_VER $_v[1]; set -g _RY_SD_SQ 0; set -l _mn (string match -r -- '^\d+' "$_v[2]"; or echo 0)
        switch "$_v[1]"; case 257; test "$_mn" -ge 11; case 258; test "$_mn" -ge 4; case 259; test "$_mn" -ge 1; case '*'; test "$_v[1]" -ge 260; end; and set -g _RY_SD_SQ 1 # systemd-boot drops single quotes, too, from 257.11, 258.4, 259.1, and 260 on
    else
        _log "SYSTEMD_VER_PARSE_FAIL: empty result from systemctl --version"
    end
    set -g _RY_SYSTEMD_VER_TRIED true; return 0
end

# ── JSONL LINE WRITER + FOOTER + CLEANUP FLAGS ──
function _jsonl_write --description "Append one JSONL line to LOG_FILE, whole or not at all (ry-verify --check tees: fish's own write errors stay off stderr)"
    if test "$MODE" = check
        printf '%s\n' "$argv[1]" | command tee -a -i -- "$LOG_FILE" >/dev/null 2>/dev/null; test "$pipestatus[2]" -eq 0 # -i: a terminal Ctrl-C reaches tee too
    else
        printf '%s\n' "$argv[1]" >>"$LOG_FILE" 2>/dev/null
    end; and return 0
    test (command tail -c 1 -- "$LOG_FILE" 2>/dev/null | command wc -l | string trim -- | string collect --allow-empty) = 0; and command truncate -c -s -(command tail -n 1 -- "$LOG_FILE" 2>/dev/null | command wc -c | string trim --) -- "$LOG_FILE" 2>/dev/null # a full disk cut the line short: drop that part, or the footer lands on it
    return 1
end
function _write_footer --argument-names exit_code extra_key --description "Append JSONL footer to LOG_FILE"
    set -q _FOOTER_WRITTEN; and return 0
    test -n "$LOG_FILE"; and test -f "$LOG_FILE"; or return 0
    if not set -q _RY_HEADER_WRITTEN; and not test -s "$LOG_FILE" # signal between the 0600 create and the header: drop the empty file
        set -g _FOOTER_WRITTEN true; set -g _RY_LOG_SUPPRESS_CREATE true; _ry_rm_log; return 0
    end
    set -l _mode_esc (_json_str "$MODE"); set -l _ts (command env LC_ALL=C date $_RY_TS_FMT); set -l _extra ""
    test -n "$extra_key"; and set _extra ",\""(_json_str "$extra_key")"\":true"; set -l _gen_fail 0; set -q VERIFY_GEN_FAIL; and set _gen_fail $VERIFY_GEN_FAIL
    block --local; set -g _FOOTER_WRITTEN true # after every fork but the write's own: one footer at most; block: a signal waits until it is written
    _jsonl_write (printf '{"ts":"%s","event":"footer","mode":"%s","exit_code":%d,"pass":%d,"fail":%d,"warn":%d,"gen_fail":%d%s}' "$_ts" "$_mode_esc" "$exit_code" "$VERIFY_OK" "$VERIFY_FAIL" "$VERIFY_WARN" "$_gen_fail" "$_extra")
    test "$status" -ne 0; and not set -q _RY_LOG_WRITE_FAIL; and set -g _RY_LOG_WRITE_FAIL true
end
set -g _CLEANUP_DONE false; set -g _RY_SETTLE_DONE false

# ── CLEANUP ORCHESTRATION: CHILDREN → GLOBALS ──
function _dc_erase_globals --description "_do_cleanup sub: Erase cached globals"
    set --erase _KCONFIG_DATA _KCONFIG_LOADED _RY_ESP_PATH _RY_BOOT_PATH; set --erase _RY_ESP_TRIED _RY_BOOT_TRIED; set --erase _RY_SYSTEMD_VER _RY_SYSTEMD_VER_TRIED _RY_SD_SQ
    set --erase _RY_PROFILE_USES_WIFI_BACKEND _RY_ESP_FALLBACK _RY_ESP_REFUSED _RY_ESP_VIA _RY_BOOT_VIA _RY_GEN_LACKS; set --erase _RY_SYSCTL_BAD_ENTRIES _RY_ENVD_BAD_ENTRIES _RY_FSTAB_NO_JOURNAL _RY_MKI_DUP_WARNED _RY_PAC_STALLED; set --erase _RY_KLOG _RY_KLOG_STATE _RY_KLOG_WHY _RY_SELF_PATH
end
command -q pgrep; and set -g _RY_STARTUP_KIDS (command pgrep -P "$fish_pid" 2>/dev/null) # config.fish and conf.d jobs are the user's: never reaped
function _dc_own_kids --description "_dc_kill_children sub: Print this run's child PIDs, startup-file jobs excluded"
    set -l _ks; for _try in 1 2 3 4 5; set _ks (command pgrep -P "$fish_pid" 2>/dev/null); test $status -lt 128; and break; end # a signal-killed pgrep is redone: its empty answer would leave the sudo keepalive
    for _k in $_ks; contains -- $_k $_RY_STARTUP_KIDS; or printf '%s\n' $_k; end
end
function _dc_kill_children --description "_dc_settle sub: Reap child PIDs (TERM → bounded grace → KILL)"
    command -q pgrep; and command -q kill; or return 0 # only pgrep tells this run's children from startup-file jobs
    set -l _kids (_dc_own_kids); set -q _kids[1]; or return 0 # no children → skip TERM/grace/KILL
    command kill -TERM -- $_kids 2>/dev/null
    set -l _grace 5 # 0.1 s polls
    for _gi in (command seq $_grace)
        set _kids (_dc_own_kids); set -q _kids[1]; or return 0
        command sleep 0.1 </dev/null 2>/dev/null
    end
    set _kids (_dc_own_kids); set -q _kids[1]; or return 0 # no children: skip KILL
    not set -q _FOOTER_WRITTEN; and _log "CLEANUP_CHILDREN_KILL: children of pid $fish_pid outlived the SIGTERM grace — sending SIGKILL"
    command kill -KILL -- $_kids 2>/dev/null
end

# ── CLEANUP: SETTLE + TOP-LEVEL ORCHESTRATOR (_dc_settle → _do_cleanup) ──
function _dc_settle --description "Reap children once, ahead of the footer"
    test "$_RY_SETTLE_DONE" = true; and return 0
    _dc_kill_children # defensive: fish runs handlers only after the foreground job exits
    set -g _RY_SETTLE_DONE true # last: a signal mid-settle redoes it (re-entry safe)
end
function _do_cleanup --description "Top-level cleanup: reap children → globals"
    _dc_settle # no-op when the footer path settled first
    _dc_erase_globals
end
set -g _RY_DO_CLEANUP_OURS true # _ry_exit runs _do_cleanup only once it is this one

# ── VERIFY COUNTERS + TEARDOWN + SIGNAL/EXIT HANDLERS ──
set -g VERIFY_OK 0; set -g VERIFY_FAIL 0; set -g VERIFY_WARN 0; set -g VERIFY_GEN_FAIL 0
function _vt_reset --description "Zero VERIFY_* for a new section; _RY_VT_CARRY keeps the dropped rows until _vt_fold"
    set -q _RY_VT_CARRY[4]; or set -g _RY_VT_CARRY 0 0 0 0
    set -g _RY_VT_SUM (math $_RY_VT_CARRY[1] + $VERIFY_OK) (math $_RY_VT_CARRY[2] + $VERIFY_FAIL) (math $_RY_VT_CARRY[3] + $VERIFY_WARN) (math $_RY_VT_CARRY[4] + $VERIFY_GEN_FAIL) # one statement: a fold mid-move reads it
    set -g _RY_VT_CARRY $_RY_VT_SUM; set -g VERIFY_OK 0; set -g VERIFY_FAIL 0; set -g VERIFY_WARN 0; set -g VERIFY_GEN_FAIL 0; set --erase _RY_VT_SUM
end
function _vt_fold --description "_teardown and _ry_verify_all sub: Fold the reset carry into VERIFY_* (re-entrant mid-move)"
    set -q _RY_VT_SUM[4]; or begin; set -q _RY_VT_CARRY[4]; or return 0; set -g _RY_VT_SUM (math $VERIFY_OK + $_RY_VT_CARRY[1]) (math $VERIFY_FAIL + $_RY_VT_CARRY[2]) (math $VERIFY_WARN + $_RY_VT_CARRY[3]) (math $VERIFY_GEN_FAIL + $_RY_VT_CARRY[4]); end # set: a move was cut short
    set -g VERIFY_OK $_RY_VT_SUM[1]; set -g VERIFY_FAIL $_RY_VT_SUM[2]; set -g VERIFY_WARN $_RY_VT_SUM[3]; set -g VERIFY_GEN_FAIL $_RY_VT_SUM[4]; set --erase _RY_VT_CARRY _RY_VT_SUM
end
function _teardown --argument-names mode --description "Unified cleanup: footer, resources"
    set -l _code 0 # validate argv[2] numeric before footer
    test (count $argv) -ge 2; and string match -qr '^\d+$' -- "$argv[2]"; and set _code $argv[2]
    switch "$mode"
        case signal
            _dc_settle # reap records precede the footer
            _vt_fold; _write_footer "$_code" interrupted; _do_cleanup
        case exit
            _dc_settle # its records precede the footer
            _write_footer "$_code" ""; _do_cleanup
        case '*'
            _err "BUG: _teardown called with unknown mode '$mode'"; return 1
    end
end
function _cleanup --on-signal INT --on-signal TERM $_RY_ON_HUP --on-signal ABRT --description "Signal handler for INT/TERM/HUP/ABRT" # 128+N per signal; no QUIT: fish keeps SIGQUIT at SIG_IGN, so a handler would never run; a command that dies of it, as from Ctrl-\, ends fish at once, with 131
    test "$_CLEANUP_DONE" = true; and return 0
    set -g _CLEANUP_DONE true; set -l _sig_label SIG$argv[1]; string match -q 'SIG*' -- "$argv[1]"; and set _sig_label "$argv[1]"
    test -z "$argv[1]"; and set _sig_label exit
    set -q _RY_HEADER_WRITTEN; and not set -q _FOOTER_WRITTEN; and _log "WARN: Caught $_sig_label — cleaning up..." # JSONL first, like _msg
    set -l _sig_silent false # --check stays stderr-silent even before argparse sets MODE
    test "$MODE" = check; and set _sig_silent true
    set -q _RY_ARGV_CHECK_ONLY; and test "$_RY_ARGV_CHECK_ONLY" = true; and set _sig_silent true # any MODE: main pins verify before argparse
    if not set -q _RY_OUTPUT_BROKEN; and test "$_sig_silent" = false
        echo "" >&2
        echo "[WARN] Caught $_sig_label — cleaning up..." >&2
    end
    set -l _sig_name (string replace -r '^SIG' '' -- "$_sig_label"); set -l _sig_exit ""
    for _sm in HUP:129 INT:130 TERM:143 ABRT:134 # 128+N per signal
        string match -q "$_sig_name:*" -- $_sm; and set _sig_exit (string split ':' -- $_sm)[2]; and break
    end
    if test -z "$_sig_exit"
        _log "CLEANUP_UNKNOWN_SIGNAL: argv[1]='$argv[1]' fallback_exit=130"; set _sig_exit 130
    end
    _teardown signal $_sig_exit
    set -q _RY_HEADER_WRITTEN; or set -q _RY_LOG_WRITTEN; or begin; _ry_rm_log; _ry_rm_new_dirs; end # nothing logged: its empty log and dirs go
    string match -qr '^[A-Z]+$' -- "$_sig_name"; and exec /bin/sh -c "kill -$_sig_name \$\$; exit $_sig_exit" 2>/dev/null # fish swallows handler exit status: sh re-raises 128+N; 2>/dev/null: bash also warns of an LC_ALL locale that is not installed
    _ry_erase_handlers; exit $_sig_exit # fallback: fish exits with the interrupted job's status, not 128+N
end
functions -e _cleanup_startup # _cleanup now owns INT/TERM/HUP/ABRT
function _cleanup_on_exit --on-event fish_exit --description "Exit handler: ensure cleanup runs on fish_exit"
    set -l _exit_status $status
    if set -q _INTENDED_EXIT_CODE
        set _exit_status $_INTENDED_EXIT_CODE
    end
    test "$_CLEANUP_DONE" = true; and return 0
    _teardown exit $_exit_status
end

# ── EMBEDDED CONFIG: DESTINATIONS (_content_ FNS, DEPLOY ORDER) ──
set -g SYSTEM_DESTINATIONS \
    "/boot/loader/loader.conf" "/etc/kernel/cmdline" "/etc/sdboot-manage.conf" "/etc/mkinitcpio.conf" \
    "/etc/systemd/resolved.conf.d/99-cachyos-resolved.conf" "/etc/systemd/logind.conf.d/99-cachyos-logind.conf" \
    "/etc/systemd/system/NetworkManager-dispatcher.service.d/logging.conf" "/etc/NetworkManager/conf.d/99-cachyos-nm.conf" \
    "/etc/iw-regdomain" "/etc/bluetooth/main.conf" "/etc/nftables.conf" "/etc/default/cpupower-service.conf" \
    "/etc/sysctl.d/95-ry-overrides.conf" "/etc/udev/rules.d/99-ry-perf.rules" "/etc/modprobe.d/60-ry-modules.conf"
set -g USER_DESTINATIONS "$HOME/.config/environment.d/10-environment.conf" "$HOME/.config/MangoHud/MangoHud.conf" "$HOME/.config/wireplumber/wireplumber.conf.d/51-ry-bluez-roles.conf"
set -l _ry_dst_count (count $SYSTEM_DESTINATIONS $USER_DESTINATIONS)
if test "$_ry_dst_count" -ne "$_RY_MANAGED_FILE_COUNT"; test "$_RY_ARGV_CHECK_ONLY" != true; and echo "[ERR] _RY_MANAGED_FILE_COUNT drift: declared=$_RY_MANAGED_FILE_COUNT computed=$_ry_dst_count" >&2; _ry_exit $EXIT_PREFLIGHT; end
set --erase _ry_dst_count

# ── EMBEDDED DATA: BOOT LOADER KEYS + KERNEL_PARAMS + MKINITCPIO ──
set -g LOADER_DEFAULT "@saved"; set -g LOADER_TIMEOUT 0; set -g LOADER_CONSOLE_MODE keep; set -g LOADER_EDITOR no
set -g SDBOOT_DEFAULT_ENTRY manual; set -g SDBOOT_OVERWRITE yes; set -g SDBOOT_REMOVE_EXISTING yes; set -g SDBOOT_REMOVE_OBSOLETE yes
set -g KERNEL_PARAMS amd_pstate=active btusb.enable_autosuspend=n fsck.mode=force fsck.repair=yes iommu=pt ipv6.disable=1 mt7925e.disable_aspm=1 nowatchdog \
    nvme_core.default_ps_max_latency_us=0 pcie_aspm.policy=performance processor.max_cstate=1 quiet split_lock_detect=off usbcore.autosuspend=-1 zswap.enabled=0
set -g MKINITCPIO_MODULES amdgpu
set -g MKINITCPIO_HOOKS base systemd autodetect microcode modconf kms keyboard sd-vconsole block filesystems fsck
set -g MKINITCPIO_COMPRESSION zstd; set -g MKINITCPIO_COMPRESSION_OPTIONS -3 # mkinitcpio prepends -T0 for zstd

# ── EMBEDDED DATA: SERVICE KEYS ──
set -g RESOLVED_MDNS no; set -g RESOLVED_LLMNR no
set -g NM_DISPATCHER_LOGLEVELMAX notice # drop info-level dispatcher spam, keep notice+
set -g COUNTRY US
set -g LOGIND_IGNORE_KEYS HandlePowerKey HandlePowerKeyLongPress HandleSuspendKey HandleSuspendKeyLongPress HandleHibernateKey HandleHibernateKeyLongPress HandleRebootKey HandleRebootKeyLongPress
set -g NM_WIFI_BACKEND wpa_supplicant; set -g NM_WIFI_POWERSAVE 2; set -g NM_LOG_LEVEL WARN # Wi-Fi PS off: MT7925/mt76 PS causes latency spikes
set -g CPUPOWER_GOVERNOR powersave # CPPC floor at the lowest nonlinear level; EPP performance steers the firmware
set -g BT_AUTO_ENABLE true; set -g BT_FAST_CONNECTABLE true; set -g BT_RECONNECT_ATTEMPTS 3 # adapter auto-power-on; paired-sink reconnect retries
set -g WP_BLUEZ_ROLES a2dp_sink a2dp_source bap_sink bap_source # WirePlumber bluez5.roles; no hfp_*/hsp_*: no headset profile
set -g _RY_BLUEZ_ROLES hsp_hs hsp_ag hfp_hf hfp_ag a2dp_sink a2dp_source bap_sink bap_source bap_bcast_sink bap_bcast_source asha_sink # role names PipeWire parses
set -g GPU_DPM_LEVEL high # gfx1151 DPM; high pins clocks, gating stays active
set -g _RY_DPM_LEVELS auto low high manual profile_standard profile_min_sclk profile_min_mclk profile_peak # power_dpm_force_performance_level levels; amdgpu's write parser also takes profile_exit, which only leaves a profile_* level, and perf_determinism, which this APU's driver refuses: excluded
set -g EPP_PREFERENCE performance; set -g _RY_EPP_LEVELS default performance balance_performance balance_power power # accepted set; udev-pinned per CPU; the global dynamic_epp of 7.1, 7.2, and 6.18 LTS from 6.18.52 blocks it
set -g EXPECTED_SCALING_DRIVER amd-pstate-epp # scaling_driver under amd_pstate=active
set -g BLACKLIST_AMDXDNA false # false + iommu=pt enables the NPU

# ── EMBEDDED DATA: ENV_VARS + SYSCTL_VALUES ──
set -g ENV_VARS "DXVK_LOG_LEVEL=none" "GSK_RENDERER=gl" "MANGOHUD=1" "MANGOHUD_DLSYM=1" "MESA_SHADER_CACHE_MAX_SIZE=16G" "POWERDEVIL_NO_DDCUTIL=1" "PROTON_LOCAL_SHADER_CACHE=1" \
    "RADV_PERFTEST=nggc,nircache" "SDL_GAMECONTROLLER_IGNORE_DEVICES=0x3434/0x0e20,0x3434/0xd030,0x3434/0x0b00" "VKD3D_DEBUG=none" "VKD3D_SHADER_DEBUG=none" "WINEDEBUG=-all"
set -g SYSCTL_VALUES "kernel.nmi_watchdog=0" "net.core.default_qdisc=fq" "net.ipv4.tcp_congestion_control=bbr" "net.ipv4.tcp_notsent_lowat=16384" "net.ipv4.tcp_slow_start_after_idle=0" \
    "vm.compaction_proactiveness=0" "vm.max_map_count=2147483642" "vm.watermark_boost_factor=0" "vm.watermark_scale_factor=125"

# ── EMBEDDED DATA: PACKAGES (ADD / DEL / VULKAN) ──
set -g PKGS_ADD \
    nvme-cli cachyos-gaming-meta cachyos-gaming-applications cachyos-benchmarker lib32-mesa mkinitcpio-firmware fd sd dust procs \
    bottom htop lm_sensors rtkit realtime-privileges pipewire-jack nftables pacman-contrib # pacman-contrib: pactree + paccache
set -g PKGS_DEL plymouth cachyos-plymouth-bootanimation cachyos-plymouth-theme breeze-plymouth plymouth-kcm micro cachyos-micro-settings cachy-update kdeconnect
set -g EXPECTED_VULKAN_PKGS vulkan-radeon lib32-vulkan-radeon # chwd Vulkan drivers; a missing one becomes a -Syu target

# ── EMBEDDED DATA: UNITS (MASK / EXPECTED) + CPU MATCH ──
set -g MASK ananicy-cpp.service power-profiles-daemon.service NetworkManager-wait-online.service avahi-daemon.service avahi-daemon.socket ufw.service \
    sleep.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target # avahi+resolved: mDNS off by design; ufw: nft owns the ruleset
set -g EXPECTED_SERVICES fstrim.timer NetworkManager.service cpupower.service nftables.service bluetooth.service # enabled in phase 4
set -g EXPECTED_CPU_MATCH "Ryzen AI Max"

# ── RUNTIME INIT: ROOT UUID + ROOT LAYOUT + CACHE PRECOMPUTE ──
function _ir_resolve_root_uuid --description "_init_runtime sub: Cache root UUID into _ROOT_UUID"
    set -g _ROOT_UUID; set -l _fm_rc 127 # probe first: fish prints its own not-found error past 2>/dev/null
    command -q findmnt; and begin; set -g _ROOT_UUID (command findmnt -f -no UUID / 2>/dev/null); set _fm_rc $status; end; test "$_fm_rc" -eq 0; or set -g _ROOT_UUID # what a failed call prints is no answer
    set -l _reason "findmnt failed (rc=$_fm_rc)"; test "$_fm_rc" -eq 0; and set _reason "findmnt returned no UUID"; test "$_fm_rc" -eq 127; and set _reason "findmnt absent"
    if test -n "$_ROOT_UUID"; and not string match -qr '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\z' -- "$_ROOT_UUID"
        set _reason "invalid UUID shape (got: $_ROOT_UUID)"
        set -g _ROOT_UUID # reset, not erased: no universal surfaces
    end
    test -n "$_ROOT_UUID"; and begin; _log "ROOT_UUID_OK: uuid=$_ROOT_UUID"; return 0; end
    switch "$MODE"
        case check
            _log "ROOT_UUID_UNAVAILABLE: $_reason (silent for --check)"; _pre_dispatch_exit $EXIT_PREFLIGHT
        case verify
            _warn "Cannot detect root UUID ($_reason) — exact root=UUID match in /etc/kernel/cmdline skipped, and the one in the boot entries too; other checks continue"
            _log "ROOT_UUID_UNAVAILABLE: $_reason — verify continues with a generic root=UUID presence check in /etc/kernel/cmdline, and none in the boot entries"
        case '*'
            _log "ROOT_UUID_UNAVAILABLE: mode=$MODE reason=$_reason — non-fatal for this mode"
    end
end
function _ir_warn_root_layout --description "_init_runtime sub: --verify: WARN on a root ry-install refuses: btrfs subvolume, ZFS, device-mapper, md RAID; and on one that findmnt does not describe"
    command -q findmnt; or return 0
    set -l _fst (command findmnt -f -no FSTYPE / 2>/dev/null); or set _fst; set -l _fsr (command findmnt -f -no FSROOT / 2>/dev/null); or set _fsr
    set -l _src (command findmnt -f -nvo SOURCE / 2>/dev/null); or set _src; set -l _dev; set -l _what # -v: no [/subvolume] suffix
    string match -q -- '/dev/*' "$_src"; and command -q realpath; and set _dev (command realpath -e -- "$_src" 2>/dev/null)
    test -n "$_dev"; or set _dev "$_src" # realpath absent or failed: judge the source as named, as ry-install
    if contains -- "$_fst" btrfs ''; and test -n "$_fst$_fsr" -a "$_fsr" != / # findmnt can fail for one of the two: only a root of / settles it
        set -l _sv "$_fsr"; test -n "$_sv"; or set _sv "(name unread)"; set _what "btrfs subvolume $_sv"
    else if test "$_fst" = zfs
        set _what "ZFS dataset $_src"
    else if string match -qr -- '^/dev/(dm-|md|mapper/)' "$_dev" # device-mapper (LUKS, LVM) or md RAID; a plain partition or loop device passes
        set -l _on "$_src"; test "$_dev" = "$_src"; or set _on "$_src ($_dev)" # the resolved node only where it differs from the source
        set _what "on $_on"
    else if not string match -qr -- '^/dev/[^/]+\z' "$_dev"; or test -z "$_fst$_fsr" # no source, one outside /dev, an unresolved LVM link, or neither type nor root: nothing is ruled out
        _warn "Cannot tell the layout of the root filesystem (findmnt: type '$_fst', root '$_fsr', source '$_src') — ry-install refuses to deploy on it"
        _log "ROOT_LAYOUT_UNREAD: fstype=$_fst fsroot=$_fsr source=$_src"; return 0
    end
    if test -z "$_what" # the probes of ry-install's _ir_check_root_layout, which refuses to deploy on each
        set -l _un; test -n "$_fst"; or set -a _un FSTYPE; test -n "$_src"; or set -a _un SOURCE; test "$_fst" = btrfs; and test -z "$_fsr"; and set -a _un FSROOT; set -q _un[1]; or return 0
        _warn "Root layout unverified (findmnt gives no "(string join ', ' -- $_un)" for /) — ry-install refuses a btrfs subvolume, ZFS, device-mapper, and md RAID root"; _log "ROOT_LAYOUT_UNREAD: fstype=$_fst fsroot=$_fsr source=$_src"; return 0
    end
    _warn "Root is $_what — ry-install refuses to deploy on it: the boot configuration rows compare against a cmdline or HOOKS ry-install does not support on this root"
    _log "ROOT_LAYOUT_UNSUPPORTED: fstype=$_fst fsroot=$_fsr source=$_src dev=$_dev"
end
function _ir_precompute_caches --description "_init_runtime sub: Precompute the Wi-Fi-backend cache"
    set -g _RY_PROFILE_USES_WIFI_BACKEND false
    for _d in $SYSTEM_DESTINATIONS
        if string match -q '*nm.conf' -- "$_d"; set -g _RY_PROFILE_USES_WIFI_BACKEND true; break; end
    end
end

# ── RUNTIME INIT: INVARIANT VALIDATION ──
function _ir_validate_counts --description "_init_runtime sub: Refuse to run when array counts drift from expected"
    set -l _expect \
        KERNEL_PARAMS:15 \
        MKINITCPIO_HOOKS:11 \
        MKINITCPIO_MODULES:1 \
        LOGIND_IGNORE_KEYS:8 \
        WP_BLUEZ_ROLES:4 \
        ENV_VARS:12 \
        SYSCTL_VALUES:9 \
        PKGS_ADD:18 \
        PKGS_DEL:9 \
        MASK:11 \
        EXPECTED_VULKAN_PKGS:2 \
        EXPECTED_SERVICES:5 \
        _RY_ARGPARSE_SPEC:5 \
        _RY_BOOT_CRITICAL_DSTS:4 \
        _RY_BACKUP_TARGETS:4 \
        SYSTEM_DESTINATIONS:15 \
        USER_DESTINATIONS:3 \
        MKINITCPIO_COMPRESSION_OPTIONS:1 # drift tripwires; sync arrays + docs on change
    for _kv in $_expect
        set -l _parts (string split -m1 ':' -- "$_kv"); set -l _name $_parts[1]; set -l _want $_parts[2]; set -l _got (count $$_name)
        if test "$_got" -ne "$_want"; _err_loud "$_name count drift: got=$_got expected=$_want — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
end
function _ir_validate_keys --description "_init_runtime sub: Refuse to run on out-of-domain embedded keys and tokens; warn on dual-stack"
    for _k in BT_AUTO_ENABLE BT_FAST_CONNECTABLE BLACKLIST_AMDXDNA
        if not contains -- "$$_k" true false; _err_loud "$_k must be true|false (got: "(string escape -- "$$_k")") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _k in SDBOOT_OVERWRITE SDBOOT_REMOVE_EXISTING SDBOOT_REMOVE_OBSOLETE RESOLVED_MDNS RESOLVED_LLMNR
        if not contains -- "$$_k" yes no; _err_loud "$_k must be yes|no (got: "(string escape -- "$$_k")") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _k in LOADER_TIMEOUT BT_RECONNECT_ATTEMPTS
        if not string match -qr '^\d+\z' -- "$$_k"; _err_loud "$_k must be a non-negative integer (got: "(string escape -- "$$_k")") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    if not string match -qr '^[1-3]\z' -- "$NM_WIFI_POWERSAVE"; _err_loud "NM_WIFI_POWERSAVE must be 1|2|3 (got: "(string escape -- "$NM_WIFI_POWERSAVE")") — refusing to run (NetworkManager.conf accepts no other wifi.powersave value)"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    if not string match -qr '^[A-Z][A-Z]\z' -- "$COUNTRY"; _err_loud "COUNTRY must be an ISO-3166-1 alpha-2 code (got: "(string escape -- "$COUNTRY")") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    if string match -qr '^(AA|Q[M-Z]|X[A-Z]|ZZ)\z' -- "$COUNTRY"; _err_loud "COUNTRY '$COUNTRY' is in the ISO-3166-1 user-assigned/reserved range (AA, QM-QZ, XA-XZ, ZZ) — not a real country code; would silently fall back to world regdomain; refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    if not contains -- "$GPU_DPM_LEVEL" $_RY_DPM_LEVELS; _err_loud "GPU_DPM_LEVEL must be one of "(string join '|' -- $_RY_DPM_LEVELS)" (got: "(string escape -- "$GPU_DPM_LEVEL")") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end # value is interpolated unescaped into udev ATTR
    if not contains -- "$EPP_PREFERENCE" $_RY_EPP_LEVELS; _err_loud "EPP_PREFERENCE must be one of "(string join '|' -- $_RY_EPP_LEVELS)" (got: "(string escape -- "$EPP_PREFERENCE")") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end # value is interpolated unescaped into udev ATTR
    for _r in $WP_BLUEZ_ROLES # spliced unquoted into SPA-JSON
        if not contains -- "$_r" $_RY_BLUEZ_ROLES; _err_loud "WP_BLUEZ_ROLES entries must be among "(string join '|' -- $_RY_BLUEZ_ROLES)" (got: "(string escape -- "$_r")") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    if not string match -qr '^[a-z][a-z0-9_-]*\z' -- "$CPUPOWER_GOVERNOR"; _err_loud "CPUPOWER_GOVERNOR must match ^[a-z][a-z0-9_-]*\\z (got: "(string escape -- "$CPUPOWER_GOVERNOR")") — refusing to run (the domain ry-install's _grep_cpupower_entry accepts)"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    if contains -- /etc/nftables.conf $SYSTEM_DESTINATIONS; and not contains -- ipv6.disable=1 $KERNEL_PARAMS # base ICMPv6 is accepted; a service needs its own rule
        _warn "Dual-stack (KERNEL_PARAMS lacks ipv6.disable=1): the shipped ruleset accepts only the ICMPv6 base set over IPv6 — add any service-specific IPv6 rules to _content__etc_nftables.conf in both scripts, then deploy that one file with ./ry-install.fish --install-file /etc/nftables.conf in ry-install's directory, which reloads the ruleset (a hand edit to it reads as MISMATCH); this reminder repeats while the token is absent"
    end
    if test "$BLACKLIST_AMDXDNA" = false; and begin; contains -- amd_iommu=off $KERNEL_PARAMS; or contains -- iommu=off $KERNEL_PARAMS; end # amdxdna needs the IOMMU; iommu=off disables AMD-Vi
        _err_loud "BLACKLIST_AMDXDNA=false requires the IOMMU (drop amd_iommu=off / iommu=off; set iommu=pt) — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT
    end
    for _k in LOADER_DEFAULT LOADER_CONSOLE_MODE LOADER_EDITOR SDBOOT_DEFAULT_ENTRY NM_WIFI_BACKEND NM_LOG_LEVEL NM_DISPATCHER_LOGLEVELMAX MKINITCPIO_COMPRESSION EXPECTED_SCALING_DRIVER
        if test -z "$$_k"; _err_loud "$_k must be non-empty — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _k in NM_WIFI_BACKEND NM_LOG_LEVEL NM_DISPATCHER_LOGLEVELMAX EXPECTED_SCALING_DRIVER # one bare word: written as key=value, or compared to sysfs
        if not string match -qr -- '^[A-Za-z0-9_-]+\z' "$$_k"; _err_loud "$_k must match ^[A-Za-z0-9_-]+\\z (got: "(string escape -- "$$_k")") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _lk in $LOGIND_IGNORE_KEYS # each becomes a <key>=ignore line in the logind drop-in
        if not string match -qr -- '^[A-Za-z]+\z' "$_lk"; _err_loud "LOGIND_IGNORE_KEYS entries must match ^[A-Za-z]+\\z (got: "(string escape -- "$_lk")") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _k in SYSCTL_VALUES ENV_VARS # each entry is one drop-in line and a ry-verify row label: the generators refuse a control character, and a label would show it as ?
        for _e in $$_k; string match -qr -- '[\x00-\x1f\x7f]' "$_e"; or continue; _err_loud "$_k entries must hold no control character (got: "(string escape -- "$_e" | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?')") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _ev in $ENV_VARS # environment.d drops an empty value, and one with a byte that is not UTF-8 or a noncharacter such as U+FFFE (before systemd 263 every variable with it), and trims, unquotes, unescapes, and expands a value: ry-verify compares it as written
        if string match -qr -- '^[^=]*=(\s|\z)|["\x27\\\\$]|\s\z|\p{NChar}|[\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' "$_ev"; _err_loud "ENV_VARS entries need a value with no quote, backslash, \$, leading or trailing blank, noncharacter, non-UTF-8 byte, or private-use character that fish reads as such (got: "(string escape -- "$_ev" | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?')") — refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    set -l _scalar_metachar_re '[\s"`$;\\\\&|<>(){}*?\x27~!#]' # shell metachar class for scalars written to boot configs
    for _k in MKINITCPIO_COMPRESSION SDBOOT_DEFAULT_ENTRY LOADER_DEFAULT LOADER_CONSOLE_MODE LOADER_EDITOR
        if string match -qr -- "$_scalar_metachar_re" "$$_k"; _err_loud "$_k contains whitespace, quote, or shell metacharacter: "(string escape -- "$$_k")" — refusing to run (would corrupt a shell-sourced or parser-read boot config)"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _co in $MKINITCPIO_COMPRESSION_OPTIONS # spliced into a shell array literal; flag charset only
        if not string match -qr -- '^-?[A-Za-z0-9]+\z' "$_co"; _err_loud "MKINITCPIO_COMPRESSION_OPTIONS token invalid: "(string escape -- "$_co")" — refusing to run (spliced into a shell-sourced array literal)"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _kp in $KERNEL_PARAMS # spliced into boot configs; charset excludes shell metachars, and a lone -- would hand every later token to init
        if not string match -qr -- '^(?!--\z)[A-Za-z0-9._,=:/@+%-]+\z' "$_kp"; _err_loud "KERNEL_PARAMS token invalid: "(string escape -- "$_kp")" — refusing to run (spliced into a shell-sourced boot config and the kernel cmdline)"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _mt in $MKINITCPIO_MODULES $MKINITCPIO_HOOKS # plain names (no ? marker): presence checks take them literally
        if not string match -qr -- '^[A-Za-z0-9_-]+\z' "$_mt"; _err_loud "MKINITCPIO_MODULES/HOOKS token invalid: "(string escape -- "$_mt")" — refusing to run (plain names only; spliced into a shell-sourced array literal)"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
end
function _ir_validate_sets --description "_init_runtime sub: Refuse to run when add and remove sets contradict each other"
    for _p in $PKGS_ADD # phase 2 installs, phase 4 -Rns removes: verify would assert both
        if contains -- "$_p" $PKGS_DEL; _err_loud (string escape -- "$_p")" is in both PKGS_ADD and PKGS_DEL — phase 4 would remove what phase 2 installed; refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _p in $EXPECTED_VULKAN_PKGS # phase 2 installs a missing one, as it does PKGS_ADD
        if contains -- "$_p" $PKGS_DEL; _err_loud (string escape -- "$_p")" is in both EXPECTED_VULKAN_PKGS and PKGS_DEL — phase 4 would remove what phase 2 installed; refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
    for _u in $EXPECTED_SERVICES # phase 4 masks before it enables: enable would fail
        if contains -- "$_u" $MASK; _err_loud (string escape -- "$_u")" is in both MASK and EXPECTED_SERVICES — phase 4 masks before it enables; refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
end

# ── RUNTIME INIT: RUN IDENTITY + ORCHESTRATOR (_init_runtime) ──
function _ir_run_identity --description "_init_runtime sub: Log what this run looked at, to pair it with other logs: boot ID, running kernel, this script's SHA-256, root device, and booted entry"
    set -l _b (command cat -- /proc/sys/kernel/random/boot_id 2>/dev/null | string match -r -- '^[[:xdigit:]-]{36}$'); set -l _k (command cat -- /proc/sys/kernel/osrelease 2>/dev/null | string match -r -- '^\S+')
    set -l _s (command sha256sum -- "$_RY_SELF_PATH" 2>/dev/null | string match -rg -- '^\\\\?([[:xdigit:]]{64})'); set -l _r (command findmnt -f -n -v -o SOURCE / 2>/dev/null)
    set -l _ev /sys/firmware/efi/efivars/LoaderEntrySelected-4a67b082-0a4c-41cf-b6c7-440b29bb8c4f; set -l _e; test -r $_ev; and set _e (command tail -c +5 -- $_ev 2>/dev/null | command tr -d '\\0' | string collect) # systemd-boot's own variable: 4 attribute bytes, then UTF-16
    for _x in _b _k _s _r _e; test -n "$$_x"; or set $_x unknown; end
    _log "RUN_IDENTITY: boot_id=$_b kernel=$_k script_sha256=$_s root_dev=$_r entry=$_e" # the entry last: its file name can hold a blank
end
function _init_runtime --description "Cache root UUID + root-layout warn (--verify) + CPU-model gate + validate config + precompute caches"
    _log "KERNEL_RELEASE: "(command cat -- /proc/sys/kernel/osrelease 2>/dev/null | string match -rg -- '^(\S+)'; or echo unknown); _ir_run_identity
    _ir_resolve_root_uuid; test "$MODE" = verify; and _ir_warn_root_layout # --check stays silent
    if set -q EXPECTED_CPU_MATCH; and test -n "$EXPECTED_CPU_MATCH"
        set -l _cpu_model (string match -rg -- '^model name\s*:\s*(.*)$' (command cat -- /proc/cpuinfo 2>/dev/null))[1]
        if test -z "$_cpu_model"
            if test "$RY_INSTALL_SKIP_HARDWARE_CHECK" = 1 # fail-closed for --check: empty model requires override
                _warn_loud "Hardware check (override): CPU model unreadable from /proc/cpuinfo — proceeding"
                _log "HARDWARE_MODEL_UNREADABLE_OVERRIDE: /proc/cpuinfo missing 'model name'"
            else if test "$MODE" = verify # read-only: warn and continue
                _warn "Hardware check: CPU model unreadable from /proc/cpuinfo — verify continues; deploy would refuse"
                _log "HARDWARE_MODEL_UNREADABLE_VERIFY: /proc/cpuinfo missing 'model name'"
            else
                _err_loud "Hardware check: CPU model unreadable from /proc/cpuinfo (no 'model name' field) — refusing to run"
                _err_loud_cont "  Checking gfx1151/Strix Halo expectations without CPU validation reports meaningless drift"
                _err_loud_cont "  Override (at your risk): RY_INSTALL_SKIP_HARDWARE_CHECK=1 $_RY_SELF --check"
                _log "HARDWARE_MODEL_UNREADABLE_REFUSED: /proc/cpuinfo missing 'model name'"; _pre_dispatch_exit $EXIT_PREFLIGHT
            end
        else if not string match -q -i -- "*$EXPECTED_CPU_MATCH*" "$_cpu_model"
            if test "$RY_INSTALL_SKIP_HARDWARE_CHECK" = 1
                _warn_loud "Hardware mismatch (override): expected $EXPECTED_CPU_MATCH, detected: $_cpu_model"
                _log "HARDWARE_MISMATCH_OVERRIDE: expected=$EXPECTED_CPU_MATCH detected=$_cpu_model"
            else if test "$MODE" = verify # read-only: warn and continue
                _warn "Hardware mismatch: expected $EXPECTED_CPU_MATCH, detected: $_cpu_model — verify continues; deploy would refuse"
                _log "HARDWARE_MISMATCH_VERIFY: expected=$EXPECTED_CPU_MATCH detected=$_cpu_model"
            else
                _err_loud "Hardware mismatch: profile $PROFILE_NAME expects $EXPECTED_CPU_MATCH, detected: $_cpu_model — refusing to run"
                _err_loud_cont "  Checking gfx1151/Strix Halo expectations on a non-matching CPU reports meaningless drift"
                _err_loud_cont "  Override (at your risk): RY_INSTALL_SKIP_HARDWARE_CHECK=1 $_RY_SELF --check"
                _log "HARDWARE_MISMATCH_REFUSED: expected=$EXPECTED_CPU_MATCH detected=$_cpu_model"; _pre_dispatch_exit $EXIT_PREFLIGHT
            end
        else
            _log "HARDWARE_MATCH: expected=$EXPECTED_CPU_MATCH detected=$_cpu_model"
        end
    end
    _ir_validate_counts; _ir_validate_keys; _ir_validate_sets
    for _bt in $_RY_BACKUP_TARGETS
        string match -qr -- '/(sysctl|environment)\.d/' "$_bt"; or continue
        _err_loud "_RY_BACKUP_TARGETS member "(string escape -- "$_bt")" uses a side-effecting content generator — the install-side post-write restore would mutate run state; refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT
    end
    _ir_precompute_caches
    for _pn in $PKGS_ADD $PKGS_DEL $EXPECTED_VULKAN_PKGS
        if string match -q -- '-*' "$_pn"; _err_loud "Package name starts with dash: "(string escape -- "$_pn")" — pacman would parse as flag; refusing to run"; _pre_dispatch_exit $EXIT_PREFLIGHT; end
    end
end

# ── CONTENT GENERATORS: BOOT (LOADER, CMDLINE, SDBOOT-MANAGE, MKINITCPIO) ──
function _content__boot_loader_loader.conf --description "Generate content for /boot/loader/loader.conf"
    printf '%s\n' "# ry-install: systemd-boot loader config (managed file, do not edit by hand)" "default $LOADER_DEFAULT" "timeout $LOADER_TIMEOUT" "console-mode $LOADER_CONSOLE_MODE" "editor $LOADER_EDITOR"
end
function _content__etc_kernel_cmdline --description "Generate content for /etc/kernel/cmdline"; test -z "$_ROOT_UUID"; and return $EXIT_GEN_NOUUID; printf '%s %s\n' "rw root=UUID=$_ROOT_UUID" (string join -- " " $KERNEL_PARAMS); end
function _content__etc_sdboot-manage.conf --description "Generate content for /etc/sdboot-manage.conf"
    printf '%s\n' \
        "# ry-install: sdboot-manage config (managed file, do not edit by hand)" \
        "LINUX_OPTIONS=\""(string join -- " " $KERNEL_PARAMS)"\"" \
        "LINUX_FALLBACK_OPTIONS=\"quiet\"" \
        "DEFAULT_ENTRY=\"$SDBOOT_DEFAULT_ENTRY\"" \
        "REMOVE_EXISTING=\"$SDBOOT_REMOVE_EXISTING\"" \
        "OVERWRITE_EXISTING=\"$SDBOOT_OVERWRITE\"" \
        "REMOVE_OBSOLETE=\"$SDBOOT_REMOVE_OBSOLETE\""
end
function _content__etc_mkinitcpio.conf --description "Generate content for /etc/mkinitcpio.conf"
    printf '%s\n' \
        "# ry-install: mkinitcpio config (managed file, do not edit by hand)" \
        "MODULES=($MKINITCPIO_MODULES)" \
        "BINARIES=()" \
        "FILES=()" \
        "HOOKS=($MKINITCPIO_HOOKS)" \
        "COMPRESSION=\"$MKINITCPIO_COMPRESSION\""
    if set -q MKINITCPIO_COMPRESSION_OPTIONS[1]; printf '%s\n' "COMPRESSION_OPTIONS=($MKINITCPIO_COMPRESSION_OPTIONS)"; end
end

# ── CONTENT GENERATORS: SYSTEM (RESOLVED → MODPROBE, DEPLOY ORDER) ──
function _content__etc_systemd_resolved.conf.d_99-cachyos-resolved.conf --description "Generate content for systemd-resolved drop-in"
    printf '%s\n' "# ry-install: systemd-resolved drop-in, link DNS from DHCP (managed file, do not edit by hand)" "[Resolve]" "MulticastDNS=$RESOLVED_MDNS" "LLMNR=$RESOLVED_LLMNR"
end
function _content__etc_systemd_logind.conf.d_99-cachyos-logind.conf --description "Generate content for systemd-logind drop-in"
    printf '%s\n' "# ry-install: systemd-logind drop-in, desktop power handling (managed file, do not edit by hand)"
    printf '%s\n' "[Login]"
    for key in $LOGIND_IGNORE_KEYS
        printf '%s\n' "$key=ignore"
    end
end
function _content__etc_systemd_system_NetworkManager-dispatcher.service.d_logging.conf --description "Generate content for NetworkManager-dispatcher logging drop-in (journal noise suppression)"
    printf '%s\n' "# ry-install: NetworkManager-dispatcher logging drop-in (managed file, do not edit by hand)" "# LogLevelMax drops info-level dispatcher lines (journald-logged; StandardError=null ineffective)" "[Service]" "LogLevelMax=$NM_DISPATCHER_LOGLEVELMAX"
end
function _content__etc_NetworkManager_conf.d_99-cachyos-nm.conf --description "Generate content for NetworkManager drop-in (wifi.backend from NM_WIFI_BACKEND)"
    printf '%s\n' "# ry-install: NetworkManager config, $NM_WIFI_BACKEND backend (managed file, do not edit by hand)" \
        "[main]" "autoconnect-retries-default=0" "" "[device]" "wifi.backend=$NM_WIFI_BACKEND" "" \
        "[device-no-p2p]" "match-device=type:wifi-p2p" "managed=0" "" \
        "[connection]" "wifi.powersave=$NM_WIFI_POWERSAVE" "" "[logging]" "level=$NM_LOG_LEVEL" "" "[connectivity]" "enabled=false"
end
function _content__etc_iw-regdomain --description "Generate content for /etc/iw-regdomain (CachyOS regdomain input)"; printf '%s\n' "# ry-install: wireless regulatory domain (managed file, do not edit by hand)" "COUNTRY=$COUNTRY"; end
function _content__etc_bluetooth_main.conf --description "Generate content for /etc/bluetooth/main.conf (adapter auto-power-on + paired-sink reconnect)"
    printf '%s\n' "# ry-install: BlueZ daemon config (managed file, do not edit by hand)" "[General]" "FastConnectable=$BT_FAST_CONNECTABLE" "" "[Policy]" "AutoEnable=$BT_AUTO_ENABLE" "ReconnectAttempts=$BT_RECONNECT_ATTEMPTS"
end
function _content__etc_nftables.conf --description "Generate content for nftables default-deny-inbound ruleset"
    printf '%s\n' \
        "#!/usr/bin/nft -f" \
        "# ry-install: default-deny-inbound ruleset, ufw masked (managed file, do not edit by hand)" \
        "flush ruleset" \
        "table inet filter {" \
        "    chain input {" \
        "        type filter hook input priority filter; policy drop;" \
        "        ct state invalid drop # early drop of invalid connections" \
        "        ct state established,related accept" \
        "        iif \"lo\" accept" \
        "        # IPv4 ICMP: inbound ping (echo-request) + error/PMTUD types (replies match ct established)" \
        "        icmp type { echo-request, destination-unreachable, time-exceeded, parameter-problem } accept" \
        "        # ICMPv6: inbound ping (echo-request) + NDP, MLD query, and error/PMTUD types (a desktop host's subset of RFC 4890 4.4.1); live on a boot without ipv6.disable=1" \
        "        icmpv6 type { echo-request, destination-unreachable, packet-too-big, time-exceeded, parameter-problem, nd-router-solicit, nd-router-advert, nd-neighbor-solicit, nd-neighbor-advert, mld-listener-query } accept"
    printf '%s\n' \
        "    }" \
        "    chain forward { type filter hook forward priority filter; policy drop; }" \
        "    chain output { type filter hook output priority filter; policy accept; }" \
        "}"
end
function _content__etc_default_cpupower-service.conf --description "Generate content for cpupower-service.conf"; printf '%s\n' "# ry-install: cpupower.service governor, read via EnvironmentFile= (managed file, do not edit by hand)" "GOVERNOR='$CPUPOWER_GOVERNOR'"; end
function _content__etc_sysctl.d_95-ry-overrides.conf --description "Generate content for sysctl drop-in"
    printf '%s\n' "# ry-install: sysctl tunables, priority 95 loads after vendor 70-cachyos-settings.conf (managed file, do not edit by hand)"
    set -l _printed 0; set -g _RY_SYSCTL_BAD_ENTRIES
    for entry in $SYSCTL_VALUES
        if not string match -qr '^\s*[A-Za-z0-9._-]+\s*=\s*\S' -- "$entry"; set -ga _RY_SYSCTL_BAD_ENTRIES "$entry"; _log "SYSCTL_SKIP_MALFORMED: '$entry' (require key=value, key charset [A-Za-z0-9._-])"; continue; end
        if string match -qr '[\x00-\x1f\x7f]' -- "$entry"; set -ga _RY_SYSCTL_BAD_ENTRIES "$entry"; _log "SYSCTL_SKIP_CTRLCHAR: entry contains control character (newline/CR/etc) — refusing to emit"; continue; end
        set -l parts (string split -m1 '=' -- "$entry"); set -l key (string trim -- "$parts[1]"); set -l val (string trim -- "$parts[2]")
        printf '%s = %s\n' "$key" "$val"; set _printed (math $_printed + 1)
    end
    if test "$_printed" -ne (count $SYSCTL_VALUES); _log "SYSCTL_COUNT_MISMATCH: printed=$_printed expected="(count $SYSCTL_VALUES); return $EXIT_GEN_SYSCTL; end
end
function _content__etc_udev_rules.d_99-ry-perf.rules --description "Generate content for combined udev perf and input rules"
    printf '%s\n' \
        "# ry-install: udev performance and input rules (managed file, do not edit by hand)" \
        "# NVMe scheduler none (lowest tail latency; pins what cachyos-settings 60-ioschedulers.rules sets)" \
        'ACTION=="add|change", KERNEL=="nvme[0-9]*n[0-9]*", ENV{DEVTYPE}=="disk", ATTR{queue/scheduler}="none"' \
        "# AMD P-State EPP $EPP_PREFERENCE (CPPC hint)" \
        'ACTION=="add|change", SUBSYSTEM=="cpu", KERNEL=="cpu[0-9]*", ATTR{cpufreq/energy_performance_preference}="'$EPP_PREFERENCE'"' \
        "# GPU performance level $GPU_DPM_LEVEL (gfx1151)" \
        'ACTION=="add", KERNEL=="card[0-9]*", SUBSYSTEM=="drm", ENV{DEVTYPE}=="drm_minor", DRIVERS=="amdgpu", ATTR{device/power_dpm_force_performance_level}="'$GPU_DPM_LEVEL'"' \
        "# Xbox Wireless Controller ignored by libinput (games still read it directly)" \
        'ACTION!="remove", SUBSYSTEM=="input", KERNEL=="event[0-9]*", ATTRS{name}=="Xbox Wireless Controller", ENV{LIBINPUT_IGNORE_DEVICE}="1"'
end
function _content__etc_modprobe.d_60-ry-modules.conf --description "Generate content for /etc/modprobe.d/60-ry-modules.conf (optional amdxdna blacklist)"
    printf '%s\n' \
        "# ry-install: module blacklist (managed file, do not edit by hand)"
    if test "$BLACKLIST_AMDXDNA" = true # false = NPU path (see BLACKLIST_AMDXDNA global)
        printf '%s\n' \
            "# blacklist amdxdna: the XDNA NPU needs the IOMMU, which amd_iommu=off turns off" \
            "blacklist amdxdna"
    else
        printf '%s\n' \
            "# no directives: BLACKLIST_AMDXDNA=false (NPU path); MT7925 ASPM handled on the kernel command line"
    end
end

# ── CONTENT GENERATORS: USER ($HOME DOTFILES; ENVIRONMENT.D + MANGOHUD + WIREPLUMBER) ──
function _content_HOME_.config_environment.d_10-environment.conf --description "Generate content for ~/.config/environment.d/10-environment.conf"
    printf '%s\n' "# ry-install: session environment for systemd --user services and graphical sessions (managed file, do not edit by hand)"
    set -l _printed 0; set -g _RY_ENVD_BAD_ENTRIES
    for var in $ENV_VARS
        if not string match -qr '^[A-Za-z_][A-Za-z0-9_]*=' -- "$var"; set -ga _RY_ENVD_BAD_ENTRIES "$var"; _log "ENVD_SKIP_MALFORMED: '$var' (require KEY=value, KEY charset [A-Za-z_][A-Za-z0-9_]*)"; continue; end
        if string match -qr '[\x00-\x1f\x7f]' -- "$var"; set -ga _RY_ENVD_BAD_ENTRIES "$var"; _log "ENVD_SKIP_CTRLCHAR: entry contains control character (newline/CR/etc) — refusing to emit"; continue; end
        printf '%s\n' "$var"; set _printed (math $_printed + 1)
    end
    if test "$_printed" -ne (count $ENV_VARS); _log "ENVD_COUNT_MISMATCH: printed=$_printed expected="(count $ENV_VARS); return $EXIT_GEN_ENVD; end
end
function _content_HOME_.config_MangoHud_MangoHud.conf --description "Generate content for ~/.config/MangoHud/MangoHud.conf (readout-only HUD; Radeon 8060S / gfx1151)"
    printf '%s\n' \
        "# ry-install: MangoHud readout-only HUD (managed file, do not edit by hand)" \
        "horizontal" \
        "legacy_layout=0" \
        "position=top-left" \
        "toggle_hud=Shift_R+F12" \
        "fps" \
        "frametime" \
        "frame_timing" \
        "gpu_stats" \
        "gpu_temp" \
        "gpu_core_clock" \
        "gpu_power" \
        "cpu_stats" \
        "# cpu_temp intentionally disabled — up to MangoHud 0.8.4 it shows 0 °C on this APU" \
        "# cpu_custom_temp_sensor is inert up to MangoHud 0.8.4, which takes apu_cpu_temp from gpu_metrics before any hwmon lookup" \
        "cpu_mhz" \
        "cpu_power" \
        "vram" \
        "ram" \
        "font_size=20" \
        "text_outline=0" \
        "no_small_font" \
        "alpha=0.8" \
        "background_alpha=0.4"
end
function _content_HOME_.config_wireplumber_wireplumber.conf.d_51-ry-bluez-roles.conf --description "Generate content for the WirePlumber bluez5.roles drop-in (WP_BLUEZ_ROLES)"
    printf '%s\n' \
        "# ry-install: WirePlumber Bluetooth audio roles (managed file, do not edit by hand)"
    if string match -qr -- '^h[fs]p_' $WP_BLUEZ_ROLES # an hfp_*/hsp_* role: PipeWire offers a headset profile
        printf '%s\n' \
            "# hfp_*/hsp_* role present: headset profile offered for calls"
    else
        printf '%s\n' \
            "# no hfp_*/hsp_* role: no headset profile to drop to when an app opens a microphone"
    end
    printf '%s\n' \
        "monitor.bluez.properties = {" \
        "  bluez5.roles = [ $WP_BLUEZ_ROLES ]" \
        "}"
end

# ── CONTENT DISPATCH (_ry_get_file_content; FN NAME DERIVED VIA _content_fn_for) ──
function _content_fn_for --argument-names dst --description "Resolve the _content_ generator function name for a destination"; echo "_content_"(_dst_key "$dst"); end
function _ry_get_file_content --argument-names dst --description "Generate expected content for a destination (dispatcher)"; set -l fn (_content_fn_for "$dst"); functions -q $fn; or return $EXIT_GEN_NOFN; $fn; end

# ── SUDO CREDENTIAL CACHE + COMMAND ESCALATION ──
function _ensure_sudo_cached --description "Cache sudo credential once before repeated sudo -n calls"
    _log "SUDO_CACHE_START"
    if not command -q sudo; _err "sudo credential cache failed: sudo not found"; _log "SUDO_CACHE_FAIL: sudo not found"; return 1; end
    if sudo -n true 2>/dev/null; _log "SUDO_CACHE_OK"; return 0; end # as every later call runs: -v asks for a password unless all of the user's sudoers entries are NOPASSWD (verifypw=all)
    set -l _sudo_err (sudo -n -v 2>&1 >/dev/null) # stderr kept in memory, no tmpfile; set keeps the cmdsub status
    set -l _rc $status; set -l _asked false; set -l _refusal '^sudo: (?!.*/etc/sudo(?:ers)?\.).*' # sudo's own refusal: the lecture or a line about sudo.conf or an included sudoers file can come before it
    if test "$_rc" -ne 0
        if test -t 0; and test -t 2
            set _sudo_err (sudo -v 2>&1 >/dev/null) # replaces stale stderr; the prompt goes to /dev/tty
            set _rc $status; set _asked true
        else
            set -l _nt "stdin/stderr is not a TTY — pre-cache via 'sudo -v' before running"; set _sudo_err (string match -r -- $_refusal $_sudo_err) $_sudo_err; test -n "$_sudo_err[1]"; and set _nt "$_nt ($_sudo_err[1])"; set _sudo_err $_nt # the one ERR below names it, with sudo's own refusal
            _log "SUDO_CACHE_NONINTERACTIVE: stdin or stderr is not a tty — refusing to run sudo -v interactively"
        end
    end
    if test "$_rc" -eq 0; and not sudo -n true 2>/dev/null # -v can pass yet cache nothing: timestamp_timeout=0, verifypw
        set _rc 1; set _sudo_err "sudo -v left sudo -n unusable (likely timestamp_timeout=0 or verifypw)"
        if test "$_asked" = false; and test -t 0; and test -t 2 # -v passed unasked (verifypw): a command authenticates
            set -l _cmd_err (sudo true 2>&1 >/dev/null); set -l _cmd_rc $status # the prompt goes to /dev/tty; a failed one's stderr replaces the guess
            if test "$_cmd_rc" -ne 0; set -q _cmd_err[1]; and set _sudo_err $_cmd_err
            else if sudo -n true 2>/dev/null; set _rc 0; end
        end
    end
    if test "$_rc" -ne 0
        set -l _reason (string match -r -- $_refusal $_sudo_err) $_sudo_err; set _reason $_reason[1]; _log "SUDO_CACHE_FAIL: $_reason"
        if test -n "$_reason"
            _err "sudo credential cache failed: $_reason"
        else
            _err "sudo credential cache failed"
        end
        return 1
    end
    _log "SUDO_CACHE_OK"; return 0
end
function _as --argument-names use_sudo --description "Prefix command with sudo or command based on use_sudo flag"
    if test (count $argv) -lt 2; _log "BUG: _as called without command (argv=$argv)"; return $EXIT_AS_MISUSE; end
    if test "$use_sudo" != true; and test "$use_sudo" != false; _log "BUG: _as called with non-bool use_sudo='$use_sudo' (argv=$argv)"; return $EXIT_AS_MISUSE; end
    if test "$use_sudo" = true
        sudo -n -- $argv[2..-1]
    else
        command $argv[2..-1]
    end
end

# ── KEY DERIVATION ──
function _dst_key --argument-names path --description "Generator-name key for a destination path (HOME prefix → HOME, / → _)"
    set -l p $path
    set -l _hlen (string length -- "$HOME") # literal HOME-prefix match
    set -l _pfx (string sub -l (math $_hlen + 1) -- "$p" | string collect)
    if test "$p" = "$HOME"
        set p HOME
    else if test "$_pfx" = "$HOME/"
        set p "HOME"(string sub -s (math $_hlen + 1) -- "$p")
    end
    string replace -a / _ -- "$p"
end
function _ry_bak_path --argument-names dst --description "Slash-encoded .ry.bak path for dst under _RY_BACKUP_DIR"; string join '' -- "$_RY_BACKUP_DIR/" (string replace -a / _ -- "$dst") "$_RY_BACKUP_SUFFIX"; end

# ── FILESYSTEM PROBES (SYMLINK, SYSTEM-DST, BYTE READ, BYTE COUNT) ──
function _is_symlink --argument-names path use_sudo --description "Sudo-aware test -L (rc 0/1/2 = symlink/not/sudo lapse)"
    if test "$use_sudo" = true
        sudo -n true 2>/dev/null; or return 2
        sudo -n test -L "$path" 2>/dev/null
    else
        test -L "$path"
    end
end
function _is_system_dst --argument-names dst --description "True when dst is a system path (requires sudo to read)"
    set -l _p (string trim -r -c / -- "$dst"); for _u in $USER_DESTINATIONS; test "$_p" = "$_u"; or test "$_p" = (path dirname -- "$_u"); and return 1; end # HOME may sit under /etc or /boot
    string match -q '/etc/*' -- "$dst"; or string match -q '/boot/*' -- "$dst"
end
function _installed_bytes --argument-names dst --description "Raw bytes of installed file" # callers read $pipestatus[1] only
    set -l _bytes
    if _is_system_dst "$dst"
        sudo -n true 2>/dev/null; or return 2
        sudo -n test -f "$dst" -a -r "$dst" 2>/dev/null; or begin; sudo -n true 2>/dev/null; or return 2; return 1; end # a regular file only: cat waits on a FIFO for a writer
        set _bytes (sudo -n cat -- "$dst" 2>/dev/null | string collect --no-trim-newlines --allow-empty); set -l _ps $pipestatus
        if test "$_ps[1]" -ne 0; sudo -n true 2>/dev/null; or return 2; return 1; end
    else
        test -f "$dst" -a -r "$dst"; or return 1
        set _bytes (command cat -- "$dst" 2>/dev/null | string collect --no-trim-newlines --allow-empty); set -l _ps $pipestatus; test "$_ps[1]" -eq 0; or return 1
    end
    printf '%s' "$_bytes" # bare printf: an added newline would break the byte compare
    return 0
end
function _installed_size_is --argument-names dst bytes --description "True when dst's size (stat -L) equals the byte length of the bytes argument"
    set -l _su false; _is_system_dst "$dst"; and set _su true; set -l _sz (_as $_su stat -L -c '%s' -- "$dst" 2>/dev/null)
    test -n "$_sz"; and test "$_sz" = (string escape --style=url -- "$bytes" | string replace -ra -- '%..' x | string length --) # url style: one character or one %XX per byte; not wc, which a small stack limit kills: no count would read as another size
end

# ── JSON ESCAPE ──
function _json_str --description "Escape a string for safe JSON embedding (RFC 8259 mandatory + DEL; a raw byte becomes U+FFFD)"
    set -l s $argv[1]; set -l _u8 (string length -- —) # 1 where fish reads UTF-8: always from 4.2 on, before it by the locale
    if test "$_u8" -eq 1; or string match -qr -- '^[\x00-\x7f]*\z' "$s"; and not string match -qr -- '[\x00-\x1f"\x5c\x7f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' "$s"; printf '%s' "$s"; return 0; end # fast path: no escape needed (\x5c = backslash)
    set s "$s"x # sentinel: string collect would drop trailing newlines
    if test "$_u8" -ne 1; set s (string escape --style=url -- "$s"); set -fx LC_ALL C.UTF-8; set s (string unescape --style=url -- "$s" | string collect); end # the same bytes read as UTF-8, which this script's own text is
    set s (string replace -ar -- '\x5c' '\x5c\x5c' "$s" | string collect) # backslash first; \x5c literals avoid grammar desync
    set s (string replace -ar -- '"' '\\\\"' "$s" | string collect); set s (string replace -ar -- '\n' '\\\\n' "$s" | string collect)
    set s (string replace -ar -- '\r' '\\\\r' "$s" | string collect); set s (string replace -ar -- '\t' '\\\\t' "$s" | string collect)
    set s (string replace -ar -- '\x08' '\\\\b' "$s" | string collect); set s (string replace -ar -- '\f' '\\\\f' "$s" | string collect)
    for _hex in 01 02 03 04 05 06 07 0b 0e 0f 10 11 12 13 14 15 16 17 18 19 1a 1b 1c 1d 1e 1f 7f; set s (string replace -ar -- '\x'$_hex '\\\\u00'$_hex "$s" | string collect); end # NUL omitted: set ends a value at its first NUL
    set s (string replace -ar -- '[\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' \uFFFD "$s" | string collect) # a raw non-UTF-8 byte, or fish 3's code point past U+10FFFF: U+FFFD keeps the line UTF-8
    printf '%s' (string replace -r -- 'x$' '' "$s") # drop the sentinel
    return 0
end

# ── LOGGING + MESSAGING EMITTERS (JSONL + LEVELED STDERR) ──
function _log_section --argument-names name --description "Emit a section boundary marker line via _log"; _log "=== $name ==="; end
function _log --description "Append a timestamped JSONL line to LOG_FILE"
    set -q _RY_LOG_WRITE_FAIL; and test "$_RY_LOG_WRITE_FAIL" = true; and return 0
    test -n "$LOG_FILE"; or return 0 # skip when LOG_FILE unset
    set -q _RY_LOG_SUPPRESS_CREATE; and test "$_RY_LOG_SUPPRESS_CREATE" = true; and not test -f "$LOG_FILE"; and return 0 # no lazy create before the header or after cleanup
    if not test -f "$LOG_FILE"
        set -l _prev_umask 022; set -q umask; and set _prev_umask $umask; set -g umask 0177; command -q install; and command install -m 0600 -- /dev/null "$LOG_FILE" 2>/dev/null
        set -l _create_rc $status; set -g umask $_prev_umask
        if test "$_create_rc" -ne 0; not set -q _RY_LOG_WRITE_FAIL; and set -g _RY_LOG_WRITE_FAIL true; return 0; end
    end
    set -l _ts (command env LC_ALL=C date $_RY_TS_FMT); set -l raw "$argv"; set -l data (_json_str "$raw") # quoted: keeps embedded and trailing \n for _json_str
    _jsonl_write (printf '{"ts":"%s","event":"log","data":"%s"}' "$_ts" "$data"); set -l _write_rc $status
    test "$_write_rc" -eq 0; and not set -q _RY_LOG_WRITTEN; and set -g _RY_LOG_WRITTEN true
    if test "$_write_rc" -ne 0; and not set -q _RY_LOG_WRITE_FAIL; set -g _RY_LOG_WRITE_FAIL true; end
end
function _output_broken --description "Mark stderr gone after a failed write; log it once"
    set -q _RY_OUTPUT_BROKEN; and return 0; set -g _RY_OUTPUT_BROKEN true
    set -q _RY_HEADER_WRITTEN; or set -ga _RY_PERM_FIX_NOTICES "STDERR_WRITE_FAIL: stderr consumer gone; continuing with JSONL log only" # logged behind the header
    set -q _RY_HEADER_WRITTEN; and not set -q _FOOTER_WRITTEN; and _log "STDERR_WRITE_FAIL: stderr consumer gone; continuing with JSONL log only"; return 0
end
function _tty_str --description "_msg_print and _echo sub: Join a message's words; a control byte in a name or value prints as ?"
    set -l _re '[\x00-\x08\x0a-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' # a tab stays: the fstab rows quote a line
    string match -qr -- $_re —; and set _re '[\x00-\x08\x0a-\x1f\x7f]' # a locale that is not UTF-8, before fish 4.2: this script's own dashes are raw bytes too
    string replace -ra -- $_re '?' "$argv" # quoted, not piped: a pipe splits at a newline before the pattern sees it
end
function _msg_print --argument-names level --description "Internal: leveled message to stderr"
    set -l _force false
    set -l _msg_start 2 # _msg_start indexes msg in argv
    if test "$level" = --force; set _force true; set level $argv[2]; set _msg_start 3; end
    set -l msg (_tty_str $argv[$_msg_start..]); test -z "$msg"; and return 0
    if test "$_force" = false; test "$QUIET" = false; or return 0; end
    set -q _RY_OUTPUT_BROKEN; and return 0
    if test "$_RY_NO_COLOR" = true; or not test -t 2; printf '[%s] %s\n' "$level" "$msg" >&2; or _output_broken; return 0; end # a failed write (EPIPE) marks stderr gone
    set -l _color normal
    switch "$level"
        case FAIL ERR
            set _color red
        case WARN
            set _color yellow
        case OK
            set _color green
        case INFO
            set _color blue
    end
    begin
        set_color $_color; printf '[%s]' "$level"; set_color normal; printf ' %s\n' "$msg"
    end >&2; or _output_broken
end
function _msg --argument-names level --description "Format and print a leveled status message"
    set -l msg (string join -- " " $argv[2..-1]); test -z "$msg"; and return 0
    _log "$level: $msg"
    switch "$level"
        case OK
            set -g VERIFY_OK (math $VERIFY_OK + 1)
        case FAIL ERR
            set -g VERIFY_FAIL (math $VERIFY_FAIL + 1)
        case WARN
            set -g VERIFY_WARN (math $VERIFY_WARN + 1)
    end
    _msg_print $argv
end
function _msg_nocount --argument-names level --description "Like _msg but skips VERIFY_* counter bump"; set -l msg (string join -- " " $argv[2..-1]); test -z "$msg"; and return 0; _log "$level: $msg"; _msg_print $argv; end
function _ok --description "Emit OK-level message and increment VERIFY_OK"; _msg OK $argv; return 0; end # always return 0 (callers chain via and)
function _fail --description "Emit FAIL-level message and increment VERIFY_FAIL"; _msg FAIL $argv; return 0; end
function _info --description "Emit INFO-level message (no counter)"; _msg INFO $argv; return 0; end
function _warn --description "Emit WARN-level message and increment VERIFY_WARN"; _msg WARN $argv; return 0; end
function _err --description "Emit ERR-level message and increment VERIFY_FAIL"; _msg ERR $argv; return 0; end

# ── MESSAGING: LOUD EMITTERS (BYPASS QUIET) + PLAIN ECHO ──
function _err_loud --description "Fatal-preflight err: stderr regardless of QUIET, except MODE=check (silent-probe contract)"
    set -l msg (string join -- " " $argv); test -n "$msg"; or return 0 # as _msg: an empty message neither logs nor counts
    _log "ERR: $msg"; set -q VERIFY_FAIL; and set -g VERIFY_FAIL (math $VERIFY_FAIL + 1); test "$MODE" = check; and return 0
    _msg_print --force ERR $argv
end
function _err_loud_cont --description "Continuation for _err_loud: same routing, no VERIFY_FAIL bump"; set -l msg (string join -- " " $argv); test -n "$msg"; or return 0; _log "ERR: $msg"; test "$MODE" = check; and return 0; _msg_print --force ERR $argv; end
function _warn_loud --description "Override-path warn: stderr regardless of QUIET, except MODE=check (silent-probe contract)" # mirrors _err_loud
    set -l msg (string join -- " " $argv); test -n "$msg"; or return 0 # as _msg: an empty message neither logs nor counts
    _log "WARN: $msg"; set -q VERIFY_WARN; and set -g VERIFY_WARN (math $VERIFY_WARN + 1); test "$MODE" = check; and return 0
    _msg_print --force WARN $argv
end
function _echo --description "Print a plain message without level prefix"
    set -q argv[1]; and _log "ECHO: $argv"
    if test "$QUIET" = false; and not set -q _RY_OUTPUT_BROKEN; printf '%s\n' (_tty_str $argv) >&2; or _output_broken; end
end

# ── VERIFY SUMMARY ──
function _verify_summary --argument-names scope --description "Print one section's pass/fail/warn summary; VERIFY_RESULT names its scope"
    _echo; _echo "VERIFICATION SUMMARY"; set -l snap_ok $VERIFY_OK; set -l snap_fail $VERIFY_FAIL; set -l snap_warn $VERIFY_WARN; set -l snap_gen_fail 0
    set -q VERIFY_GEN_FAIL; and set snap_gen_fail $VERIFY_GEN_FAIL; set -l summary "Results: $snap_ok OK"
    test "$snap_warn" -gt 0; and set summary "$summary, $snap_warn WARN"; test "$snap_fail" -gt 0; and set summary "$summary, $snap_fail FAIL"
    test "$snap_gen_fail" -gt 0; and set summary "$summary, $snap_gen_fail GEN_FAIL"
    if test "$snap_fail" -gt 0; or test "$snap_gen_fail" -gt 0
        _msg_nocount FAIL "$summary"; _log "VERIFY_RESULT: scope=$scope status=fail ok=$snap_ok fail=$snap_fail warn=$snap_warn gen_fail=$snap_gen_fail"; return 1
    else if test "$snap_warn" -gt 0
        _msg_nocount WARN "$summary"; _log "VERIFY_RESULT: scope=$scope status=warn ok=$snap_ok fail=$snap_fail warn=$snap_warn gen_fail=$snap_gen_fail"; return 0
    else
        _msg_nocount OK "$summary"; _log "VERIFY_RESULT: scope=$scope status=ok ok=$snap_ok fail=$snap_fail warn=$snap_warn gen_fail=$snap_gen_fail"; return 0
    end
end

# ── GENERIC CHECK HELPERS (COMPARE, SYSFS, PERMS, PRESENCE, FILE, ACCESS) ──
function _chk_eq --argument-names label actual expected --description "Compare actual vs expected; emit _ok or _fail"
    if test "$actual" = "$expected"
        _ok "  $label: $actual"
    else
        _fail "  $label: $actual (expected: $expected)"
    end
end
function _chk_sysfs_read --argument-names path label --description "Print a sysfs/proc value, as root where only root reads (rc 1: none, logged or warned)"
    if not test -f "$path"; _log "CHECK_SYSFS_ABSENT: $label path=$path — skipped"; return 1; end
    set -l _su false; test -r "$path"; or set _su true # a 0400 node, as processor.max_cstate
    set -l _v (_as $_su cat -- "$path" 2>/dev/null | string trim --)
    if test "$pipestatus[1]" -eq 0; printf '%s\n' "$_v"; return 0; end
    if test "$_su" = true; and not sudo -n true 2>/dev/null; _warn "  $label: sudo cache lapsed — cannot read $path"; return 1; end
    _warn "  $label: unreadable ($path)"; return 1
end
function _chk_sysfs_match --argument-names path regex label want --description "Read sysfs/proc, regex-match value (missing path: no row, JSONL note only)"
    set -l _v (_chk_sysfs_read "$path" "$label"); or return 0 # no value: logged or warned there
    if string match -qr -- "$regex" "$_v"
        _ok "  $label: $_v"
    else
        _fail "  $label: $_v (expected: $want)"
    end
end
function _chk_sysfs_eq --argument-names path expected label --description "Read sysfs/proc, compare to expected (missing path: no row, JSONL note only)"
    set -l _val (_chk_sysfs_read "$path" "$label"); or return 0 # no value: logged or warned there
    _chk_eq "$label" "$_val" (_int_dec "$expected")
end
function _int_dec --argument-names v --description "Print a list of integers with the hex and octal ones in decimal, as the kernel prints them (0x403 and 02003: 1027), and any other value as it is"
    if not string match -qr -- '^-?(0[xX][[:xdigit:]]+|\d+)([\s,-]+(?1))*,?\z' "$v"; printf '%s\n' "$v"; return 0; end
    set -l _o; for _t in (string match -ra -- '\w+|\W+' "$v"); set -l _d (printf '%u' "$_t" 2>/dev/null); and set _t "$_d"; set -a _o "$_t"; end # rc 1: a separator, 08, or out of range
    string join '' -- $_o
end
function _chk_perms --argument-names path expected_perms expected_owner use_sudo follow --description "Compare file mode+owner; refuse 4-digit modes (setuid/sgid/sticky); rc 2 = sudo lapse; follow=true: of a link's target"
    set -l _po; set -l _fl; test "$follow" = true; and set _fl -L; set -l _pd (string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$path") # a swept name's control bytes never reach the terminal: NM names a keyfile after its SSID
    if test "$use_sudo" = true
        set _po (sudo -n stat $_fl -c '%a %U:%G' -- "$path" 2>/dev/null)
    else
        set _po (command stat $_fl -c '%a %U:%G' -- "$path" 2>/dev/null)
    end
    if test -z "$_po"
        if test "$use_sudo" = true; and not sudo -n true 2>/dev/null; _warn "  $_pd: sudo cache lapsed — cannot read mode/owner"; _log "CHECK_PERMS_SUDO_LAPSE: $path"; return 2; end
        _fail "  $_pd: stat failed (file disappeared or unreadable)"; return 1
    end
    set -l _parts (string split -m1 ' ' -- "$_po")
    if test (count $_parts) -lt 2; _fail "  $_pd: stat output malformed (got: '$_po')"; return 1; end
    set -l _actual_perms $_parts[1]
    if test (string length -- "$_actual_perms") -eq 4
        _fail "  $_pd: $_parts[1] $_parts[2] (unexpected setuid/sgid/sticky bit; expected: $expected_perms $expected_owner)"; return 1
    end
    set -l _bad 0; test "$_actual_perms" != "$expected_perms"; and set _bad 1; test "$_parts[2]" != "$expected_owner"; and set _bad 1
    if test "$_bad" -eq 1; _fail "  $_pd: $_parts[1] $_parts[2] (expected: $expected_perms $expected_owner)"; return 1; end
    return 0
end
function _chk_present --argument-names rc label fail_suffix --description "Emit _ok / _fail based on rc; configurable suffix"
    test -z "$fail_suffix"; and set fail_suffix MISSING
    if test "$rc" -eq 0
        _ok "  $label: present"
    else
        _fail "  $label: $fail_suffix"
    end
end
function _chk_file --argument-names filepath --description "Verify file exists; /boot as root only, other system paths with a sudo fallback"
    _log "CHECK_FILE: $filepath"
    if not string match -q '/boot/*' -- "$filepath"; test -f "$filepath"; and _ok "File exists: $filepath"; and return 0; end # /boot: only root sees into a 0700 ESP
    if string match -q '/boot/*' -- "$filepath"
        if not command -q sudo; _fail "File check requires sudo: $filepath"; return 1; end
        if sudo -n test -L "$filepath" 2>/dev/null; _fail "File is a symlink (refused for /boot path): $filepath"; _log "CHECK_FILE_SYMLINK_REJECT: $filepath"; return 1; end
        sudo -n test -f "$filepath" 2>/dev/null; and _ok "File exists: $filepath"; and return 0
        if not sudo -n true 2>/dev/null; _warn "$filepath: sudo cache lapsed — cannot determine presence"; _log "CHECK_FILE_SUDO_LAPSE: $filepath"; return 1; end
    else if _is_system_dst "$filepath"; and command -q sudo # a parent this user cannot traverse (perms drift) hides it
        sudo -n test -f "$filepath" 2>/dev/null; and _ok "File exists: $filepath"; and return 0
        if not sudo -n true 2>/dev/null; _warn "$filepath: sudo cache lapsed — cannot determine presence"; _log "CHECK_FILE_SUDO_LAPSE: $filepath"; return 1; end
    end
    set -l _su false; _is_system_dst "$filepath"; and command -q sudo; and set _su true
    _as $_su test -e "$filepath" 2>/dev/null; and begin; _fail "Not a regular file: $filepath"; return 1; end # a directory or device: present, not missing
    if test "$_su" = true; and not sudo -n true 2>/dev/null; _fail "File NOT FOUND or not a regular file: $filepath (sudo cache lapsed)"; return 1; end
    _fail "File NOT FOUND: $filepath"; return 1
end
function _cg_access_ok --argument-names file label use_sudo --description "Preflight read access check (use_sudo: sudo-mediated probe)"
    if test "$use_sudo" = false
        test -r "$file"; and return 0
        if test -f "$file"
            _fail "  $label: PERMISSION DENIED (check its owner and mode)"
        else
            _fail "  $label: FILE NOT FOUND"
        end
        return 1
    end
    if not command -q sudo; _fail "  $label: sudo required to read $file"; return 1; end
    if not sudo -n test -f "$file" 2>/dev/null; sudo -n true 2>/dev/null; or begin; _warn "  $label: sudo cache lapsed — re-run ry-verify"; return 1; end; _fail "  $label: FILE NOT FOUND"; return 1; end # a lapse fails test -f too
    return 0
end

# ── CHECK HELPERS: GREP/TOKEN (SUDO-AWARE FILE-CONTENT ASSERTIONS) ──
function _ry_sourced_text --argument-names use_sudo file --description "A shell-sourced conf's text as bash's source takes its NUL bytes (rc 126: bash refuses the file)"
    _as $use_sudo env LC_ALL=C awk 'BEGIN { RS = "\0"; ORS = "" }
{ if ($0 != "" || NR == 1) k = 0; if (!d) t = t $0; if (RT != "") { if (++k % 2) n++; else d = 1 } }
END { if (n > 256) exit 126; print t }' "$file" 2>/dev/null # bash drops a NUL but keeps the next one of a run, which ends the text; past 256 dropped it takes the file for a binary
end
function _ry_sourced_var --argument-names use_sudo file key --description "What bash leaves in KEY of a shell-sourced conf: the count of its KEY= assignments, then s and a string, or a and an array's words; -1 alone: not what the file lists; nothing: no text but comments"
    _ry_sourced_text $use_sudo "$file" | command env LC_ALL=C awk -v K="$key" 'function ex(g, k, i, h, o, c) { for (i = 1; !U && (h = substr(s, i, 1)) != ""; i++) { c = substr(k, 1, 1); o = substr(s, i + 1, 1)
if (h == "\\\\" && c != "\047") i++; else if (h == c || h == "\047" && c == "$") { if ((k = substr(k, 2)) == "") return i } else if (c ~ /[\047$`]/) continue
else if (h == "$" && o ~ /[({[]/ || h == "[" && c == "]") { k = (h == "[" || o == "[" ? "]" : o == "(" ? ")" : "}") k; if (h == "$") i++ } else if (h ~ /["`]/ || h == "(" && c ~ /^\)?$/) k = (h == "(" ? ")" : h) k
else if (h == "\047" && c != "\"") k = (substr(s, i - 1, 1) == "$" ? "$" : h) k
else if (h == "#" && !g && c == ")" && substr(s, i - 1, 1) ~ /[ \t\n;&|(]/) while (substr(s, i + 1, 1) ~ /[^\n]/) i++ }; U = 1; return 0 }
function br(w, i, j, n, d, e, c, p, r) { for (i = 1; (c = substr(w, i, 1)) != ""; i++) if (c == "\005" && substr(w, i + 1, 1) != "\007") { n = d = e = r = 0; for (j = i + 1; !e && (c = substr(w, j, 1)) != ""; j++) if (c == "\005") d++; else if (c == "\007" && d) d--; else if (!d) { if (c == "\006") p[++n] = j; else if (c == "\007" && (n || r)) e = j; else if (substr(w, j) ~ /^\.\.[^\007]/) r = 1 }
if (e && n) { p[0] = i; p[n + 1] = e; for (j = 0; j <= n; j++) br(substr(w, 1, i - 1) substr(w, p[j] + 1, p[j + 1] - p[j] - 1) substr(w, e + 1)); return }
if (e) { c = substr(w, i + 1, e - i - 1); if (c ~ /\006|^(-?[0-9]+\.\.-?[0-9]+|[A-Za-z]\.\.[A-Za-z])(\.\.-?[0-9]+)?$/) { w = substr(w, 1, i - 1) "\002{\003" substr(w, i + 1); e += 2 }; i = e } }
gsub(/\005/, "{", w); gsub(/\006/, ",", w); gsub(/\007/, "}", w); if (w != "" || Q) v[++m] = w }
function word(q, d, l, x) { w = ""; Q = 0; for (q = d = 0; s != ""; s = substr(s, l + 1)) { l = 1; if (s ~ /^\\\\\n/) { l = 2; continue }
if (s ~ /^"/ && (d || ex() || s ~ /^"([^"\\\\]|\\\\.)*"/)) { d = !d; Q = 1 } else if (d ? match(s, /^[^"\\\\$`]+/) : match(s, /^[^ \t\n;&|<>()"\047\\\\$`]+/)) { x = substr(s, 1, l = RLENGTH)
if (A && !d) { gsub(/[*[]/, "\002&\003", x); gsub(/[{]/, "\005", x); gsub(/,/, "\006", x); gsub(/}/, "\007", x); gsub(/\?/, "\010", x); if (!q) sub(/^~/, "\002~\003", x) }; w = w x }
else if (d ? s ~ /^\\\\[$`"\\\\]/ : s ~ /^\\\\./) { l = 2; w = w substr(s, 2, 1) } else if (!d && match(s, /^\$\047([^\047\\\\]|\\\\.)*\047/)) { x = substr(s, 1, l = RLENGTH); Q = 1; w = w (x ~ /\\\\/ ? "\002" x "\003" : substr(x, 3, l - 3)) } else if (!d && match(s, /^\047[^\047]*\047/)) { w = w substr(s, 2, (l = RLENGTH) - 2); Q = 1 }
else if (s ~ /^(`|\$[({[])/ && (l = ex()) || match(s, /^\$([A-Za-z_][A-Za-z0-9_]*|[0-9*@#?$!-])/) && (l = RLENGTH)) { x = substr(s, 1, l); gsub(/[ \t\n]+/, " ", x); w = w "\002" x "\003" }
else if (!d && w ~ /[?*+@!\010]$|[*]\003$/ && s ~ /^\(/ && (l = ex(1))) w = w (A ? "\002" substr(s, 1, l) "\003" : substr(s, 1, l)); else if (d || s ~ /^[$`]/) { l = 1; if (d || s !~ /^\$"/) w = w substr(s, 1, 1) } else break; q = 1 }; sub(/\010$/, "?", w); gsub(/\010/, "\002?\003", w); return q }
function undo() { if (t) { b = 1; y = Y }; t = 0 }
BEGIN { RS = "\0" } { s = $0; gsub(/[\001-\003\005-\010]/, "\004", s) }
END { for (P = 1; s != "";) { if (match(s, /^([ \t]|\\\\\n|#[^\n]*)+/)) { s = substr(s, RLENGTH + 1); continue }
while (match(s, /^[^ \t\n;&|<>()"\047\\\\$`]+\\\\\n/)) s = substr(s, 1, RLENGTH - 2) substr(s, RLENGTH + 1); if (match(s, /^[0-9]+[<>]/)) s = substr(s, RLENGTH)
if (match(s, /^(&&|\|\||&>|[\n;&|()<>])/)) { o = substr(s, 1, RLENGTH); s = substr(s, RLENGTH + 1); if (o ~ /[<>]/) { x = s ~ /^<[^<]/; sub(/^[<>&|]*-?[ \t]*/, "", s); word(); if (x) { E = w; gsub(/[^A-Za-z0-9_]/, "[&]", E) }; continue }; if (o == "\n" && E != "") { if (match("\n" s "\n", "\n\t*" E "\n")) s = substr(s, RSTART + RLENGTH - 1); E = "" }; if (o ~ /^[&|]$/) undo(); P = o == "\n" || P && !C && o !~ /[()]/; X = o ~ /\|/; C = t = 0; continue }
f = 1; if (C || !match(s, /^[A-Za-z_][A-Za-z0-9_]*(\[[^]]*\])?[+]?=/)) { if (!word()) s = substr(s, 2); else if (!C) { C = w != "export"; undo() }; continue }
k = substr(s, 1, RLENGTH - 1); s = substr(s, RLENGTH + 1); a = sub(/[+]$/, "", k); m = 0; if (c = s ~ /^\(/) { A = 1; for (s = substr(s, 2);; br(w)) { sub(/^([ \t\n]|\\\\\n|#[^\n]*)+/, "", s); if (!word()) break }; A = 0; z = s !~ /^\)/; s = substr(s, 2); if (word()) z = 1 } else { word(); v[1] = w; z = s ~ /^\(/ }
if (!P || X || k != K && index(k, K "[") != 1) continue; if (!t) { t = 1; Y = y }; if (k != K) { b = 1; y = "a"; continue }; if (z) { c = 0; v[1] = "(" }; if (!a) { n++; if (c || y != "a") y = N = b = 0 }
if (c) { y = "a"; for (i = 1; i <= m; i++) V[++N] = v[i] } else if (a && y == "a" && N) b = 1; else { V[1] = (a && N ? V[1] : "") v[1]; if (!N) N = 1; if (!y) y = "s" }; if (z) b = 1 }
if (b) print -1; else if (f) { print n + 0; if (y) { print y; for (i = 1; i <= N; i++) { gsub(/\n/, "\001", V[i]); print V[i] } } } }' 2>/dev/null # ex(): the length of the $(...), ${...}, `...`, or "..." that s opens with, or of the (...) of an extglob pattern (g: # is no comment there); 0: it never closes, and none is looked for behind that. word(): the next word, unquoted; between \002 and \003 what bash expands: a $x, ${...}, $(...), $[...], `...`, a $'...' with an escape, and, in an array (A), the sign of a ~, a file name pattern, [n]=, or {1..3}. br(): an array's word with its brace lists expanded; \005, \006, \007, and \010 are its unquoted { , } and ?, of which the last at a word's end is mkinitcpio's. E: what ends a here-document. A line is read to its end while only assignments come, as one behind a command can hang on a condition. -1: a word glued to an array, += of a string to one, one entry set alone, or an assignment bash makes for a single command, on a pipe, or in the background. A line end inside a value: \001
    set -l _ps $pipestatus; test "$_ps[1]" -eq 0; and test "$_ps[2]" -ne 0; and return 125; return $_ps[1] # 125: the parser failed, which would read as a file without text
end
function _chk_grep --argument-names file pattern label match cmt sec --description "Check a file for a token: a line, a word, or a key's value as its parser reads it"
    test -z "$label"; and set label "$pattern"; _log "CHECK_GREP: file=$file pattern=$pattern"
    set -l use_sudo false; string match -q '/boot/*' -- "$file"; and set use_sudo true
    if test "$use_sudo" = false; and not test -r "$file"; and _is_system_dst "$file"; set use_sudo true; end # sudo read avoids false DENIED on perms drift
    _cg_access_ok "$file" "$label" $use_sudo; or return 1
    if test "$match" = sh # bash splits the text itself: a value can span lines, and a line hold several assignments
        set -l _k (string replace -r -- '=.*' '' "$pattern"); set -l _v (_ry_sourced_var $use_sudo "$file" "$_k"); set -l _s1 $status; test "$_s1" -eq 0; and not set -q _v[1]; and set _s1 1
        test "$_v[2]" = s; and test "$_k=$_v[3]" = "$pattern"; _cg_grade "$label" "$pattern" $use_sudo "$_s1" $status; return
    end
    set -l _grep_flags -awF # -a: a NUL left in the text ends no line
    contains -- "$match" line kv sd env sysctl ws; and set _grep_flags -axF # KEY=value: -w lets KEY=a,b satisfy KEY=a
    set -l _cg_awk '{ sub(/^[[:space:]]+/, ""); sub(/[[:space:]]+$/, "") } /^#/ { next } NF { print; f=1 } END { exit f ? 0 : 1 }' # whole-line # comments only; exit 1 = no content line
    set -l _cg_nul '{ sub(/\0.*/, "") } ' # what a NUL ends: here its line, as for a reader of C strings (GKeyFile, libkmod)
    set -l _cg_eol 'RS=\n\r?\0?|\r\n?\0?|\0' # systemd's read_line: LF, CR, and NUL each end a line; LF and CR side by side, and a NUL behind them, end one
    set -l _cg_av # awk: S=sep C=join Q|D|U=quote E=no empty value K=sysctl G|P=bare W=section
    switch "$match"
        case kv; set _cg_av -v S== -v G=1; test "$cmt" = hash; or set -a _cg_av -v P=1 # G: MangoHud keeps a bare key, as k=1; P: what GKeyFile rejects fails
        case sd; set _cg_av -v S== -v C=1 -v $_cg_eol # systemd: a trailing \ joins over comments, a section header that 261 and later refuse ends the reading, as does a line that is not UTF-8
        case env; set _cg_av -v S== -v U=1; string match -q -- '*/environment.d/*' "$file"; and set -a _cg_av -v E=1; set _cg_nul '/\0/ { e = 2; exit } ' # EnvironmentFile=, environment.d: ev() unwraps quotes and escapes; one NUL and systemd reads none of the file; E: environment.d skips a key without a value
        case sysctl; set _cg_av -v S== -v K=1 -v $_cg_eol # sysctl.d: a - prefix, and separators (/ or .) also doubled, in front, or at the end; one alone between two of the other kind counts for nothing
        case ws; _resolve_systemd_ver; set _cg_av -v 'S= ' -v D=1; test "$_RY_SD_SQ" = 1; and set -a _cg_av -v Q=1 # systemd-boot strips double quotes, from 257.11, 258.4, 259.1, and 260 on single ones too
            set _cg_nul 'z { exit } { z = sub(/\0.*/, "") } ' # and its text ends at the first NUL
    end
    set -q _cg_av[1]; and set -a _cg_av -v "W=$sec"; and set _cg_awk 'function ev(v, o, q, i, c, n) { for (i = 1; (c = substr(v, i, 1)) != ""; i++) { if (q == "\047") { if (c == q) q = ""; else o = o c; continue }
if (q == "\"") { if (c == q) q = ""; else if (c == "\\\\") { c = substr(v, ++i, 1); o = o (c ~ /["\\\\$`]/ ? "" : "\\\\") c } else if (c != "\005") o = o c; continue }
if (q == "") { if (c ~ /[[:space:]]/) continue; if (c ~ /["\047]/) { q = c; continue } }; q = "v"; if (c == "\\\\") c = substr(v, ++i, 1); else if (c == "\005") c = ""; else if (c ~ /[[:space:]]/) { o = o c; continue }; o = o c; n = length(o) }; return q == "v" ? substr(o, 1, n) : o }
{ sub(/^[[:space:]]+/, ""); sub(/[[:space:]]+$/, "") } /^#/ { next }
C && !/^;/ { t = $0; gsub(/[\302-\337][\200-\277]|\340[\240-\277][\200-\277]|[\341-\357][\200-\277][\200-\277]|\360[\220-\277][\200-\277][\200-\277]|[\361-\363][\200-\277][\200-\277][\200-\277]|\364[\200-\217][\200-\277][\200-\277]/, "", t); if (t ~ /[\200-\377]/) { f = 1; exit } }
P && NF { if ($0 ~ /^\[/) { if ($0 ~ /^\[[^][[:cntrl:]]+\]$/) g = 1; else { e = 1; exit } } else if (!g || $0 !~ /^[^]=[]*[^]=[ ](\[[[:alnum:]_.@-]*\])?[[:space:]]*=/) { e = 1; exit } }
C && /^\[/ && !/^\[[^[*?"\047\\\\[:cntrl:]]+\]$/ { f = 1; exit } W != "" && /^\[.*\]$/ { s = $0; f = 1; next }
NF { f=1; if (W != "" && s != "[" W "]") next; i=(S == "=" ? index($0, "=") : match($0, /[[:space:]]/)); k=(i ? substr($0, 1, i-1) : $0); v=(i ? substr($0, i+1) : ""); sub(/[[:space:]]+$/, "", k); sub(/^[[:space:]]+/, "", v); if (U) v = ev(v); else if (Q && v ~ /^(".*"|\047.*\047)$/ || D && v ~ /^".*"$/) v = substr(v, 2, length(v) - 2); if (E && v == "") next; if (K)
{ d = sub(/^-[[:space:]]*/, "", k); if (k ~ /^[^.]*\//) { while (sub(/(^|\/)\.(\/|$)/, "/", k)); gsub(/^\/+|\/+$/, "", k); gsub(/\./, "\001", k); gsub(/\/+/, ".", k); gsub(/\001/, "/", k) } else { while (sub(/(^|\.)\/(\.|$)/, ".", k)); gsub(/^\.+|\.+$/, "", k); gsub(/\.+/, ".", k) } }; if (i || G || (K && d)) a[s SUBSEP k]=(i ? k S v (G && !P && v == "1" ? "\n" k : "") : k) } END { if (e) exit e + 2; for (x in a) print a[x]; exit f ? 0 : 1 }' # per section, each key's last assignment wins
    if test "$cmt" = inline; or begin; not contains -- "$match" line kv sd env sysctl ws; and test "$cmt" != udev; end; set _cg_awk '{ sub(/[[:space:]]+#.*$/, "") } '$_cg_awk; end # word checks, nft: a trailing # comment too
    test "$cmt" = hash; and set _cg_nul; and set _cg_awk '{ sub(/#.*$/, ""); if ((i = index($0, "="))) { v = substr($0, i); sub(/\0.*/, "", v); $0 = substr($0, 1, i - 1) v } } '$_cg_awk # MangoHud: a # anywhere starts a comment; a NUL ends a value, but a key with one is unknown
    test "$cmt" = udev; and set _cg_av -v "X= $sec " -v $_cg_eol; and set _cg_awk '{ l = " " FNR " "; if ($0 !~ /^[[:space:]]*#/) while (/\\\\$/ && (getline n) > 0) { if (n ~ /^[[:space:]]*#/) continue; sub(/^[[:space:]]+/, "", n); $0 = substr($0, 1, length($0) - 1) n }
t = $0; for (;;) { sub(/^[[:space:],]+/, "", t); if (t == "" || !match(t, /^[[:alnum:]_]+(\{[^}]*\})?[[:space:]]*([!+:-]?=|==)[[:space:]]*/)) break; t = substr(t, RLENGTH + 1)
if (!match(t, /^(ei|ie|e)"([^"\\\\]|\\\\.)*"/) && !match(t, /^i?"([^"\\\\]|\\\\+"|\\\\+[^"\\\\])*"/)) { t = "!"; break }; t = substr(t, RLENGTH + 1) }
if (t != "" || index(X, l)) { f = f || $0 ~ /^[[:space:]]*[^[:space:]#]/; next } } '$_cg_awk # udev joins \ lines, then drops a rule it cannot parse; sec: line numbers of the rules udevadm says it ignores
    set _cg_awk "$_cg_nul$_cg_awk"
    contains -- "$match" sd env; and set _cg_awk '{ while ($0 !~ /^[[:space:]]*[#;]/) { t = $0
q = !C && match(t, /^[^=]*=([[:space:]]|"([^"\\\\]|\\\\.)*"|\047[^\047]*\047)*/) ? substr(t, RLENGTH + 1, 1) : ""; j = q != "\047" && match(t, /\\\\+$/) && RLENGTH % 2; if (!j && q !~ /["\047]/) break; if ((getline n) <= 0) { if (j) sub(/\\\\$/, C ? "" : "\005"); break }
if (C && n ~ /^[[:space:]]*[#;]/) continue; $0 = (j ? substr(t, 1, length(t) - 1) : t "\001") (C ? " " : j ? "\005" : "") n } } '$_cg_awk # an odd run of trailing \ joins the next line, unless in a comment or '...'; env: so does an open quote, its newline kept as \001, and a joined one as \005, as a blank in front of it belongs to the value
    _as $use_sudo env LC_ALL=C awk $_cg_av "$_cg_awk" "$file" 2>/dev/null | command grep $_grep_flags -- "$pattern" >/dev/null 2>/dev/null; set -l _ps $pipestatus # LC_ALL=C: in a UTF-8 locale . and [^x] stop at a byte that is not UTF-8
    _cg_grade "$label" "$pattern" $use_sudo "$_ps[1]" "$_ps[2]"
end
function _cg_grade --argument-names label pattern use_sudo s1 g --description "_chk_grep sub: Grade the parse (stage 1) and grep rcs: present, MISSING, or unreadable"
    switch "$s1"
        case 0
        case 1
            if test "$use_sudo" = true; and not sudo -n true 2>/dev/null; _warn "  $label: sudo cache lapsed during read — cannot determine presence"; return 1; end
            _fail "  $label: MISSING (its reader finds no non-comment line in the file)"; return 1
        case 3
            _fail "  $label: MISSING (not GKeyFile-parsable: its parser reads none of the file)"; return 1
        case 4
            _fail "  $label: MISSING (a NUL byte in the file: systemd reads none of it)"; return 1
        case '*'
            if test "$use_sudo" = true; and not sudo -n true 2>/dev/null; _warn "  $label: sudo cache lapsed during read — cannot determine presence"; return 1; end
            _fail "  $label: unreadable (awk rc=$s1)"; return 1
    end
    switch "$g"
        case 0
            _ok "  $label: present"; return 0
        case 1
            set -l _x ""; test "$label" != "$pattern"; and set _x " (expected: $pattern)"; _fail "  $label: MISSING$_x"; return 1
        case '*'
            _warn "  $label: grep error rc=$g (binary/IO/regex) — cannot determine presence"; return 1
    end
end
function _chk_token_in --argument-names line token label opt ok_word --description "Verify a token is present in a config line, bounded by whitespace, parens, =, or quotes; WARN where bash expands a part of the line (\x02), which can hold it"
    test -n "$ok_word"; or set ok_word present
    set -l _re (string escape --style=regex -- "$token"); test "$opt" = '?'; and set _re "$_re\\??" # mkinitcpio MODULES: name? loads only if present
    if string match -qr -- "(^|[\\s(=\"'])$_re([\\s)\"']|\$)" "$line"
        _ok "  $label: $ok_word"
    else if string match -q -- '*'\x02'*' "$line"
        _warn "  $label: cannot check (bash expands part of the array)"
    else
        _fail "  $label: MISSING"
    end
end
function _kp_last --argument-names line param --description "_vsb_kp_rows, _vsb_entry_options, _check_phase_cmdline, and _vrk_cmdline sub: rc 1 = param is not on a kernel command line, rc 2 = an unmanaged value of its key comes after it (printed)"
    string match -qr -- '^(rw\z|fsck\.)' "$param"; or set line (string replace -r -- '(?<!\S)--(?!\S).*' '' "$line") # the kernel hands what follows a lone -- to init; systemd reads rw, ro, and fsck.* from the whole line
    set -l _k (string match -r -- '^[^=]+' "$param" | string escape --style=regex | string replace -ar -- '\\\\?[-_]' '[-_]') # - and _ are alike in a key
    set -l _v (string match -r -- '=.*' "$param" | string escape --style=regex)
    string match -qr -- "(?<!\S)$_k$_v(?!\S)" "$line"; or return 1
    if test "$param" = rw; set _k 'r[ow]'; else if test "$param" = iommu=pt; set _k 'iommu(?:\.passthrough)?=\S*'; else if set -q _v[1]; set _k "$_k=\S*"; else; return 0; end # any other flag takes no value; iommu.passthrough= sets the same default domain type, and the later one wins
    set -l _l (string match -ar -- "(?<!\S)$_k(?!\S)" "$line")[-1] # most keys take their last value; console=, hugepagesz=, and systemd.mask= take each, so KERNEL_PARAMS can hold several of theirs
    string match -qr -- '^iommu\.passthrough=([1yYtTeE]|[oO][nN])' "$_l"; and return 0 # the same as iommu=pt
    contains -- (string replace -r -- '^[^=]*=' '' "$_l") (string replace -r -- '^[^=]*=' '' "$param" (string match -r -- "^$_k\$" $KERNEL_PARAMS)); and return 0
    printf '%s\n' "$_l"; return 2
end
function _chk_bash_syntax --argument-names file effect --description "FAIL a shell-sourced conf bash cannot parse, as its tool then reads none of it (rc 1: skip the file's other rows)"
    set -l _su false; test -r "$file"; or set _su true # perms drift: read as root
    _as $_su test -f "$file" 2>/dev/null; or return 0 # awk waits on a FIFO for a writer; the read after this one reports it, a missing file, or a sudo lapse
    set -l _err (_ry_sourced_text $_su "$file" | command env -i LC_ALL=C bash -n $argv[3..] 2>&1 >/dev/null); set -l _ps $pipestatus # -n: parsed, never run; -i: bash would parse an exported BASH_ENV's file too
    if test "$_ps[1]" -eq 126; set _err "bash: cannot execute binary file"
    else if not contains -- "$_ps[2]" 1 2 # 0: it parses; 126, 127: bash did not read it
        if test "$_ps[1]" -ne 0; and test "$_su" = true; and not sudo -n true 2>/dev/null; _warn "  $file: sudo cache lapsed during read — remaining checks skipped"; return 1; end
        test "$_ps[2]" -eq 0; or _warn "  $file: syntax unverified (bash rc=$_ps[2])"; return 0
    end
    _fail "  $file"(string replace -r -- '^bash' '' "$_err[1]" | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?')" — bash cannot parse the file, so $effect; remaining checks skipped"; return 1 # the error can quote the file's bytes
end

# ── MKINITCPIO HOOK VALIDATORS ──
function _mkinitcpio_hook_exists --argument-names hook --description "Find a HOOKS entry's build script in an initcpio install dir (0 found, 1 absent, 2 sudo lapsed)"
    test -z "$hook"; and return 1
    for _d in /etc/initcpio/install /usr/lib/initcpio/install; test -f "$_d/$hook"; and return 0; end # this user first: no sudo exec per hook
    for _d in /etc/initcpio/install /usr/lib/initcpio/install; sudo -n test -f "$_d/$hook" 2>/dev/null; and return 0; end # mkinitcpio reads them as root
    sudo -n true 2>/dev/null; or return 2 # lapsed: no verdict either way
    return 1
end
function _vmh_existence_only --description "_ry_validate_mkinitcpio_hooks sub: Existence-only path: one _ok, _warn, or _fail row per hook"
    set -l errors 0
    for hook in $argv
        test -z "$hook"; and continue
        _mkinitcpio_hook_exists "$hook"; set -l _he $status
        if test "$_he" -eq 0
            _ok "  $hook: exists"
        else if test "$_he" -eq 2
            _warn "  $hook: cannot check (sudo cache lapsed)"; set errors (math $errors + 1)
        else
            _fail "  $hook: NOT FOUND"; set errors (math $errors + 1)
        end
    end
    test "$errors" -eq 0
end
function _ry_validate_mkinitcpio_hooks --description "Check live mkinitcpio HOOKS presence: _ok/_warn/_fail per hook (ordering not re-checked here)"
    test "$argv[1]" = --existence-only; and set --erase argv[1] # the sole mode here; ry-install keeps the ordering branch
    _vmh_existence_only $argv
end

# ── MANAGED FILE PROBES: CONF ARRAY + CONTENT BYTES + MODE/OWNER DRIFT ──
function _ry_mkinitcpio_array --argument-names key raw --description "A key of mkinitcpio.conf as mkinitcpio gets it from bash: KEY=(words), or KEY=\"text\" for a string it splits itself; a \$x or \$(...) in it reads as its text, raw: between \x02 and \x03; rc 3 = not what the file lists"
    set -l file /etc/mkinitcpio.conf; set -l _out; set -l _src
    if test -r "$file"
        test -f "$file"; or return 1 # a regular file only: awk waits on a FIFO for a writer
        set _out (_ry_sourced_var false "$file" "$key"); set _src $status
    else
        sudo -n test -e "$file" -a ! -f "$file" 2>/dev/null; and return 1 # the same as root; a missing file reads as no assignment
        set _out (_ry_sourced_var true "$file" "$key"); set _src $status
    end
    if test "$_src" -ne 0 # 2: sudo lapsed, 1: unreadable; a missing file: no assignment
        test -r "$file"; or sudo -n true 2>/dev/null; or return 2
        test -e "$file"; or sudo -n test -e "$file" 2>/dev/null; and return 1; return 0
    end
    test "$_out[1]" = -1; and return 3 # as with a word after an array's ), or a += with no ( on one: mkinitcpio reads hook "(base" or "baseencrypt", or none
    set -q _out[2]; or return 0 # no assignment
    test "$_out[1]" -gt 1 2>/dev/null; and not contains -- "$file:$key" $_RY_MKI_DUP_WARNED; and set -ga _RY_MKI_DUP_WARNED "$file:$key"; and _warn "  $file: multiple $key= assignments ($_out[1]) — using the last (the file is shell-sourced)" # once per key per run: boot + syntax both read HOOKS
    set -l _w $_out[3..]; set -l _q '"' '"'
    if test "$_out[2]" = a; set _q '(' ')'; contains -- "" $_w; and return 3; end # an empty entry, as from "", names no hook or module
    if test "$key" = COMPRESSION; set _w $_w[1] # mkinitcpio reads "$COMPRESSION": of an array the first entry
    else if test "$_out[2]" = s; set _w (string replace -r -- '\x01.*' '' "$_w" | string match -ar -- '(?:\x02[^\x03]*\x03|[^ \x02]+)+'); end # arrayize_config: read -a takes the first line and splits it at each space
    not contains -- "$key" BINARIES FILES; and string replace -ar -- '\x02[^\x03]*\x03' '' $_w | string match -qr -- '[\s\x01()"\']'; and return 3 # no hook, module, or option holds a blank, a quote, or a parenthesis: quotes joined several, or a CR stayed
    set _w "$key=$_q[1]$_w$_q[2]"; test "$raw" = raw; or set _w (string replace -ar -- '[\x02\x03]' '' "$_w"); printf '%s\n' "$_w"
end
function _ry_content_bytes --argument-names dst --description "Raw bytes of embedded content" # pipestatus[1]=gen rc
    set -l _content (_ry_get_file_content "$dst" 2>/dev/null | string collect --no-trim-newlines --allow-empty); set -l _ps $pipestatus
    test "$_ps[1]" -ne 0; and return "$_ps[1]"
    printf '%s' "$_content"
end
function _ry_mode_drift --argument-names dst use_sudo perms --description "Emit the current mode when it differs from the managed contract, else nothing (rc 2: unread)"
    test "$use_sudo" = true; and string match -q '/boot/*' -- "$dst"; and return 1 # vfat synthesizes modes from mount options; a user file is not on the ESP
    _is_symlink "$dst" $use_sudo; set -l _ln $status; test "$_ln" -eq 0; and return 1; test "$_ln" -eq 1; or return 2 # a link: its own mode is moot; a lapsed probe: no verdict
    set -l _cur (_as $use_sudo stat -c '%a' -- "$dst" 2>/dev/null | string trim --); test -z "$_cur"; and return 2
    test "$_cur" = (string replace -r '^0+(?=.)' '' -- "$perms"); and return 1
    printf '%s' (string pad -w 4 -c 0 -- "$_cur") # 0644 form, as the contract
end
function _ry_owner_drift --argument-names dst --description "Emit a system dst's owner when it is not root:root, else nothing (rc 2: unread)"
    string match -q '/boot/*' -- "$dst"; and return 1 # vfat synthesizes owners from mount options
    _is_symlink "$dst" true; set -l _ln $status; test "$_ln" -eq 0; and return 1; test "$_ln" -eq 1; or return 2 # a link: its owner is moot; a lapsed probe: no verdict
    set -l _ow (sudo -n stat -c '%U:%G' -- "$dst" 2>/dev/null | string trim --); test -n "$_ow"; or return 2; test "$_ow" != root:root; or return 1
    printf '%s' "$_ow"
end

# ── VERIFY-STATIC: BOOT (LOADER + SDBOOT) ──
function _vsb_esp_layout --description "_vsb_loader sub: ESP at /boot or /boot linked to it, \$BOOT on it (no XBOOTLDR), as ry-install requires"
    set -l _bp (_resolve_boot_path); test -n "$_bp"; or return 0 # unresolved: the entries row reports it
    set -l _esp (_resolve_esp); set -l _rb (command readlink -f -- /boot 2>/dev/null); test -n "$_rb"; or set _rb /boot # /boot linked to the ESP passes
    set -l _lay; set -l _fs
    if test "$_RY_ESP_VIA" != bootctl; and not sudo -n true 2>/dev/null; _warn "  ESP layout: unverified (sudo cache lapsed)"; return 0; end # bootctl may have failed for it alone
    if test "$_RY_BOOT_VIA" = bootctl; and test "$_RY_ESP_VIA" != bootctl # bootctl -x found $BOOT, -p no ESP
        set _lay "XBOOTLDR \$BOOT=$_bp, no ESP found"; test "$_RY_ESP_VIA" = findmnt; and test "$_esp" != "$_bp"; and set _lay "XBOOTLDR \$BOOT=$_bp, ESP=$_esp" # findmnt's vfat: one bootctl -p rejected or never searched
    else if test "$_bp" != "$_esp"; or test "$_esp" != "$_rb"
        set _lay "ESP=$_esp, \$BOOT=$_bp"
    else if test "$_RY_ESP_VIA" = fallback # as ry-install's vfat gate: a fallback /boot must be vfat
        set _fs (command findmnt -n -o FSTYPE /boot 2>/dev/null | string trim -- | string match -v -- autofs)[-1]; test -n "$_fs"; or set _fs none
        test "$_fs" = vfat; or set _lay "no ESP found, /boot fstype=$_fs"
    end
    if not set -q _lay[1]; test "$_rb" = /boot; or set _rb "$_rb, /boot linked to it"; _ok "  ESP layout: ESP at $_rb, no XBOOTLDR"; return 0; end
    set -g _RY_ESP_REFUSED true; _fail "  ESP layout: $_lay — systemd-boot reads loader.conf only from the ESP"; _info "  ↳ Mount the ESP at /boot, or link /boot to it, with no XBOOTLDR: ry-install refuses this layout"
    _log "VERIFY_ESP_LAYOUT_FAIL: esp=$_esp boot=$_bp boot_dir=$_rb esp_via=$_RY_ESP_VIA boot_via=$_RY_BOOT_VIA"
end
function _vsb_loader --description "_verify_static_boot sub: /boot/loader/loader.conf key/value verification"
    _echo "── loader.conf ──"; _vsb_esp_layout; _chk_file /boot/loader/loader.conf; or return 0
    for kv in "default $LOADER_DEFAULT" "timeout $LOADER_TIMEOUT" "console-mode $LOADER_CONSOLE_MODE" "editor $LOADER_EDITOR"; _chk_grep /boot/loader/loader.conf "$kv" "" ws; end
end
function _vsb_kp_rows --argument-names line where --description "_vsb_sdboot and _vsb_cmdline sub: One row per KERNEL_PARAMS token (argv[3..] adds others) in the text a boot entry takes its options from, judged as the kernel reads it; one WARN for those that a part bash expands can hold"
    set -l _unk
    for param in $KERNEL_PARAMS $argv[3..]
        set -l _x (_kp_last "$line" "$param"); set -l _xr $status
        if test "$_xr" -ne 0; and string match -q -- '*'\x02'*' "$line"; set -a _unk "$param"; continue; end
        set -l _sf "MISSING from $where"; test "$_xr" -eq 2; and set _sf "another value follows in $where ($_x)"
        _chk_present $_xr "$param" "$_sf"
    end
    set -q _unk[1]; and _warn "  $where: cannot check "(count $_unk)" kernel parameter(s) (bash expands part of it): $_unk"
    string match -qr -- '(?<!\S)--(?!\S)' "$line"; and _warn "  $where: holds a lone --, past which the kernel reads no parameter of its own"; return 0
end
function _vsb_sdboot --description "_verify_static_boot sub: Check sdboot-manage.conf LINUX_OPTIONS + keys"
    _echo "── sdboot-manage.conf ──"; _chk_file /etc/sdboot-manage.conf; or return 0
    _chk_bash_syntax /etc/sdboot-manage.conf "sdboot-manage writes no entry (systemd-boot-manager 22+)"; or return 0
    set -l _o (_ry_sourced_var false /etc/sdboot-manage.conf LINUX_OPTIONS); set -l _rd_rc $status
    if test "$_rd_rc" -ne 0 # perms drift: sudo retry before judging missing
        set _o (_ry_sourced_var true /etc/sdboot-manage.conf LINUX_OPTIONS); set _rd_rc $status
        if test "$_rd_rc" -ne 0; and not sudo -n true 2>/dev/null; _warn "  /etc/sdboot-manage.conf: sudo cache lapsed during read — sdboot-manage.conf checks skipped"; return 0; end
        if test "$_rd_rc" -ne 0; _fail "  /etc/sdboot-manage.conf: unreadable (awk rc=$_rd_rc) — sdboot-manage.conf checks skipped"; return 0; end
    end
    set -l _opts_ok true
    if test "$_o[1]" = -1; or test "$_o[2]" = a
        _fail "  /etc/sdboot-manage.conf: LINUX_OPTIONS= is not one quoted string — parameter extraction skipped"; set _opts_ok false
    else if not set -q _o[2]
        _fail "  /etc/sdboot-manage.conf: LINUX_OPTIONS= line missing"; set _opts_ok false
    else if test "$_o[1]" -gt 1
        _warn "  /etc/sdboot-manage.conf: $_o[1] LINUX_OPTIONS= lines — using the last (the file is shell-sourced)"
    end
    if test "$_opts_ok" = true
        set -l _ln (string split -m1 -- \x01 "$_o[3]") # sdboot-manage writes the text behind the entry's options key: a line end in it ends the options
        string match -qr -- '[^\s\x01]' "$_ln[2]"; and _fail "  /etc/sdboot-manage.conf: LINUX_OPTIONS= goes on past a line end — the options of a boot entry stop there"
        _vsb_kp_rows "$_ln[1]" LINUX_OPTIONS
    end
    _chk_grep /etc/sdboot-manage.conf LINUX_FALLBACK_OPTIONS=quiet "" sh
    for _kv in "DEFAULT_ENTRY:$SDBOOT_DEFAULT_ENTRY" "REMOVE_EXISTING:$SDBOOT_REMOVE_EXISTING" "OVERWRITE_EXISTING:$SDBOOT_OVERWRITE" "REMOVE_OBSOLETE:$SDBOOT_REMOVE_OBSOLETE" # emission order
        set -l _p (string split -m1 ':' -- $_kv); _chk_grep /etc/sdboot-manage.conf "$_p[1]=$_p[2]" "" sh
    end
end

# ── VERIFY-STATIC: BOOT (DROP-IN SWEEP + SDBOOT DROP-INS + CMDLINE) ──
function _vsb_dropins --argument-names name conf dots follow keys logkey --description "_vsb_sdboot_dropins and _vsb_mkinitcpio_dropins sub: Drop-ins sourced after a managed conf"
    set -l _found; set -l _unlistable false; set -l _nodot '!' -name '.*'; test "$dots" = true; and set _nodot # dots=true: the tool's own find counts dotfiles
    set -l _fl -H; test "$follow" = true; or set _fl # follow=false: the tool's find never enters a linked dir
    for _dir in $argv[7..-1]
        test -d "$_dir"; or test -L "$_dir"; or continue # a link this user cannot resolve reaches find; -H fails on it
        set -l _hits (command find $_fl "$_dir" -maxdepth 1 -name '*.conf' $_nodot '(' -type f -o -type l ')' -print0 2>/dev/null | string split0); set -l _ps $pipestatus # NUL: a name may hold LF
        if test "$_ps[1]" -ne 0 # a 0700 dir hides its drop-ins from this user: list them as root
            set _hits (sudo -n find $_fl "$_dir" -maxdepth 1 -name '*.conf' $_nodot '(' -type f -o -type l ')' -print0 2>/dev/null | string split0); set _ps $pipestatus
        end
        if test "$_ps[1]" -ne 0; set -l _why "read error"; sudo -n true 2>/dev/null; or set _why "sudo cache lapsed"; _warn "  $_dir: cannot list ($_why) — $name drop-in check skipped"; set _unlistable true; continue; end
        test (count $_hits) -gt 1; and set _hits (path sort -- $_hits)
        for _h in $_hits # the tool reads them as root: a regular file or a link to one
            if test -f "$_h"; or sudo -n test -f "$_h" 2>/dev/null; set -a _found "$_h"; continue; end
            test -e "$_h"; or sudo -n true 2>/dev/null; and continue # this user resolves it, or sudo works: not a regular file
            _warn "  "(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_h")": unresolvable without sudo (sudo cache lapsed) — $name drop-in check incomplete"; set _unlistable true
        end
    end
    if test (count $_found) -eq 0
        test "$_unlistable" = false; and _ok "  No $name drop-ins present"; return 0
    end
    set -l _fd (string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' $_found | string join -- ' ') # control bytes never reach the terminal
    _warn "  "(count $_found)" $name drop-in(s) sourced after $conf — any key they set, $keys included, overrides the managed value: $_fd"
    _log "$logkey: "(string join ',' -- $_found | string collect) # one record: a name holding LF stays one
end
function _vsb_sdboot_dropins --description "_verify_static_boot sub: List sdboot-manage drop-ins that outrank the managed conf"
    _echo "── sdboot-manage drop-ins ──"
    _vsb_dropins sdboot-manage /etc/sdboot-manage.conf false true LINUX_OPTIONS SDBOOT_DROPIN_PRESENT /usr/lib/sdboot-manage.conf.d /etc/sdboot-manage.conf.d # upstream bash glob: skips dotfiles, enters a linked dir
end
function _vsb_cmdline --description "_verify_static_boot sub: Check cmdline KERNEL_PARAMS + root=UUID + rw"
    _echo "── Kernel cmdline ──"; _chk_file /etc/kernel/cmdline; or return 0
    set -l _su false; test -r /etc/kernel/cmdline; or set _su true # perms drift: read as root
    set -l cmdline_content (_as $_su cat -- /etc/kernel/cmdline 2>/dev/null | command tr -d '\0'); set -l _crc $pipestatus[1] # sdboot-manage's $(...) drops each NUL; fish's set ends each line at its first
    if test -z "$cmdline_content"
        test "$_crc" -ne 0; and test "$_su" = true; and not sudo -n true 2>/dev/null; and begin; _warn "  /etc/kernel/cmdline: sudo cache lapsed — cannot determine content"; return 0; end
        test "$_crc" -eq 0; and _fail "  /etc/kernel/cmdline: empty"; or _fail "  /etc/kernel/cmdline: unreadable (cat rc=$_crc)"; return 0
    end
    set -l _rt (string match -ar -- '(?<!\S)root=\S*' "$cmdline_content")[-1] # the last one counts
    if test -n "$_ROOT_UUID"
        set -l _sf MISSING; test -n "$_rt"; and set _sf "MISMATCH ($_rt)"
        test "$_rt" = "root=UUID=$_ROOT_UUID"; _chk_present $status "root=UUID=$_ROOT_UUID" "$_sf in /etc/kernel/cmdline"
    else
        string match -q -- 'root=UUID=?*' "$_rt"; _chk_present $status root=UUID "MISSING from /etc/kernel/cmdline"
    end
    _vsb_kp_rows "$cmdline_content" /etc/kernel/cmdline rw
end

# ── VERIFY-STATIC: BOOT (MKINITCPIO + PRESETS + DROP-INS) ──
function _vsb_mki_unread --argument-names rc --description "_vsb_mkinitcpio and _verify_static_syntax sub: One row for an unread or misread conf (rc 2 = sudo lapse, rc 3 = not as bash reads it)"
    if test "$rc" -eq 2; _warn "  /etc/mkinitcpio.conf: sudo cache lapsed during read — remaining checks skipped"; else if test "$rc" -eq 3; _fail "  /etc/mkinitcpio.conf: bash reads an assignment otherwise (quotes around several entries, a quote closed on a later line, a CR LF line end, a word after an array's closing parenthesis, or += with no parentheses or typed =+) — mkinitcpio does not get the array as listed; remaining checks skipped"; else; _fail "  /etc/mkinitcpio.conf: unreadable (read error)"; end
end
function _vsb_mkinitcpio --description "_verify_static_boot sub: /etc/mkinitcpio.conf MODULES/BINARIES/FILES/HOOKS/COMPRESSION checks"
    _echo "── mkinitcpio.conf ──"; _chk_file /etc/mkinitcpio.conf; or return 0
    if not test -r /etc/mkinitcpio.conf; and not sudo -n true 2>/dev/null; _warn "  /etc/mkinitcpio.conf: unreadable (sudo cache lapsed) — array checks skipped"; return 0; end # an empty read would FAIL every token
    _chk_bash_syntax /etc/mkinitcpio.conf "mkinitcpio builds no image" -O extglob; or return 0 # extglob: as mkinitcpio sets it
    set -l modules_line (_ry_mkinitcpio_array MODULES raw); or begin; _vsb_mki_unread $status; return 0; end; _echo "  Config: "(string replace -ar -- '[\x02\x03]' '' "$modules_line")
    if contains -- amdgpu $MKINITCPIO_MODULES # the generator emits only what the tunable lists
        _chk_token_in "$modules_line" amdgpu amdgpu '?' "present (early KMS)" # amdgpu? is mkinitcpio's optional form
    end
    for mod in $MKINITCPIO_MODULES; test "$mod" = amdgpu; and continue; _chk_token_in "$modules_line" "$mod" "$mod" '?'; end
    for _mka in BINARIES FILES # generator emits both empty; a populated array is drift
        set -l _mkl (_ry_mkinitcpio_array $_mka); or begin; _vsb_mki_unread $status; return 0; end
        if string match -qr -- "^$_mka=\\(\\s*\\)\$" "$_mkl"; _ok "  $_mka=(): empty"; else if test -z "$_mkl"; _fail "  $_mka: no $_mka= line (expected: an empty array)"; else; _fail "  $_mka: $_mkl (expected: an empty array)"; end
    end
    set -l hooks_line (_ry_mkinitcpio_array HOOKS raw); or begin; _vsb_mki_unread $status; return 0; end; _echo "  Config: "(string replace -ar -- '[\x02\x03]' '' "$hooks_line")
    for hook in $MKINITCPIO_HOOKS; _chk_token_in "$hooks_line" "$hook" "$hook"; end
    set -l comp_line (_ry_mkinitcpio_array COMPRESSION raw); or begin; _vsb_mki_unread $status; return 0; end
    _chk_token_in "$comp_line" "$MKINITCPIO_COMPRESSION" "COMPRESSION=$MKINITCPIO_COMPRESSION" # whole token: zstdmt is not zstd
    if set -q MKINITCPIO_COMPRESSION_OPTIONS; and test -n "$MKINITCPIO_COMPRESSION_OPTIONS"
        set -l comp_opts_line (_ry_mkinitcpio_array COMPRESSION_OPTIONS raw); or begin; _vsb_mki_unread $status; return 0; end; set -l _missing
        for _co in $MKINITCPIO_COMPRESSION_OPTIONS; set -l _co_re (string escape --style=regex -- "$_co"); string match -qr -- "(^|[\\s(=\"'])$_co_re([\\s)\"']|\$)" "$comp_opts_line"; or set -a _missing "$_co"; end
        if test (count $_missing) -eq 0
            _ok "  COMPRESSION_OPTIONS=$MKINITCPIO_COMPRESSION_OPTIONS: present"
        else if string match -q -- '*'\x02'*' "$comp_opts_line"
            _warn "  COMPRESSION_OPTIONS: cannot check (bash expands part of the array)"
        else
            _fail "  COMPRESSION_OPTIONS: missing tokens: $_missing"
        end
    end
end
function _vsb_preset_values --argument-names key --description "_vsb_mkinitcpio_dropins, _vsb_syu_hint, _vsb_fix, and _vsb_entries sub: Preset _config, _image, or _options values (key), as root where needed (rc 2 = sudo lapse)"
    set -l _d /etc/mkinitcpio.d; set -l _pf /etc/mkinitcpio.d/*.preset
    if test -d "$_d"; and begin; not test -r "$_d"; or not test -x "$_d"; end # a 0700 or x-only dir hides its presets: list as root
        set _pf (sudo -n find -H $_d -maxdepth 1 -name '*.preset' -not -name '.*' -print0 2>/dev/null | string split0); test "$pipestatus[1]" -eq 0; or begin; sudo -n true 2>/dev/null; or return 2; return 1; end; test (count $_pf) -gt 1; and set _pf (path sort -- $_pf)
    end
    set -q _pf[1]; or return 0
    set -l _awk '{ for (a = 0;;) { sub(/^[ \t;&|(){}<>]+/, ""); if ($0 == "" || /^#/) break; k = match($0, /^[A-Za-z_][A-Za-z0-9_]*[+]?=/) ? substr($0, 1, RLENGTH) : ""; $0 = substr($0, length(k) + 1)
match($0, /^(\([^)]*\)|"[^"]*"|\047[^\047]*\047|[^ \t;&|<>()"\047])*/); l = substr($0, RLENGTH + 1) ~ /^["\047]/ ? length($0) : RLENGTH; v = substr($0, 1, l); $0 = substr($0, l + 1)
if (k == "") { if (a || v == "export") continue; break }; a = 1; gsub(/["\047]/, "", v)
if (k ~ /^PRESETS[+]?=$/ && gsub(/^\(|\).*$/, "", v)) { if (k !~ /[+]/) n = 0; m = split(v, t); for (i = 1; i <= m; i++) P[++n] = t[i]; ps = 1 } else if (sub("_" K "=$", "", k)) C[k] = v } }
END { if (!ps) { for (k in C) if (C[k] != "") print C[k]; exit } for (i = 1; i <= n; i++) { x = C[P[i]]; if (x == "") x = C["ALL"]; if (x != "") print x } }' # as mkinitcpio -P: per p in PRESETS, ${p}_config, else ALL_config; no one-line PRESETS=(...): every one. A line that starts with an assignment is read word by word to its end, one behind a condition included
    set -l _l
    for _f in $_pf
        test -f "$_f"; or sudo -n test -f "$_f" 2>/dev/null; or begin; test -e "$_f"; or sudo -n true 2>/dev/null; or return 2; continue; end # a regular file only: awk waits on a FIFO for a writer
        set -l _su false; test -r "$_f"; or set _su true # a preset this user cannot read: read it as root
        set -a _l (_ry_sourced_text $_su "$_f" | command env LC_ALL=C awk -v K="$key" "$_awk"); test "$pipestatus" = "0 0"; or begin; sudo -n true 2>/dev/null; or return 2; return 1; end
    end
    set -q _l[1]; and printf '%s\n' $_l # an empty _config passes no -c
    return 0
end
function _vsb_mkinitcpio_dropins --description "_verify_static_boot sub: List conf.d drop-ins and preset _config and _options that outrank mkinitcpio.conf"
    _echo "── mkinitcpio drop-ins ──"
    _vsb_dropins mkinitcpio /etc/mkinitcpio.conf true false "HOOKS and MODULES" MKINITCPIO_DROPIN_PRESENT /etc/mkinitcpio.conf.d # upstream find -xtype f: dotfiles count; a linked dir is skipped
    set -l _pc (_vsb_preset_values config); set -l _pcr $status; set -l _ov (_vsb_preset_values options); set -a _pcr $status; set -l _pw "read error"; contains -- 2 $_pcr; and set _pw "sudo cache lapsed"
    test "$_pcr" = "0 0"; or _warn "  /etc/mkinitcpio.d: cannot read presets ($_pw) — preset _config and _options checks skipped"
    set -l _po (string match -v -- /etc/mkinitcpio.conf $_pc | path sort -u) # a preset _config makes mkinitcpio -P pass -c
    set -q _po[1]; and _warn "  A mkinitcpio preset builds from $_po, not /etc/mkinitcpio.conf, and skips mkinitcpio.conf.d"
    set -q _pc[1]; and not set -q _po[1]; and _info "  A mkinitcpio preset sets _config=/etc/mkinitcpio.conf: mkinitcpio -P passes -c, so that preset skips mkinitcpio.conf.d"
    set -l _px (string replace -ra -- '(^|[( ])(-S|--skiphooks)[= ]?autodetect(?=[ )]|$)' '$1' $_ov | string match -r -- '.*(?:^|[( ])(?:-[cAzS]|--(?:config|compress|addhooks|skiphooks)).*' | path sort -u) # a fallback image leaves out autodetect
    set -q _px[1]; and _warn "  A mkinitcpio preset passes options that override mkinitcpio.conf: "(string trim --chars='() ' -- $_px | string join -- '; ')
    set -q _pc[1]; and _log "MKINITCPIO_PRESET_CONFIG: "(path sort -u -- $_pc | string join -- ', ')" (mkinitcpio -P passes -c: mkinitcpio.conf.d skipped)"
end

# ── VERIFY-STATIC: BOOT (ENTRIES + REPAIR HINTS + ORCHESTRATOR) ──
function _vsb_entry_read --argument-names e --description "_vsb_entries, _vsb_entry_options, and _vsb_entry_images sub: An entry as systemd-boot parses it: one line per linux, initrd, and options key, then its type"
    _resolve_systemd_ver; set -l _sq 0; test "$_RY_SD_SQ" = 1; and set _sq 1 # single quotes, as _chk_grep's ws mode
    set -l _nb 0; test "$_RY_SYSTEMD_VER" -ge 263 2>/dev/null; and set _nb 1 # efi-next-boot: a kind of its own from 263 on, an unknown key before
    _as true env LC_ALL=C awk -v Q=$_sq -v N=$_nb 'BEGIN { RS = "\0"; t = "none" }
NR == 1 { n = split($0, L, /[\r\n]/); for (i = 1; i <= n; i++) { s = L[i]; gsub(/^[ \t]+|[ \t]+$/, "", s); if (s ~ /^#/ || !match(s, /[ \t]+/)) continue
k = substr(s, 1, RSTART - 1); v = substr(s, RSTART + RLENGTH); c = substr(v, 1, 1); if ((c == "\"" || Q && c == "\047") && c == substr(v, length(v))) v = substr(v, 2, length(v) - 2)
if (k == "architecture" && tolower(v) != "x64") { t = "foreign"; break }
if (k ~ /^(linux|uki|uki-url|efi)$/ || N && k == "efi-next-boot") { if (t != "none" && t != k) { t = "mixed"; break }; t = k }
if (k != "options") gsub(/\\\\/, "/", v); if (k ~ /^(linux|initrd|options)$/) print k, v } }
END { print t }' "$e" 2>/dev/null # the text ends at the first NUL, a CR ends a line too, a key with no value is no key, and \ in a path reads as /; LC_ALL=C: in a UTF-8 locale gawk rewrites a byte that is not UTF-8
end
function _vsb_root_cmp --argument-names opt --description "_vsb_entry_root sub: Does a root= option name the mounted root (rc 0 yes, 1 no, 2 cannot tell)"
    string match -q -- 'root=UUID=*' "$opt"; and begin; test "$opt" = "root=UUID=$_ROOT_UUID"; return $status; end
    set -l _v (string replace -r -- '^root=' '' "$opt"); set -l _t (string match -rg -- '^((?:PART)?(?:UUID|LABEL))=' "$_v"); set -l _dev "$_v"
    test -n "$_t"; and set _dev /dev/disk/by-(string lower -- "$_t")/(string replace -r -- '^[^=]*=' '' "$_v") # the udev link that systemd waits for
    string match -q -- '/dev/*' "$_dev"; and test -d (path dirname -- "$_dev"); or return 2 # gpt-auto and the like, or no such udev directory here
    set -l _src (command findmnt -f -nvo SOURCE / 2>/dev/null); set -l _rp (command readlink -e -- "$_src" 2>/dev/null); test -n "$_rp"; or return 2
    set -l _dp (command readlink -e -- "$_dev" 2>/dev/null); test "$_dp" = "$_rp"; and return 0
    test -z "$_dp"; and contains -- "$_t" LABEL PARTLABEL; and return 2 # udev escapes some characters of a label
    return 1
end
function _vsb_entry_root --argument-names n opts --description "_vsb_entry_options sub: Judge every root= option of an entry against the mounted root (rc 1: it may not boot, rc 2: a row that wants a fix)"
    test -n "$_ROOT_UUID"; or return 0 # unresolved: a WARN at startup says so
    set -l _rs (string match -ar -- '(?<!\S)root=\S*' "$opts"); set -l _bad; set -l _c 2 # systemd in the initramfs takes the last one of the whole line, past a lone -- too
    if not set -q _rs[1]; _warn "  $n: no root= option — it boots only if systemd finds the root partition by its type in the partition table"; return 2; end
    for _r in $_rs; _vsb_root_cmp "$_r"; set _c $status; test "$_c" -eq 1; and set -a _bad "$_r"; end
    if test "$_c" -eq 1; _fail "  $n: $_rs[-1] is not the mounted root (root=UUID=$_ROOT_UUID)"; return 1; end
    if test "$_c" -eq 2; _warn "  $n: cannot check $_rs[-1] against the mounted root (root=UUID=$_ROOT_UUID)"; return 0; end
    set -q _bad[1]; or return 0
    _warn "  $n: $_bad stands before the mounted root's (the last one counts, so it still boots)"; return 2 # as sdboot-manage 25 and later leaves a stale one of /etc/kernel/cmdline
end
function _vsb_entry_options --description "_vsb_entries sub: Assert each non-fallback linux entry carries every KERNEL_PARAMS token and rw, with no unmanaged value after it, and names the mounted root"
    set -l _chk 0; set -l _told
    for _e in $argv
        set -l _n (command basename -- "$_e")
        string match -qr -- '-fallback\.conf$' "$_n"; and continue # sdboot-manage names them *-fallback.conf
        set -l _ls (_vsb_entry_read "$_e"); set -l _rc $status; test "$_rc" -eq 0; and test "$_ls[-1]" != linux; and continue # _vsb_entry_images names one systemd-boot drops
        set _chk (math $_chk + 1); set -l _opts (string replace -rf -- '^options ' '' $_ls | string join -- ' ') # BLS: options may repeat; lines combine in order
        if test "$_rc" -ne 0 # read failed; readable with no options line: all tokens missing
            sudo -n true 2>/dev/null; or begin; _warn "  $_n and later entries: kernel parameters unverified (sudo cache lapsed)"; break; end # one lapse, one WARN
            _warn "  $_n: unreadable (read error) — cannot compare against KERNEL_PARAMS"; continue
        end
        set -l _missing; set -l _over
        for _p in $KERNEL_PARAMS rw
            set -l _x (_kp_last "$_opts" "$_p"); and continue
            set -q _x[1]; and set -a _over "$_p ($_x)"; or set -a _missing "$_p"
        end
        set -q _missing[1]; and _fail "  $_n: missing "(count $_missing)" kernel parameter(s): $_missing"
        set -q _over[1]; and _fail "  $_n: another value follows "(count $_over)" kernel parameter(s): $_over"
        if not set -q _missing[1]; and not set -q _over[1]
            _ok "  $_n: all "(count $KERNEL_PARAMS)" kernel parameters and rw present"
        else
            string match -qr -- '(?<!\S)--(?!\S)' "$_opts"; and _info "  ↳ A lone -- stands in its options: the kernel hands what follows it to init"
            set -l _fx (_vsb_fix options "$_n" $_ls); contains -- "$_fx" $_told; or _info "  ↳ $_fx"; set -a _told "$_fx" # each hint once
        end
        _vsb_entry_root "$_n" "$_opts"; set -l _rr $status; test "$_rr" -eq 0; and continue
        set -l _fx (_vsb_fix options "$_n" $_ls); test "$_rr" -eq 1; and set _fx "System may not boot — $_fx"
        contains -- "$_fx" $_told; or _info "  ↳ $_fx"; set -a _told "$_fx"
    end
    test "$_chk" -eq 0; and begin; _fail "  No non-fallback linux entry: none carries KERNEL_PARAMS"; _info "  ↳ The next boot gets no profile kernel parameters — "(_vsb_fix entry); end
end
function _db_rec_cut --argument-names rec --description "_vsb_syu_hint, _vsb_cut_kernels, _vsb_kernel_images, and _vsp_installed sub: True when pacman left this record of a package incomplete"
    not test -s "$rec/desc"; or begin; not test -s "$rec/files"; and command grep -q -- '^%SIZE%$' "$rec/desc"; end # a full disk leaves both empty, a killed pacman neither; a package without files has no size
end
function _db_lck_held --description "_vsb_syu_hint sub: True when a program holds pacman's db.lck open, or when a killed or refused find leaves that unknown"
    test -f "$_RY_PAC_DIR/db.lck"; or return 1
    set -l _fd (sudo -n find /proc -mindepth 2 -maxdepth 3 ! -path '*/fd*' -prune -o -lname '*/db.lck' -print 2>/dev/null) # libalpm keeps it open until it unlocks, in pacman, Shelly, and PackageKit alike; root searches /proc itself: hidepid= hides its processes from this user's globs
    test $status -gt 1; or set -q _fd[1]; or not sudo -n true 2>/dev/null
end
function _hand_sudo --description "The sudo to type before pacman or sdboot-manage gen: with LC_ALL=C.UTF-8 in a multibyte locale that is not UTF-8, which grep -P refuses; there sdboot-manage gen, and autogen in a kernel's pacman hooks, delete the boot entries, find no kernel, and write none"
    command grep -qP x </dev/null 2>/dev/null; test $status -eq 2; and echo "sudo LC_ALL=C.UTF-8"; or echo sudo
end
function _vsb_syu_hint --description "_vsb_fix sub: The pacman command to type for the kernel packages of argv, in the words of ry-install's DO NOT REBOOT banner; what a killed pacman left in its way and a preset that builds no initramfs are cleared first, by steps that can be typed again if pacman then fails, and a package manager still at work is waited for"
    set -l _left; set -l _rm; set -l _ow; set -l _cut; set -l _new; set -l _held "(once no package manager holds $_RY_PAC_DIR/db.lck)"
    if not _db_lck_held
        set _held; test -f "$_RY_PAC_DIR/db.lck"; and set _rm (string escape -- "$_RY_PAC_DIR/db.lck") # SIGTERM or SIGKILL: no unlock
        for _pe in $_RY_PAC_DIR/local/*-*-*
            set -l _pn (string match -rg -- '/([^/]+)-[^-/]+-[^-/]+\z' "$_pe"); and contains -- "$_pn" $argv; and _db_rec_cut "$_pe"; and set -a _cut (string escape -- "$_pe") # also one that the touch below left empty
        end
        set -q _cut[1]; and set _left sudo touch $_cut"/{desc,files}" '&&'; and set _ow --overwrite "'/usr/lib/modules/*'" # pacman takes it for installed, but refuses an entry without these two, and with empty ones knows none of its files
    end
    set -l _im (_vsb_preset_values image); test $status -eq 0; or set _im '$' # unread: no verdict
    for _kn in $argv
        string match -qr -- '-'(string escape --style=regex -- "$_kn")'\.img$|\$' $_im; and continue # a value with a variable: no verdict either
        set -l _pf "/etc/mkinitcpio.d/$_kn.preset"; set -l _su false; test -r "$_pf"; or test -x /etc/mkinitcpio.d -a ! -e "$_pf"; or set _su true # as in _vsb_entry_gap
        set -l _bad; _as $_su test -f "$_pf" 2>/dev/null; and set _bad (_as $_su grep -LE '^[[:space:]]*[[:alnum:]_]+_(uki|efi_image)=["\']?[^"\'[:space:]#]|^[^#]*(\.|source)[[:space:]]' -- "$_pf" 2>/dev/null) # no UKI either, and no file sourced, which could name an image: the hooks write mkinitcpio's own preset only where there is none
        set -q _bad[1]; and set -a _rm "$_bad"; and set _new " and write a preset that builds an initramfs"
    end
    set -q _rm[1]; and set -p _left sudo rm -f $_rm '&&'; set -q _left[1]; and set -p _left "reinstall the kernel, so that its pacman hooks run$_new:"
    set -l _qm; set -l _rp (_ry_pac_bounded false pacman-conf --config /etc/pacman.conf --repo-list 2>/dev/null); set -q _rp[1]; and _ry_pac_local -Qq pacman >/dev/null 2>/dev/null; and set _qm (printf '%s\n' "[options]" "DBPath = $_RY_PAC_DBP" "SigLevel = Never" "["$_rp"]" | _ry_pac_bounded false env LC_ALL=C pacman --config /dev/stdin -Qmq -- $argv 2>&1) (for _db in $_RY_PAC_DIR/sync/*.db; test -s "$_db"; or echo "$_db: empty"; end); string match -q -- '*: *' $_qm; and set _qm # the names no repository has, which -Syu refuses; with a warning or error, as for a database not downloaded, or an empty database, as a full disk leaves it, the list proves nothing
    set -l _syu; set -l _u; for _kn in $argv; contains -- "$_kn" $_qm; and set -a _u (string escape -- "$_kn"); or set -a _syu (string escape -- "$_kn"); end
    set -q _syu[1]; and set _syu (string join ' ' -- (_hand_sudo) pacman -Syu $_ow $_syu)
    set -q _u[1]; and set _u (string join ' ' -- (_hand_sudo) pacman -U $_ow "with the package file of" (string join ' and ' -- $_u))", which no repository has"
    string join ' ' -- $_left (string join ', then ' -- $_syu $_u) $_held
end
function _vsb_cut_kernels --description "_vsb_fix, _vsb_kernel_images, _vsb_entry_gap, and _vsb_hand_entries sub: Installed kernels with no pkgbase in their module tree, or one that names nothing, as pacman died upgrading them, the disk was full, or the tree was deleted"
    test -r /usr/lib/modules -a -x /usr/lib/modules; or test ! -e /usr/lib/modules; or return 0 # hidden from this user: no verdict
    set -l _pb /usr/lib/modules/*/pkgbase; set -q _pb[1]; and set _pb (command grep -D skip -sl '[[:graph:]]' $_pb) # those that name a kernel: a power cut leaves one empty, a full disk one of NUL bytes; -D skip: no wait on a FIFO
    set -l _bare (for _kd in /usr/lib/modules/*-*; contains -- "$_kd/pkgbase" $_pb; or path basename -- "$_kd"; end | string replace -a -- - .)
    set -l _gone; set -l _there
    for _pe in $_RY_PAC_DIR/local/*-*-*
        test -s "$_pe/desc" -a -s "$_pe/files"; and continue # without them, pacman died unpacking the package, and a full disk leaves them empty; a kernel's tree, named by its version, may have no pkgbase yet
        set -l _nv (string match -rg -- '/([^/]+)(?<!-headers)-([^-/]+-[^-/]+)\z' "$_pe"); or continue # the headers of a kernel have its version, too
        set -l _kr (string replace -r -- '^(\d+\.\d+)(?=-|\.\D)' '$1.0' "$_nv[2]")'*'(string replace -r -- '^linux\d*' '' "$_nv[1]") # the name of its tree: linux-cachyos-rc 7.4.rc5-2 has 7.4.0-rc5-2-cachyos-rc, and cpupower 7.4-1 none
        string match -q -- (string replace -a -- - . "$_kr") $_bare; and _db_rec_cut "$_pe"; and set -a _gone "$_nv[1]"
    end
    set -l _fl $_RY_PAC_DIR/local/linux*-*-*/files; set -q _fl[1]; and for _l in (command grep -D skip -asxHE 'usr/lib/modules/[^/]+/pkgbase' $_fl) # a whole record: pacman died removing the release before, or the tree was deleted; -a: a NUL byte, as a power cut can leave, hides no line
        set -l _m (string match -rg -- '^(.*/([^/]+)-[^-/]+-[^-/]+)/files:usr/lib/modules/(.+)/pkgbase$' "$_l"); test -s "$_m[1]/desc"; or continue
        contains -- "/usr/lib/modules/$_m[3]/pkgbase" $_pb; and set -a _there "$_m[2]"; or set -a _gone "$_m[2]"
    end
    for _kn in $_gone; contains -- "$_kn" $_there; or echo "$_kn"; end # pacman tolerates an older record beside the current one, left by an old copy of its database
end
function _vsb_fix --argument-names lost --description "_vsb_entries, _vsb_entry_options, _vsb_entry_images, _vsb_kernel_images, and _vsb_entry_gap sub: What to type, decided here alone from what is there. lost: entry or options (argv[2..]: the entry's name and lines), image (argv[2..]: kernel images, if any), or initrd (argv[2]: the entry's kernel image, argv[3..]: its lost files)"
    if test "$_RY_ESP_FALLBACK" = true; test "$lost" = options; and echo -n "With no ESP found, /boot is a plain directory — "; echo "check the ESP mount (findmnt /boot), then re-run: no sdboot-manage gen by hand"; return 0; end
    if test "$_RY_ESP_REFUSED" = true; test "$lost" = options; and echo -n "ry-install refuses this ESP layout — "; echo "mount the ESP at /boot, or link /boot to it, with no XBOOTLDR, then re-run: no sdboot-manage gen by hand"; return 0; end # a kernel package writes to /boot, gen to the ESP, and ry-install stops
    set -l _cut (_vsb_cut_kernels) # gen finds a kernel by its pkgbase: it deletes the entry of one without and writes none
    if set -q _cut[1]; and test "$lost" != image; test "$lost" = options; and echo -n "Rebuilding the entries would delete that of a kernel with an incomplete module tree — "; _vsb_fix image (test "$lost" = initrd; and echo "$argv[2]"); return 0; end # the package of an initrd row's own kernel may be all that builds the lost file
    set -l _gen (_hand_sudo)" sdboot-manage gen"; contains -- loader.conf $_RY_GEN_LACKS; and set _gen "./ry-install.fish --install-file /boot/loader/loader.conf in ry-install's directory, which rebuilds the entries"
    set -l _s; contains -- entries $_RY_GEN_LACKS; and set _s "sudo mkdir -p "(string escape -- (_resolve_boot_path)/loader/entries)
    set -l _how "The entries take their options from /etc/kernel/cmdline, then LINUX_OPTIONS in /etc/sdboot-manage.conf and its drop-ins (systemd-boot-manager 23+; 22: /etc/kernel/cmdline alone; 21 and earlier: LINUX_OPTIONS alone); redeploy a file that lacks the tokens, names another root, or adds another value with ./ry-install.fish --install-file <path> in ry-install's directory, which rebuilds the entries, or, with no such value left in a drop-in, rebuild them"
    set -l _iq $_RY_PAC_DIR/local/*-*-*; set _iq (string match -rg -- '/([^/]+)-[^-/]+-[^-/]+\z' $_iq) # the installed packages, with no pacman.conf read
    set -l _eac "sudo eac-setup (CachyOS's Easy Anti-Cheat guide), as sdboot-manage deletes the entry of linux-cachyos-eac and writes none"
    if test "$lost" != image; and string match -qr -- '(^|[/ ])(vmlinuz-linux-cachyos-eac|cachyos-eac\.conf)$' $argv[2..]; and begin; contains -- linux-cachyos-eac $_iq; or not set -q _iq[1]; end
        set _how "This entry holds the options of the system it was made on"
        set _gen "once the running system has the profile's options, as after a reboot, make this entry again: $_eac"
    end
    switch "$lost"
        case entry
            set -l _uk (_vsb_preset_values uki; _vsb_preset_values efi_image); set -l _ui (_vsb_preset_values image)
            if set -q _uk[1]; and not set -q _ui[1] # by hand; the UKIs of sdboot-manage's own USE_UKI=yes go with gen
                set -a _s "unified kernel images alone are not supported: in /etc/mkinitcpio.d/*.preset, set default_image= in place of default_uki=, then sudo env -C / mkinitcpio -P && $_gen"
            else; set -a _s "$_gen"; end
        case options; set _s "$_how — $_gen"
        case image
            set -l _kn (string replace -rf -- '^(.*/)?vmlinuz-' '' $argv[2..])
            set -q _cut[1]; and set _kn (for _k in $_cut $_kn; contains -- "$_k" $_iq; and echo "$_k"; end | path sort -u) # all in one command, whose hooks run gen: it deletes the entry of each kernel that is still incomplete; a name that no package has is a stale entry's
            if not set -q _kn[1]; or not set -q _iq[1]
                set -a _s "reinstall the package that provides $argv[2..]"
            else if contains -- "$_kn[1]" $_iq
                set -a _s (_vsb_syu_hint $_kn) # the package restores the image, and its hooks the initramfs and the entry
            else
                set _s "$_gen ("(string escape -- "$_kn[1]")" is not installed: a stale entry, which gen drops under REMOVE_EXISTING=yes)"
            end
            contains -- loader.conf $_RY_GEN_LACKS; and not string match -q -- "$_gen*" "$_s"; and set -a _s "$_gen" # without it, the hook that writes the entry stops
        case initrd
            set -l _im (_vsb_preset_values image | path basename); set -l _prc $pipestatus[1]; set -l _mk; set -l _fb; set -l _x
            set -l _re (string replace -r -- '^(.*/)?vmlinuz-' '' "$argv[2]" | string escape --style=regex)
            for _f in $argv[3..]
                if not string match -qr -- '(^|/)(initramfs-[^/]*|[^/]*-'"$_re"'(-fallback)?\.img)$' "$_f"; set -a _x "$_f" # not mkinitcpio's, such as a microcode image; the second form: an INITRD_PREFIX of its own
                else if test "$_prc" -ne 0; or contains -- (path basename -- "$_f") $_im; set _mk "sudo env -C / mkinitcpio -P" # env -C /: typed in a FUSE mount of the user's own, which root may not enter, mkinitcpio fails
                else if string match -q -- '*-fallback.img' "$_f"; set _fb "$_gen (no mkinitcpio preset builds $_f: a stale entry, which gen drops under REMOVE_EXISTING=yes)"
                else; _vsb_fix image "$argv[2]"; return 0; end # its package's hooks build it and write the entry anew
            end
            set -a _s $_mk $_fb; set -q _x[1]; and set -a _s "reinstall the package that provides $_x, or drop it from INITRD_ENTRIES (sdboot-manage.conf or a drop-in), then $_gen"
    end
    set -l _fx "$_s[1]"; for _t in $_s[2..]; string match -q -- 'sudo *' "$_t"; and set _fx "$_fx && $_t"; or set _fx "$_fx, then $_t"; end
    if contains -- initramfs $_RY_GEN_LACKS; and not string match -qr -- 'mkinitcpio -P|eac-setup' "$_fx" # mkinitcpio -P before gen, whichever hint is typed first
        string match -q -- "*$_gen*" "$_fx"; or set _fx "$_fx, then $_gen" # a kernel package's hook runs gen too
        set _fx (string replace -- "$_gen" "sudo env -C / mkinitcpio -P && $_gen" "$_fx")
    end
    contains -- linux-cachyos-eac $_iq; and not string match -qr -- '^sudo env -C / mkinitcpio -P$|eac-setup' "$_fx"; and set _fx "$_fx, then $_eac" # all the rest rebuilds the entries, by hand or in a pacman hook
    echo "$_fx"
end
function _vsb_entry_images --argument-names boot --description "_vsb_entries sub: Name each entry systemd-boot drops; each linux entry's kernel and initrd files exist, non-empty, in \$BOOT"
    set -l _br (sudo -n readlink -m -- "$boot" 2>/dev/null); test -n "$_br"; or set _br "$boot"
    for _e in $argv[2..]
        set -l _n (command basename -- "$_e")
        set -l _ls (_vsb_entry_read "$_e"); set -l _rc $status
        if test "$_rc" -ne 0
            sudo -n true 2>/dev/null; or begin; _warn "  $_n and later entries: boot images unverified (sudo cache lapsed)"; break; end # one lapse, one WARN
            _fail "  $_n: unreadable (read error) — boot images unverified"; _info "  ↳ System may not boot — "(_vsb_fix entry "$_n"); continue
        end
        set -l _why; test "$_ls[-1]" = none; and set _why "no linux, uki, uki-url, efi, or, from systemd-boot 263 on, efi-next-boot line with a value (systemd-boot drops the entry)"; test "$_ls[-1]" = mixed; and set _why "more than one of linux, uki, uki-url, efi, and efi-next-boot (systemd-boot 258 and later drops the entry)"
        if set -q _why[1]; _fail "  $_n: $_why"; _info "  ↳ System may not boot — "(_vsb_fix entry "$_n" $_ls); continue; end
        test "$_ls[-1]" = linux; or continue # an efi, efi-next-boot, or uki entry, or one for another architecture: no kernel to probe
        set -l _kl (string replace -rf -- '^linux ' '' $_ls)[-1] # systemd-boot keeps the last linux line
        set -l _ir (string replace -rf -- '^initrd ' '' $_ls); set -l _gone; set -l _out # BLS: one path per initrd line, as ry-install's sanity check
        if not set -q _ir[1]; _fail "  $_n: no initrd line (the kernel would boot without an initramfs)"; _info "  ↳ System may not boot — "(_vsb_fix entry "$_n" $_ls); continue; end # gen writes one per entry
        for _p in $_kl $_ir
            set -l _r (string replace -r -- '^/+' '' "$_p"); set -l _f (sudo -n readlink -m -- "$boot/$_r" 2>/dev/null) # as root: a 0700 $BOOT hides its links
            if string match -q -- '*/../*' "/$_r/"; or not string match -qr -- '^'(string escape --style=regex -- "$_br")'(/|$)' "$_f"; set -a _out "$_p"; continue; end # .. or a link out of $BOOT, as ry-install refuses
            sudo -n test -f "$_f" 2>/dev/null; and sudo -n grep -qas '[[:graph:]]' -- "$_f" 2>/dev/null; or set -a _gone "$_p" # empty, or NUL bytes alone, as a power cut on vfat can leave it
        end
        if not set -q _gone[1]; and not set -q _out[1]; _ok "  $_n: kernel and "(count $_ir)" initrd image(s) present"; continue; end
        sudo -n true 2>/dev/null; or begin; _warn "  $_n and later entries: boot images unverified (sudo cache lapsed)"; break; end # a lapsed readlink reads as out of $BOOT
        if set -q _out[1]; _fail "  $_n: path leaves \$BOOT (.. or a symlink out of it): $_out"; _info "  ↳ System may not boot — "(_vsb_fix entry "$_n" $_ls); continue; end
        _fail "  $_n: missing, empty, all NUL bytes, or not a file: $_gone"; set -l _fx (contains -- "$_kl" $_gone; and _vsb_fix image "$_kl"; or _vsb_fix initrd "$_kl" $_gone)
        _info "  ↳ System may not boot — $_fx"
    end
end
function _kimg_same --argument-names pkg img --description "True when a kernel image in \$BOOT is its package's, byte for byte or signed for Secure Boot"
    set -l _sz (sudo -n stat -L -c '%s' -- "$pkg" "$img" 2>/dev/null); set -q _sz[2]; and test "$_sz[1]" -gt 512; and test "$_sz[2]" -ge "$_sz[1]"; or return 1
    sudo -n cmp -s -i 512 -n (math $_sz[1] - 512) -- "$pkg" "$img" 2>/dev/null; or return 1
    set -l _hd (sudo -n cmp -l -n 512 -- "$pkg" "$img" 2>/dev/null | count); contains -- "$pipestatus[1]" 0 1; or return 1
    if test "$_sz[2]" -eq "$_sz[1]"; test "$_hd" -eq 0; return $status; end
    test "$_hd" -ge 1; and test "$_hd" -le 12 # a signature (sbctl) is appended, its place written to the PE header in the first 512 bytes: 8 bytes, and 4 of a checksum
end
function _vsb_kernel_images --argument-names boot --description "_vsb_entries sub: The images the entries name (argv[2..]) are those of the installed kernel packages: none cut short, as on a full ESP, nor damaged, nor of another release, as after an upgrade with the ESP not mounted; no such package lacks its pacman record, its pkgbase, or its modules.dep.bin"
    command -q cmp; or begin; _warn "  Kernel images: cmp(1) absent — comparison with the installed kernels skipped"; return 0; end
    set -l _db $_RY_PAC_DIR/local/*-*-*; set -l _cut (_vsb_cut_kernels); set -l _seen; set -l _bad; set -l _same; set -l _none; set -l _kept
    for _k in $argv[2..]
        contains -- "$_k" $_seen; and continue; set -a _seen "$_k"
        set -l _kn (string replace -rf -- '^(.*/)?vmlinuz-' '' "$_k"); set -l _pe (string match -r -- '^.*/'(string escape --style=regex -- "$_kn")'-[^-/]+-[^-/]+\z' $_db)[-1]; test -n "$_kn" -a -n "$_pe"; or begin; set -a _none "$_k"; continue; end # no package has it; the newest record, as an older one can stand beside it
        if sudo -n test -f "$boot/$_k" -a -s "$boot/$_k" 2>/dev/null # _vsb_entry_images names a lost one; regular files only: cmp waits on a FIFO for a writer
            if _db_rec_cut "$_pe"; contains -- "$_kn" $_bad; or begin; _fail "  $_kn: incomplete pacman record (killed while unpacking it, or a full disk)"; set -a _bad "$_kn"; end; continue; end
            set -l _kv (test -f "$_pe/files"; and command cat -- "$_pe/files" 2>/dev/null | string match -rg -- '^usr/lib/modules/([^/]+)/vmlinuz$')[1]; test -n "$_kv"; or begin; set -a _none "$_k"; continue; end # the package's own tree: one that kernel-modules-hook kept is in no list
            set -l _md; contains -- "$_kn" $_cut; and set _md pkgbase; or sudo -n grep -qas '[[:graph:]]' -- "/usr/lib/modules/$_kv/modules.dep.bin" 2>/dev/null; or not sudo -n true 2>/dev/null; or set _md modules.dep.bin # the index that kmod reads: a depmod hook that fails, as on a full disk, leaves none, or one of NUL bytes, and pacman exits 0 all the same
            if set -q _md[1]; contains -- "$_kn" $_bad; or begin; _fail "  $_kn: incomplete module tree (/usr/lib/modules/$_kv/$_md missing or empty)"; set -a _bad "$_kn"; end; continue; end
            set -l _ki "/usr/lib/modules/$_kv/vmlinuz"; sudo -n test -f "$_ki" 2>/dev/null; and _kimg_same "$_ki" "$boot/$_k"; and set -a _same "$_k"; and continue
            string match -q -- '*/*' "$_k"; and contains -- "vmlinuz-$_kn" $argv[2..]; and sudo -n true 2>/dev/null; and set -a _kept "$_k"; and continue # beside the kernel's own entry, a copy in a subdirectory is one kept by hand, and can be of another release on purpose
            sudo -n true 2>/dev/null; and _fail "  $boot/$_k: differs from the installed kernel's $_ki (one is cut short, damaged, missing, or of another release)"; and set -a _bad "$_kn"; and continue
        end
        sudo -n true 2>/dev/null; or begin; _warn "  $_k and later images: not compared with the installed kernels (sudo cache lapsed)"; break; end
    end
    set -q _bad[1]; and _info "  ↳ System may not boot — "(_vsb_fix image vmlinuz-$_bad)
    set -q _same[1]; and _ok "  Kernel images: "(count $_same)" as in the installed package: $_same"
    set -q _kept[1]; and _info "  Kernel copies in a subdirectory, not the installed package's image (another release, or damaged): $_kept"
    set -q _none[1]; and _info "  Kernel images not compared (no readable package record lists them): $_none"; return 0
end
function _vsb_entry_gap --argument-names boot --description "_vsb_entries sub: What writes the missing linux entries, then each installed kernel, counted as ry-install does, that none starts (argv[2..]: the images the entries name; rc 2: a sudo lapse left a preset or image unread)"
    set -l _db $_RY_PAC_DIR/local/*-*-*; set -l _iq (string match -rg -- '/([^/]+)-[^-/]+-[^-/]+\z' $_db); set -l _kns; set -l _no; set -l _lost; set -l _rc 0; set -l _im; set -q argv[2]; and set _im (path basename -- $argv[2..])
    for _pb in /usr/lib/modules/*/pkgbase
        test -f "$_pb" -a -r "$_pb"; and read -l _kn <"$_pb"; and test -n "$_kn"; or continue # a regular file only: fish waits on a FIFO for a writer
        set -q _iq[1]; and not contains -- "$_kn" $_iq; and continue # kernel-modules-hook keeps the running kernel's tree when another kernel replaces it, by default for good
        contains -- "$_kn" $_kns; or set -a _kns "$_kn" # by name: a kept copy of a replaced kernel's tree shares it
    end
    for _kn in (_vsb_cut_kernels); contains -- "$_kn" $_kns; or set -a _kns "$_kn"; end
    for _kn in $_kns
        test "$_kn" = linux-cachyos-eac; or contains -- "vmlinuz-$_kn" $_im; and continue # sdboot-manage writes no entry for the first
        set -l _pf "/etc/mkinitcpio.d/$_kn.preset"; set -l _su false; test -r "$_pf"; or test -x /etc/mkinitcpio.d -a ! -e "$_pf"; or set _su true # one this user cannot read or see: read it as root
        _as $_su test -f "$_pf" 2>/dev/null; and _as $_su grep -qE '^[[:space:]]*[[:alnum:]_]+_(uki|efi_image)=["\']?[^"\'[:space:]#]' -- "$_pf" 2>/dev/null; and continue # systemd-boot lists a UKI without an entry file; *_efi_image= is the deprecated name of *_uki=; an empty one builds none
        test "$_su" = true; and not sudo -n true 2>/dev/null; and set _rc 2; and continue # a lapse is no verdict, nor for the images below
        set -a _no "$_kn"; sudo -n test -s "$boot/vmlinuz-$_kn" 2>/dev/null; and sudo -n test -s "$boot/initramfs-$_kn.img" 2>/dev/null; and continue
        sudo -n true 2>/dev/null; and set -a _lost "$_kn"; or set _rc 2
    end
    set -l _fx (_vsb_fix entry); set -q _lost[1]; and set _fx (_vsb_fix image vmlinuz-$_lost) # gen skips a kernel that lacks either file
    printf '%s\n' "$_fx" $_no; return $_rc
end
function _vsb_hand_entries --description "_vsb_entries sub: Name the entries of argv that sdboot-manage does not write, as its next run deletes them"
    set -l _pb /usr/lib/modules/*/pkgbase; test "$SDBOOT_REMOVE_EXISTING" = yes; and set -q _pb[1]; or return 0 # no kernel, or the trees are hidden from this user: no verdict
    for _f in $_pb; test -r "$_f"; or return 0; end
    set -l _kns (command grep -D skip -sh '[[:graph:]]' $_pb | string match -v -- linux-cachyos-eac) (_vsb_cut_kernels) # it writes <pkgbase>.conf for each tree, whatever pacman knows of it, and skips linux-cachyos-eac
    set -l _hand (for _e in (path basename -- $argv | string match -- '*.conf'); contains -- (string replace -r -- '(-fallback)?\.conf\z' '' "$_e") $_kns; or echo "$_e"; end)
    set -q _hand[1]; and _info "  Entries that sdboot-manage does not write: $_hand — its next run, as in a kernel upgrade or a repair named below, deletes them (REMOVE_EXISTING=yes); keep a copy elsewhere"
    return 0
end
function _vsb_entries --description "_verify_static_boot sub: \$BOOT entries enumeration + count check, and a linux entry for each installed kernel"
    _echo "── Boot entries ──"; set -l _boot (_resolve_boot_path)
    if test -z "$_boot"; _warn "  Boot entries: cannot resolve \$BOOT path (bootctl/findmnt failed) — entry checks skipped"; return 0; end
    set -l entry_count 0; set -l _entries_pipe_ok true; set -l _entries
    set -l _lx 0 # linux entries: an unread one counts (its rows name it)
    set -l _im; set -l _unread false # the images they name
    set -g _RY_GEN_LACKS; sudo -n test -f "$_boot/loader/loader.conf" 2>/dev/null; or set _RY_GEN_LACKS loader.conf # sdboot-manage gen refuses to run without it, or without the directory
    if sudo -n test -d "$_boot/loader/entries" 2>/dev/null
        set _entries (sudo -n find -H "$_boot/loader/entries" -maxdepth 1 -type f -iname '*.conf' ! -name '.*' ! -iname 'auto-*' -print0 2>/dev/null | string split0); set -l _ps $pipestatus # as systemd-boot: no hidden or auto-* entries (auto- in any letter case from 257 on)
        test (count $_entries) -gt 1; and set _entries (path sort -- $_entries); test "$_ps[1]" -eq 0; or set _entries_pipe_ok false; set entry_count (count $_entries)
        for _e in $_entries
            set -l _t (_vsb_entry_read "$_e"); set -l _rc $status
            if test "$_rc" -ne 0; set _lx (math $_lx + 1); set _unread true
            else if test "$_t[-1]" = linux; set _lx (math $_lx + 1); set -a _im (string replace -rf -- '^linux /*' '' $_t)[-1]; end
        end
    else if not sudo -n true 2>/dev/null
        _warn "  Boot entries: sudo cache lapsed — cannot enumerate $_boot/loader/entries"; return 0
    else
        set -a _RY_GEN_LACKS entries
    end
    for _k in $_im # gen deletes the entry of a kernel whose initramfs is lost, and writes none until it is back
        set -l _f (_vsb_preset_values image | path basename | string match -- '*-'(string replace -r -- '^(.*/)?vmlinuz-' '' "$_k").img)[1] # what mkinitcpio -P builds for it
        test -n "$_f"; and sudo -n test -s "$_boot/$_k" 2>/dev/null; and not sudo -n test -s "$_boot/$_f" 2>/dev/null; and set -a _RY_GEN_LACKS initramfs
    end
    set -l _gap (_vsb_fix entry); test "$_entries_pipe_ok" = true; and test "$_unread" = false; and test "$_RY_ESP_FALLBACK" != true; and set _gap (_vsb_entry_gap "$_boot" $_im); set -l _gl $status # an unread entry may start any kernel; ESP fallback: its mount comes first
    if test "$_entries_pipe_ok" = false; and not sudo -n true 2>/dev/null
        _warn "  Boot entries: sudo cache lapsed — cannot enumerate $_boot/loader/entries"
    else if test "$_entries_pipe_ok" = false
        _fail "  Boot entries: cannot enumerate $_boot/loader/entries (read error)"
    else if contains -- entries $_RY_GEN_LACKS
        _fail "  Boot entries: $_boot/loader/entries/ does not exist"; _info "  ↳ System may not boot — $_gap[1]"
    else if test "$entry_count" -gt 0; and test "$_lx" -eq 0 # efi, efi-next-boot, uki, foreign, or dropped entries only
        _fail "  Boot entries: $entry_count found, none that systemd-boot reads as a linux entry"; _info "  ↳ System may not boot — $_gap[1]"
    else if test "$entry_count" -gt 0
        _ok "  Boot entries: $entry_count found"; _vsb_hand_entries $_entries; _vsb_entry_options $_entries; _vsb_entry_images "$_boot" $_entries
        _vsb_kernel_images "$_boot" $_im
        set -q _gap[2]; and _fail "  No linux entry for "(count $_gap[2..])" installed kernel(s): $_gap[2..]"; and _info "  ↳ The next boot cannot start it — $_gap[1]"
    else
        _fail "  Boot entries: NONE in $_boot/loader/entries/"; _info "  ↳ System may not boot — $_gap[1]"
    end
    if test "$_gl" -eq 2; and test "$_lx" -eq 0; _warn "  Boot images: sudo cache lapsed — unverified for an installed kernel"; end # with a linux entry, its rows name the lapse
end
function _verify_static_boot --description "Verify loader.conf, sdboot-manage + mkinitcpio (+ drop-ins), kernel cmdline, boot entries"; _echo "BOOT CONFIGURATION"; _vsb_loader; _vsb_sdboot; _vsb_sdboot_dropins; _vsb_cmdline; _vsb_mkinitcpio; _vsb_mkinitcpio_dropins; _vsb_entries; end

# ── VERIFY-STATIC: SYSTEM (DROP-INS, REGDOM, BT, CPUPOWER, UDEV, NFT) ──
function _vss_logind --description "_verify_static_system sub: Check logind.conf.d keys"
    _echo "── logind.conf ──"; _chk_file /etc/systemd/logind.conf.d/99-cachyos-logind.conf; or return 0
    for key in $LOGIND_IGNORE_KEYS
        _chk_grep /etc/systemd/logind.conf.d/99-cachyos-logind.conf "$key=ignore" "$key" sd "" Login
    end
end
function _vss_nmdispatch --description "_verify_static_system sub: NetworkManager-dispatcher logging drop-in"
    _echo "── NetworkManager-dispatcher logging ──"; _chk_file /etc/systemd/system/NetworkManager-dispatcher.service.d/logging.conf; or return 0
    _chk_grep /etc/systemd/system/NetworkManager-dispatcher.service.d/logging.conf "LogLevelMax=$NM_DISPATCHER_LOGLEVELMAX" "dispatcher LogLevelMax=$NM_DISPATCHER_LOGLEVELMAX" sd "" Service
end
function _vss_nm --description "_verify_static_system sub: NetworkManager config"
    _echo "── NetworkManager ──"; _chk_file /etc/NetworkManager/conf.d/99-cachyos-nm.conf; or return 0
    _chk_grep /etc/NetworkManager/conf.d/99-cachyos-nm.conf "autoconnect-retries-default=0" "autoconnect retries unlimited" kv "" main
    _chk_grep /etc/NetworkManager/conf.d/99-cachyos-nm.conf "wifi.backend=$NM_WIFI_BACKEND" "Wi-Fi backend $NM_WIFI_BACKEND" kv "" device
    _chk_grep /etc/NetworkManager/conf.d/99-cachyos-nm.conf "match-device=type:wifi-p2p" "Wi-Fi P2P device matched" kv "" device-no-p2p
    _chk_grep /etc/NetworkManager/conf.d/99-cachyos-nm.conf "managed=0" "Wi-Fi P2P device unmanaged" kv "" device-no-p2p
    _chk_grep /etc/NetworkManager/conf.d/99-cachyos-nm.conf "wifi.powersave=$NM_WIFI_POWERSAVE" "Wi-Fi powersave $NM_WIFI_POWERSAVE" kv "" connection
    _chk_grep /etc/NetworkManager/conf.d/99-cachyos-nm.conf "level=$NM_LOG_LEVEL" "logging level $NM_LOG_LEVEL" kv "" logging
    _chk_grep /etc/NetworkManager/conf.d/99-cachyos-nm.conf "enabled=false" "connectivity checking disabled" kv "" connectivity
end
function _vss_regdom --description "_verify_static_system sub: /etc/iw-regdomain as /usr/lib/iw-set-regdomain reads it"
    _echo "── Wireless regulatory domain (iw-regdomain) ──"; _chk_file /etc/iw-regdomain; or return 0
    set -l _l "iw-regdomain COUNTRY=$COUNTRY"; set -l _su false; test -r /etc/iw-regdomain; or set _su true # perms drift: sudo read
    set -l _cc (_as $_su awk 'sub(/^COUNTRY=/, "") { gsub(/\0/, ""); print substr($0, 1, 2); exit }' /etc/iw-regdomain 2>/dev/null); set -l _rc $status # first COUNTRY= line; its $(...) drops a NUL; iw reads 2 chars
    if test "$_rc" -ne 0
        test "$_su" = true; and not sudo -n true 2>/dev/null; and begin; _warn "  $_l: sudo cache lapsed during read — cannot determine presence"; return 0; end
        _fail "  $_l: unreadable (awk rc=$_rc)"; return 0
    end
    if test "$_cc" = "$COUNTRY"
        _ok "  $_l: present"
    else if test -z "$_cc"
        _fail "  $_l: MISSING (no line starts with COUNTRY=, or its value is empty)"
    else
        _fail "  $_l: MISSING ($_cc from the first COUNTRY= line, as iw reads it)"
    end
end
function _vss_bluetooth --description "_verify_static_system sub: BlueZ main.conf (auto-power-on, fast connect, reconnect attempts)"
    _echo "── Bluetooth (main.conf) ──"; _chk_file /etc/bluetooth/main.conf; or return 0
    _chk_grep /etc/bluetooth/main.conf "FastConnectable=$BT_FAST_CONNECTABLE" "" kv "" General
    _chk_grep /etc/bluetooth/main.conf "AutoEnable=$BT_AUTO_ENABLE" "" kv "" Policy
    _chk_grep /etc/bluetooth/main.conf "ReconnectAttempts=$BT_RECONNECT_ATTEMPTS" "" kv "" Policy
end
function _vss_sysctl --description "_verify_static_system sub: Check sysctl drop-in key=value entries"
    _echo "── sysctl drop-in ──"
    if _chk_file /etc/sysctl.d/95-ry-overrides.conf
        for entry in $SYSCTL_VALUES; set -l parts (string split -m1 '=' -- "$entry" | string trim --); set -l key (string replace -r -- '^-' '' "$parts[1]"); set -l val $parts[2]; _chk_grep /etc/sysctl.d/95-ry-overrides.conf "$key=$val" "" sysctl; end # sysctl.d's - prefix (ignore a failed write) is no part of the key
    end
end
function _vss_udev --description "_verify_static_system sub: Combined udev rules (NVMe scheduler, EPP, GPU DPM, Xbox controller)"
    _echo "── udev (performance: I/O scheduler, EPP, GPU DPM level; input: Xbox controller) ──"; _chk_file /etc/udev/rules.d/99-ry-perf.rules; or return 0
    set -l _su false; test -r /etc/udev/rules.d/99-ry-perf.rules; or set _su true # perms drift: read as root
    command -q udevadm; or _info "  udevadm(8) absent — whether udev accepts each rule is unverified"
    set -l _bad (_as $_su env -i SYSTEMD_LOG_LEVEL=err udevadm verify /etc/udev/rules.d/99-ry-perf.rules 2>&1 >/dev/null | string match -r -- '^/etc/udev/rules\.d/99-ry-perf\.rules:\d+ (?!GOTO=|conflicting match |Invalid (?:value|attribute) ").*') # "path:line message" per rule udev ignores: a warning keeps the rule, as does an error that quotes a malformed value or attribute, a GOTO= without its label drops only itself, and udev never tests for conflicting matches, which two TAG== pass on a device with both tags; no such verb before systemd 254; -i: an exported SYSTEMD_LOG_* reshapes the text
    set -l _bl (string match -rg -- '^[^:]*:(\d+)' $_bad)
    _chk_grep /etc/udev/rules.d/99-ry-perf.rules 'queue/scheduler}="none"' "NVMe scheduler=none" "" udev "$_bl"
    _chk_grep /etc/udev/rules.d/99-ry-perf.rules 'energy_performance_preference}="'$EPP_PREFERENCE'"' "EPP=$EPP_PREFERENCE" "" udev "$_bl"
    _chk_grep /etc/udev/rules.d/99-ry-perf.rules 'power_dpm_force_performance_level}="'$GPU_DPM_LEVEL'"' "GPU DPM=$GPU_DPM_LEVEL" "" udev "$_bl"
    _chk_grep /etc/udev/rules.d/99-ry-perf.rules 'KERNEL=="card[0-9]*"' "GPU rule card-scoped" "" udev "$_bl"
    _chk_grep /etc/udev/rules.d/99-ry-perf.rules 'ACTION!="remove", SUBSYSTEM=="input", KERNEL=="event[0-9]*", ATTRS{name}=="Xbox Wireless Controller", ENV{LIBINPUT_IGNORE_DEVICE}="1"' "Xbox controller libinput ignore" line udev "$_bl"
    for _b in $_bad; _info "  ↳ udev ignores a rule: "(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_b"); end
end
function _vss_modprobe --description "_verify_static_system sub: Check the modprobe drop-in + sweep unmanaged 60-ry-*"
    _echo "── modprobe (60-ry-modules.conf) ──"
    set -l _stale (_ry_stale_ry_dropins); or begin; set -l _w "read error"; command -q sudo; and not sudo -n true 2>/dev/null; and set _w "sudo cache lapsed"; _warn "  /etc/modprobe.d: cannot list ($_w) — unmanaged 60-ry-* sweep skipped"; end # same sweep --check records
    if test (count $_stale) -gt 0
        set -l _sd (string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' /etc/modprobe.d/$_stale | string join -- ' ') # control bytes never reach the terminal; full paths: pacman -Qo reads a bare name against the cwd
        _warn "  /etc/modprobe.d: unmanaged ry drop-in(s): $_sd — superseded by 60-ry-modules.conf; confirm each with pacman -Qo <path>, then remove"
        _log "MODPROBE_STALE_DROPIN: count="(count $_stale)" files="(string join ',' -- $_stale | string collect)
    end
    _chk_file /etc/modprobe.d/60-ry-modules.conf; or return 0
    test "$BLACKLIST_AMDXDNA" = true; and _chk_grep /etc/modprobe.d/60-ry-modules.conf 'blacklist amdxdna' 'amdxdna blacklisted'
end
function _vss_nft_load --description "_vss_nft sub: FAIL a ruleset file nft refuses, as nftables.service then loads none of it"
    set -l _err (_as true timeout --foreground --kill-after=1 5 env -C / LC_ALL=C nft -I /etc -c 'flush ruleset; include "/etc/nftables.conf";' 2>&1 >/dev/null); set -l _rc $status; test "$_rc" -eq 0; and return 0 # -c: checked, never loaded, but on top of the live ruleset: flushed first, as at boot the kernel holds none; -I: nft -f looks for relative includes beside its file first; as root: nft refuses any file to a user; in /, as the unit runs it
    set -l _why; set -l _kv (command uname -r 2>/dev/null); set -l _e (string match -r -- '^(?:(?!<cmdline>:).*:[1-9]\d*:\d+-\d+: Error: |Error: syntax error, ).*' $_err | string replace -r -- '^Error: .*' '/etc/nftables.conf: Error: syntax error, unexpected end of file')[1] # the first error that blames a line of the file or of one it includes; a syntax error with no line stands behind the file's last one, in the typed text
    if test -z "$_e"
        set _why "nft -c rc=$_rc"; set -q _err[1]; and set _why "$_err[1]"; contains -- "$_rc" 124 137; and set _why "no answer within 5 s"; sudo -n true 2>/dev/null; or set _why "sudo cache lapsed"
    else if string match -q -- '*: Could not process rule: *' "$_e"; and not test -d "/usr/lib/modules/$_kv/kernel" # the kernel's refusal, not the parser's
        set _why "running kernel $_kv has no module tree, as after an upgrade"
    end
    if set -q _why[1]; _warn "  /etc/nftables.conf: loading at the next boot unverified ("(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_why")")"; return 0; end
    _fail "  "(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_e")" — nft refuses the whole file: the next boot loads no ruleset"
end
function _vss_nft --description "_verify_static_system sub: Check nftables flush, table, chain policies, and input accept rules"
    _echo "── nftables ──"; _chk_file /etc/nftables.conf; or return 0
    if command -q nft; _vss_nft_load; else; _info "  nft(8) absent — whether the whole file loads is unverified"; end
    _chk_grep /etc/nftables.conf "flush ruleset" "nftables flush ruleset" line inline # without it a reload appends the rules again
    _chk_grep /etc/nftables.conf "table inet filter {" "nftables table inet filter" line inline
    _chk_grep /etc/nftables.conf "hook input priority filter; policy drop" "nftables input policy drop" "" inline
    _chk_grep /etc/nftables.conf "ct state invalid drop" "nftables invalid drop" line inline
    _chk_grep /etc/nftables.conf "ct state established,related accept" "nftables established/related accept" line inline
    _chk_grep /etc/nftables.conf 'iif "lo" accept' "nftables loopback accept" line inline
    _chk_grep /etc/nftables.conf "icmp type { echo-request, destination-unreachable, time-exceeded, parameter-problem } accept" "nftables IPv4 ping accept" line inline # regression guard: inbound ping stays accepted
    _chk_grep /etc/nftables.conf "icmpv6 type { echo-request, destination-unreachable, packet-too-big, time-exceeded, parameter-problem, nd-router-solicit, nd-router-advert, nd-neighbor-solicit, nd-neighbor-advert, mld-listener-query } accept" "nftables ICMPv6 base accept" line inline # NDP/MLD
    _chk_grep /etc/nftables.conf "hook forward priority filter; policy drop" "nftables forward policy drop" "" inline
    _chk_grep /etc/nftables.conf "hook output priority filter; policy accept" "nftables output policy accept" "" inline
end
function _verify_static_system --description "Verify resolved, logind, NM + dispatcher, regdom, BT, cpupower, sysctl, udev, modprobe, nftables"
    _echo "SYSTEM CONFIGURATION"; _echo "── resolved ──"
    if _chk_file /etc/systemd/resolved.conf.d/99-cachyos-resolved.conf
        for kv in "MulticastDNS=$RESOLVED_MDNS" "LLMNR=$RESOLVED_LLMNR"; _chk_grep /etc/systemd/resolved.conf.d/99-cachyos-resolved.conf "$kv" "" sd "" Resolve; end
    end
    _vss_logind; _vss_nmdispatch; _vss_nm; _vss_regdom; _vss_bluetooth; _echo "── cpupower-service.conf ──"
    _chk_file /etc/default/cpupower-service.conf; and _chk_grep /etc/default/cpupower-service.conf "GOVERNOR=$CPUPOWER_GOVERNOR" "" env; _vss_sysctl; _vss_udev
    _vss_modprobe; _vss_nft
end

# ── VERIFY-STATIC: USER (ENVIRONMENT.D, MANGOHUD, WIREPLUMBER ROLES + OTHER-CONFIG SWEEP) ──
function _vsu_wireplumber --description "_verify_static_user sub: Check bluez5.roles drop-in + other WirePlumber config that sets the key"
    _echo "── WirePlumber (Bluetooth roles) ──"; set -l _f "$HOME/.config/wireplumber/wireplumber.conf.d/51-ry-bluez-roles.conf"
    if _chk_file "$_f"
        _chk_grep "$_f" "monitor.bluez.properties = {" "monitor.bluez.properties block" line inline
        _chk_grep "$_f" "bluez5.roles = [ $WP_BLUEZ_ROLES ]" "bluez5.roles (WP_BLUEZ_ROLES)" line inline
    end
    set -l _main; set -l _seen; set -l _cand # WirePlumber's config dirs, highest priority first
    for _d in $HOME/.config/wireplumber /etc/xdg/wireplumber /etc/wireplumber /usr/local/share/wireplumber /usr/share/wireplumber
        test -z "$_main"; and test -f "$_d/wireplumber.conf"; and set _main "$_d/wireplumber.conf" # only the first one loads
        for _c in $_d/wireplumber.conf.d/*.conf
            test -f "$_c"; or continue
            set -l _n (path basename -- "$_c"); contains -- "$_n" $_seen; and continue # a higher dir's name shadows it
            set -a _seen "$_n"; test "$_c" = "$_f"; or set -a _cand "$_c"
        end
    end
    set -l _others; set -l _unr # arrays concatenate across files: another list adds its roles
    for _c in $_main $_cand
        command env LC_ALL=C awk '{ sub(/#.*/, "") } /bluez5\.roles|override\.monitor\.bluez\.properties/ { f = 1; exit } END { exit !f }' "$_c" 2>/dev/null
        switch $status; case 0; set -a _others "$_c"; case 1; case '*'; test -r "$_c"; and set -a _unr "$_c"; end # WirePlumber runs as this user, and skips a file it cannot open
    end
    set -q _unr[1]; and _warn "  "(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' $_unr | string join -- ' ')": unreadable — WirePlumber role sweep incomplete"
    for _o in $_others; _warn "  "(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_o")": also sets bluez5.roles or overrides monitor.bluez.properties — its roles add to ours; a later override replaces them"; end
    set -q _others[1]; or set -q _unr[1]; or _ok "  No other WirePlumber config sets bluez5.roles"; _log "WP_ROLES_SWEEP: others="(count $_others)" unread="(count $_unr)
    set -l _wd (_has_user_bus_active; and _ry_bounded systemctl --user show-environment 2>/dev/null | string match -rg -- '^WIREPLUMBER_CONFIG_DIR=(.+)'); set -q _wd[1]; and not contains -- "$HOME/.config/wireplumber" (string split -- : "$_wd"); and _warn "  WIREPLUMBER_CONFIG_DIR="(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_wd")" in the user manager: WirePlumber reads no other configuration directory, so not the managed drop-in" # its base-dirs.c: the variable replaces the whole search path
end
function _verify_static_user --description "Verify environment.d ENV_VARS, the MangoHud HUD config, and the WirePlumber roles drop-in"
    _echo "USER CONFIGURATION"; _echo "── environment.d ──"
    if _chk_file "$HOME/.config/environment.d/10-environment.conf"
        for exp in $ENV_VARS; _chk_grep "$HOME/.config/environment.d/10-environment.conf" "$exp" "" env; end
    end
    _echo "── MangoHud (readout-only HUD) ──"
    if _chk_file "$HOME/.config/MangoHud/MangoHud.conf"
        for _hud in horizontal legacy_layout=0 position=top-left toggle_hud=Shift_R+F12 fps frametime frame_timing gpu_stats gpu_temp gpu_core_clock gpu_power \
            cpu_stats cpu_mhz cpu_power vram ram font_size=20 text_outline=0 no_small_font alpha=0.8 background_alpha=0.4 # every generator directive, emission order; lockstep
            _chk_grep "$HOME/.config/MangoHud/MangoHud.conf" "$_hud" "" kv hash
        end
    end
    test -r /etc/MangoHud.conf; and _warn "  /etc/MangoHud.conf: outranks the managed file — MangoHud reads only the first one it finds" # it looks there before ~/.config/MangoHud/MangoHud.conf, and passes over one this user cannot read
    _vsu_wireplumber
end

# ── VERIFY-STATIC: PACKAGES + SERVICES + SYNTAX ──
function _vsp_installed --argument-names pkg --description "_vsp_required sub: OK for a package that pacman lists, or FAIL for an incomplete record of one, as ry-install judges it"
    for _d in $_RY_PAC_DIR/local/$pkg-*-*
        string match -qr -- '/'(string escape --style=regex -- "$pkg")'-[^-/]+-[^-/]+\z' "$_d"; and _db_rec_cut "$_d"; or continue
        _fail "  $pkg: incomplete pacman record (killed while unpacking it, or a full disk)"; _info "  ↳ Files may be missing — re-run ry-install, which installs it again or names the commands (a full run: it also upgrades the system, removes PKGS_DEL, and redeploys every managed file)"; return 0
    end
    _ok "  $pkg: installed"
end
function _vsp_required --description "_verify_static_packages sub: Check PKGS_ADD + Vulkan pkgs against installed list in argv"
    _echo "── Required packages ──"
    for pkg in $PKGS_ADD
        if contains -- "$pkg" $argv
            _vsp_installed "$pkg"
        else
            _fail "  $pkg: NOT INSTALLED"
        end
    end
    if set -q EXPECTED_VULKAN_PKGS; and test (count $EXPECTED_VULKAN_PKGS) -gt 0 # argv = caller-validated installed list
        _echo "── Vulkan driver packages ──"
        for pkg in $EXPECTED_VULKAN_PKGS
            if contains -- "$pkg" $argv
                _vsp_installed "$pkg"
            else
                _fail "  $pkg: NOT INSTALLED (DXVK/VKD3D-Proton requires this)"; _info "  ↳ Install missing: re-run ry-install, which also replaces a build that conflicts with it, such as mesa-git (a full run: it upgrades the system, removes PKGS_DEL, and redeploys every managed file)" # pacman refuses to swap mesa-git for $pkg alone
            end
        end
        _vsp_vulkan_libs
    end
end
function _vsp_vulkan_libs --description "_vsp_required sub: Each library the 64-bit and the 32-bit Vulkan driver need is installed"
    command -q ldd; or return 0
    for _so in /usr/lib/libvulkan_radeon.so /usr/lib32/libvulkan_radeon.so
        test -f "$_so"; or continue # the package rows report a missing driver
        set -l _l (command env LC_ALL=C ldd "$_so" 2>/dev/null); set -l _rc $status; set -l _nf (string match -rg -- '^\s*(\S+) => not found' $_l)
        if set -q _nf[1]
            _fail "  $_so: needs $_nf, which is not installed — the Vulkan games that load it do not start"
            _info "  ↳ The driver and the library come from different updates: sudo pacman -Syu; never link another version to that name"
        else if test "$_rc" -ne 0
            _warn "  $_so: ldd failed (rc=$_rc) — its libraries are unchecked"
        else
            _ok "  $_so: every library found"
        end
    end
end
function _vsp_removed --description "_verify_static_packages sub: Check PKGS_DEL against installed; warn if still present"
    _echo "── Removed packages ──"
    for pkg in $PKGS_DEL
        if contains -- "$pkg" $argv
            _warn "  $pkg: still installed (should be removed)"
        else
            _ok "  $pkg: not installed"
        end
    end
end
function _vsp_pacman_conf --description "_verify_static_packages sub: Inspect IgnorePkg / ParallelDownloads in /etc/pacman.conf"
    _echo "── pacman.conf ──"
    if not test -f /etc/pacman.conf; _warn "  /etc/pacman.conf: not found"; return 0; end
    set -l _pc_sudo false # sudo read avoids false 'not set' on 0600 conf
    if not test -r /etc/pacman.conf
        if command -q sudo; and sudo -n test -r /etc/pacman.conf 2>/dev/null
            set _pc_sudo true
        else
            _warn "  /etc/pacman.conf: not readable (permissions drift; sudo unavailable or cache lapsed) — IgnorePkg/ParallelDownloads inspection skipped"
            _log "PACMAN_CONF_UNREADABLE: inspection skipped"; return 0
        end
    end
    set -l ignore_lines (_ry_pac_bounded $_pc_sudo pacman-conf --config /etc/pacman.conf IgnorePkg 2>/dev/null); set -l _ig_rc $status # pacman's parser: Include= files count
    if test "$_ig_rc" -ne 0; and test "$_pc_sudo" = false; and command -q sudo; and sudo -n true 2>/dev/null # an Include= file only root reads
        set _pc_sudo true; set ignore_lines (_ry_pac_bounded true pacman-conf --config /etc/pacman.conf IgnorePkg 2>/dev/null); set _ig_rc $status
    end
    if test "$_ig_rc" -ne 0
        if command -q sudo; and not sudo -n true 2>/dev/null; _warn "  /etc/pacman.conf: sudo cache lapsed during read — inspection skipped"; _log "PACMAN_CONF_SUDO_LAPSE: IgnorePkg read"; return 0; end # a lapse also skips the root retry above
        _warn "  /etc/pacman.conf: pacman-conf failed (rc=$_ig_rc) — inspection skipped"; _log "PACMAN_CONF_READ_FAIL: pacman-conf IgnorePkg rc=$_ig_rc"; return 0
    end
    if set -q ignore_lines[1]; _info "  IgnorePkg = $ignore_lines"; else; _info "  No IgnorePkg set"; end # nothing asserted: a hold is the owner's call
    test "$_RY_PAC_DIR" = /var/lib/pacman; or _info "  DBPath = $_RY_PAC_DIR (not pacman's default)"
    set -l parallel (_ry_pac_bounded $_pc_sudo pacman-conf --config /etc/pacman.conf ParallelDownloads 2>/dev/null); set -l _pl_rc $status
    if test "$_pl_rc" -ne 0
        if test "$_pc_sudo" = true; and not sudo -n true 2>/dev/null; _warn "  /etc/pacman.conf: sudo cache lapsed during read — inspection skipped"; _log "PACMAN_CONF_SUDO_LAPSE: ParallelDownloads read"; return 0; end
        _warn "  /etc/pacman.conf: pacman-conf failed (rc=$_pl_rc) — ParallelDownloads check skipped"; _log "PACMAN_CONF_READ_FAIL: pacman-conf ParallelDownloads rc=$_pl_rc"; return 0
    end
    if test "$parallel" -gt 1 2>/dev/null
        _ok "  ParallelDownloads = $parallel"
    else
        _info "  ParallelDownloads = $parallel (sequential downloads — set it above 1 in /etc/pacman.conf, or in the Include= file that sets it)"
    end
end
function _verify_static_packages --description "Verify PKGS_ADD, EXPECTED_VULKAN_PKGS, PKGS_DEL, pacman.conf"
    _echo "PACKAGES"; set -l _installed_pkgs
    if not command -q pacman; _warn "  pacman absent — package checks skipped"; return 0; end
    set _installed_pkgs (_ry_pac_local -Qq 2>/dev/null); set -l _qq_rc $status # -Q takes no db.lck
    if test "$_qq_rc" -ne 0; set -l _why "pacman.conf or an Include= file unreadable or invalid, or the local database unreadable"; command -q sudo; and not sudo -n true 2>/dev/null; and set _why "sudo cache lapsed, so root's pacman-conf did not run"; set -q _RY_PAC_STALLED; and set _why "$_RY_PAC_STALLED"; _warn "  pacman -Qq failed (rc=$_qq_rc: $_why) — package checks skipped"; _log "VERIFY_PKGS_QQ_FAIL: pacman -Qq rc=$_qq_rc"; set -q _RY_PAC_STALLED; or _vsp_pacman_conf; return 0; end
    _vsp_required $_installed_pkgs; _vsp_removed $_installed_pkgs; _vsp_pacman_conf
end
function _vssv_orphan_masks --argument-names any --description "_verify_static_services sub: Masked units absent from MASK; any: true when a unit of MASK reads masked, so that an empty list is a failed call"
    set -l _orphan (_ry_orphan_masked_units); test $status -eq 1; and test "$any" = true; and _warn "  Other masked units: cannot check (systemctl list-unit-files failed)"
    test (count $_orphan) -eq 0; and return 0
    _info "  "(count $_orphan)" masked unit(s) not in MASK: $_orphan"
    _info "  ↳ Admin-scope masks only (vendor masks filtered) — unmask any this profile masked under an earlier MASK"
    _log "MASK_ORPHAN: count="(count $_orphan)" units="(string join ',' -- $_orphan)
end
function _verify_static_services --description "Verify masked units state"
    _echo "SERVICES"; _echo "── Masked units ──"; set -l _any false
    for _svc in $MASK
        set -l _rec (_unit_state_padded $_svc)
        if test "$_rec[3]" = ERR_NO_DATA
            _warn "  $_svc: systemctl state unavailable (absent or no running manager) — cannot verify mask state"
        else if test "$_rec[1]" = not-found
            _info "  $_svc: not installed"
        else if test "$_rec[3]" = masked
            _ok "  $_svc: masked"; set _any true
        else
            _fail "  $_svc: load=$_rec[1] state=$_rec[2] file=$_rec[3] (expected: masked)"
        end
    end
    _vssv_orphan_masks $_any
end
function _verify_static_syntax --description "Validate mkinitcpio.conf bash syntax and live HOOKS presence (multi-line HOOKS tolerated)"
    _echo "SYNTAX VALIDATION"; _echo "── mkinitcpio hooks ──"
    if not test -r /etc/mkinitcpio.conf; and not sudo -n true 2>/dev/null; _warn "  /etc/mkinitcpio.conf: unreadable (sudo cache lapsed) — hook check skipped"; return 0; end
    _chk_bash_syntax /etc/mkinitcpio.conf "mkinitcpio builds no image" -O extglob; or return 0
    set -l hooks_syntax_line (_ry_mkinitcpio_array HOOKS raw); or begin; _vsb_mki_unread $status; return 0; end
    if test -n "$hooks_syntax_line"
        set -l _hooks (string replace -r -- '^HOOKS=.(.*).$' '$1' "$hooks_syntax_line" | string match -ar -- '(?:\x02[^\x03]*\x03|[^ \x02]+)+') # what bash expands, as $(...), is one word, its blanks included
        set -q _hooks[1]; or begin; _fail "  HOOKS is empty in mkinitcpio.conf — mkinitcpio builds no image (No hooks found)"; return 0; end
        _ry_validate_mkinitcpio_hooks --existence-only (string match -rv -- '\x02' $_hooks)
        for _x in (string match -r -- '.*\x02.*' $_hooks); _warn "  "(string replace -ar -- '[\x02\x03]' '' "$_x")": cannot check (bash expands it)"; end
    else
        _warn "  Could not parse HOOKS from mkinitcpio.conf"
    end
end

# ── VERIFY-STATIC: CHECKSUM (BYTE COMPARE + UUID FALLBACK + MISMATCH ROW) ──
function _vsc_check_one --argument-names dst --description "_verify_static_checksum sub: Expected vs installed bytes of one destination; rc 2 = sudo lapse"
    set -l _sl false; _is_system_dst "$dst"; and set _sl true
    if _is_symlink "$dst" $_sl; _fail "  $dst: symlink — a managed destination must be a regular file"; _log "VERIFY_STATIC_SYMLINK: dst=$dst"; return 0; end
    set -l expected (_ry_content_bytes "$dst" | string collect --no-trim-newlines --allow-empty); set -l _gen_rc $pipestatus[1]
    if test "$_gen_rc" -ne 0
        if test "$_gen_rc" -eq "$EXIT_GEN_NOUUID"; and test -z "$_ROOT_UUID"; _vsc_uuid_fallback "$dst"; return $status; end
        set -l _bad; test "$_gen_rc" -eq "$EXIT_GEN_SYSCTL"; and set _bad $_RY_SYSCTL_BAD_ENTRIES; test "$_gen_rc" -eq "$EXIT_GEN_ENVD"; and set _bad $_RY_ENVD_BAD_ENTRIES
        set -l _why ""; set -q _bad[1]; and set _why " — malformed entries: "(string escape -- $_bad | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' | string join ', ')
        _msg_nocount FAIL "  $dst: generator failed (rc=$_gen_rc)$_why"; set -g VERIFY_GEN_FAIL (math $VERIFY_GEN_FAIL + 1); _log "VERIFY_STATIC_GEN_FAIL: dst=$dst rc=$_gen_rc"; return 0
    end
    set -l actual (_installed_bytes "$dst" | string collect --no-trim-newlines --allow-empty); set -l _ib_rc $pipestatus[1]
    switch "$_ib_rc"
        case 1
            set -l _why missing; if _as $_sl test -e "$dst" 2>/dev/null; set _why unreadable; else if test "$_sl" = true; and not sudo -n true 2>/dev/null; set _why "missing or unreadable (sudo cache lapsed)"; end # missing vs cannot read
            _fail "  $dst: $_why"; _log "VERIFY_STATIC_READ_FAIL: dst=$dst reason=$_why"; return 0
        case 2
            _warn "  $dst: sudo cache lapsed during read — checksum skipped"; _log "VERIFY_STATIC_SUDO_LAPSE: dst=$dst probe=read"; return 2
        case 0
        case '*'
            _fail "  $dst: unexpected read rc=$_ib_rc"; _log "VERIFY_STATIC_READ_UNEXPECTED: dst=$dst rc=$_ib_rc"; return 0
    end
    if test "$expected" = "$actual"; and _installed_size_is "$dst" "$expected"
        _ok "  $dst: match"
    else
        _vsc_mismatch "$dst" $_sl "$expected" "$actual" ""; or return 2 # sudo lapse: no verdict
    end
    return 0
end
function _vsc_uuid_fallback --argument-names dst --description "_vsc_check_one sub: Compare under the root UUID the installed file carries; rc 2 = sudo lapse"
    set -l _sl false; _is_system_dst "$dst"; and set _sl true
    set -l _actual (_installed_bytes "$dst" | string collect --no-trim-newlines --allow-empty); set -l _ib_rc $pipestatus[1]
    if test "$_ib_rc" -eq 2; _warn "  $dst: checksum skipped — root UUID unresolved and sudo cache lapsed"; _log "VERIFY_STATIC_SUDO_LAPSE: dst=$dst probe=read phase=nouuid_fallback"; return 2; end
    if test "$_ib_rc" -ne 0 # no UUID needed: absent bytes match no generator output
        set -l _why missing; if _as $_sl test -e "$dst" 2>/dev/null; set _why unreadable; else if test "$_sl" = true; and not sudo -n true 2>/dev/null; set _why "missing or unreadable (sudo cache lapsed)"; end # as _vsc_check_one
        _fail "  $dst: $_why"; _log "VERIFY_STATIC_READ_FAIL: dst=$dst reason=$_why"; return 0
    end
    set -l _uuid (string match -rg -- 'root=UUID=(\S+)' "$_actual")
    if test -z "$_uuid"; _warn "  $dst: checksum skipped — no root=UUID= in the installed file either"; _log "VERIFY_STATIC_GEN_SKIP_NOUUID: dst=$dst reason=no_uuid_in_file"; return 0; end
    set -l _prev $_ROOT_UUID # generators read the global, not a caller local
    set -g _ROOT_UUID "$_uuid"; set -l _expected (_ry_content_bytes "$dst" | string collect --no-trim-newlines --allow-empty); set -l _gen_rc $pipestatus[1]
    set -g _ROOT_UUID $_prev # restored exactly: reset, never erased
    if test "$_gen_rc" -ne 0
        _msg_nocount FAIL "  $dst: generator failed under the adopted root UUID (rc=$_gen_rc)"
        set -g VERIFY_GEN_FAIL (math $VERIFY_GEN_FAIL + 1); _log "VERIFY_STATIC_GEN_FAIL: dst=$dst rc=$_gen_rc phase=nouuid_fallback"; return 0
    end
    if test "$_expected" = "$_actual"; and _installed_size_is "$dst" "$_expected"
        _ok "  $dst: match (root UUID adopted from the file; its value unverified)"
    else
        _vsc_mismatch "$dst" $_sl "$_expected" "$_actual" " (compared under the file's own root UUID)"; or return 2 # sudo lapse: no verdict
    end
    _log "VERIFY_STATIC_NOUUID_FALLBACK: dst=$dst adopted_uuid=$_uuid"
end
function _vsc_mismatch --argument-names dst sl expected actual note --description "_vsc_check_one and _vsc_uuid_fallback sub: MISMATCH row + SHA-256 log; rc 1 = sudo lapse"
    set -l _nul ""; set -l _szk ""
    if test "$expected" = "$actual" # text equal, size not
        set _nul " (bytes after a NUL)"; set -l _sz (_as $sl stat -L -c '%s' -- "$dst" 2>/dev/null)
        if test -z "$_sz"; test "$sl" = true; and not sudo -n true 2>/dev/null; and begin; _warn "  $dst: sudo cache lapsed during the size probe — checksum skipped"; _log "VERIFY_STATIC_SUDO_LAPSE: dst=$dst probe=size"; return 1; end; set _nul " (size unreadable)"; end
        test -n "$_sz"; and set _szk " expected_bytes="(printf '%s' "$expected" | command wc -c | string trim --)" actual_bytes=$_sz" # the sizes are what differ
    end
    _fail "  $dst: MISMATCH$_nul$note"
    set -l _exp_sha (printf '%s' "$expected" | command sha256sum 2>/dev/null | string match -rg -- '^(\S+)'); set -l _act_sha (printf '%s' "$actual" | command sha256sum 2>/dev/null | string match -rg -- '^(\S+)')
    test -z "$_exp_sha"; and set _exp_sha ERR; test -z "$_act_sha"; and set _act_sha ERR
    _log "VERIFY_STATIC_MISMATCH: dst=$dst expected_content_sha=$_exp_sha actual_content_sha=$_act_sha expected_chars="(string length -- "$expected")" actual_chars="(string length -- "$actual")"$_szk"
    return 0
end

# ── VERIFY-STATIC: BACKUPS + STRAYS + ORCHESTRATORS (_verify_static_checksum + _ry_verify_static) ──
function _vsc_own_copy --argument-names dst copy --description "_vsc_backups sub: True when a recovery copy reads as a file ry-install wrote: its header, one from before 7.203.0, a token no stock file carries, or its ext4 options"
    test "$dst" = /etc/fstab; and begin; command awk '$1 !~ /^#/ && $3 == "ext4" && $4 ~ /(^|,)lazytime(,|$)/ && $4 ~ /(^|,)commit=10(,|$)/ { f = 1 } END { exit !f }' "$copy" 2>/dev/null; return; end
    command grep -qE -- '^# (ry-install: |(systemd-boot loader|sdboot-manage|mkinitcpio) configuration)|(^|[" ])usbcore\.autosuspend=-1([" ]|$)' "$copy" 2>/dev/null
end
function _vsc_backups --description "_verify_static_checksum sub: .ry.bak and .ry.orig recovery copies non-empty, or of a file that was empty, and .ry.absent markers as ry-install leaves them; live under _RY_BACKUP_DIR"
    _echo "── Recovery copies ──"; set -l _present 0; set -l _empty; set -l _odd; set -l _absent; set -l _was_empty; set -l _self; set -l _lnk; set -l _own; set -l _foreign false; set -l _badm; set -l _none; set -l _un false
    test -d "$_RY_BACKUP_DIR"; or test -L "$_RY_BACKUP_DIR"; and set _own (command stat -c '%u' -- "$_RY_BACKUP_DIR" 2>/dev/null) (command stat -L -c '%u' -- "$_RY_BACKUP_DIR" 2>/dev/null); for _uid in $_own; test "$_uid" = "$_MY_UID"; or set _foreign true; end # the link and its target, as ry-install judges them at its start
    test -e "$_RY_BACKUP_DIR"; or test -L "$_RY_BACKUP_DIR"; and begin; test -d "$_RY_BACKUP_DIR" -a -x "$_RY_BACKUP_DIR"; or set _un true; end # each test below would read as no copy
    for _dst in $_RY_BACKUP_TARGETS /etc/fstab # the only files ry-install backs up
        test "$_foreign" = true; or test "$_un" = true; and break
        set -l _bk (_ry_bak_path "$_dst"); set -l _sx (string escape --style=regex -- "$_RY_BACKUP_SUFFIX")'$'; set -l _og (string replace -r -- $_sx .ry.orig "$_bk"); set -l _mk (string replace -r -- $_sx .ry.absent "$_bk"); set -l _e false; set -l _p0 $_present
        if test -f "$_mk" -a ! -L "$_mk" -a ! -s "$_mk" -a ! -e "$_og" -a ! -L "$_og"; and test "$_dst" != /etc/fstab; set -a _absent "$_dst" # ry-install created it: nothing to restore
        else if test -e "$_mk"; or test -L "$_mk"; set -a _badm "$_mk"; end # it makes an empty file, only where there was no .ry.orig, and none for fstab
        test -f "$_og"; and not test -L "$_og"; and not test -s "$_og"; and set _e true; and set -a _was_empty "$_dst" # copied whole or not at all since 7.309.0, which added it: the file was empty
        for _cand in $_bk $_og # the latest copy, and the first, which the uninstall restores
            if test -L "$_cand"; set -a _lnk "$_cand"; continue; end # a link is no copy: ry-install replaces a .ry.bak link and keeps a .ry.orig one that resolves, and a restore follows it
            if not test -f "$_cand"; test -d "$_cand"; and set -a _odd "$_cand"; continue; end # a real dir blocks the copy
            set _present (math $_present + 1); test -s "$_cand"; or test "$_e" = true; or set -a _empty "$_cand" # beside an empty .ry.orig, an empty .ry.bak is a whole copy too
        end
        test "$_present" -gt "$_p0"; or contains -- "$_dst" $_absent; or set -a _none "$_dst"
        set -l _rs "$_og"; test -f "$_og"; or set _rs "$_bk"; contains -- "$_dst" $_absent; or test -L "$_rs"; or not _vsc_own_copy "$_dst" "$_rs"; or set -a _self "$_rs" # the copy the uninstall restores
    end
    if test "$_foreign" = true
        _warn "  $_RY_BACKUP_DIR: not yours (owner uid "(string join / -- $_own)") — no copy there counts, and ry-install refuses to run"
    else if test "$_un" = true
        _warn "  $_RY_BACKUP_DIR: not a directory you can enter — recovery copies unverified"
    else if test "$_present" -eq 0
        _info "  No $_RY_BACKUP_SUFFIX or .ry.orig copies in $_RY_BACKUP_DIR (no run has rewritten a boot file or fstab, a release before 7.174.0 kept them beside the files, the copy failed, or they were removed by hand)"
    else if test (count $_empty) -gt 0
        _warn "  $_RY_BACKUP_SUFFIX/.ry.orig: "(count $_empty)" of $_present empty (the file was empty when copied, or a release before 7.309.0 cut the copy short): $_empty" # not a FAIL: ry-install copies an empty file as it is
    else
        set -l _ne ", all non-empty"; set -q _was_empty[1]; and set _ne ""
        _ok "  $_RY_BACKUP_SUFFIX/.ry.orig: $_present present$_ne"
    end
    set -q _odd[1]; and _warn "  $_RY_BACKUP_SUFFIX/.ry.orig: a directory holds the name, so ry-install keeps no copy there: $_odd"
    set -q _lnk[1]; and _warn "  $_RY_BACKUP_SUFFIX/.ry.orig: a symlink holds the name — no copy; restoring from it follows the link: $_lnk"
    set -q _badm[1]; and _warn "  .ry.absent: not as ry-install leaves one (a link, not empty, beside a .ry.orig, or for fstab) — remove no file on its word: $_badm"
    test "$_present" -gt 0; and set -q _none[1]; and _info "  No copy or marker of: $_none (not rewritten since 7.174.0, the copy failed, or it was removed by hand)"
    set -q _absent[1]; and _info "  No file before ry-install (.ry.absent; see Uninstall step 3 in ry-install's README): $_absent"
    set -q _self[1]; and _info "  Reads as written by ry-install, not as the file before it (see Uninstall step 3 in ry-install's README): $_self"
    set -q _was_empty[1]; and _info "  Empty file before ry-install (empty .ry.orig; the uninstall restores it empty): $_was_empty"
    _log "BACKUP_SWEEP: suffix=$_RY_BACKUP_SUFFIX+.ry.orig present=$_present empty="(count $_empty)" odd="(count $_odd)" self="(count $_self)" none="(count $_none)" bad_markers="(count $_badm); _vsc_legacy_copies
end
function _vsc_legacy_copies --description "_vsc_backups sub: Copies that releases before 7.176.0 left beside the managed files"
    set -l _legacy; set -l _stray; set -l _sole
    for _dst in $_RY_BACKUP_TARGETS /etc/fstab
        _as true test -f "$_dst$_RY_BACKUP_SUFFIX" 2>/dev/null; and set -a _legacy "$_dst$_RY_BACKUP_SUFFIX"
    end
    test (count $_legacy) -gt 0; and _info "  Legacy sibling $_RY_BACKUP_SUFFIX at the old location (left in place): $_legacy"
    for _dst in $SYSTEM_DESTINATIONS $USER_DESTINATIONS /etc/fstab
        set -l _su false; _is_system_dst "$_dst"; and set _su true; _as $_su test -f "$_dst.ry.orig" 2>/dev/null; or continue
        if contains -- "$_dst" $_RY_BACKUP_TARGETS /etc/fstab; set -a _stray "$_dst.ry.orig"; else; set -a _sole "$_dst.ry.orig"; end # ry-install seeds a backups/*.ry.orig only for the files it backs up
    end
    sudo -n true 2>/dev/null; or _warn "  $_RY_BACKUP_SUFFIX/.ry.orig beside managed files: sudo cache lapsed — search incomplete" # a refused test -f reads as no copy
    test (count $_stray) -gt 0; and _info "  .ry.orig beside a managed file, from releases before 7.176.0: the first copy kept, left in place (ry-install seeds backups/*.ry.orig from it): $_stray"
    test (count $_sole) -gt 0; and _info "  .ry.orig beside a managed file, from releases before 7.176.0: the first copy kept, left in place (the only copy: ry-install backs up only the boot files and fstab; ry-install's own content where a release before 7.135.1 had already deployed the file): $_sole"; return 0
end
function _vsc_strays --description "_verify_static_checksum sub: Unmanaged files beside the managed destinations"
    _echo "── Stray files ──"; set -l _all $SYSTEM_DESTINATIONS $USER_DESTINATIONS; set -l _dirs; set -l _stray; set -l _skip 0; set -l _lapsed false; set -l _stale_ry (_ry_stale_ry_dropins)
    for _dst in $_all; set -l _d (string replace -r -- '/[^/]+$' '' "$_dst"); contains -- "$_d" $_dirs; or set -a _dirs "$_d"; end
    for _d in $_dirs
        set -l _su false; _is_system_dst "$_d/"; and set _su true
        if test "$_lapsed" = true; and test "$_su" = true; set _skip (math $_skip + 1); continue; end # one lapse, one WARN
        if not _as $_su test -d "$_d" 2>/dev/null; test "$_su" = true; and not sudo -n true 2>/dev/null; and begin; _warn "  $_d: sudo cache lapsed — stray sweep skipped here and in later system directories"; set _lapsed true; set _skip (math $_skip + 1); end; continue; end
        set -l _names (_as $_su find -H "$_d" -mindepth 1 -maxdepth 1 '(' -type f -o -type l ')' -printf '%f\0' 2>/dev/null | string split0); set -l _fps $pipestatus[1]
        if test "$_fps" -ne 0
            set _skip (math $_skip + 1); test "$_su" = true; and not sudo -n true 2>/dev/null; and begin; _warn "  $_d: sudo cache lapsed — stray sweep skipped here and in later system directories"; set _lapsed true; continue; end
            _warn "  $_d: cannot list (read error) — stray sweep skipped"; continue
        end
        set -l _own (for _x in $_all; test (string replace -r -- '/[^/]+$' '' "$_x") = "$_d"; and string replace -r -- '^.*/' '' "$_x"; end)
        set -l _cand; set -l _shared false; test "$_su" = true; and not string match -q -- '*.d' "$_d"; and set _shared true # non-.d system dirs (/etc, /boot/loader...): siblings only
        for _n in $_names
            contains -- "$_n" $_own; and continue
            contains -- "$_d/$_n" $_all.ry.orig /etc/fstab.ry.orig $_RY_BACKUP_TARGETS$_RY_BACKUP_SUFFIX /etc/fstab$_RY_BACKUP_SUFFIX; and _as $_su test -f "$_d/$_n" 2>/dev/null; and continue # what _vsc_backups reports: those names, when they test -f
            test "$_d" = /etc/modprobe.d; and contains -- "$_n" $_stale_ry; and continue # only the names _vss_modprobe reported
            if test "$_shared" = true
                set -l _sib false; test "$_d" = /etc; and contains -- "$_n" fstab.ry.orig fstab$_RY_BACKUP_SUFFIX; and set _sib true; string match -q -- '.ry-install.*' "$_n"; and set _sib true; for _o in $_own; string match -q -- "$_o*" "$_n"; and set _sib true; end # .ry-install.*: a killed run's tmpfile
                test "$_sib" = true; or continue
            end
            _as $_su test -L "$_d/$_n" -a -d "$_d/$_n" 2>/dev/null; and continue # a link to a directory, such as a linked sdboot-manage.conf.d, is no stray file; find -xtype d would fail the whole listing on a target it cannot search
            set -a _cand "$_d/$_n"
        end
        if set -q _cand[1]; and test "$_su" = true; and not sudo -n true 2>/dev/null; _warn "  $_d: sudo cache lapsed — stray sweep skipped here and in later system directories"; set _lapsed true; set _skip (math $_skip + 1); continue; end # a lapse at the tests above is no verdict on these names
        set -a _stray $_cand
    end
    test (count $_stray) -gt 1; and set _stray (path sort -- $_stray)
    set -l _owners; set -l _qo_ok true
    if test (count $_stray) -gt 0; and not command -q pacman
        set _qo_ok false
    else if test (count $_stray) -gt 0
        set _owners (_ry_pac_local -Qo -- $_stray 2>/dev/null); set -l _no (_ry_pac_local -Qo -- $_stray 2>&1 >/dev/null | count) # each name gets a line, an owned path on stdout and another on stderr; C pins 'is owned by' text
        test (math (count $_owners) + $_no) -ge (count $_stray); or set _qo_ok false # it stopped part way: the rest would read as unowned
        not set -q _owners[1]; and not _ry_pac_local -Qq pacman >/dev/null 2>/dev/null; and set _qo_ok false
    end
    if test "$_qo_ok" = false # no owner read: every candidate prints as Stray:, package files included
        set -l _why "pacman.conf or an Include= file unreadable or invalid, or the local database unreadable"; command -q sudo; and not sudo -n true 2>/dev/null; and set _why "sudo cache lapsed, so root's pacman-conf did not run"; set -q _RY_PAC_STALLED; and set _why "$_RY_PAC_STALLED"; command -q pacman; or set _why "pacman absent"
        _warn "  Package ownership unread ($_why) — Stray rows may include package files"; _log "STRAY_SWEEP_OWNER_UNREAD: reason=$_why"
    end
    set -l _n 0
    for _s in $_stray
        set -l _rs (command readlink -f -- (path dirname -- "$_s") 2>/dev/null)/(path basename -- "$_s"); set -q _rs[1]; or set _rs $_s # pacman -Qo prints the dir-resolved path
        set -l _pkg; set -q _owners[1]; and set _pkg (string match -rg -- '^'(string escape --style=regex -- "$_rs")' is owned by (\S+)' $_owners)[1]
        set -l _sd (string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_s") # a name's control bytes never reach the terminal
        if test -n "$_pkg"; _info "  Package file: $_sd (owned by $_pkg)"; continue; end
        set _n (math $_n + 1); _info "  Stray: $_sd"
    end
    test "$_n" -eq 0; and test "$_skip" -eq 0; and _ok "  No stray files beside "(count $_all)" managed files"
    _log "STRAY_SWEEP: dirs="(count $_dirs)" strays=$_n package_files="(math (count $_stray) - $_n)" skipped=$_skip"; return 0
end
function _verify_static_checksum --description "Verify installed bytes vs generator output (SHA-256 on mismatch), recovery copies, strays"
    _echo "CHECKSUM VERIFICATION"; set -l _f0 $VERIFY_FAIL
    _echo "── Embedded versus installed ──"
    for dst in $SYSTEM_DESTINATIONS
        _vsc_check_one "$dst"; test $status -eq 2; or continue
        test "$dst" = "$SYSTEM_DESTINATIONS[-1]"; or _info "  ↳ Remaining system files skipped (sudo cache lapsed)"; break # one lapse, one WARN
    end
    for dst in $USER_DESTINATIONS; _vsc_check_one "$dst"; end
    test "$VERIFY_FAIL" -gt "$_f0"; and _info "  ↳ To redeploy one file: ./ry-install.fish --install-file <path> in ry-install's directory (a boot file also rebuilds the boot entries or the initramfs: back up hand-added entries first)"
    _vsc_backups; _vsc_strays
end
function _ry_verify_static --description "Verify installed configs: boot, system, user, packages, services, syntax, checksums"
    _log_section "STATIC VERIFICATION START"
    _ensure_sudo_cached; or begin
        _info "  ↳ Verification requires sudo"; _log_section "STATIC VERIFICATION END"; return $EXIT_PREFLIGHT
    end
    _vt_reset; _info "Static verification (config files)..."; _ry_pac_dbp; _verify_static_boot
    _verify_static_system; _verify_static_user; _verify_static_packages; _verify_static_services; _verify_static_syntax; _verify_static_checksum
    _log_section "STATIC VERIFICATION END"; _verify_summary static
end

# ── --check MODE: DRIFT FLAG + FILES PHASE + CMDLINE PHASE + EXPECTED UNITS ──
function _check_drift --argument-names key detail --description "Set the check-mode drift flag and record the cause"; set -g _RY_CHECK_DRIFT 1; _log "$key: $detail"; end
function _check_phase_files --description "Check-mode phase: file content byte compare + symlink, mode, and owner drift"
    for dst in $SYSTEM_DESTINATIONS $USER_DESTINATIONS
        set -l _mp 0644; set -l _ms true; contains -- "$dst" $USER_DESTINATIONS; and set _mp 0600; and set _ms false
        _is_symlink "$dst" $_ms; and _check_drift CHECK_SYMLINK_DRIFT "dst=$dst"
        set -l expected (_ry_content_bytes "$dst" | string collect --no-trim-newlines --allow-empty); set -l _gen_rc $pipestatus[1]
        if test "$_gen_rc" -ne 0; _log "CHECK_PREFLIGHT: generator failed for $dst (rc=$_gen_rc)"; return $EXIT_PREFLIGHT; end
        set -l actual (_installed_bytes "$dst" | string collect --no-trim-newlines --allow-empty); set -l _ib_rc $pipestatus[1]
        switch "$_ib_rc"
            case 0
            case 1
                _check_drift CHECK_CONTENT_DRIFT "dst=$dst reason=absent-or-unreadable"; continue
            case 2
                _log "CHECK_PREFLIGHT: sudo lapse reading $dst"; return $EXIT_PREFLIGHT
            case '*'
                _log "CHECK_PREFLIGHT: _installed_bytes returned unexpected rc=$_ib_rc for $dst"; return $EXIT_PREFLIGHT
        end
        if test "$expected" != "$actual"
            _check_drift CHECK_CONTENT_DRIFT "dst=$dst reason=content"
        else if not _installed_size_is "$dst" "$expected" # size: fish strings stop at NUL
            test "$_ms" = true; and not sudo -n true 2>/dev/null; and begin; _log "CHECK_PREFLIGHT: sudo lapse sizing $dst"; return $EXIT_PREFLIGHT; end # a lapse is no verdict
            _check_drift CHECK_CONTENT_DRIFT "dst=$dst reason=size"
        end
        set -l _mc (_ry_mode_drift "$dst" "$_ms" "$_mp"); set -l _un $status; test -n "$_mc"; and _check_drift CHECK_MODE_DRIFT "dst=$dst mode=$_mc expected=$_mp"
        if test "$_ms" = true; set -l _oc (_ry_owner_drift "$dst"); set -a _un $status; test -n "$_oc"; and _check_drift CHECK_OWNER_DRIFT "dst=$dst owner=$_oc expected=root:root"; end
        test "$_ms" = true; and not sudo -n true 2>/dev/null; and begin; _log "CHECK_PREFLIGHT: sudo lapse probing the mode or owner of $dst"; return $EXIT_PREFLIGHT; end # a lapse is no verdict
        contains -- 2 $_un; and begin; _log "CHECK_PREFLIGHT: stat gave no mode or owner of $dst"; return $EXIT_PREFLIGHT; end
    end
    return 0
end
function _check_phase_cmdline --description "Check-mode phase: cmdline contains KERNEL_PARAMS + rw, none followed by an unmanaged value"
    set -l _cmdline (command cat -- /proc/cmdline 2>/dev/null); set -l _crc $status
    if test "$_crc" -ne 0; _log "CHECK_PREFLIGHT: /proc/cmdline unreadable (rc=$_crc)"; return $EXIT_PREFLIGHT; end # empty but read: every token drifts, as --verify FAILs them
    for _p in $KERNEL_PARAMS rw
        set -l _x (_kp_last "$_cmdline" "$_p"); and continue
        set -q _x[1]; and set _x " followed_by=$_x"; _check_drift CHECK_CMDLINE_DRIFT "token=$_p$_x"
    end
    return 0
end
function _svc_chk_expected --description "_check_phase_units sub: EXPECTED_SERVICES active+enabled, nftables ruleset live; rc 3 = unprobed"
    for unit in $EXPECTED_SERVICES
        set -l _v (_unit_state_padded $unit); set -l load $_v[1]; set -l active $_v[2]; set -l ufs $_v[3]
        if test "$load" = ERR_NO_DATA
            _log "CHECK_PREFLIGHT: cannot determine state for $unit (systemctl error)"; return $EXIT_PREFLIGHT
        else if test "$load" = not-found
            if contains -- (string replace -r -- '\.[^.]*$' '' "$unit") $PKGS_ADD # a unit named for a PKGS_ADD package, which -Syu installs if absent; a unit lost from an installed package takes a reinstall by hand
                _check_drift CHECK_UNIT_DRIFT "unit=$unit load=not-found expected=loaded"
            else
                _log "CHECK_UNIT_NOT_INSTALLED: unit=$unit (--verify WARNs; a re-run does not install it)"
            end
        else
            if test "$unit" = nftables.service # oneshot reads inactive; an active one can still lack the ruleset
                if not command -q nft
                    _log "CHECK_NFT_UNPROBEABLE: nft(8) absent — live ruleset unverifiable, treating as drift (fail-closed)"
                    _check_drift CHECK_UNIT_DRIFT "unit=$unit reason=nft-absent"
                else
                    _nft_input_drop_live; set -l _nl $status
                    if test "$_nl" -eq 2; _log "CHECK_PREFLIGHT: sudo lapse probing nftables"; return $EXIT_PREFLIGHT; end # a lapse is no ruleset verdict
                    test "$_nl" -eq 0; or _check_drift CHECK_UNIT_DRIFT "unit=$unit reason=ruleset-not-live"
                end
            else
                contains -- "$active" active reloading refreshing; or begin; test "$unit" = bluetooth.service; and not test -d /sys/class/bluetooth; end; or _check_drift CHECK_UNIT_DRIFT "unit=$unit active=$active expected=active" # RemainAfterExit oneshots read active; no Bluetooth controller: its start condition skips it, a re-run cannot start it
            end
            test "$ufs" = enabled; or _check_drift CHECK_UNIT_DRIFT "unit=$unit ufs=$ufs expected=enabled"
            contains -- "$load" bad-setting error; and _log "CHECK_UNIT_LOAD_ERROR: unit=$unit load=$load (--verify FAILs; a re-run does not mend a unit file)"
        end
    end
    return 0
end

# ── SHARED COLLECTORS: CONF.D UNITS + STALE DROP-INS + ORPHAN MASKS (--check + VERIFY) ──
function _implicit_confd_units --description "Units implied by managed conf.d drop-ins (shared: --check + runtime verify)"
    set -l _u
    for _dst in $SYSTEM_DESTINATIONS
        switch "$_dst"
            case '*/systemd/resolved.conf.d/*'
                contains -- systemd-resolved.service $_u; or set -a _u systemd-resolved.service
        end
    end
    test (count $_u) -gt 0; and printf '%s\n' $_u; return 0
end
function _ry_stale_ry_dropins --description "Unmanaged 60-ry-* modprobe drop-ins (shared: --check + static verify); rc 1: unlistable"
    test -d /etc/modprobe.d; or return 0 # no dir: nothing to sweep
    set -l _q -H /etc/modprobe.d -maxdepth 1 -name '60-ry-*.conf' ! -name '60-ry-modules.conf' -xtype f -printf '%f\0' # kmod reads files and links to them
    set -l _l (command find $_q 2>/dev/null | string split0); test "$pipestatus[1]" -eq 0; or begin; command -q sudo; or return 1; set _l (sudo -n find $_q 2>/dev/null | string split0); test "$pipestatus[1]" -eq 0; or return 1; end # a 0700 modprobe.d: as root; NUL: a name may hold LF
    test (count $_l) -gt 0; and path sort -- $_l
    return 0 # pre-7.99 leftovers: this profile neither writes nor removes them
end
function _ry_orphan_masked_units --description "Masked units absent from MASK (shared: --check + static verify; rc 1: none listed)"
    command -q systemctl; or return 0
    set -l _raw (command systemctl list-unit-files --state=masked,masked-runtime --no-legend --plain 2>/dev/null)
    test "$status" -ne 0; and return 1 # none masked, no manager, or an old systemctl: all rc 1
    for _line in $_raw
        set -l _u (string match -rg -- '^(\S+)' (string trim -- "$_line")) # column padding is spaces today, tabs would still parse
        test -z "$_u"; and continue
        contains -- "$_u" $MASK; and continue
        set -l _admin false
        for _d in /etc/systemd/system /run/systemd/system
            if test -L "$_d/$_u"; and test (command readlink -- "$_d/$_u" | string collect --allow-empty) = /dev/null
                set _admin true; break
            end
        end
        test "$_admin" = false; and continue # systemctl mask writes only to /etc or /run
        set -l _alias ""
        for _d in /usr/lib/systemd/system /lib/systemd/system
            test -L "$_d/$_u"; or continue
            set _alias (string replace -r '.*/' '' -- (command readlink -- "$_d/$_u")); break
        end
        test -n "$_alias"; and contains -- "$_alias" $MASK; and continue # Alias= of a masked unit
        printf '%s\n' "$_u"
    end
    return 0
end

# ── --check MODE: ORPHAN RECORD + UNITS PHASE + ORCHESTRATOR (_ry_do_check) ──
function _check_record_orphans --description "_ry_do_check sub: Record masked-unit leftovers a re-run cannot clear; never sets drift"
    set -l _orphan (_ry_orphan_masked_units); test (count $_orphan) -gt 0; and _log "MASK_ORPHAN: count="(count $_orphan)" units="(string join ',' -- $_orphan); return 0
end
function _check_phase_units --description "Check-mode phase: EXPECTED_SERVICES + MASK + conf.d-driven units"
    set -l _implicit_svcs (_implicit_confd_units); _svc_chk_expected; or return $status
    for unit in $MASK
        set -l _v (_unit_state_padded $unit)
        if test "$_v[1]" = ERR_NO_DATA; _log "CHECK_PREFLIGHT: cannot determine state for $unit (systemctl error)"; return $EXIT_PREFLIGHT; end
        test "$_v[1]" = not-found; and begin; contains -- "$_v[2]" active activating reloading refreshing; and _check_drift CHECK_UNIT_DRIFT "unit=$unit load=not-found active=$_v[2] expected=inactive"; continue; end # ry-install masks and stops one still running
        test "$_v[3]" = masked; or _check_drift CHECK_UNIT_DRIFT "unit=$unit ufs=$_v[3] expected=masked"
        contains -- "$_v[2]" active activating reloading refreshing; and _check_drift CHECK_UNIT_DRIFT "unit=$unit active=$_v[2] expected=inactive" # ry-install's next mask --now stops it
        test "$_v[2]" = failed; and _log "CHECK_UNIT_FAILED: unit=$unit (--verify WARNs; masked and not running, and a re-run does not reset it)"
    end
    for unit in $_implicit_svcs
        set -l _v (_unit_state_padded $unit)
        if test "$_v[1]" = ERR_NO_DATA; _log "CHECK_PREFLIGHT: cannot determine state for $unit (systemctl error)"; return $EXIT_PREFLIGHT; end
        test "$_v[1]" = not-found; and continue
        contains -- "$_v[2]" active reloading refreshing; or _check_drift CHECK_UNIT_DRIFT "unit=$unit active=$_v[2] expected=active"
        test "$_v[3]" = enabled; or test "$_v[3]" = static; or _log "CONFD_UNIT_NOT_ENABLED: unit=$unit ufs=$_v[3]" # ry-install restarts it, never enables it: not drift
        contains -- "$_v[1]" bad-setting error; and _log "CHECK_UNIT_LOAD_ERROR: unit=$unit load=$_v[1] (--verify FAILs; a re-run does not mend a unit file)"
    end
    return 0
end
function _ry_do_check --description "Silent drift probe: managed files, cmdline, units" # ERR_NO_DATA → preflight unless drift confirmed
    _log_section "CHECK START"
    set -l _stale (_ry_stale_ry_dropins); or _log "MODPROBE_STALE_UNREAD: /etc/modprobe.d could not be listed" # sudo -n only when modprobe.d is unlistable: runs before the gate
    test (count $_stale) -gt 0; and _log "MODPROBE_STALE_DROPIN: count="(count $_stale)" files="(string join ',' -- $_stale | string collect)
    if not command -q sudo; _log "CHECK_PREFLIGHT: sudo not available"; _log_section "CHECK END"; return $EXIT_PREFLIGHT; end
    if not sudo -n true 2>/dev/null; _log "CHECK_PREFLIGHT: sudo not cached"; _log_section "CHECK END"; return $EXIT_PREFLIGHT; end
    if not command -q systemctl; _log "CHECK_PREFLIGHT: systemctl not available"; _log_section "CHECK END"; return $EXIT_PREFLIGHT; end
    _check_record_orphans # observations only, before any phase can bail
    set -g _RY_CHECK_DRIFT 0; set -l _rc 0
    for _phase in _check_phase_files _check_phase_cmdline _check_phase_units # non-zero phase rc = cannot probe
        $_phase; set _rc $status
        if test "$_rc" -ne 0
            set -l _drift_seen $_RY_CHECK_DRIFT; set --erase _RY_CHECK_DRIFT
            if test "$_drift_seen" -ne 0; _log "CHECK_DRIFT_CONFIRMED_BEFORE_PREFLIGHT: returning EXIT_DRIFT despite later probe failure (probe_rc=$_rc)"; _log_section "CHECK END"; return $EXIT_DRIFT; end
            _log_section "CHECK END"; return $_rc
        end
    end
    set -l _drift $_RY_CHECK_DRIFT; set --erase _RY_CHECK_DRIFT
    if test "$_drift" -ne 0; _log_section "CHECK END"; return $EXIT_DRIFT; end
    _log_section "CHECK END"; return $EXIT_OK
end

# ── VERIFY-RUNTIME: KERNEL CMDLINE + PARAM ACCEPTANCE + GPU + CPU ──
function _vrk_cmdline --description "_verify_runtime_kparams sub: /proc/cmdline token check"
    _echo "KERNEL CMDLINE"
    set -l cmdline (command cat -- /proc/cmdline 2>/dev/null); or begin; _warn "  /proc/cmdline: unreadable — live kernel tokens unverified"; return 0; end # --check exits 3 on it, 10 if drift was already found
    for param in $KERNEL_PARAMS rw
        set -l _x (_kp_last "$cmdline" "$param")
        switch $status
            case 0
                _ok "  $param: active"
            case 1
                _fail "  $param: NOT in cmdline"
            case '*'
                _fail "  $param: another value follows in cmdline ($_x)"
        end
    end
    set -l _extra; for _w in (string split -n ' ' -- (string replace -r -- '(?:^|\s)--(?:\s.*)?$' '' "$cmdline")); contains -- "$_w" $KERNEL_PARAMS rw $_extra; or string match -qr -- '^(root|rootfstype|rootflags|initrd|BOOT_IMAGE)=' "$_w"; or set -a _extra "$_w"; end # those five come with the boot entry
    if set -q _extra[1]; _warn "  Options outside the profile: $_extra — find what adds them (a drop-in, another boot entry, or the boot menu)"; else; _ok "  Options outside the profile: none"; end
    test -n "$_ROOT_UUID"; or return 0 # the startup row says why the mounted root is unknown
    set -l _rt (string match -ar -- '(?<!\S)root=\S*' "$cmdline")[-1] # systemd in the initramfs reads the whole line, and the last one counts
    if test "$_rt" = "root=UUID=$_ROOT_UUID"; _ok "  $_rt: active"; else; _warn "  Live root=: "(string replace -r -- '^$' absent "$_rt")" (expected: root=UUID=$_ROOT_UUID, the mounted root) — not as this profile writes a boot entry; bootctl list marks the one in use as selected"; end
end
function _vrk_klog --description "_vrk_param_rejects, _vrk_gpu_rings, _vrk_reset_reason, and _vrkm_iommu sub: Cache this boot's kernel messages in _RY_KLOG; _RY_KLOG_STATE: ok, partial (no boot-time lines), or none, and _RY_KLOG_WHY says why"
    set -q -g _RY_KLOG_STATE; and return 0
    set -g _RY_KLOG; set -g _RY_KLOG_WHY ""; set -l _krn; set -l _jn "journalctl empty"; set -l _dmn ""
    set -l _bootre '^\[ *[0-9]+\.[0-9]+\] (?:\[ *[TC][0-9]+\] )?(?:kernel: )?Kernel command line: ' # the kernel's own record starts with it; any user can log text holding it, as a file name a segfault quotes
    if command -q journalctl
        set _krn (command env SYSTEMD_COLORS=0 journalctl -q -k -b 0 --no-pager --no-hostname -o short-monotonic 2>/dev/null); set -l _jrc $status # -q: no '-- No entries --' line to read as kernel text; short-monotonic indents a record's own newlines, as dmesg does; an exported SYSTEMD_COLORS=1 colors a pipe too
        test "$_jrc" -eq 0; or begin; set _krn; set _jn "journal read failed (rc=$_jrc)"; _log "KERNEL_LOG_JOURNAL_FAIL: journalctl rc=$_jrc — its output is dropped, dmesg asked instead"; end # a damaged journal ends the output early: what came before is no whole log
    end
    if not string match -qr -- "$_bootre" $_krn; and command -q dmesg # empty or rotated past boot: the ring buffer may hold it
        set -l _dm (_as true dmesg 2>/dev/null); set -l _dmrc $status; test "$_dmrc" -eq 0; or begin; set _dm; sudo -n true 2>/dev/null; and set _dmn "; dmesg failed (rc=$_dmrc)"; or set _dmn "; dmesg unread: sudo cache lapsed"; end; test -z "$_krn"; or string match -qr -- "$_bootre" $_dm; and set _krn $_dm # a lapse is not an empty buffer
    end
    if test -z "$_krn"
        set -g _RY_KLOG_WHY "$_jn$_dmn"; test "$_jn$_dmn" = "journalctl empty"; and set -g _RY_KLOG_WHY "journalctl and dmesg both empty"; set -g _RY_KLOG_STATE none; return 0
    end
    set -g _RY_KLOG (printf '%s\n' $_krn | command awk '/^\[ *[0-9]+\.[0-9]+\] / { if (r != "") print r; r = $0; next } { r = "" } END { if (r != "") print r }' | string match -rg -- '^\[ *[0-9]+\.[0-9]+\] (?:\[ *[TC][0-9]+\] )?(?:kernel: )?(.*)$') # one-line records only, without their stamp: the messages read here hold no newline, and a record's first line can end where any user chooses, as in an exec warning or a segfault quoting a file name that holds one
    string match -qr -- "$_bootre" $_krn; or set -g _RY_KLOG_WHY "rotated out$_dmn"; set -g _RY_KLOG_STATE ok; test -z "$_RY_KLOG_WHY"; or set -g _RY_KLOG_STATE partial
end
function _vrk_param_rejects --description "_verify_runtime_kparams sub: Kernel parser rejections naming a managed token"
    _echo "── Kernel parameter acceptance ──"; _vrk_klog
    if test "$_RY_KLOG_STATE" = none; _warn "  Kernel ring buffer unreadable ($_RY_KLOG_WHY) — token acceptance unverified"; _log "KPARAM_REJECT_SCAN_SKIP: ring buffer unreadable ($_RY_KLOG_WHY)"; return 0; end
    set -l _boot_seen true; if test "$_RY_KLOG_STATE" = partial; set _boot_seen false; _warn "  Kernel log lacks the boot-time lines ($_RY_KLOG_WHY) — a rejection at boot is unverified"; _log "KPARAM_REJECT_SCAN_PARTIAL: no 'Kernel command line:' line ($_RY_KLOG_WHY)"; end
    set -l _susp (printf '%s\n' $_RY_KLOG | command grep -iE -- 'unknown (option|parameter|kernel command line)|malformed early option|invalid (option|parameter)|(invalid|too large) for parameter' 2>/dev/null | string match -rv -- '^[^ :]+: Unknown parameter \'') # fs_context's '<fstype>: Unknown parameter' names a mount option, which any user can log
    if test -z "$_susp"; test "$_boot_seen" = true; and _ok "  No kernel parser rejections this boot ("(count $KERNEL_PARAMS)" tokens)"; return 0; end
    set -l _hit; set -l _maybe; set -l _raw; set -l _rawl 0 # _rawl: lines listing only a raw-read token
    for _line in $_susp
        _log "KPARAM_REJECT_LINE: $_line"
        for _p in $KERNEL_PARAMS
            set -l _parts (string split -m1 '=' -- "$_p"); set -l _key $_parts[1]; set -l _val ""; test (count $_parts) -gt 1; and set _val $_parts[2]
            set -l _kre (string escape --style=regex -- "$_key") # dots and dashes count as token chars
            set -l _vre (string escape --style=regex -- "$_val" | string replace -r -- ',(.*)' '(,$1)?'); set -l _tre "$_kre"; test (count $_parts) -gt 1; and set _tre "$_kre=$_vre"; test "$_key" = split_lock_detect; and set _tre "$_kre(=[^ ]*)?" # the kernel quotes the value it refused, an array's up to the first comma: another value of the key is no rejection of this token; split_lock_detect is listed whatever its value
            set -l _fre '^(Malformed early option \''$_kre'\'|[^:]+: (Unknown parameter |`'"$_vre"'\' (invalid|too large) for parameter )`'$_kre'\'|Unknown kernel command line parameters "(.* )?'"$_tre"'( .*)?", will be passed to user space\.)$' # init/main.c and kernel/params.c formats, whole message
            set -l _mre; set -l _kp (string split -m1 . -- "$_key") # a loaded module prints mod: ... 'param'
            if test (count $_kp) -eq 2
                set -l _m (string escape --style=regex -- $_kp[1]); set -l _q (string escape --style=regex -- $_kp[2])
                set _mre '(^|[^A-Za-z0-9_.-])'$_m': .*[`\'"]'$_q'[`\'"]'; set _fre $_fre'|^'$_m': (unknown parameter \''$_q'\' ignored|(Unknown parameter |`'"$_vre"'\' (invalid|too large) for parameter )`'$_q'\')$' # kernel/module/main.c too
            end
            if string match -qr -- "$_fre" "$_line" # a FAIL needs the kernel's own format: any user can log text that names a token
                if test "$_key" = split_lock_detect; and string match -q -- '*passed to user space*' "$_line" # sld_setup() reads it raw; older kernels still list it
                    contains -- "$_p" $_raw; or set -a _raw "$_p"
                    set -l _rest (string match -rg -- '"([^"]*)"' "$_line" | string replace -ra -- '(^|\s)'$_kre'(=\S*)?' '' | string trim --) # the kernel lists every unknown token on this one line
                    test -n "$_rest"; or set _rawl (math $_rawl + 1) # another token on it keeps the line an unrelated complaint
                else
                    contains -- "$_p" $_hit; or set -a _hit "$_p"
                end
            else if string match -qr -- '(^|[^A-Za-z0-9_.-])'$_kre'([^A-Za-z0-9_.-]|$)' "$_line"; or begin; test -n "$_mre"; and string match -qr -- "$_mre" "$_line"; end; or begin; test -n "$_val"; and begin; string match -q -- "*'$_val'*" "$_line"; or string match -q -- "*\"$_val\"*" "$_line"; end; end
                contains -- "$_p" $_maybe; or set -a _maybe "$_p" # outside those formats, or another value in them: names the token or quotes its value
            end
        end
    end
    set -l _mv; for _x in $_maybe; contains -- "$_x" $_hit $_raw; or set -a _mv "$_x"; end; set _maybe $_mv # FAILed or read raw: no confirm WARN
    if test (count $_hit) -gt 0
        _fail "  Kernel REJECTED managed token(s): $_hit — without effect, or their module does not load; drop or correct them"; _log "KPARAM_REJECTED: tokens="(string join ',' -- $_hit)
    end
    if test (count $_maybe) -gt 0
        _warn "  Parser complaint names or quotes the value of: $_maybe — read the log lines and confirm"
        _log "KPARAM_REJECT_VALUE_MATCH: tokens="(string join ',' -- $_maybe)
    end
    test (count $_raw) -gt 0; and begin; _info "  Read raw at boot, listed as unknown by older kernels: $_raw"; _log "KPARAM_RAW_READ: tokens="(string join ',' -- $_raw); end
    set -l _un (math (count $_susp) - $_rawl); test (count $_hit) -eq 0; and test (count $_maybe) -eq 0; or return 0 # _un: lines naming no managed token, or another token beside a raw-read one
    if test "$_un" -gt 0
        _info "  $_un parser complaint(s) in the ring buffer, none rejecting a managed token"; _log "KPARAM_REJECT_UNRELATED: count=$_un"
    else if test "$_boot_seen" = true
        _ok "  No kernel parser rejections this boot ("(count $KERNEL_PARAMS)" tokens)"
    end
end
function _vrk_gpu_state --description "_verify_runtime_kparams sub: GPU performance level"
    _echo "HARDWARE STATE"; _echo "── GPU performance level ──"; set -l gpu_ok false; set -l found_gpu false; set -l gpu_bad false
    for f in /sys/class/drm/card*/device/power_dpm_force_performance_level
        if test -f "$f"
            set found_gpu true
            set -l level (command cat -- "$f" 2>/dev/null); or begin; _warn "  $f: unreadable"; continue; end
            if test "$level" = "$GPU_DPM_LEVEL"
                _ok "  $f: $level"; set gpu_ok true
            else
                _fail "  $f: $level (expected: $GPU_DPM_LEVEL)"; set gpu_bad true
            end
        end
    end
    if test "$found_gpu" = false
        _warn "  No GPU DPM sysfs entries found"
    else if test "$gpu_ok" = false; and test "$gpu_bad" = true # read and wrong: an unreadable level warned already
        _info "  ↳ GPU not at '$GPU_DPM_LEVEL' — reboot if the udev rule is newer than this boot, for it runs when the card is added; otherwise check dmesg for amdgpu errors"
    end
end
function _vrk_cpu_state --description "_verify_runtime_kparams sub: CPU governor/EPP + amd_pstate + boost"
    _echo "── CPU performance ──"; set -l _cpu_dirs
    for cpu_dir in /sys/devices/system/cpu/cpu*/cpufreq; test -d "$cpu_dir"; and set -a _cpu_dirs "$cpu_dir"; end
    if test (count $_cpu_dirs) -eq 0
        _warn "  No CPU frequency scaling found"
    else
        for _attr in scaling_driver:$EXPECTED_SCALING_DRIVER scaling_governor:$CPUPOWER_GOVERNOR energy_performance_preference:$EPP_PREFERENCE # one row each, every policy
            set -l _a (string split -m1 ':' -- "$_attr"); set -l _bad; set -l _unread; set -l _miss; set -l _n 0 # _n = policies read
            for _d in $_cpu_dirs
                test -r "$_d/$_a[1]"; or begin; set -a _miss (string replace -r '.*/cpu(\d+)/.*' 'cpu$1' -- "$_d"); continue; end
                set -l _v (command cat -- "$_d/$_a[1]" 2>/dev/null | string trim --)
                if test "$pipestatus[1]" -ne 0; set -a _unread (string replace -r '.*/cpu(\d+)/.*' 'cpu$1' -- "$_d"); continue; end # offline CPU: EBUSY
                test "$_attr:$_v" = energy_performance_preference:performance:0; and set _v performance # written as the number 0, which is this CPU's performance level, 7.4 shows it as written
                set _n (math $_n + 1); test "$_v" = "$_a[2]"; or set -a _bad (string replace -r '.*/cpu(\d+)/.*' 'cpu$1' -- "$_d")":$_v"
            end
            if test "$_attr" = energy_performance_preference:default; and test (count $_bad) -eq "$_n" # the driver shows the level it set for default, never default; a value with no level name reads as a number from 7.4 on, as an error before
                set -l _u (string match -rg -- '^cpu\d+:(\w+)(?: cpu\d+:\1)*$' "$_bad"); and set _bad; or set _u "default, one value on every policy"; set _a[2] "$_u"
            end
            set -q _unread[1]; and _warn "  $_a[1]: unreadable on $_unread"
            test "$_n" -gt 0; and set -q _miss[1]; and _warn "  $_a[1]: not exposed by "(count $_miss)" of "(count $_cpu_dirs)" policies: $_miss"
            if test "$_n" -eq 0
                set -q _unread[1]; or _info "  $_a[1]: not exposed by any of "(count $_cpu_dirs)" policies" # e.g. EPP under acpi-cpufreq: nothing to compare
            else if test (count $_bad) -eq 0
                _ok "  $_a[1]: $_a[2], uniform across $_n of "(count $_cpu_dirs)" policies"
            else
                _fail "  $_a[1]: "(count $_bad)" of "(count $_cpu_dirs)" policies diverge: $_bad (expected: $_a[2])"
            end
        end
    end
    _echo "── amd_pstate / CPU boost ──"; set -l _aps (_vrkm_kp_value amd_pstate); test -n "$_aps"; and _chk_sysfs_eq /sys/devices/system/cpu/amd_pstate/status "$_aps" "amd_pstate status"
    _chk_sysfs_eq /sys/devices/system/cpu/amd_pstate/prefcore enabled "amd_pstate prefcore"
    _chk_sysfs_eq /sys/devices/system/cpu/amd_pstate/dynamic_epp disabled "amd_pstate dynamic_epp" # 7.1, 7.2, and 6.18 LTS from 6.18.52 only; 7.3 folds it into per-CPU EPP dynamic
    set -l _off (command grep -lsx -- 0 $_cpu_dirs/boost </dev/null | string replace -r '.*/cpu(\d+)/.*' 'cpu$1:0') # amd-pstate sets the common switch to 1 whatever the firmware allows; a policy's own file says 0 where its boost is off
    if set -q _off[1]; _fail "  CPU boost: "(count $_off)" of "(count $_cpu_dirs)" policies diverge: $_off (expected: 1)"; else; _chk_sysfs_eq /sys/devices/system/cpu/cpufreq/boost 1 "CPU boost"; end
end

# ── VERIFY-RUNTIME: PERFORMANCE READBACKS (GPU, CPU, VULNERABILITIES, LAST RESET) ──
function _vrk_gpu_rings --description "_verify_runtime_kparams sub: The amdgpu gfx rings of this boot, the live MES and KIQ firmware, and the GPU's power cap where the driver shows one"
    _echo "── GPU rings and firmware ──"; _vrk_klog
    set -l _rg (string match -rg -- '^amdgpu [[:xdigit:]:.]+: (?:amdgpu: )?ring (gfx_\d+\.\d+\.\d+) uses VM inv eng \d+ on hub \d+$' $_RY_KLOG | path sort -u) # one line per ring at each driver load
    if not set -q _rg[1]
        set -l _w "no ring line in the kernel log"; test -n "$_RY_KLOG_WHY"; and set _w "$_w ($_RY_KLOG_WHY)"; _info "  amdgpu gfx rings: $_w — unverified"
    else if test (count $_rg) -eq 1
        _ok "  amdgpu gfx rings: 1 ($_rg)"
    else
        _warn "  amdgpu gfx rings: "(count $_rg)" ($_rg, expected: 1) — a second gfx pipe is linked to hangs of this GPU; boot a kernel that sets up one"
    end
    set -l _fw; for _f in /sys/class/drm/card*/device/fw_version/{mes_fw_version,mes_kiq_fw_version}
        set -l _v (command cat -- $_f 2>/dev/null | string match -r -- '^0x[[:xdigit:]]+$'); and set -a _fw (string match -q '*kiq*' -- $_f; and echo KIQ; or echo MES)" "(string replace -r -- '^0x0+(?=.)' 0x $_v)
    end
    if set -q _fw[1]; _info "  GPU scheduler firmware: "(string join ', ' -- $_fw); else; _log "GPU_FW_ABSENT: no readable mes_fw_version or mes_kiq_fw_version under /sys/class/drm/card*/device/fw_version"; end
    set -l _cp; for _f in /sys/class/drm/card*/device/hwmon/hwmon*/power1_cap; set -l _v (command cat -- $_f 2>/dev/null | string match -r -- '^\d+$'); and set -a _cp (math -s1 "$_v / 1000000"); end
    if set -q _cp[1]; _info "  GPU power cap (PPT): $_cp W"; else; _log "GPU_POWER_CAP_ABSENT: amdgpu shows no power1_cap, as on this APU — the BIOS power limits have no readback here"; end
    for _d in /sys/class/drm/card*/device # PERF-16 (V3), the memory row
        set -l _m (command cat -- $_d/mem_info_{vram_used,vram_total,gtt_used,gtt_total} 2>/dev/null | string match -r -- '^\d+$'); set -q _m[4]; or continue
        set _m (for _b in $_m; math -s1 "$_b / 1073741824"; end); _info "  GPU memory: VRAM $_m[1] of $_m[2] GiB, GTT $_m[3] of $_m[4] GiB"
    end
    _vrk_gpu_errors
end
function _vrk_gpu_errors --description "_vrk_gpu_rings sub: GPU timeouts, resets, page faults, and MES failures the kernel logged this boot"
    set -l _e (string match -r -- '^amdgpu \S+ .*(?:ring \S+ timeout|GPU reset begin|page fault \(src_id:|MES failed to respond|device wedged).*' $_RY_KLOG) # the driver's own prefix: any user can log text that quotes one
    if set -q _e[1]; _warn "  GPU errors: "(count $_e)" kernel log line(s), the first: $_e[1]"; _info "  ↳ Read them before timing a game: journalctl -k -b -g amdgpu"
    else if test "$_RY_KLOG_STATE" = ok; _ok "  GPU errors: none logged this boot"
    else; _info "  GPU errors: none found, but the kernel log is incomplete ($_RY_KLOG_WHY) — unverified"; end
end
function _vrk_cpu_limits --description "_verify_runtime_kparams sub: A cpufreq policy for every online CPU, each ceiling at its hardware maximum, and the clocksource"
    _echo "── CPU coverage, ceiling, and clocksource ──"; set -l _all /sys/devices/system/cpu/cpu*/cpufreq; set -l _on; set -l _no; set -l _un; set -l _low; set -l _mx
    for _r in (command cat -- /sys/devices/system/cpu/online 2>/dev/null | string split ',' | string match -r -- '^\d+(?:-\d+)?$'); set -l _e (string split '-' -- $_r); set -a _on (command seq $_e[1] $_e[-1]); end
    if set -q _all[1]; and not set -q _on[1]
        _warn "  CPU policies: /sys/devices/system/cpu/online unreadable — coverage and ceiling unverified"
    else if set -q _all[1] # with no policy at all, _vrk_cpu_state has warned
        for _c in $_on
            set -l _d /sys/devices/system/cpu/cpu$_c/cpufreq; test -d $_d; or begin; set -a _no cpu$_c; continue; end
            set -l _v (command cat -- $_d/scaling_max_freq $_d/cpuinfo_max_freq 2>/dev/null | string match -r -- '^\d+$'); test (count $_v) -eq 2; or begin; set -a _un cpu$_c; continue; end
            set -l _m (math -s0 "$_v[2] / 1000"); contains -- $_m $_mx; or set -a _mx $_m; test $_v[1] -ge $_v[2]; or set -a _low cpu$_c:(math -s0 "$_v[1] / 1000")/$_m
        end
        if set -q _no[1]; _warn "  CPU policies: none on "(count $_no)" of "(count $_on)" online CPUs: $_no — no governor, EPP, or boost is set there"; else; _ok "  CPU policies: one on each of "(count $_on)" online CPUs"; end
        set -q _un[1]; and _warn "  scaling_max_freq: unreadable on $_un"
        if set -q _low[1]
            set -l _u (string replace -r -- '^[^:]+:' '' $_low | path sort -u); set -l _w "$_low"; set -q _u[2]; or set _w "each at $_u"
            _warn "  scaling_max_freq: "(count $_low)" of "(count $_on)" online CPUs below the hardware maximum: $_w MHz — not set by this profile: a tool, a thermal limit, or the firmware lowered it, and a reboot clears what a tool wrote"
        else if set -q _mx[1]
            set -l _w; set -q _mx[2]; or set _w ", $_mx MHz"; _ok "  scaling_max_freq: hardware maximum on "(math (count $_on) - (count $_no) - (count $_un))" of "(count $_on)" online CPUs$_w"
        end
    end
    _vrk_platform_profile
    set -l _cs (_chk_sysfs_read /sys/devices/system/clocksource/clocksource0/current_clocksource Clocksource); or return 0 # no value: logged or warned there
    if test "$_cs" = tsc; _ok "  Clocksource: tsc"; else; _warn "  Clocksource: $_cs (expected: tsc) — every clock read takes longer; for the cause: journalctl -k -b -g 'tsc|clocksource'"; end
end
function _vrk_platform_profile --description "_vrk_cpu_limits sub: The platform profile, by which a driver such as amd-pmf sets power limits"
    set -l _pp; for _p in /sys/class/platform-profile/*; set -l _v (command cat -- $_p/{name,profile} 2>/dev/null); set -q _v[2]; and set -a _pp "$_v[1] $_v[2]"; end
    set -q _pp[1]; or set _pp "none registered"
    if string match -qr -- ' (?:low-power|quiet|cool)$' $_pp; _warn "  Platform profile: "(string join ', ' -- $_pp)" — it can lower the power limits"; else; _info "  Platform profile: "(string join ', ' -- $_pp); end
end
function _vrk_cpu_vulns --description "_verify_runtime_kparams sub: CPU vulnerability files that read Vulnerable, as tsa does without its microcode"
    set -l _fs /sys/devices/system/cpu/vulnerabilities/*; set -l _vl; set -l _un
    if not set -q _fs[1]; _log "CPU_VULN_ABSENT: no /sys/devices/system/cpu/vulnerabilities files"; return 0; end
    _echo "── CPU vulnerabilities ──"
    for _f in $_fs
        set -l _v (command cat -- "$_f" 2>/dev/null); or begin; set -a _un (path basename -- "$_f"); continue; end
        string match -qr -- '^(KVM: )?(Processor v|V)ulnerable' "$_v"; and set -a _vl (path basename -- "$_f")" ($_v)" # a mitigation with a weak spot, as SMT vulnerable, still starts with Mitigation
    end
    set -q _un[1]; and _warn "  CPU vulnerabilities: unreadable: $_un"
    if set -q _vl[1]
        _warn "  CPU vulnerabilities: "(string join ', ' -- $_vl)" — keep the mitigations on; the missing part comes with a BIOS or microcode update"
    else
        _ok "  CPU vulnerabilities: none of "(math (count $_fs) - (count $_un))" reads Vulnerable"
    end
end
function _vrk_reset_reason --description "_verify_runtime_kparams sub: How the previous boot ended, as the platform recorded it (kernel 6.16 or later)"
    _vrk_klog; set -l _rr (string match -rg -- '^x86/amd: Previous system reset reason (\[0x[[:xdigit:]]+\]: .+)$' $_RY_KLOG | string replace -r -- '^\[(\S+)\]: (.*)$' '$2 ($1)' | path sort -u) # one line per reason bit
    if not set -q _rr[1]; _log "RESET_REASON_ABSENT: kernel log $_RY_KLOG_STATE, no reset reason in it"; return 0; end
    _echo "── Previous reset ──"; set -l _ab (string match -rv -- '^(software wrote 0x|software issued PCI reset|ACPI power state transition|keyboard reset pin)' $_rr) # these follow a reboot or power-off the system asked for
    if set -q _ab[1]; _warn "  Previous reset: "(string join '; ' -- $_rr)" — no reboot or power-off the system asked for; for the end of that boot: journalctl -b -1 -e"; else; _info "  Previous reset: "(string join '; ' -- $_rr); end
end

# ── VERIFY-RUNTIME: MODULE STATE (_vrk_module_state + ITS _vrkm_* SUBS) ──
function _vrkm_kp_value --argument-names key --description "_vrkm_module_params, _vrkm_amdgpu, and _vrk_cpu_state sub: Value of the last KERNEL_PARAMS token named key, the one the kernel uses"
    set -l _kre (string escape --style=regex -- "$key"); set -l _v (string match -rg -- "^$_kre=(.*)\$" $KERNEL_PARAMS); test -n "$_v"; and printf '%s\n' "$_v[-1]"
end
function _vrkm_param_assert --argument-names mp path want kind --description "_vrkm_module_params and _vrkm_amdgpu sub: Assert one module_param by kind — bracketed list, bool Y/N, or exact"
    set -l _bool_params zswap.enabled btusb.enable_autosuspend mt7925e.disable_aspm # bool module_params read Y/N; integers compare exactly
    test "$kind" = bool; and set -a _bool_params "$mp"
    set -l _bracket_params pcie_aspm.policy # list readers mark the active entry in brackets
    if contains -- "$mp" $_bracket_params
        _chk_sysfs_match "$path" '\['(string escape --style=regex -- "$want")'\]' "$mp" "[$want] selected"
    else if test "$mp" = processor.max_cstate; and test "$want" = 0
        _chk_sysfs_match "$path" '^[01]$' "$mp" 1 # the kernel's C-state setup raises 0 to 1
    else if not contains -- "$mp" $_bool_params
        _chk_sysfs_eq "$path" "$want" "$mp"
    else if string match -qr -- '^([0nNfFdD]|[oO][fF])' "$want" # kstrtobool: first character decides, e and d from 6.16 on
        _chk_sysfs_match "$path" '^[N0]$' "$mp" N
    else if string match -qr -- '^([1yYtTeE]|[oO][nN])' "$want"
        _chk_sysfs_match "$path" '^[Y1]$' "$mp" Y
    else
        _chk_sysfs_eq "$path" "$want" "$mp"
    end
end
function _vrkm_module_params --description "_vrk_module_state sub: Tokens vs /sys/module + kernel.watchdog; expectations from KERNEL_PARAMS"
    for _mp in btusb.enable_autosuspend ipv6.disable mt7925e.disable_aspm nvme_core.default_ps_max_latency_us pcie_aspm.policy processor.max_cstate usbcore.autosuspend zswap.enabled # sysfs-readable module_params among the managed tokens
        set -l _want (_vrkm_kp_value "$_mp"); test -n "$_want"; or continue # token absent: nothing to assert
        set -l _path /sys/module/(string replace -a -- '-' '_' (string replace -r '\.[^.]*$' '' -- "$_mp"))/parameters/(string replace -r '^[^.]*\.' '' -- "$_mp")
        _vrkm_param_assert "$_mp" "$_path" "$_want"
    end
    if contains -- nowatchdog $KERNEL_PARAMS; _chk_sysfs_eq /proc/sys/kernel/watchdog 0 "nowatchdog (kernel.watchdog)"; end # bare token: read back through kernel.watchdog
    string match -q -- 'processor.max_cstate=*' $KERNEL_PARAMS; and _vrkm_idle_driver
    contains -- pcie_aspm.policy=performance $KERNEL_PARAMS; and _vrkm_aspm_links
end
function _vrkm_idle_driver --description "_vrkm_module_params sub: The cpuidle driver is acpi_idle, the only one processor.max_cstate limits"
    set -l _v (_chk_sysfs_read /sys/devices/system/cpu/cpuidle/current_driver "cpuidle driver"); or return 0 # no value: logged or warned there
    if test "$_v" = acpi_idle; _ok "  cpuidle driver: acpi_idle"; else; _warn "  cpuidle driver: $_v — processor.max_cstate limits acpi_idle only, so the cap has no effect"; end
end
function _vrkm_aspm_links --description "_vrkm_module_params sub: No PCIe link keeps ASPM or clock power management on"
    set -l _f /sys/bus/pci/devices/*/link/*; if not set -q _f[1]; _info "  PCIe link states: none exposed (the firmware kept ASPM control)"; return 0; end
    set -l _on (command grep -lsx -- 1 $_f </dev/null | string replace -r '.*/devices/([^/]+)/link/(.*)' '$1:$2')
    if set -q _on[1]; _warn "  PCIe link states: on despite pcie_aspm.policy=performance: $_on"; else; _ok "  PCIe link states: all off on "(count (path dirname -- $_f | path sort -u))" links"; end
end
function _vrkm_amdgpu --description "_vrk_module_state sub: Check amdgpu parameters (hex- and bool-aware compare; expected from KERNEL_PARAMS)"
    test -d /sys/module/amdgpu/parameters; or return 0
    set -l _pairs
    for _kp in $KERNEL_PARAMS
        string match -q 'amdgpu.*=*' -- "$_kp"; and set -a _pairs (string replace -r '^amdgpu\.([^=]+)=' '$1:' -- "$_kp")
    end
    test (count $_pairs) -eq 0; and return 0 # no amdgpu.* module params in KERNEL_PARAMS
    for pair in $_pairs
        set -l _p (string split -m1 ':' -- "$pair"); set -l pname $_p[1]; set -l expected (_vrkm_kp_value amdgpu.$pname); set -l ppath /sys/module/amdgpu/parameters/$pname
        set -l sysfs_val (_chk_sysfs_read "$ppath" amdgpu.$pname); or continue # no value: logged or warned there
        if contains -- "$sysfs_val" Y N; _vrkm_param_assert amdgpu.$pname "$ppath" "$expected" bool; continue; end # only a bool reads Y or N
        set -l sysfs_val_dec (_int_dec "$sysfs_val"); set -l expected_dec (_int_dec "$expected") # amdgpu emits hex or decimal
        if test "$sysfs_val_dec" = "$expected_dec"
            _ok "  amdgpu.$pname: $sysfs_val"
        else
            _fail "  amdgpu.$pname: $sysfs_val (expected: $expected)"
        end
    end
end
function _vrkm_iommu --description "_vrk_module_state sub: The default domain type the kernel logged vs iommu=pt; iommu.passthrough= sets the same default, and the later of the two wins"
    set -l _w (_vrkm_kp_value iommu); test "$_w" = pt; or return 0 # no other value is asserted
    _vrk_klog; set -l _dt (string match -rg -- '^iommu: Default domain type: (\w+)' $_RY_KLOG)[-1]
    if test -z "$_dt"
        set _w "no default domain type in the kernel log"; test -n "$_RY_KLOG_WHY"; and set _w "$_w ($_RY_KLOG_WHY)"; _info "  iommu=pt: $_w — unverified"
    else if test "$_dt" = Passthrough
        _ok "  iommu=pt: default domain type Passthrough"
    else
        _fail "  iommu=pt: default domain type $_dt (expected: Passthrough; an iommu.passthrough= on the kernel command line overrides it)"
    end
end
function _vrkm_blacklist --description "_vrk_module_state sub: Scan module_blacklist= from KERNEL_PARAMS"
    set -l _bl_mods
    for _kp in $KERNEL_PARAMS
        if string match -q 'module_blacklist=*' -- "$_kp"; set _bl_mods (string split ',' -- (string replace 'module_blacklist=' '' -- "$_kp")); end # the kernel takes the last one
    end
    if test (count $_bl_mods) -eq 0; _info "  No module_blacklist= entry in KERNEL_PARAMS"; return 0; end
    if not command -q lsmod; _warn "  module_blacklist: lsmod absent — cannot verify load state"; return 0; end
    set -l _lm (command env LC_ALL=C lsmod 2>/dev/null); or begin; _warn "  module_blacklist: lsmod failed — cannot verify load state"; return 0; end
    for mod in $_bl_mods
        set -l _mod_lsmod (string replace -a -- '-' '_' "$mod")
        if string match -q -- "$_mod_lsmod *" $_lm
            _fail "  $mod: LOADED (should be blacklisted)"
        else
            _ok "  $mod: not loaded"
        end
    end
end
function _vrkm_blacklist_modprobe --description "_vrk_module_state sub: Check 'blacklist' entries from managed modprobe.d content via lsmod"
    set -l _mods
    for _dst in $SYSTEM_DESTINATIONS
        string match -q '*/modprobe.d/*' -- "$_dst"; or continue
        set -l _content (_ry_get_file_content "$_dst" 2>/dev/null)
        test "$status" -eq 0; or continue # generator failure: surfaced by static checksum verify
        for _bl in (string match -rg -- '^[[:space:]]*blacklist[[:space:]]+(\S+)' $_content)
            contains -- "$_bl" $_mods; or set -a _mods "$_bl"
        end
    end
    test (count $_mods) -eq 0; and return 0 # no managed modprobe.d blacklist entries
    if not command -q lsmod; _warn "  modprobe.d blacklist: lsmod absent — cannot verify load state"; return 0; end
    set -l _lm (command env LC_ALL=C lsmod 2>/dev/null); or begin; _warn "  modprobe.d blacklist: lsmod failed — cannot verify load state"; return 0; end
    for mod in $_mods
        set -l _mod_lsmod (string replace -a -- '-' '_' "$mod")
        if string match -q -- "$_mod_lsmod *" $_lm
            _fail "  $mod: LOADED (modprobe.d blacklist not in effect — reboot pending, or loaded from initramfs)"
        else
            _ok "  $mod: not loaded (modprobe.d)"
        end
    end
end
function _vrk_module_state --description "_verify_runtime_kparams sub: Module parameters + NVMe I/O scheduler + blacklist"
    _echo "MODULE STATE"
    _echo "── Module parameters ──"; _vrkm_module_params; _vrkm_amdgpu; _vrkm_iommu; _echo "── I/O scheduler (NVMe) ──"
    set -l _nvme_bdevs (command find /sys/block -mindepth 1 -maxdepth 1 -name 'nvme*n*' 2>/dev/null | path sort); set -l _frc $pipestatus[1]
    if test "$_frc" -ne 0; _warn "  I/O scheduler: cannot list /sys/block (find rc=$_frc) — NVMe drives unverified"; else if test (count $_nvme_bdevs) -eq 0; _info "  No NVMe block device present"; end
    for _bdev in $_nvme_bdevs
        _chk_sysfs_match "$_bdev/queue/scheduler" '\[none\]' "I/O scheduler "(command basename -- "$_bdev") "[none] selected"
    end
    _echo "── Blacklisted modules ──"; _vrkm_blacklist; _vrkm_blacklist_modprobe
end

# ── VERIFY-RUNTIME: KPARAMS ORCHESTRATOR (_verify_runtime_kparams) ──
function _verify_runtime_kparams --description "Verify /proc/cmdline, kernel parser rejections, hardware state, module params"; _vrk_cmdline; _vrk_param_rejects; _vrk_gpu_state; _vrk_gpu_rings; _vrk_cpu_state; _vrk_cpu_limits; _vrk_cpu_vulns; _vrk_reset_reason; _vrk_module_state; end

# ── VERIFY-RUNTIME: SERVICES (UNITS, RESOLVED, CPUPOWER, NFTABLES) ──
function _vrsv_boot_note --argument-names ufs unit note --description "_vrsv_chk_* sub: Boot note of a unit that is not enabled; a --runtime mask lasts only until the next boot"; test "$ufs" = masked-runtime; and set note "masked until the next boot: sudo systemctl unmask --runtime $unit"; echo "$note"; end
function _vrsv_chk_active_enabled --argument-names label rec_str --description "_vrsv_sys_units, _vrsv_chk_cpupower, and _vrsv_chk_nftables sub: OK active+enabled; FAIL active but not enabled, or not active; WARN absent, unread"
    set -l rec (string split ':' -- "$rec_str")
    if test "$rec[1]" = ERR_NO_DATA; _warn "  $label: systemctl state unavailable (absent or no running manager) — cannot verify"; return 0; end
    if test "$rec[1]" = not-found
        _warn "  $label: not installed"; return 0
    else if contains -- "$rec[2]" active reloading refreshing # systemd: reloading and refreshing are active
        if test "$rec[3]" = enabled
            _ok "  $label: active (enabled)"
        else
            _fail "  $label: active but $rec[3] (expected: enabled — "(_vrsv_boot_note "$rec[3]" $label "will not persist across boots")")"
        end
    else if test "$rec[3]" = enabled
        _fail "  $label: $rec[2] (expected: active)"
    else
        _fail "  $label: $rec[2] and $rec[3] (expected: active and enabled)" # a start alone lasts only until the next boot
    end
end
function _vrsv_nft_assert_ping --argument-names fix --description "_vrsv_chk_nftables sub: Assert live input chain accepts inbound IPv4 ping (warn-only; fix: command that reloads the ruleset)"
    set -l _chain (_as true env LC_ALL=C nft list chain inet filter input 2>/dev/null); or begin; set -l _w "nft list failed"; sudo -n true 2>/dev/null; or set _w "sudo cache lapsed"; _warn "  nftables: $_w — live IPv4 ping rule unverified"; return 0; end
    set _chain (string replace -ra -- '"[^"]*"' '' (string join \n -- $_chain | string collect --allow-empty)) # a comment or log prefix holding accept must not pass; joined: a quoted text may hold a newline
    if string match -qr -- '(^|\s)icmp type (echo-request|\{[^}]*\becho-request\b[^}]*\})\s(.*\s)?accept(\s|$)' $_chain # per line: the icmpv6 rule's echo-request must not pass for IPv4
        _ok "  nftables: live IPv4 ping (echo-request) accept present"
    else
        _warn "  nftables: live input chain has no IPv4 icmp echo-request accept — inbound ping may be blocked until $fix" # may: a rule for all of ICMP, as in the nftables package's own file, lets it in
    end
end
function _vrsv_nft_assert_forward --argument-names fix --description "_vrsv_chk_nftables sub: Assert the live forward chain drops by policy, as the managed ruleset sets it (warn-only; fix: command that reloads the ruleset)"
    set -l _chain (_as true env LC_ALL=C nft list chain inet filter forward 2>/dev/null); or set _chain
    if string match -qr -- '^\s*type filter hook forward\b.*\spolicy drop;' $_chain; _ok "  nftables: live forward policy drop"; return 0; end
    if not sudo -n true 2>/dev/null; _warn "  nftables: sudo cache lapsed — live forward policy unverified"; return 0; end
    _warn "  nftables: no live inet/filter/forward chain with policy drop — this host would pass on packets where IP forwarding is on; $fix"
end
function _vrsv_chk_nftables --argument-names label rec_str --description "_vrsv_sys_units sub: Check nftables.service: oneshot reads inactive after clean load"
    set -l rec (string split ':' -- "$rec_str")
    if test "$rec[1]" = not-found; _fail "  $label: not installed"; _info "  ↳ Install missing: "(_hand_sudo)" pacman -Syu nftables"; return 0; end # drift for --check too: the next boot loads no ruleset
    if test "$rec[1]" = ERR_NO_DATA; _warn "  $label: systemctl state unavailable (absent or no running manager) — cannot verify"; return 0; end
    set -l _nft_probe_ok false; command -q nft; and sudo -n true 2>/dev/null; and set _nft_probe_ok true; set -l _nl 1 # _nl: the live-ruleset probe's rc
    set -l _fix "sudo systemctl restart $label"; test "$rec[3]" = enabled; or set _fix "sudo systemctl enable $label && $_fix" # restart leaves a disabled unit disabled, a --runtime mask hides that state, and enable --now leaves an active unit as it is
    test "$rec[3]" = masked; and set _fix "sudo systemctl unmask $label && $_fix" # systemd refuses to enable or start a masked unit
    test "$rec[3]" = masked-runtime; and set _fix "sudo systemctl unmask --runtime $label && $_fix"
    if contains -- "$rec[2]" active reloading refreshing
        _vrsv_chk_active_enabled $label "$rec_str"
        if test "$_nft_probe_ok" = false # the inactive path reports the same gaps
            command -q nft; and _warn "  $label: active — sudo cache lapsed, live ruleset unverifiable"; or _fail "  $label: active but nft(8) absent — live ruleset unverifiable"
            return 0
        end
        _nft_input_drop_live; set _nl $status # live ruleset asserted on both unit-state paths
        if test "$_nl" -eq 0
            _vrsv_nft_assert_ping "$_fix"; _vrsv_nft_assert_forward "$_fix"
        else if test "$_nl" -eq 2
            _warn "  $label: active — sudo cache lapsed, live ruleset unverifiable"
        else
            _fail "  $label: active but no live inet/filter/input chain with policy drop (flushed, replaced, or dormant — $_fix)"
        end
        return 0
    end
    set -l _st "$rec[2]"; test "$rec[3]" = enabled; or set _st "$_st ($rec[3])"
    if not command -q nft
        _fail "  $label: $_st and nft(8) absent — live ruleset unverifiable"; return 0
    end
    if test "$_nft_probe_ok" = false
        _warn "  $label: $_st — sudo cache lapsed, live ruleset unverifiable"; return 0
    end
    _nft_input_drop_live; set _nl $status
    if test "$_nl" -eq 2; _warn "  $label: $_st — sudo cache lapsed, live ruleset unverifiable"; return 0; end
    if test "$_nl" -ne 0
        test "$rec[2]" = failed; and set _fix "systemctl status $label for the cause, then $_fix" # a start fails again while the cause stands
        _fail "  $label: $_st and no live inet/filter/input chain with policy drop ($_fix)"; return 0
    end
    if test "$rec[2]" != inactive # the live ruleset predates a start that did not finish cleanly
        _warn "  $label: ruleset live, input policy drop, but unit $rec[2] ($rec[3]) — last start did not finish cleanly (systemctl status $label)"
        test "$rec[3]" = enabled; or _fail "  $label: unit $rec[3] (expected: enabled — "(_vrsv_boot_note "$rec[3]" $label "the ruleset will not load at next boot")")"
    else if test "$rec[3]" = enabled
        _ok "  $label: ruleset live, input policy drop ($rec[3]; $rec[2] — oneshot, no RemainAfterExit)"
    else
        _fail "  $label: ruleset live but unit $rec[3] (expected: enabled — "(_vrsv_boot_note "$rec[3]" $label "the ruleset will not load at next boot")")"
    end
    _vrsv_nft_assert_ping "$_fix"; _vrsv_nft_assert_forward "$_fix"; return 0
end
function _vrsv_chk_resolved --argument-names rec_str --description "_vrsv_sys_units sub: Check systemd-resolved active + persistent state"
    set -l rec (string split ':' -- "$rec_str")
    if test "$rec[1]" = not-found; _warn "  systemd-resolved.service: not installed"; return 0; end
    if test "$rec[1]" = ERR_NO_DATA; _warn "  systemd-resolved.service: systemctl state unavailable (absent or no running manager) — cannot verify"; return 0; end
    if not contains -- "$rec[2]" active reloading refreshing
        set -l _st "$rec[2]"; set -l _exp active; contains -- "$rec[3]" enabled static; or begin; set _st "$_st and $rec[3]"; set _exp "active and enabled"; end
        _fail "  systemd-resolved.service: $_st (expected: $_exp — DNS may be broken)"
    else if contains -- "$rec[3]" enabled static
        _ok "  systemd-resolved.service: active ($rec[3])"
    else
        _warn "  systemd-resolved.service: active but $rec[3] ("(_vrsv_boot_note "$rec[3]" systemd-resolved.service "will not persist across boots")")"
    end
end
function _vrsv_chk_cpupower --argument-names rec_str --description "_vrsv_sys_units sub: Check cpupower.service (RemainAfterExit oneshot reads active)"
    set -l rec (string split ':' -- "$rec_str")
    if test "$rec[1]" = not-found; _warn "  cpupower.service: not installed"; _info "  ↳ Install missing: "(_hand_sudo)" pacman -Syu cpupower"; return 0; end
    _vrsv_chk_active_enabled cpupower.service "$rec_str"
end

# ── VERIFY-RUNTIME: SERVICE STATE (SYSTEM UNITS, MASK INACTIVE) ──
function _vrsv_sys_units --description "_verify_runtime_services sub: Check conf.d-implied + EXPECTED_SERVICES (per-unit dispatch)"
    set -l sys_units (_implicit_confd_units)
    for _e in $EXPECTED_SERVICES; contains -- $_e $sys_units; or set -a sys_units $_e; end
    for _u in $sys_units
        set -l _v (_unit_state_padded $_u); set -l _rec "$_v[1]:$_v[2]:$_v[3]"
        if contains -- "$_v[1]" bad-setting error; _fail "  $_u: $_v[2] ($_v[3]), but its unit file does not load ($_v[1]) — the next start fails: systemctl status $_u"; continue; end # a running unit outlives the edit that broke its file
        switch "$_u"
            case systemd-resolved.service
                _vrsv_chk_resolved "$_rec"
            case cpupower.service
                _vrsv_chk_cpupower "$_rec"
            case nftables.service
                _vrsv_chk_nftables $_u "$_rec"
            case bluetooth.service # bluez: ConditionPathIsDirectory=/sys/class/bluetooth; with no controller nothing starts it
                if test -d /sys/class/bluetooth; or contains -- "$_v[1]" not-found ERR_NO_DATA; or contains -- "$_v[2]" active reloading refreshing
                    _vrsv_chk_active_enabled $_u "$_rec"
                else if test "$_v[3]" = enabled
                    _warn "  $_u: $_v[2] (enabled) — no Bluetooth controller (/sys/class/bluetooth absent): its start condition skips it"
                else
                    _fail "  $_u: $_v[2] and $_v[3] (expected: enabled; with no Bluetooth controller it stays inactive)"
                end
            case '*'
                _vrsv_chk_active_enabled $_u "$_rec"
        end
    end
end
function _vrsv_masked_inactive --description "_verify_runtime_services sub: MASK units must be inactive"
    _echo "── Masked units (runtime) ──"
    for _u in $MASK
        set -l _v (_unit_state_padded $_u)
        if test "$_v[3]" = ERR_NO_DATA
            _warn "  $_u: systemctl state unavailable (absent or no running manager) — cannot verify"
        else if test "$_v[1]" = not-found; and contains -- "$_v[2]" active activating reloading refreshing
            _fail "  $_u: ACTIVE with no unit file (package removed while running) — sudo systemctl mask --now $_u, or reboot"
        else if test "$_v[1]" = not-found
            _info "  $_u: not installed"
        else if contains -- "$_v[2]" active activating reloading refreshing; and test "$_v[3]" != masked
            _fail "  $_u: ACTIVE and not masked ($_v[3]) — sudo systemctl mask --now $_u, as ry-install does"
        else if contains -- "$_v[2]" active activating reloading refreshing
            _fail "  $_u: ACTIVE (masked but still running — sudo systemctl mask --now $_u, or reboot)"
        else if test "$_v[2]" = inactive
            _ok "  $_u: inactive"
        else
            set -l _h ""; test "$_v[2]" = failed; and set _h " — not running, but it counts as a failed unit: sudo systemctl reset-failed $_u"; _warn "  $_u: $_v[2] (expected: inactive)$_h"
        end
    end
end

# ── VERIFY-RUNTIME: LIVE SETTINGS (LOGIND KEYS + RESOLVED MDNS/LLMNR OVER THE SYSTEM BUS) ──
function _bus_prop --argument-names dest path iface prop --description "_vrsv_live_conf sub: One string property off the system bus, without bus activation"
    command busctl --system --auto-start=no --timeout=3 call $dest $path org.freedesktop.DBus.Properties Get ss $iface $prop 2>/dev/null | string match -rg -- '^v s "(.*)"$' # a hung daemon costs 3 s, not sd-bus's 25 s; get-property ignores --timeout
end
function _vrsv_live_conf --description "_verify_runtime_services sub: logind keys + resolved mDNS/LLMNR as the running daemons hold them"
    _echo "── logind and resolved (live) ──"
    if not command -q busctl; _info "  Live settings: busctl(1) absent — cannot query logind or resolved"; return 0; end
    set -l _off; set -l _unread
    for _k in $LOGIND_IGNORE_KEYS
        set -l _v (_bus_prop org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager $_k)
        if test -z "$_v"; set -a _unread $_k; else if test "$_v" != ignore; set -a _off "$_k=$_v"; end
        test -z "$_v"; and test "$_k" = "$LOGIND_IGNORE_KEYS[1]"; and begin; set _unread $LOGIND_IGNORE_KEYS; break; end # no answer to the first key: the rest would wait as long
    end
    if set -q _off[1]
        _warn "  logind live: $_off (expected: ignore) — sudo systemctl kill -s HUP systemd-logind if 99-cachyos-logind.conf is new; else it is missing or outranked by another logind.conf.d drop-in"
    else if not set -q _unread[1]
        _ok "  logind live: "(count $LOGIND_IGNORE_KEYS)" Handle*Key* settings ignore"
    end
    set -q _unread[1]; and _info "  logind live: "(count $_unread)" key(s) not readable over the system bus (no bus, no answer within 3 s, or a systemd that does not expose them) — unverified: $_unread"
    set -l _rs (_unit_state_padded systemd-resolved.service); contains -- "$_rs[2]" active reloading refreshing; or return 0 # the unit row reports a resolved that is down
    set -l _fix "sudo systemctl restart systemd-resolved.service"; test "$_rs[3]" = masked; and set _fix "sudo systemctl unmask systemd-resolved.service && $_fix"; test "$_rs[3]" = masked-runtime; and set _fix "sudo systemctl unmask --runtime systemd-resolved.service && $_fix" # systemd refuses to restart a masked unit
    for _kv in "MulticastDNS=$RESOLVED_MDNS" "LLMNR=$RESOLVED_LLMNR"
        set -l _p (string split -m1 '=' -- $_kv); set -l _v (_bus_prop org.freedesktop.resolve1 /org/freedesktop/resolve1 org.freedesktop.resolve1.Manager $_p[1])
        if test "$_v" = "$_p[2]"
            _ok "  resolved live: $_kv"
        else if test -n "$_v"
            _warn "  resolved live: $_p[1]=$_v (expected: $_p[2]) — $_fix; else 99-cachyos-resolved.conf is missing or outranked by another resolved.conf.d drop-in"
        else
            _info "  resolved live: $_p[1] not readable over the system bus — unverified"
        end
    end
end

# ── VERIFY-RUNTIME: USER-SCOPE UNITS ──
function _vrsv_user_units --description "_verify_runtime_services sub: Check plasma-powerdevil not failed; other failed user units warn"
    _echo "── User units (runtime) ──"
    if not _has_user_bus_active; _warn "  User units: skipped (no active user bus — log in graphically or run loginctl enable-linger to verify)"; return 0; end # unverifiable warns, as the ENV_VARS skip does
    set -l _pd (_ry_bounded systemctl --user show --value --property=LoadState,ActiveState -- plasma-powerdevil.service 2>/dev/null); set -l _pd_rc $status # not list-unit-files: it exits 1 for an absent unit and an unreachable manager alike; one query: the manager can stop answering before a second
    if test "$_pd_rc" -ne 0; or test (count $_pd) -lt 2; _warn "  User units: systemctl --user show failed (rc=$_pd_rc) — user-unit health unverified"; return 0; end # a stale bus socket passes _has_user_bus_active
    if test "$_pd[1]" = not-found
        _info "  plasma-powerdevil.service: not installed — powerdevil row skipped"
    else if test "$_pd[2]" = failed
        _fail "  plasma-powerdevil.service: failed — journalctl --user -u plasma-powerdevil -b · coredumpctl list /usr/lib/org_kde_powerdevil"
    else
        _ok "  plasma-powerdevil.service: not failed ($_pd[2])"
    end
    set -l _failed_n (_ry_bounded systemctl --user --failed --plain --no-legend 2>/dev/null | string match -rv -- '^plasma-powerdevil\.service\s' | count); set -l _fl_rc $pipestatus[1] # powerdevil has its own row
    if test "$_fl_rc" -ne 0; _warn "  User units: systemctl --user --failed gave no list (rc=$_fl_rc) — other failed units unverified"; return 0; end
    test "$_failed_n" -gt 0; and _warn "  systemd --user reports $_failed_n other failed unit(s) — systemctl --user --failed"; return 0
end

# ── VERIFY-RUNTIME: FIREWALL POSTURE + WI-FI ──
function _vrsv_fw_posture --description "_verify_runtime_services sub: Firewall posture (ufw unit state + live nft rule count; info only)"
    _echo "── Firewall posture ──"; set -l _ufw; command -q systemctl; and set _ufw (command systemctl is-active -- ufw.service 2>/dev/null | string trim --); test -n "$_ufw"; or set _ufw unknown
    set -l _nft n/a # n/a=nft absent, unknown=sudo lapse or nft failed, else count
    if command -q nft
        if sudo -n true 2>/dev/null
            set _nft (_as true env LC_ALL=C nft -a list ruleset 2>/dev/null | command env LC_ALL=C grep -E -- '# handle [0-9]+$' | command env LC_ALL=C grep -cvE -- '\{ # handle [0-9]+$'); set -l _nps $pipestatus # LC_ALL=C: in a UTF-8 locale grep leaves out a rule whose comment is not UTF-8
            test "$_nps[1]" -eq 0; and string match -qr '^\d+$' -- "$_nft"; or set _nft unknown # grep -c prints 0 on empty input: trust it only when nft ran
        else
            set _nft unknown
        end
    end
    _info "  Firewall posture: ufw.service=$_ufw nft_rules=$_nft" # the unit's state, not ufw's: ufw enable filters without starting it
end
function _vrsv_wifi_nm_backend --description "_vrsv_wifi sub: Verify NM effective wifi.backend vs NM_WIFI_BACKEND"
    if not command -q NetworkManager
        _info "  NetworkManager binary absent — backend check skipped"; return 0
    end
    if test -p /etc/NetworkManager/nm-system-settings.conf # NM tries this deprecated file before NetworkManager.conf: the open waits on a FIFO for a writer; any other non-regular file there it skips with a warning
        _fail "  NetworkManager effective wifi.backend: /etc/NetworkManager/nm-system-settings.conf is a FIFO (NetworkManager may not start)"; return 0
    end
    for _c in /etc/NetworkManager/NetworkManager.conf {/usr/lib,/run,/etc}/NetworkManager/conf.d/{*,.*,}.conf # NM opens each before it refuses a non-regular one: the open waits on a FIFO for a writer; it reads every conf.d name that ends in .conf, a hidden one or .conf itself included, which * skips
        test -e "$_c" -a ! -f "$_c"; or continue
        set -l _hid false; for _h in (string replace -r -- '^/(usr/lib|run)/' /etc/ "$_c") (string replace -- /usr/lib/ /run/ "$_c"); test "$_h" = "$_c"; and continue; test -e "$_h" -o -L "$_h"; or sudo -n test -e "$_h" -o -L "$_h" 2>/dev/null; and set _hid true; end; test "$_hid" = true; and continue # shadowed: NM reads a conf.d name from /etc, else from /run, else from /usr/lib, and opens only that one
        _fail "  NetworkManager effective wifi.backend: "(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_c")" is not a regular file (NetworkManager may not start)"; return 0
    end
    set -l _secs (_as true timeout --foreground --kill-after=1 5 NetworkManager --print-config --intern-config= 2>/dev/null | command env LC_ALL=C awk '/^\[/ { s = $0; if (/^\[device/ && s != "[device]") o[++n] = s; next } /^match-device=/ && (/except:/ || !/(^match-device=|[^\\\\][,;])[[:space:]]*(type:wifi|(interface-name:~?)?\*)[[:space:]]*([,;]|$)/) { m[s] = 1 } /^stop-match=/ && tolower($0) ~ /=(1|yes|true|on)[[:space:]]*$/ && !(s in v) { v[s] = "wpa_supplicant" } sub(/^wifi\.backend=/, "") { sub(/[[:space:]]+$/, ""); v[s] = $0 } END { o[++n] = "[device]"; for (i = 1; i <= n; i++) if (o[i] in v) print (o[i] in m) o[i] v[o[i]] }' | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?'); set -l _nm_rc $pipestatus[1] # --intern-config=: as root, NM creates a missing or rewrites a stale intern file; wifi.backend is never stored there. One line per device section that sets it, in NM's lookup order: the named ones as printed, then [device]; a leading 1: its match-device can leave a Wi-Fi device out; a stop-match one without the key leaves NM's default
    if test "$_nm_rc" -ne 0 # rc 7: a conf file cannot be read or parsed; the next NM start would fail on it too
        if not sudo -n true 2>/dev/null; _warn "  NetworkManager effective wifi.backend: sudo cache lapsed — cannot determine"; return 0; end
        if contains -- "$_nm_rc" 124 137; _fail "  NetworkManager effective wifi.backend: NetworkManager --print-config gave no answer within 5 s, as when a file it reads is a FIFO (NetworkManager may not start)"; return 0; end # one this user cannot see: the tests above miss it
        _fail "  NetworkManager effective wifi.backend: NetworkManager --print-config rc=$_nm_rc (a config file is unreadable or invalid — NetworkManager may not start)"; return 0
    end
    set -l _want (string lower -- "$NM_WIFI_BACKEND"); set -l _sec ""; set -l _rest ""; set -l _eff # NM ignores the case of the value
    for _l in $_secs
        set -l _f (string match -rg -- '^(.)(\[[^]]*\])(.*)$' "$_l"); set _eff $_f[3]; test -n "$_eff"; or set _eff "an empty value" # NM takes its default only for an unset key
        if test "$_f[1]" = 0; set _sec $_f[2]; break; end # it holds for every Wi-Fi device left
        test (string lower -- "$_eff") = "$_want"; or begin; _warn "  NetworkManager effective wifi.backend: $_eff for the devices $_f[2] matches (expected: $NM_WIFI_BACKEND)"; set _rest " for any other device"; end
    end
    if test -z "$_sec"
        _info "  NetworkManager effective wifi.backend: unset$_rest (NetworkManager default is wpa_supplicant)"
        test "$_want" != wpa_supplicant; and _fail "  NetworkManager effective wifi.backend: none configured (expected: $NM_WIFI_BACKEND — drop-in not active)"
    else if test (string lower -- "$_eff") = "$_want"
        _ok "  NetworkManager effective wifi.backend: $_eff$_rest"
    else
        set -l _from ""; test "$_sec" = "[device]"; or set _from " from $_sec"; _fail "  NetworkManager effective wifi.backend: $_eff$_from$_rest (expected: $NM_WIFI_BACKEND)"
    end
end
function _vrsv_wifi_powersave --argument-names ifc --description "_vrsv_wifi sub: Live Wi-Fi power save (iw) vs NM_WIFI_POWERSAVE on a connected device"
    test -n "$ifc"; and contains -- "$NM_WIFI_POWERSAVE" 2 3; or return 0 # 1 leaves the driver's state alone
    if not command -q iw; _info "  Wi-Fi power save: iw(8) absent — cannot query (wifi.powersave=$NM_WIFI_POWERSAVE)"; return 0; end
    set -l _want off; test "$NM_WIFI_POWERSAVE" = 3; and set _want on
    set -l _ps (command env LC_ALL=C iw dev $ifc get power_save 2>/dev/null | string match -rg -- '^Power save: (on|off)$'); set -l _irc $pipestatus[1]
    if test "$_irc" -ne 0; or test -z "$_ps"
        _info "  Wi-Fi power save: iw dev $ifc get power_save gave no state (rc=$_irc) — cannot query"
    else if test "$_ps" = "$_want"
        _ok "  Wi-Fi power save: $_ps ($ifc, wifi.powersave=$NM_WIFI_POWERSAVE live)"
    else
        _warn "  Wi-Fi power save: $_ps ($ifc, expected: $_want) — restart NetworkManager to apply wifi.powersave=$NM_WIFI_POWERSAVE; else the connection profile sets its own powersave"
    end
end
function _vrsv_wifi --description "_verify_runtime_services sub: Wi-Fi + NM backend + NM state + power save + P2P device"
    _echo "WIFI STATE"
    if test "$_RY_PROFILE_USES_WIFI_BACKEND" = false
        _info "  NetworkManager not managed — Wi-Fi state checks skipped"; return 0
    end
    set -l wlan_iface
    for iface in /sys/class/net/*/wireless
        if test -d "$iface"; set -a wlan_iface (command basename -- (command dirname -- "$iface")); end
    end
    if test -n "$wlan_iface"
        _ok "  Wi-Fi interface: $wlan_iface"
    else
        _warn "  Wi-Fi interface: NOT DETECTED"
    end
    _vrsv_wifi_nm_backend
    command -q nmcli; or _info "  NetworkManager Wi-Fi state: nmcli(1) absent — radio, device, power save, and P2P unverified"
    if command -q nmcli
        set -l nm_wifi_enabled (_ry_bounded env LC_ALL=C nmcli -t -f WIFI general 2>/dev/null | string trim --); set -l _nrc $pipestatus[1]
        if test "$_nrc" -eq 124; _warn "  NetworkManager Wi-Fi state: nmcli gave no answer within 5 s — radio, device, and P2P unverified"; return 0; end # a hung NetworkManager reads active in the unit row
        if test "$_nrc" -ne 0; _info "  NetworkManager Wi-Fi state: nmcli failed (rc=$_nrc; NetworkManager may not be running) — radio, device, and P2P unverified"; return 0; end # the unit row counts it
        test -n "$nm_wifi_enabled"; and _info "  NetworkManager Wi-Fi radio: $nm_wifi_enabled"
        set -l _devs (_ry_bounded env LC_ALL=C nmcli -t -f TYPE,STATE,DEVICE device 2>/dev/null); set _nrc $status
        if test "$_nrc" -ne 0; set -l _why "nmcli failed (rc=$_nrc; NetworkManager may not be running)"; test "$_nrc" -eq 124; and set _why "nmcli gave no answer within 5 s"; _warn "  NetworkManager Wi-Fi state: $_why — device and P2P unverified"; return 0; end # NetworkManager stopped or hung after the unit row read active
        set -l wifi_state (string match -rg -- '^wifi:([^:]*):' $_devs)[1]
        if string match -qr -- '^connected\b' "$wifi_state" # also connected (externally): a link NetworkManager did not make
            _ok "  Wi-Fi device: $wifi_state"; for _wd in (string match -rg -- '^wifi:connected[^:]*:(.+)$' $_devs); _vrsv_wifi_powersave $_wd; end # every connected device: each adapter has a power save of its own
        else if test -n "$wifi_state"; and string match -qr -- '^ethernet:connected' $_devs # as the connections row: a wired-only host is not a Wi-Fi fault
            _info "  Wi-Fi device: $wifi_state (a wired link is connected)"
        else if test -n "$wifi_state"
            _warn "  Wi-Fi device: $wifi_state (not connected)"
        end
        for ifc in $wlan_iface
            set -l _p2p (string match -rg -- '^[^:]*:([^:]*):p2p-dev-'(string escape --style=regex -- "$ifc")'$' $_devs)[1]
            if string match -q -- '*unmanaged*' "$_p2p"
                _ok "  p2p-dev-$ifc: unmanaged"
            else if test -n "$_p2p"
                _fail "  p2p-dev-$ifc: $_p2p (expected: unmanaged — restart NetworkManager)"
            else
                _info "  p2p-dev-$ifc: not listed by NetworkManager"
            end
        end
    end
end

# ── VERIFY-RUNTIME: SERVICES ORCHESTRATOR (_verify_runtime_services) ──
function _verify_runtime_services --description "Verify system units, masked units, live logind/resolved settings, user units, firewall, Wi-Fi"; _echo "SERVICE STATE"; _vrsv_sys_units; _vrsv_masked_inactive; _vrsv_live_conf; _vrsv_user_units; _vrsv_fw_posture; _vrsv_wifi; return 0; end

# ── VERIFY-RUNTIME: ENVIRONMENT (SESSION ENV_VARS + LIVE SYSCTL) ──
function _sysd_env_value --description "_vre_envvars sub: Decode a show-environment value (\$'...' quoting)"
    string match -qr -- '^\$\'.*\'$' "$argv[1]"; or begin; printf '%s' "$argv[1]"; return 0; end
    string replace -r -- '^\$\'(.*)\'$' '$1' "$argv[1]" | string replace -ra -- '\\\\([\\\\\'])' '$1' | string collect # decodes \\ and \'; \n, \t stay escaped (no ENV_VARS value has them)
end
function _vre_envvars --description "_verify_runtime_env sub: ENV_VARS via systemctl --user show-environment"
    _echo "ENVIRONMENT STATE"
    if not _has_user_bus_active; _warn "  ENV_VARS: skipped (no active user bus — log in graphically or run loginctl enable-linger to verify)"; return 0; end # unverifiable warns
    set -l _user_env (_ry_bounded systemctl --user show-environment 2>/dev/null); set -l _se_rc $status
    if test "$_se_rc" -ne 0; _warn "  ENV_VARS: systemctl --user show-environment failed (rc=$_se_rc) — session environment unverifiable"; return 0; end
    for exp in $ENV_VARS
        set -l _ev_parts (string split -m1 '=' -- "$exp"); set -l var_name $_ev_parts[1]; set -l expected $_ev_parts[2]; set -l actual ""
        if test -n "$_user_env"; set -l _vn_re (string escape --style=regex -- $var_name); set actual (printf '%s\n' $_user_env | string match -rg -- "^"$_vn_re"=(.*)"); set actual (_sysd_env_value "$actual"); end # special values come $'...'-quoted
        if test "$actual" = "$expected"
            _ok "  $var_name=$actual"
        else if string match -qr -- "^"(string escape --style=regex -- $var_name)"=" $_user_env # set, even empty: it differs, not NOT SET
            _fail "  $var_name=$actual (expected: $expected)"
        else
            _warn "  $var_name: NOT SET in current session (re-login or systemctl --user daemon-reload)"
        end
    end
    _vre_env_extra $_user_env
end
function _vre_env_extra --description "_vre_envvars sub: Graphics and Proton variables outside ENV_VARS, by name, never by value"
    set -l _re '^((?:DXVK|VKD3D|PROTON|RADV|FSR4?|MANGOHUD|MESA_(?:VK|SHADER|DISK))_[A-Z0-9_]+|AMD_VULKAN_ICD|DISABLE_MANGOHUD|LOW_LATENCY_LAYER|ENABLE_LAYER_MESA_ANTI_LAG|SDL_GAMECONTROLLER_IGNORE_DEVICES_EXCEPT|VK_(?:DRIVER_FILES|ICD_FILENAMES)|WINE_(?:AUDIO_DRIVER|CPU_TOPOLOGY|HIDE_APU))='
    set -l _own (string split -f1 -m1 '=' -- $ENV_VARS); set -l _x; for _n in (string match -rg -- "$_re" $argv); contains -- "$_n" $_own; or set -a _x "$_n"; end
    if set -q _x[1]; _warn "  Session overrides: $_x — every game inherits them; move each to one title's launch options"; else; _ok "  Session overrides: none outside ENV_VARS"; end
end
function _sysctl_shown --argument-names key v live --description "_vre_sysctl_runtime sub: Print a key's value as /proc/sys shows it once written: integers in decimal, those a vector key was not given as they are live, a list of ranges sorted and its runs joined, hex groups with their leading zeros, a set of names in the live value's order"
    set -l _sep ' '; string match -q -- 'kernel.*_sys_info' "$key"; and set _sep ,
    if test "$_sep" = ,; or contains -- "$key" net.ipv4.tcp_allowed_congestion_control kernel.seccomp.actions_logged # the set keys: the kernel marks each name written and prints the marked ones in its own order
        set -l _w (string split -n "$_sep" -- "$v"); set -l _o; for _n in (string split -n "$_sep" -- "$live") $_w; contains -- "$_n" $_w; and not contains -- "$_n" $_o; and set -a _o "$_n"; end # one missing from the live value comes last, one too many there is left out
        string join "$_sep" -- $_o; return 0
    end
    if contains -- "$key" net.core.rps_default_mask net.core.flow_limit_cpu_bitmap net.ipv4.tcp_fastopen_key # the hex keys, in groups of up to 8 digits without 0x: the kernel prints each one, and those a CPU mask was not given, with leading zeros
        string match -qr -- '^[[:xdigit:], -]+\z' "$v"; and string match -qir -- '^(0+,)*'(string replace -ra -- '[ ,]+' , "$v" | string trim -c , | string replace -ra -- '\b(?=\w{1,8}\b)0*(\w+)' '0*$1')'\z' "$live"; and set v "$live"
        printf '%s\n' "$v"; return 0
    end
    set v (_int_dec "$v"); string match -qr -- '^-?\d+( -?\d+)*\z' "$v"; and string match -qr -- '^'$v'( -?\d+)+\z' "$live"; and set v "$live" # a vector key, such as kernel.printk, keeps the numbers after those it is given
    if not contains -- "$key" net.ipv4.ip_local_reserved_ports net.ipv6.icmp.ratemask kernel.watchdog_cpumask; or not string match -qr -- '^((0|[1-9]\d*)(-(?2))?)(,(?1))*,?\z' "$v"; printf '%s\n' "$v"; return 0; end # the list keys (proc_do_large_bitmap in the kernel); an integer key refuses a comma or a range, and both refuse 08
    path sort -- (string split -n , -- "$v") | command awk -F- '$NF < $1 { printf "%s,", $0; next } NR > 1 && $1 <= e + 1 { if ($NF > e) e = $NF; next } NR > 1 { printf "%s,", s (e > s ? "-" e : "") } { s = $1; e = $NF } END { print s (e > s ? "-" e : "") }' # a reversed range, which the kernel refuses, is printed as it is
end
function _vre_sysctl_runtime --description "_verify_runtime_env sub: Check sysctl values via /proc/sys"
    set -q SYSCTL_VALUES; and test (count $SYSCTL_VALUES) -gt 0; or return 0
    _echo "── sysctl (ry-install) ──"
    for entry in $SYSCTL_VALUES
        set -l _parts (string split -m1 '=' -- "$entry" | string trim --); set -l _key (string replace -r -- '^-' '' "$_parts[1]"); set -l _expected $_parts[2] # trimmed, as the generator writes them; sysctl.d's - prefix is no part of the key
        set -l _proc_path /proc/sys/(string replace -a '.' '/' -- "$_key"); if not test -f "$_proc_path"; _warn "  $_key: knob absent — init_net-only key under a private netns, or kernel lacks it"; continue; end
        set -l _actual (_chk_sysfs_read "$_proc_path" "$_key" | string replace -ra -- '\s+' ' '); test "$pipestatus[1]" -eq 0; or continue # warned there
        set -l _expected_norm (string replace -ra '\s+' ' ' -- "$_expected")
        test "$_actual" = "$_expected_norm"; or set _expected_norm (_sysctl_shown "$_key" "$_expected_norm" "$_actual") # as written first: a string sysctl keeps its text, 010 included
        if test "$_actual" = "$_expected_norm"
            _ok "  $_key: $_actual"
        else
            test -n "$_actual"; or set _actual empty; _fail "  $_key: $_actual (expected: $_expected)" # a list key reads back empty when nothing is set
        end
    end
end

# ── VERIFY-RUNTIME: ENVIRONMENT (FSTAB + LIVE EXT4 MOUNTS) ──
function _ext4_no_journal --argument-names line --description "True when this ext4 fstab row mounts without a journal, where the kernel refuses commit= (rc 2: unread, sudo cache lapsed; rc 3: not readable now, and no sign of a journal in the row)"
    set -l _f (printf '%s\n' "$line" | command awk '{ print $1; print $4 }'); string match -qr -- '(^|,)(noload|norecovery)(,|$)' "$_f[2]"; and return 0
    set -l _dev (printf '%b' (string replace -ra -- '\\\\(?![0-7]{3})' '\\\\\\\\' "$_f[1]" | string replace -ra -- '\\\\([0-7]{3})' '\\\\0$1') | string collect) # fstab writes LABEL=a b as LABEL=a\040b
    set -l _ft; command -q tune2fs; and set _ft (sudo -n timeout --foreground --kill-after=1 30 env BLKID_FILE=/dev/null tune2fs -l -- "$_dev" 2>/dev/null | string match -r -- '^Filesystem features:.*') # BLKID_FILE: libblkid, run by root, would write /run/blkid/blkid.tab; it reads every disk for a tag, and one may not answer
    if test -z "$_ft"; sudo -n true 2>/dev/null; or return 2; string match -qr -- '(^|,)commit=(?!5(,|$))[1-9][0-9]*(,|$)(?!(.*,)?commit=)' "$_f[2]"; and return 1; return 3; end # no such device now, no answer in time, or no tune2fs: a row whose last commit= is not the default (5, or 0 for it) counts as one with a journal, though releases before 7.313.0 wrote commit=10 without looking; any other may have none, and commit=10 would keep it from mounting
    not string match -qr -- '\shas_journal(\s|$)' "$_ft"
end
function _vre_fstab --description "_verify_runtime_env sub: Check fstab ext4 entries have noatime,lazytime,commit=10, or no commit= without a journal"
    _echo "── fstab mount options ──"; set -g _RY_FSTAB_NO_JOURNAL # for _vre_fstab_live: the rows with a commit= that the kernel refuses
    set -l _rootfs (command findmnt -f -n -o FSTYPE / 2>/dev/null | string trim --) # first entry, as the root UUID probe
    test -n "$_rootfs"; and _info "  Root filesystem: $_rootfs"; set -l _fstab_ext4; set -l _fstab_malformed; set -l _scan_rc 0
    if test -f /etc/fstab -a -r /etc/fstab # a regular file only: awk waits on a FIFO for a writer and skips a directory with rc 0
        set _fstab_ext4 (command awk "$_RY_AWK_EXT4_FILTER" /etc/fstab 2>/dev/null); set _scan_rc $status
        set _fstab_malformed (command awk "$_RY_AWK_EXT4_MALFORMED_FILTER" /etc/fstab 2>/dev/null); or set _scan_rc $status
    else if sudo -n test -f /etc/fstab -a -r /etc/fstab 2>/dev/null
        set _fstab_ext4 (sudo -n awk "$_RY_AWK_EXT4_FILTER" /etc/fstab 2>/dev/null); set _scan_rc $status
        set _fstab_malformed (sudo -n awk "$_RY_AWK_EXT4_MALFORMED_FILTER" /etc/fstab 2>/dev/null); or set _scan_rc $status
    else
        set -l _why "not readable (even via sudo)"; sudo -n true 2>/dev/null; or set _why "not user-readable and the sudo cache lapsed"; test -e /etc/fstab -a ! -f /etc/fstab; and set _why "not a regular file"; test -e /etc/fstab; or set _why "not found"; _warn "  /etc/fstab: $_why — mount-option check skipped"; return 0
    end
    if test "$_scan_rc" -ne 0; set -l _why "ext4 scan failed (awk rc=$_scan_rc)"; test -r /etc/fstab; or sudo -n true 2>/dev/null; or set _why "sudo cache lapsed during read"; _warn "  /etc/fstab: $_why — mount-option check skipped"; return 0; end # empty must not read as no ext4 entries; sudo -n exits 1, as awk may
    for _ml in $_fstab_malformed; _warn "  /etc/fstab: ext4-like entry with too few fields — ry-install leaves it untouched; review manually: $_ml"; end
    if test -z "$_fstab_ext4"; _info "  No complete ext4 entry in /etc/fstab (type ext4 and an options field)"; return 0; end
    set -l _fstab_ok true; set -l _nojn 0; set -l _lapsed false
    for _fl in $_fstab_ext4
        set -l _opts (printf '%s\n' "$_fl" | command awk '{ print $4 }')
        if string match -qr '^[0-9]+$' -- "$_opts"; _warn "  /etc/fstab: ext4 entry with a digits-only options field (options column missing) — ry-install leaves it untouched; review manually: $_fl"; set _fstab_ok false; continue; end # mirrors ry-install's malformed skip
        set -l _toks noatime lazytime commit=10; _ext4_no_journal "$_fl"; set -l _nj $status
        test "$_nj" -eq 0; and set --erase _toks[3]; and set _nojn (math $_nojn + 1)
        test "$_nj" -eq 2; and set --erase _toks[3]; and set _lapsed true
        if test "$_nj" -eq 3; set --erase _toks[3]; set _fstab_ok false; _info "  ext4 entry whose filesystem is not readable now (disk not attached?) — commit= unverified: $_fl"; end
        for _tok in $_toks # boundary avoids lazytime matching nolazytime
            set -l _re (string escape --style=regex -- "$_tok")
            if not string match -qr '(^|,)'$_re'(,|$)' -- "$_opts"; _fail "  ext4 entry missing $_tok: $_fl"; set _fstab_ok false; end
        end
        for _conflict in defaults relatime atime strictatime nolazytime # ry-install strips these; presence = rewrite pending
            set -l _cre (string escape --style=regex -- "$_conflict")
            if string match -qr '(^|,)'$_cre'(,|$)' -- "$_opts"; _fail "  ext4 entry has $_conflict (ry-install removes it — rewrite pending): $_fl"; set _fstab_ok false; end
        end
        set -l _nc (count (string match -ra -- '(?:^|,)commit=' "$_opts"))
        if test "$_nj" -eq 0; and test "$_nc" -gt 0; _fail "  ext4 entry has commit= without a journal, so the mount can fail (ry-install removes it — rewrite pending): $_fl"; set _fstab_ok false; set -ga _RY_FSTAB_NO_JOURNAL "$_fl"; end
        if test "$_nj" -eq 1; and test "$_nc" -gt 1; _fail "  ext4 entry has more than one commit= (ry-install keeps one — rewrite pending): $_fl"; set _fstab_ok false; end
    end
    if test "$_lapsed" = true; _warn "  ext4 entries: commit= unverified (sudo cache lapsed)"; set _fstab_ok false; end
    test "$_fstab_ok" = true; or return 0
    set -l _n (count $_fstab_ext4); set -l _has noatime,lazytime,commit=10; set -l _note ""
    if test "$_nojn" -gt 0; set _has noatime,lazytime; test "$_nojn" -lt "$_n"; and set _note ", commit=10 on "(math $_n - $_nojn); set _note "$_note, no commit= on $_nojn without a journal"; end
    _ok "  ext4 entries ($_n): $_has present$_note"
end
function _vre_fstab_live --description "_verify_runtime_env sub: Live ext4 mounts carry the fstab options"
    _echo "── fstab options applied live ──"; set -l _rows (command findmnt -rnv -t ext4 -o TARGET,SOURCE,UUID,OPTIONS 2>/dev/null)
    set -l _mi (command grep -c -- ' - ext4 ' /proc/self/mountinfo 2>/dev/null) # findmnt exits 1 for no match and for a failed read alike: the kernel's own table tells them apart
    if test "$_mi" != (count $_rows); _warn "  Live ext4 mounts: findmnt lists "(count $_rows)" of "(string replace -r -- '^$' '?' "$_mi")" — options unverified"; return 0; end
    if test "$_mi" -eq 0; _info "  No ext4 filesystem mounted"; return 0; end
    set -l _fstab_mps; set -l _scan_rc 0
    if test -f /etc/fstab -a -r /etc/fstab # a regular file only, as _vre_fstab
        set _fstab_mps (command awk "$_RY_AWK_EXT4_FILTER" /etc/fstab 2>/dev/null | command awk '{ print $1 " " $2 " " $4 }'); set _scan_rc $pipestatus[1]
    else if sudo -n test -f /etc/fstab -a -r /etc/fstab 2>/dev/null
        set _fstab_mps (sudo -n awk "$_RY_AWK_EXT4_FILTER" /etc/fstab 2>/dev/null | command awk '{ print $1 " " $2 " " $4 }'); set _scan_rc $pipestatus[1]
    else
        set -l _why "not readable (even via sudo)"; sudo -n true 2>/dev/null; or set _why "not user-readable and the sudo cache lapsed"; test -e /etc/fstab -a ! -f /etc/fstab; and set _why "not a regular file"; test -e /etc/fstab; or set _why "not found"; _warn "  /etc/fstab: $_why — live mount options unverified"; return 0
    end
    if test "$_scan_rc" -ne 0; set -l _why "ext4 scan failed (awk rc=$_scan_rc)"; test -r /etc/fstab; or sudo -n true 2>/dev/null; or set _why "sudo cache lapsed during read"; _warn "  /etc/fstab: $_why — live mount options unverified"; return 0; end # as _vre_fstab
    set -l _fstab_paths; set -l _fstab_srcs; set -l _fstab_opts; set -l _noj (printf '%s\n' $_RY_FSTAB_NO_JOURNAL | command awk '{ print $1 " " $2 " " $4 }') # fstab escapes \040, findmnt -r \x20; mount resolves the target
    for _m in $_fstab_mps[-1..1] # the last row of a target is the one mounted on top
        set -l _mo (string split -m2 ' ' -- "$_m"); set -l _p (printf '%b' (string replace -ra -- '\\\\(?![0-7]{3})' '\\\\\\\\' "$_mo[2]" | string replace -ra -- '\\\\([0-7]{3})' '\\\\0$1') | string collect)
        contains -- "$_m" $_noj; and set _mo[3] "" # held back until ry-install has removed its commit=
        set -a _fstab_paths (path resolve -- "$_p" | string collect); set -a _fstab_srcs (string replace -a -- '"' '' "$_mo[1]"); set -a _fstab_opts "$_mo[3]"
    end
    set -l _pending; set -l _checked 0; set -l _skipped 0; set -l _cmp 0; set -l _seen; set -l _held; set -l _other; set -l _off
    for _row in $_rows[-1..1] # findmnt lists mounts in the order they were made: the last one on a target is on top, where a path and a remount reach it
        set -l _f (string split -m3 ' ' -- "$_row"); set -l _mp (printf '%b' "$_f[1]" | string collect); set -l _opts "$_f[4]" # a blank inside a field is \x20
        contains -- "$_mp" $_seen; and continue; set -a _seen "$_mp"
        set -l _ix (contains -i -- "$_mp" $_fstab_paths)
        if test -z "$_ix"; set _skipped (math $_skipped + 1); continue; end
        set -l _sw (string lower -- "$_fstab_srcs[$_ix]"); set -l _sl "$_sw"; switch "$_sw"; case 'uuid=*'; test -n "$_f[3]"; and set _sl uuid=(string lower -- "$_f[3]"); case '/dev/*'; set _sw (path resolve -- "$_fstab_srcs[$_ix]"); set _sl (path resolve -- "$_f[2]"); end # LABEL= and the other tags are taken as they are
        if test "$_sw" != "$_sl"; set -a _other "$_mp ($_f[2])"; continue; end
        if test -z "$_fstab_opts[$_ix]"; set -a _held "$_mp"; continue; end
        set _checked (math $_checked + 1)
        for _tok in noatime lazytime commit=10 # same triad the rewrite writes
            set -l _re (string escape --style=regex -- "$_tok")
            string match -qr -- '(^|,)'$_re'(,|$)' "$_fstab_opts[$_ix]"; or continue # not in fstab: _vre_fstab reports it
            set _cmp (math $_cmp + 1); string match -qr -- '(^|,)'$_re'(,|$)' "$_opts"; or set -a _pending "$_mp:$_tok"
        end
    end
    test "$_skipped" -gt 0; and _info "  $_skipped ext4 mount(s) with no complete ext4 entry in /etc/fstab (type ext4 and an options field) — unmanaged, not checked"
    for _p in $_fstab_paths; contains -- "$_p" $_seen $_off; or set -a _off "$_p"; end; set -q _off[1]; and _info "  Not compared, as not mounted now: $_off"
    set -q _other[1]; and _warn "  Mounted from another device than /etc/fstab names, options not compared: "(string join ', ' -- $_other)
    test (count $_held) -gt 0; and _info "  Not compared: $_held — re-run ry-install before the next mount or reboot"
    if test "$_checked" -eq 0
        set -q _held[1]; or set -q _other[1]; or _info "  No mounted ext4 filesystem has a complete ext4 entry in /etc/fstab"
    else if test "$_cmp" -eq 0
        _info "  ext4 mounts ($_checked): /etc/fstab carries no managed option yet — nothing to compare live"
    else if test (count $_pending) -eq 0
        _ok "  ext4 mounts ($_checked): fstab options live"
    else
        set -l _or ", or reboot"; test (count $_RY_FSTAB_NO_JOURNAL) -gt 0; or not sudo -n true 2>/dev/null; and set _or "" # at a reboot a row that fails above would not mount, nor may one whose journal a sudo lapse left unread
        _warn "  Written to fstab but not live: $_pending — sudo mount -o remount <target>$_or"; _log "FSTAB_REMOUNT_PENDING: "(string join ',' -- $_pending | string collect)
    end
end

# ── VERIFY-RUNTIME: ENVIRONMENT (SWAP + NTSYNC + REGDOM + BLUETOOTH ROLES) ──
function _vre_swap --description "_verify_runtime_env sub: Active swap devices from /proc/swaps (zram expected)"
    _echo "── Swap ──"
    set -l _sw (command cat -- /proc/swaps 2>/dev/null); set -l _rc $status
    if test "$_rc" -ne 0; _warn "  Swap: /proc/swaps unreadable (rc=$_rc) — swap state unverified"; return 0; end
    set -l _n 0; set -l _z 0
    for _l in $_sw
        set -l _f (string match -rg -- '^(\S+)\s+(\S+)\s+(\d+)\s+\d+\s+(-?\d+)' "$_l"); set -q _f[4]; or continue # the header row has no digits
        set _n (math $_n + 1); set -l _sz (math -s1 "$_f[3] / 1048576")
        if string match -q -- '/dev/zram*' "$_f[1]"
            set _z (math $_z + 1); _ok "  Swap: $_f[1] active ($_sz GiB, priority $_f[4])"
        else
            _info "  Swap: $_f[1] active ($_f[2], $_sz GiB, priority $_f[4]) — not zram"
        end
    end
    test "$_n" -eq 0; and _warn "  Swap: no active swap device — zram is the swap path (systemctl status systemd-zram-setup@zram0.service)"
    if test -d /sys/kernel/mm/xswap; and string match -q N -- (command cat -- /sys/module/zswap/parameters/enabled 2>/dev/null)
        _warn "  Swap: /sys/kernel/mm/xswap present while zswap is off (zswap.enabled=0) — xswap cannot create a device"
    end
    set -l _mp (command cat -- /sys/kernel/mm/transparent_hugepage/enabled /proc/sys/vm/swappiness /proc/sys/vm/page-cluster 2>/dev/null); set -q _mp[3]; and _info "  Memory policy, left to the vendor: THP "(string match -rg -- '\[(\w+)\]' "$_mp[1]")", vm.swappiness $_mp[2], vm.page-cluster $_mp[3]"
    _log "SWAP_RUNTIME: devices=$_n zram=$_z"
end
function _vre_ntsync --description "_verify_runtime_env sub: Check ntsync state via _ntsync_state dispatch"
    _echo "── ntsync support ──"; set -l _ns (_ntsync_state)
    switch "$_ns"
        case loaded builtin
            set -l _bi ""; test "$_ns" = builtin; and set _bi "built-in, "
            if not test -c /dev/ntsync
                _warn "  ntsync: built-in (CONFIG_NTSYNC=y) but /dev/ntsync missing — check udev rules"
            else if test -r /dev/ntsync
                _ok "  ntsync: $_bi/dev/ntsync exists"
            else
                _warn "  ntsync: $_bi/dev/ntsync exists, but this user cannot open it (the driver makes it 0666) — Wine and Proton run without it; check udev rules"
            end
        case loaded_nodev
            _warn "  ntsync: module loaded but /dev/ntsync missing"
        case stale
            _warn "  ntsync: /dev/ntsync exists, but no driver serves it (module not loaded) — Wine and Proton run without it"
        case missing
            _info "  ntsync: NOT available (module not loaded)"
        case '*'
            _warn "  ntsync: unknown state '$_ns'"
    end
end
function _vre_regdom --description "_verify_runtime_env sub: Wireless regulatory domain via iw reg get: each self-managed card's own, else the global one"
    _echo "── Wireless regulatory domain ──"
    if not command -q iw
        _warn "  Regulatory domain: iw(8) absent — $COUNTRY not applied until iw is installed (cachyos-iw-set-regdomain needs it)"
        _info "  ↳ Install missing: "(_hand_sudo)" pacman -Syu iw"; return 0
    end
    set -l _rg (command env LC_ALL=C iw reg get 2>/dev/null); set -l _rg_rc $status
    if test "$_rg_rc" -ne 0; _info "  Regulatory domain: iw reg get failed (rc=$_rg_rc; no nl80211 support, as when cfg80211 cannot be loaded) — cannot query (expected: $COUNTRY)"; return 0; end # a failed query is no verdict
    set -l _rd (printf '%s\n' $_rg | command env LC_ALL=C awk 'BEGIN { b = "global" } /^(global|phy#)/ { b = (/^global/ || /\(self-managed\)/) ? $1 : "" } b && sub(/^country /, "") { print b " (country " substr($0, 1, 2) ")" }') # a phy#N block without that mark follows the global domain once iw reg set has run
    set -l _own (string match -- 'phy#*' $_rd); set -l _glob false; set -q _own[1]; or set _glob true # a self-managed card, as the MT7925 from kernel 7.3 on, ignores the global domain
    for _f in /sys/class/ieee80211/*/index; set -l _ix (command cat -- $_f 2>/dev/null); string match -q -- "phy#$_ix *" $_own; or set _glob true; end # every other radio follows it
    test "$_glob" = true; and set -a _own (string match -- 'global *' $_rd); set -l _off (string match -v -- "*(country $COUNTRY)" $_own)
    if set -q _own[1]; and not set -q _off[1]
        _ok "  Regulatory domain: country $COUNTRY active"
    else
        set -l _on ""; set -l _fix "sudo iw reg set $COUNTRY (persists via /etc/iw-regdomain → cachyos-iw-set-regdomain)"
        string match -q -- 'phy#*' $_own; and set _on " on "(string join ', ' -- $_off)
        string match -q -- 'phy#*' "$_off[1]"; and contains -- "global (country $COUNTRY)" $_rd; and set _fix "the card manages its own domain, and its driver ignores a repeated iw reg set $COUNTRY: reboot once the boot checks above pass"
        string match -qr -- '^global \(country (?!00|'"$COUNTRY"')' $_rd; and not string match -q -- 'phy#*' "$_off[1]"; and set _fix "an access point's country is in force, and the kernel ignores iw reg set until Wi-Fi disconnects: disconnect it, then sudo iw reg set $COUNTRY"
        _warn "  Regulatory domain: country $COUNTRY not active$_on — $_fix"
    end
end
function _vre_bluez_roles --description "_verify_runtime_env sub: No HFP/HSP profile on a connected Bluetooth card (pactl)"
    _echo "── Bluetooth audio roles ──"
    if string match -qr -- '^h[fs]p_' $WP_BLUEZ_ROLES; _info "  Bluetooth roles: WP_BLUEZ_ROLES includes an HFP/HSP role — headset profiles expected, check skipped"; return 0; end
    if not command -q pactl; _info "  Bluetooth roles: pactl(1) absent — cannot query (expected: no HFP/HSP profile)"; return 0; end
    if not _has_user_bus_active; _warn "  Bluetooth roles: skipped (no active user bus — log in graphically or run loginctl enable-linger to verify)"; return 0; end # unverifiable warns, as the ENV_VARS skip does
    _ry_bounded systemctl --user is-active --quiet -- pipewire-pulse.service pulseaudio.service 2>/dev/null; set -l _pa_rc $status # 3: none active; 4: neither installed (3 before systemd 253); 1: no manager answered; 124: no answer within 5 s
    if contains -- "$_pa_rc" 3 4; _info "  Bluetooth roles: no PulseAudio server running — profile check skipped (pactl would start one)"; return 0; end # read-only: pactl on pulse/native socket-activates pipewire-pulse, and with it PipeWire, WirePlumber, rtkit, and polkit
    if test "$_pa_rc" -ne 0; _warn "  Bluetooth roles: systemctl --user is-active failed (rc=$_pa_rc) — HFP/HSP state unverified"; return 0; end # unverifiable warns, as the user-unit and ENV_VARS rows do
    set -l _pk PULSE_COOKIE=/dev/zero; set -qx PULSE_COOKIE; and test -n "$PULSE_COOKIE"; and set _pk # read-only: finding no cookie, libpulse writes ~/.config/pulse/cookie; /dev/zero reads as one, and a local server admits the same uid without it; a user's exported PULSE_COOKIE stays theirs, as only an exported one reaches pactl
    set -l _psv; if not set -qx PULSE_SERVER; or test -z "$PULSE_SERVER"; if not set -q XDG_RUNTIME_DIR; or not test -S "$XDG_RUNTIME_DIR/pulse/native"; _warn "  Bluetooth roles: no audio server socket at \$XDG_RUNTIME_DIR/pulse/native — HFP/HSP state unverified"; return 0; end; set _psv PULSE_SERVER=unix:$XDG_RUNTIME_DIR/pulse/native; end # named outright, libpulse resolves no runtime dir: it would create $XDG_RUNTIME_DIR/pulse, or with XDG_RUNTIME_DIR unset ~/.config/pulse/<machine-id>-runtime → /tmp/pulse-*
    set -l _out (_ry_bounded env LC_ALL=C $_pk $_psv pactl list cards 2>/dev/null); set -l _rc $status
    if test "$_rc" -ne 0; _warn "  Bluetooth roles: pactl list cards failed (rc=$_rc) — audio server unreachable"; return 0; end
    set -l _card; set -l _sec; set -l _bt; set -l _pr; set -l _ag; set -l _hs; set -l _fix "systemctl --user restart wireplumber.service; see the WirePlumber sweep"
    for _l in $_out # sections one tab deep, profile lines two under Profiles
        if string match -qr -- '^\tName: ' "$_l"; set _card (string sub -s 8 -- "$_l"); set _sec; string match -q -- 'bluez_card.*' "$_card"; and set -a _bt "$_card"; continue; end
        string match -qr -- '^\t[^\t]' "$_l"; and set _sec (string split -m1 ':' -- (string sub -s 2 -- "$_l"))[1]
        test "$_sec" = Profiles; and string match -q -- 'bluez_card.*' "$_card"; and string match -qr -- '^\t\t[^\t]' "$_l"; or continue
        set -a _pr "$_card"; string match -qr -- '^\t\taudio-gateway:' "$_l"; and set -a _ag "$_card" # a phone or PC as a source: PipeWire gives it this one profile, with HSP/HFP or without
        set -l _hp (string match -rg -- '^\t\t(?:headset|handsfree)([-_])' "$_l"); or continue # HSP/HFP: PipeWire's headset-*, PulseAudio's headset_* and handsfree_*
        contains -- "$_card" $_hs; or set -a _hs "$_card"; test "$_hp" = _; and set _fix "PulseAudio runs this card, and bluez5.roles is a WirePlumber setting"
    end
    if not set -q _bt[1]; _info "  Bluetooth roles: no Bluetooth audio device connected — profile check skipped"; return 0; end
    for _c in $_bt
        set -l _cd (string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_c")
        if contains -- "$_c" $_hs
            _warn "  $_cd: HFP/HSP profile offered — bluez5.roles not applied ($_fix)"
        else if not contains -- "$_c" $_pr
            _warn "  $_cd: profile list unreadable in pactl list cards — HFP/HSP state unknown"
        else if contains -- "$_c" $_ag
            _info "  $_cd: audio-gateway profile, the same with HFP/HSP as without — HFP/HSP state unverified"
        else
            _ok "  $_cd: no HFP/HSP profile offered"
        end
    end
    _log "BLUEZ_ROLES_RUNTIME: cards="(count $_bt)" headset="(count $_hs)
end

# ── VERIFY-RUNTIME: ENV ORCHESTRATOR (_verify_runtime_env) ──
function _verify_runtime_env --description "Verify ENV_VARS, sysctl, fstab, swap, ntsync, regdom, and Bluetooth roles at runtime"; _vre_envvars; _vre_sysctl_runtime; _vre_fstab; _vre_fstab_live; _vre_swap; _vre_ntsync; _vre_regdom; _vre_bluez_roles; end

# ── VERIFY-RUNTIME: FILE PERMISSIONS ──
function _vrs_nm_perms --description "_verify_runtime_session sub: NetworkManager system-connections perms (root's, with no access for group or others)"
    set -l nm_conn_dir /etc/NetworkManager/system-connections; set -l nm_dropin /etc/NetworkManager/conf.d/99-cachyos-nm.conf
    if not test -d "$nm_conn_dir"; and not sudo -n test -d "$nm_conn_dir" 2>/dev/null # a 0700 parent hides it
        if test -x /etc/NetworkManager; or sudo -n true 2>/dev/null; _info "  NetworkManager connections: directory not found"; else; _warn "  NetworkManager connections: sudo cache lapsed — cannot verify"; end
        return 0
    end
    set -l conn_files (sudo -n find -H "$nm_conn_dir" -maxdepth 1 '(' -type f -o -type l -exec test -f '{}' ';' ')' -print0 2>/dev/null | string split0); set -l _conn_ps $pipestatus # perms: every file, and link to one, which NetworkManager follows (secrets); -xtype f would fail the whole listing on a target it cannot search
    test (count $conn_files) -gt 1; and set conn_files (path sort -- $conn_files)
    if test "$_conn_ps[1]" -ne 0; set -l _w "read error"; command -q sudo; and not sudo -n true 2>/dev/null; and set _w "sudo cache lapsed"; _warn "  NetworkManager connections: cannot enumerate ($_w)"; return 0; end
    set -l bad_perms 0; for conn_file in $conn_files; set -l _po (sudo -n stat -L -c '%a %U' -- "$conn_file" 2>/dev/null); string match -qr -- '^([0-7]0)?0 root\z' "$_po"; and continue; _chk_perms "$conn_file" 600 root:root true true; set -l _cp $status; test "$_cp" -ne 0; and set bad_perms (math $bad_perms + 1); test "$_cp" -eq 1; and _is_symlink "$conn_file" true; and _info "  ↳ A symlink: the mode and owner are its target's, which NetworkManager reads"; test "$_cp" -eq 2; and begin; test "$conn_file" = "$conn_files[-1]"; or _info "  ↳ Remaining connection files skipped (sudo cache lapsed)"; break; end; end # one lapse, one WARN
    set -l _w "no connection files (Wi-Fi may not auto-connect)"; set -l _ld; for _cf in $conn_files; string match -qr -- '/\.[^/]*\z|~\z|\.[A-Za-z0-9]{6}\z|\.(?i:pem|der)\z' "$_cf"; or set -a _ld "$_cf"; end # keyfile skips hidden, ~, mkstemp, .pem, .der; per element, as string match's output splits a name at its newline, and \z, as $ also matches before a final newline
    if set -q _ld[1]
        test "$bad_perms" -eq 0; and _ok "  NetworkManager connections: "(count $_ld)" file(s) with correct permissions"
    else if begin; test -f "$nm_dropin"; and command grep -q -- 'wifi.backend=' "$nm_dropin" 2>/dev/null; or begin; not test -r "$nm_dropin"; and begin; sudo -n test -f "$nm_dropin" 2>/dev/null; and sudo -n grep -q -- 'wifi.backend=' "$nm_dropin" 2>/dev/null; or begin; not sudo -n true 2>/dev/null; and set _w "no connection files; sudo cache lapsed — cannot read $nm_dropin"; end; end; end; end; and not _ry_bounded env LC_ALL=C nmcli -t -f TYPE,STATE device 2>/dev/null | string match -qr -- '^ethernet:connected' # a regular file only: grep waits on a FIFO for a writer; sudo fallback if drop-in is 0600; a connected wired link runs on NetworkManager's in-memory profile (/run), no file
        _warn "  NetworkManager connections: $_w"
    else
        _info "  NetworkManager connections: no connection files found"
    end
end
function _vrs_vfat_skip --argument-names path boot_fstype --description "_vrs_installed_file_perms sub: Return 0 on a vfat or unknown boot fstype"
    set -l _fst (_as true findmnt -n -o FSTYPE --target "$path" 2>/dev/null | string trim -- | string match -v -- autofs)[-1] # as root (0700 /boot); topmost real entry
    test -z "$_fst"; and set _fst "$boot_fstype"
    if test "$_fst" = vfat; _info "  $path: skipped (vfat — Unix permissions synthesized from mount options)"; return 0; end
    if test -z "$_fst"; _info "  $path: skipped (boot fstype undetermined — vfat-safe default)"; return 0; end
    return 1
end
function _resolve_boot_fstype --description "Emit \$BOOT partition fstype"
    set -l _boot_resolved (_resolve_boot_path); test -z "$_boot_resolved"; and set _boot_resolved /boot
    set -l _fs (command findmnt -n -o FSTYPE -- "$_boot_resolved" 2>/dev/null | string trim -- | string match -v -- autofs)[-1]; test -n "$_fs"; and printf '%s\n' "$_fs"
end
function _vrs_note --argument-names key msg --description "_vrs_installed_file_perms sub: Console INFO, logged as a KEY event"; _msg_print INFO "$msg"; _log "$key: "(string trim -- "$msg"); end
function _vrs_installed_file_perms --description "_verify_runtime_session sub: Installed system/user file perms"
    _echo "── Installed files ──"; set -l perm_bad 0; set -l perm_checked 0; set -l perm_vfat_skipped 0; set -l _boot_fstype (_resolve_boot_fstype); set -l _lapsed false
    for dst in $SYSTEM_DESTINATIONS
        if sudo -n test -f "$dst" 2>/dev/null
            if string match -q '/boot/*' -- "$dst"
                if _vrs_vfat_skip "$dst" "$_boot_fstype"; set perm_vfat_skipped (math $perm_vfat_skipped + 1); continue; end
            end
            if _is_symlink "$dst" true; _vrs_note INSTALLED_FILE_SYMLINK "  $dst: symlink — permissions not checked (the checksum phase fails it)"; continue; end
            set perm_checked (math $perm_checked + 1); _chk_perms "$dst" 644 root:root true; set -l _cp $status; test "$_cp" -eq 1; and set perm_bad (math $perm_bad + 1); test "$_cp" -eq 2; and begin; set _lapsed true; test "$dst" = "$SYSTEM_DESTINATIONS[-1]"; or _info "  ↳ Remaining system files skipped (sudo cache lapsed)"; break; end # one lapse, one WARN
        else if not sudo -n true 2>/dev/null # lapse mid-loop: warn once, stop
            _warn "  Installed-file permissions: sudo cache lapsed — remaining system files skipped"; set _lapsed true; break
        end
    end
    set -l _u_uname (command id -un)
    for dst in $USER_DESTINATIONS
        if test -f "$dst"
            if _is_symlink "$dst" false; _vrs_note INSTALLED_FILE_SYMLINK "  $dst: symlink — permissions not checked (the checksum phase fails it)"; continue; end
            set perm_checked (math $perm_checked + 1)
            set -l _po (command stat -c '%a %U' -- "$dst" 2>/dev/null); test "$_po" = "600 $_u_uname"; and continue # any group: 600 gives it no access
            set -l _pd (path dirname -- "$dst"); set -l _grp (command id -gn); test -g "$_pd"; and set _grp (command stat -L -c '%G' -- "$_pd" 2>/dev/null) # a setgid ~/.config hands its own group on
            _chk_perms "$dst" 600 "$_u_uname:$_grp" false; or set perm_bad (math $perm_bad + 1)
        end
    end
    test "$perm_bad" -eq 0; and test "$perm_checked" -gt 0; and test "$_lapsed" = false; and _ok "  All $perm_checked installed files: correct permissions and ownership"
    test "$perm_checked" -eq 0; and test "$_lapsed" = false; and _warn "  No installed files found to check"
    test "$perm_vfat_skipped" -gt 0; and _log "INSTALLED_FILE_VFAT_SKIPPED: count=$perm_vfat_skipped"
end
function _vpd_dir_perm_check --argument-names dir expected_owner use_sudo --description "_vrs_parent_dirs sub: Run stat -L + owner + group/world-write check (rc 1 = bad, 2 = sudo lapse)"
    set -l _po; set -l _lnk ""
    if _is_symlink "$dir" $use_sudo # dotfile managers link ~/.config dirs; the link's 777 means nothing
        set -l _tgt (_as $use_sudo readlink -f -- "$dir" 2>/dev/null | string collect); _log "PARENT_DIR_SYMLINK: dir=$dir target=$_tgt"
        set _lnk "  ↳ $dir: symlink → "(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' "$_tgt")" — target directory checked"
    end
    if test "$use_sudo" = true
        set _po (sudo -n stat -L -c '%a %U:%G' -- "$dir" 2>/dev/null)
    else
        set _po (command stat -L -c '%a %U' -- "$dir" 2>/dev/null)
    end
    set -l _p (string split -m1 ' ' -- "$_po")
    if test -z "$_po"
        if test "$use_sudo" = true; and not sudo -n true 2>/dev/null; _warn "  $dir: sudo cache lapsed — not checked"; return 2; end
        _fail "  $dir: stat failed"
    else if test "$_p[2]" != "$expected_owner"
        _fail "  $dir: $_p[1] $_p[2] (expected owner: $expected_owner) — sudo chown "(string join ' ' -- (string escape -- "$expected_owner" "$dir"))
    else if _dir_group_or_world_writable "$_p[1]"
        set -l _sp ""; test "$use_sudo" = true; and set _sp "sudo "; _fail "  $dir: $_p[1] (writable by group/other) — $_sp""chmod go-w "(string escape -- "$dir")
    else
        return 0 # OK: the symlink note stays a log event
    end
    test -n "$_lnk"; and _info "$_lnk" # after its FAIL, as that row's hint
    return 1
end
function _vrs_parent_dirs --description "_verify_runtime_session sub: Parent dirs of managed files"
    _echo "── Parent directories ──"; set -l dir_bad 0; set -l dir_checked 0; set -l checked_dirs; set -l _lapsed false
    for dst in $SYSTEM_DESTINATIONS
        set -l dir (command dirname -- "$dst"); contains -- "$dir" $checked_dirs; and continue
        set -a checked_dirs "$dir"
        if sudo -n test -d "$dir" 2>/dev/null
            set dir_checked (math $dir_checked + 1) # vfat too: the kernel builds owner and mode from the mount options and enforces them
            _vpd_dir_perm_check "$dir" root:root true; set -l _pc $status; test "$_pc" -eq 1; and set dir_bad (math $dir_bad + 1); test "$_pc" -eq 2; and begin; set _lapsed true; test "$dst" = "$SYSTEM_DESTINATIONS[-1]"; or _info "  ↳ Remaining system directories skipped (sudo cache lapsed)"; break; end # one lapse, one WARN
            if test "$_pc" -eq 1; and string match -q '/boot/*' -- "$dir"; set -l _dfs (_as true findmnt -n -o FSTYPE --target "$dir" 2>/dev/null | string trim -- | string match -v -- autofs)[-1]; test "$_dfs" = vfat; and _info "  ↳ $dir is on vfat: the mount's uid=, gid=, and umask= set its owner and mode, which chown and chmod cannot change — set uid=0,gid=0,umask=0077 on its /etc/fstab line, then sudo umount /boot && sudo mount /boot, or reboot (FAT ignores them on a remount)"; end # as root (0700 /boot); topmost real entry
        else if not sudo -n true 2>/dev/null # lapse mid-loop: warn once, stop
            _warn "  Parent directories: sudo cache lapsed — remaining system directories skipped"; set _lapsed true; break
        end
    end
    set -l _u_uname (command id -un)
    for dst in $USER_DESTINATIONS
        set -l dir (command dirname -- "$dst"); contains -- "$dir" $checked_dirs; and continue
        set -a checked_dirs "$dir"; test -d "$dir"; or continue
        set dir_checked (math $dir_checked + 1); _vpd_dir_perm_check "$dir" "$_u_uname" false; or set dir_bad (math $dir_bad + 1)
    end
    test "$dir_bad" -eq 0; and test "$dir_checked" -gt 0; and test "$_lapsed" = false; and _ok "  All $dir_checked parent directories: correct ownership, not world/group-writable"
    test "$dir_checked" -eq 0; and test "$_lapsed" = false; and _warn "  No parent directories found to check"
end

# ── VERIFY-RUNTIME: FILE PERMISSIONS ORCHESTRATOR (_verify_runtime_session) ──
function _verify_runtime_session --description "Verify NM connection perms, installed-file perms, parent dirs"; _echo "FILE PERMISSIONS"; _echo "── Sensitive files ──"; _vrs_nm_perms; _vrs_installed_file_perms; _vrs_parent_dirs; end

# ── VERIFY: TOP-LEVEL ORCHESTRATORS (_ry_verify_runtime + _ry_verify_all) ──
function _ry_verify_runtime --description "Verify runtime kernel params, services, environment, and file permissions"
    _log_section "RUNTIME VERIFICATION START"
    _ensure_sudo_cached; or begin
        _info "  ↳ Verification requires sudo"; _log_section "RUNTIME VERIFICATION END"; return $EXIT_PREFLIGHT
    end
    _vt_reset; _info "Runtime verification (live system state)..."; _verify_runtime_kparams
    _verify_runtime_services; _verify_runtime_env; _verify_runtime_session; _log_section "RUNTIME VERIFICATION END"; _verify_summary runtime
end
function _ry_verify_all --description "Verify both: static configs + runtime state"
    set -l _i_ok $VERIFY_OK; set -l _i_fail $VERIFY_FAIL; set -l _i_warn $VERIFY_WARN; set -l _i_gen $VERIFY_GEN_FAIL # _init_runtime rows: the section resets carry them
    _ry_verify_static; set -l _rc_s $status
    test "$_rc_s" -eq "$EXIT_PREFLIGHT"; and return $_rc_s # bail precedes the reset: VERIFY_* still hold the startup rows
    _ry_verify_runtime; set -l _rc_r $status
    _vt_fold # carry = startup + static rows; a gate bail's ERR is in VERIFY_*
    if test "$_rc_r" -eq "$EXIT_PREFLIGHT"
        test "$_rc_s" -ne 0; and return $_rc_s # static FAIL outranks runtime preflight bail
        return $_rc_r
    end
    set -l _vt_lvl OK
    if test "$VERIFY_FAIL" -gt 0; or test "$VERIFY_GEN_FAIL" -gt 0
        set _vt_lvl FAIL
    else if test "$VERIFY_WARN" -gt 0
        set _vt_lvl WARN
    end
    set -l _vt_src "static + runtime"; test (math $_i_ok + $_i_fail + $_i_warn + $_i_gen) -gt 0; and set _vt_src "startup + static + runtime" # startup rows print above the static section
    set -l _vt "Combined ($_vt_src): $VERIFY_OK OK"; test "$VERIFY_WARN" -gt 0; and set _vt "$_vt, $VERIFY_WARN WARN"
    test "$VERIFY_FAIL" -gt 0; and set _vt "$_vt, $VERIFY_FAIL FAIL"; test "$VERIFY_GEN_FAIL" -gt 0; and set _vt "$_vt, $VERIFY_GEN_FAIL GEN_FAIL"
    _msg_nocount $_vt_lvl "$_vt"; _log "VERIFY_RESULT_COMBINED: ok=$VERIFY_OK fail=$VERIFY_FAIL warn=$VERIFY_WARN gen_fail=$VERIFY_GEN_FAIL"
    test "$_rc_r" -ne 0; and return $_rc_r
    return $_rc_s
end

# ── MISC HELPERS: PERM CHECK + TIME LIMITS + USER BUS ──
function _dir_group_or_world_writable --argument-names mode --description "True when octal mode has group or world write bit"
    not string match -qr '^[0-7]+\z' -- "$mode"; and return 0 # unparsable mode → writable (fail-closed); \z: $ also matches before a final newline
    test (string length -- "$mode") -gt 3; and set mode (string sub -s -3 -- "$mode") # drop special-bits digit
    while test (string length -- "$mode") -lt 3; set mode "0$mode"; end # stat %a strips leading zeros
    set -l group_w (string sub -s 2 -l 1 -- "$mode"); set -l other_w (string sub -s 3 -l 1 -- "$mode"); set -l group_has_w (math "floor($group_w / 2) % 2"); set -l other_has_w (math "floor($other_w / 2) % 2")
    test "$group_has_w" -eq 1; and return 0
    test "$other_has_w" -eq 1; and return 0
    return 1
end
function _ry_bounded --description "Run a user-manager, PulseAudio, or NetworkManager client for at most 5 s (rc 124: no answer)"; command timeout --foreground --kill-after=1 5 $argv; set -l _rc $status; test "$_rc" -eq 137; and return 124; return $_rc; end # 137: it ignored TERM and was killed
function _ry_pac_bounded --argument-names use_sudo --description "Run a pacman or pacman-conf read for at most 30 s (rc 124: no answer); after one stall the rest fail at once"
    set -q _RY_PAC_STALLED; and return 124
    set -l _fg --foreground; set -q _RY_ON_HUP[1]; or set _fg # SIGHUP ignored: a process group of its own, for a closing shell sends SIGHUP to this run's, and pacman catches even an ignored one
    _as $use_sudo timeout $_fg --kill-after=1 30 $argv[2..]; set -l _rc $status; contains -- "$_rc" 124 137; or return $_rc
    set -g _RY_PAC_STALLED "no answer within 30 s, as when pacman.conf or an Include= file is a FIFO"; return 124
end
function _ry_pac_dbp --description "_ry_verify_static and _ry_pac_local sub: Read pacman.conf's DBPath once: _RY_PAC_DBP for pacman, _RY_PAC_DIR for the checks that read its package records themselves (rc 3: unread)"
    set -q _RY_PAC_DBP; and return 0
    set -l _d (_ry_pac_bounded false pacman-conf --config /etc/pacman.conf DBPath 2>/dev/null); or set _d (command -q sudo; and _ry_pac_bounded true pacman-conf --config /etc/pacman.conf DBPath 2>/dev/null); or return 3 # it or an Include= file may be for root alone
    test -n "$_d"; or return 3
    set -g _RY_PAC_DBP $_d; set -g _RY_PAC_DIR (string replace -r -- '(?<=.)/+\z' '' "$_d"); _log "PACMAN_DBPATH: path=$_RY_PAC_DIR"; return 0
end
function _ry_pac_local --description "A pacman query of the local database alone (rc 3: pacman.conf unread): with that file's repositories pacman checks their signatures, and GnuPG makes a missing /run/user/UID/gnupg"
    _ry_pac_dbp; or return 3
    _ry_pac_bounded false env LC_ALL=C pacman --config /dev/null --dbpath "$_RY_PAC_DBP" $argv
end
function _has_user_bus_active --description "True when a user bus socket exists or the user systemd manager answers"
    set -q XDG_RUNTIME_DIR; and test -S "$XDG_RUNTIME_DIR/bus"; and return 0
    test -S "/run/user/$_MY_UID/bus"; and set -gx XDG_RUNTIME_DIR "/run/user/$_MY_UID"; and return 0 # su and env -i leave it unset, or another user's: systemctl --user and pactl find their sockets by it
    set -l _user_state (command timeout --foreground --kill-after=1 5 systemctl --user is-system-running 2>/dev/null | string trim --); test -n "$_user_state"; and test "$_user_state" != offline; and return 0 # a hung manager costs 5 s, not sd-bus's 90 s
    return 1
end

# ── FIREWALL PROBE: LIVE NFTABLES INPUT POLICY ──
function _nft_input_drop_live --description "True when live inet/filter/input chain has policy drop and its table is not dormant (rc 2: unprobed, sudo cache lapsed)"
    command -q nft; or return 1; sudo -n true 2>/dev/null; or return 2
    set -l _in_chain (_as true env LC_ALL=C nft list chain inet filter input 2>/dev/null); or set _in_chain # what a failed list printed proves nothing
    if string match -qr -- '^\s*type filter hook input\b.*\spolicy drop;' $_in_chain # hook line only: a rule comment naming "policy drop" must not pass
        set -l _table (_as true env LC_ALL=C nft -t list table inet filter 2>/dev/null); and not string match -qr -- '^\s*flags .*\bdormant\b' $_table; and return 0 # a dormant table filters nothing, and only its own listing shows the flag
    end
    sudo -n true 2>/dev/null; or return 2; return 1 # a lapse at either read is no verdict
end

# ── BOOT PATH RESOLUTION (ESP + $BOOT VIA BOOTCTL / FINDMNT) ──
function _bootctl_dir --argument-names flag logtag fallnote --description "Probe bootctl path (user then sudo); empty on failure"
    command -q bootctl; or return 0
    set -l _p (command env -u SYSTEMD_ESP_PATH -u SYSTEMD_XBOOTLDR_PATH -u SYSTEMD_RELAX_ESP_CHECKS -u SYSTEMD_RELAX_XBOOTLDR_CHECKS bootctl $flag 2>/dev/null | string trim -- | string trim -r -c / --); test "$pipestatus[1]" -eq 0; or set _p # root's view: sudo's env_reset and sdboot-manage's pacman hooks never see these; a path printed on the way to an error is no answer
    if test -z "$_p"
        set _p (sudo -n bootctl $flag 2>/dev/null | string trim -- | string trim -r -c / --); set -l _bc_ps $pipestatus
        test "$_bc_ps[1]" -ne 0; and set _p; and _log "$logtag: bootctl $flag rc=$_bc_ps[1] (sudo lapse or bootctl error); $fallnote"
    end
    printf '%s' "$_p"
end
function _resolve_esp --description "Resolve EFI system partition path (cached; empty result also cached)"
    if set -q -g _RY_ESP_TRIED; printf '%s' "$_RY_ESP_PATH"; return 0; end
    set -l _p (_bootctl_dir -p ESP_BOOTCTL_PIPE_FAIL "falling through to findmnt"); set -g _RY_ESP_VIA bootctl # the ESP layout check reads how
    if test -z "$_p"; or begin; not test -d "$_p"; and not sudo -n test -d "$_p" 2>/dev/null; end
        set -g _RY_ESP_VIA findmnt
        for _candidate in /efi /boot/efi /boot/EFI /boot # only independently mounted vfat (plain dir: findmnt empty)
            set -l _fs (command findmnt -no FSTYPE -- "$_candidate" 2>/dev/null | string trim -- | string match -v -- autofs)[-1] # topmost real entry (an automounted ESP prints autofs, then vfat)
            if test "$_fs" = vfat; set _p "$_candidate"; command -q realpath; and set -l _rp (command realpath -- "$_candidate" 2>/dev/null); and set _p "$_rp"; break; end # resolved, as bootctl prints it: /boot may link to the ESP
        end
    end
    if test -z "$_p"; or begin; not test -d "$_p"; and not sudo -n test -d "$_p" 2>/dev/null; end
        if test -d /boot; or sudo -n test -d /boot 2>/dev/null
            set _p /boot; command -q realpath; and set -l _rp (command realpath -- /boot 2>/dev/null); and set _p "$_rp" # resolved, as above
            set -g _RY_ESP_FALLBACK true; set -g _RY_ESP_VIA fallback; _warn "  ESP autodetect failed — defaulting to /boot; verify the systemd-boot mount: findmnt /boot"
            _log "ESP_RESOLVE_FALLBACK: bootctl/findmnt failed, defaulting to /boot"
        else
            _info "  ESP autodetect failed AND /boot is not a directory — cannot resolve boot path" # a caller grades an empty $BOOT
            _log "ESP_RESOLVE_HARD_FAIL: bootctl/findmnt failed AND /boot missing"; set _p ""; set -g _RY_ESP_VIA none
        end
    else
        set -g _RY_ESP_FALLBACK false
    end
    set -g _RY_ESP_PATH "$_p"; set -g _RY_ESP_TRIED true; printf '%s' "$_p"
end
function _resolve_boot_path --description "Resolve \$BOOT (XBOOTLDR if present, else ESP) per BLS (cached; empty result also cached)"
    if set -q -g _RY_BOOT_TRIED; printf '%s' "$_RY_BOOT_PATH"; return 0; end
    set -l _p (_bootctl_dir -x BOOT_BOOTCTL_PIPE_FAIL "falling through to ESP"); set -g _RY_BOOT_VIA bootctl # with no ESP from -p: an XBOOTLDR
    test -z "$_p"; or begin; not test -d "$_p"; and not sudo -n test -d "$_p" 2>/dev/null; end; and begin; set _p (_resolve_esp); set -g _RY_BOOT_VIA esp; end
    set -g _RY_BOOT_PATH "$_p"; set -g _RY_BOOT_TRIED true; printf '%s' "$_p"
end

# ── PRE-DISPATCH EXIT (ARGPARSE-ERROR + EARLY-BAIL LOG CLEANUP) ──
function _pre_dispatch_log_cleanup --description "_pre_dispatch_exit sub: Suppress lazy JSONL creation; before the header _ry_exit removes the empty log and dirs, after it appends a bail footer"; set -g _RY_LOG_SUPPRESS_CREATE true; end
function _pre_dispatch_exit --argument-names code --description "Pre-dispatch teardown: log/dir cleanup before the header, a bail footer after it; then exit"; _pre_dispatch_log_cleanup; _ry_exit $code; end

# ── MAIN: ARGPARSE + MODE SELECTION ──
set -g MODE verify
set -l _ORIG_ARGV $argv
argparse --name=(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' (command basename -- (status filename | string collect) | string collect)) $_RY_ARGPARSE_SPEC -- $argv 2>/dev/null
set -l _argparse_rc $status
if test "$_argparse_rc" -ne 0
    set -l _ap_msg (begin; argparse --name=(string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' (command basename -- (status filename | string collect) | string collect)) $_RY_ARGPARSE_SPEC -- (string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' $_ORIG_ARGV) 2>&1 >/dev/null; end) # re-parse in a cmdsub block for the message: no /tmp file
    set -q _ap_msg[1]; and set _ap_msg (printf '%s\n' $_ap_msg[1..3] | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?' | string join -- '; ' | string trim --)
    test -n "$_ap_msg"; or set _ap_msg "Invalid arguments: "(string join ' ' -- (string escape -- $_ORIG_ARGV | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?'))
    _ry_show_help >&2
    _msg_print --force ERR "$_ap_msg"
    _pre_dispatch_exit $EXIT_USAGE
end
if set -q _flag_help; _ry_show_help; or _pre_dispatch_exit $EXIT_FAIL; _pre_dispatch_exit $EXIT_OK; end
if set -q _flag_version; echo "v$VERSION"; or _pre_dispatch_exit $EXIT_FAIL; _pre_dispatch_exit $EXIT_OK; end
set -q _flag_check; and set -g MODE check # default is verify (set above)
set --erase _RY_ARGV_CHECK_ONLY # MODE is authoritative past this point
if test (count $argv) -gt 0; _ry_show_help >&2; _msg_print --force ERR "Unexpected positional argument(s): "(string join ' ' -- (string escape -- $argv | string replace -ra -- '[\x00-\x1f\x7f-\x9f\x{f680}-\x{f6ff}]|[^\x{0}-\x{10ffff}]' '?')); _pre_dispatch_exit $EXIT_USAGE; end
test "$MODE" != check; and set -g QUIET false

# ── MAIN: LOG RENAME + 0600 CREATE + JSONL HEADER ──
set -l mode_label $MODE
set -l new_log "$LOG_DIR/$mode_label-$TIMESTAMP.jsonl"; set -l old_log "$LOG_FILE"; set -l _log_rename_ok true
if test -f "$old_log"; and test "$old_log" != "$new_log"
    if not command mv -T -- "$old_log" "$new_log" 2>/dev/null
        if command cp -pT -- "$old_log" "$new_log" 2>/dev/null
            command rm -f -- "$old_log" 2>/dev/null
            test "$MODE" != check; and _msg_print --force WARN "Log rename via mv failed; recovered via cp+rm: $old_log → $new_log"; set -ga _RY_PERM_FIX_NOTICES "LOG_RENAME_CP_FALLBACK: $old_log → $new_log"
        else
            set _log_rename_ok false # old path stays writable: keep logging there
            test "$MODE" != check; and _msg_print --force WARN "Log rename failed (mv and cp both): $old_log → $new_log (keeping old path)"; set -ga _RY_PERM_FIX_NOTICES "LOG_RENAME_FAIL: kept $old_log"
        end
    end
end
test "$_log_rename_ok" = true; and set -g LOG_FILE "$new_log"
if test -L "$LOG_FILE"; command rm -f -- "$LOG_FILE" 2>/dev/null; test "$MODE" != check; and _msg_print --force WARN "The log file was a symlink — removed; will re-create with 0600"; set -ga _RY_PERM_FIX_NOTICES "LOG_SYMLINK_REMOVED: $LOG_FILE"; end
if not test -f "$LOG_FILE"
    set -l _prev_umask 022; set -q umask; and set _prev_umask $umask
    set -g umask 0177
    if not command -q install; or not command install -m 0600 -- /dev/null "$LOG_FILE" 2>/dev/null # probe first: fish takes a command it cannot find as false, even after not
        if not command -q touch; or not command touch -- "$LOG_FILE" 2>/dev/null; set -g umask $_prev_umask; test "$MODE" != check; and _msg_print --force ERR "Failed to create log file: $LOG_FILE"; _ry_exit $EXIT_PREFLIGHT; end
        if not command chmod -- 600 "$LOG_FILE" 2>/dev/null; set -g umask $_prev_umask; command rm -f -- "$LOG_FILE" 2>/dev/null; test "$MODE" != check; and _msg_print --force ERR "Failed to set 0600 on log file: $LOG_FILE"; _ry_exit $EXIT_PREFLIGHT; end
    end
    set -g umask $_prev_umask
else
    command chmod -- 600 "$LOG_FILE" 2>/dev/null
end
set -l _argv_parts; set -l _argv_in (status filename | string collect) $_ORIG_ARGV
for _r in $_argv_in; set -a _argv_parts '"'(_json_str "$_r" | string collect --allow-empty)'"'; end
set --erase _r
set -l _argv_json '['(string join -- ',' $_argv_parts)']'; set -l _verbose_json false
test "$QUIET" = false; and set _verbose_json true
set -l _hdr_ts (command env LC_ALL=C date $_RY_TS_FMT) # quoted below: an empty date must not shift the fields
_jsonl_write (printf '{"ts":"%s","event":"header","version":"%s","profile":"%s","mode":"%s","verbose":%s,"argv":%s}' "$_hdr_ts" "$VERSION" "$PROFILE_NAME" "$MODE" "$_verbose_json" "$_argv_json")
if test "$status" -eq 0
    set -g _RY_HEADER_WRITTEN true
else
    not set -q _RY_LOG_WRITE_FAIL; and set -g _RY_LOG_WRITE_FAIL true
end
if set -q _RY_PERM_FIX_NOTICES
    for _n in $_RY_PERM_FIX_NOTICES; _log "$_n"; end
    set --erase _RY_PERM_FIX_NOTICES _n
end

# ── MAIN: RUNTIME INIT + MODE DISPATCH + FOOTER ──
set -g _RY_EXIT_CODE 0
_init_runtime
switch "$MODE"
    case verify
        _ry_verify_all >/dev/null; _set_exit $status # no result goes to stdout: on a terminal, sudo's pam_systemd writes an OSC 3008 start/end pair per sudo session
    case check
        _ry_do_check >/dev/null; _set_exit $status
    case '*'
        _log "ERR: BUG: unknown mode '$MODE'"
        _msg_print --force ERR "BUG: unknown mode '$MODE'"
        _set_exit $EXIT_USAGE
end
_dc_settle # reap records precede the footer
_write_footer "$_RY_EXIT_CODE" ""
set -q _RY_LOG_WRITE_FAIL; and test "$_RY_LOG_WRITE_FAIL" = true; and test "$MODE" != check; and _msg_print --force WARN "Log writes failed during this run — JSONL may be incomplete or removed (check disk space / file permissions under $LOG_DIR)"
test "$MODE" != check; and not set -q _RY_LOG_WRITE_FAIL; and _msg_print --force INFO "Log file: $LOG_FILE"
exit $_RY_EXIT_CODE
