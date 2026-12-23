#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
bash -n preflight.sh
source ./preflight.sh
kernel='Darwin arm64'
model=Jupiter
uname() { echo "$kernel"; }
read_value() {
    case $1 in
        */sys_vendor) echo Valve ;;
        *) echo "$model" ;;
    esac
}
expect() {
    local result=0 out
    out=$(main 2>&1) || result=$?
    [[ $result == "$1" && $out == *"$2"* ]] || { echo "$result $out"; exit 1; }
}
expect 2 'Linux x86_64 only'
kernel='Linux x86_64'
model=Galileo
expect 2 'LCD Jupiter unconfirmed'
model=Jupiter
for name in grep lsblk findmnt df lspci lsusb cat nmcli systemctl; do
    eval "$name() { echo fixture; }"
done
expect 0 'install approval: UNKNOWN'
lsblk() { return 1; }
expect 1 'UNKNOWN (lsblk)'
expect 1 'Local sshd only'
echo 'PASS: Mac, OLED, LCD fixture, probe failure and continuation'
