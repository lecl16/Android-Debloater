#!/bin/sh
# Uninstall Android packages for the main user (user 0) over ADB.

# Not an exhaustive list: other packages can be essential too.
PROTECTED="com.miui.securitycenter com.miui.securitycore com.miui.home
com.mi.android.globallauncher com.miui.global.packageinstaller
com.google.android.packageinstaller com.xiaomi.finddevice com.android.updater
com.android.systemui com.android.settings com.android.phone
com.google.android.gms com.google.android.gsf com.google.android.webview"

dry_run=0
list_file=

usage() {
    cat <<USAGE
Usage: $0 [-n] [-f FILE] [PACKAGE ...]

  -n       dry run: show what would be removed
  -f FILE  read packages from FILE (one per line, # for comments)
  -h       show this help
USAGE
}

die() {
    echo "Error: $*" >&2
    exit 1
}

while getopts 'nf:h' opt; do
    case $opt in
        n) dry_run=1 ;;
        f) list_file=$OPTARG ;;
        h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))

if [ -n "$list_file" ]; then
    [ -f "$list_file" ] && [ -r "$list_file" ] || die "can't read $list_file"
    # Drop comments and CRs; accept "package:" prefixes from 'pm list packages'
    file_packages=$(tr -d '\r' < "$list_file" |
        sed -e 's/#.*//' -e 's/^[[:space:]]*package://')
    set -f # no filename expansion while splitting
    set -- "$@" $file_packages
    set +f
fi

[ "$#" -gt 0 ] || { usage >&2; exit 2; }

if [ "$dry_run" -eq 0 ]; then
    command -v adb >/dev/null 2>&1 || die "adb not found"
    adb get-state >/dev/null 2>&1 ||
        die "no usable device (check cable, USB debugging and authorization)"
fi

is_protected() {
    for p in $PROTECTED; do
        [ "$1" = "$p" ] && return 0
    done
    return 1
}

removed=0 failed=0 skipped=0

for package in "$@"; do
    # adb shell re-parses its arguments on the device, so reject odd characters
    case $package in
        -*|*[!A-Za-z0-9._]*)
            echo "Skipping invalid name: $package" >&2
            skipped=$((skipped + 1))
            continue ;;
    esac

    if is_protected "$package"; then
        echo "Skipping protected package: $package" >&2
        skipped=$((skipped + 1))
        continue
    fi

    if [ "$dry_run" -eq 1 ]; then
        echo "Would uninstall: $package"
        continue
    fi

    echo "Uninstalling $package..."
    output=$(adb shell pm uninstall --user 0 "$package" </dev/null 2>&1)
    echo "  $output"
    case $output in
        *Success*) removed=$((removed + 1)) ;;
        *) failed=$((failed + 1)) ;;
    esac
done

echo "Removed: $removed, failed: $failed, skipped: $skipped"
[ "$failed" -eq 0 ]
