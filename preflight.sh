#!/usr/bin/env bash
# SteamOS Desktop Mode / Konsole. No sudo, network requests or file writes.
export LC_ALL=C
read_value() {
    local value
    if IFS= read -r value < "$1" 2>/dev/null; then
        printf '%s\n' "$value"
    else
        printf 'unknown\n'
    fi
}
probe() {
    printf '\n[%s]\n' "$1"
    shift
    if ! command -v "$1" >/dev/null || ! "$@" 2>/dev/null; then
        printf 'UNKNOWN (%s)\n' "$1"
        incomplete=1
    fi
}
main() {
    local base=/sys/class/dmi/id product board vendor incomplete=0
    if [[ $(uname -sm) != "Linux x86_64" ]]; then
        echo 'STOP: Steam Deck Linux x86_64 only' >&2
        return 2
    fi
    vendor=$(read_value "$base/sys_vendor")
    product=$(read_value "$base/product_name")
    board=$(read_value "$base/board_name")
    printf 'Vendor=%s Product=%s Board=%s\n' "$vendor" "$product" "$board"
    if [[ $vendor != Valve || ( $product != Jupiter && $board != Jupiter ) || $product == Galileo || $board == Galileo ]]; then
        echo 'STOP: LCD Jupiter unconfirmed' >&2
        return 2
    fi
    probe OS grep -E '^(NAME|ID|VERSION_ID|BUILD_ID)=' /etc/os-release
    probe Kernel uname -r
    probe BIOS read_value "$base/bios_version"
    probe 'Storage bytes (no automatic target selection)' lsblk -b -o NAME,TYPE,SIZE,MODEL,TRAN,RM,RO,FSTYPE
    probe Root findmnt -no SOURCE,FSTYPE /
    probe Home df -h /home
    probe 'PCI drivers' lspci -nnk
    probe USB lsusb
    probe 'Input names' grep '^N: Name=' /proc/bus/input/devices
    probe 'Audio cards' cat /proc/asound/cards
    probe 'Network devices' nmcli -f TYPE,STATE device status
    probe 'Sleep modes only' cat /sys/power/mem_sleep
    probe 'Battery percent' cat /sys/class/power_supply/BAT*/capacity
    printf '\n[Local sshd only]\n'
    if command -v systemctl >/dev/null; then
        systemctl is-active sshd.service 2>/dev/null || echo 'SSH active state unconfirmed or inactive'
        systemctl is-enabled sshd.service 2>/dev/null || echo 'SSH enablement unconfirmed or disabled'
    else
        echo UNKNOWN
        incomplete=1
    fi
    echo 'Backup, USB contents, remote access and install approval: UNKNOWN'
    return "$incomplete"
}
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    main
fi
