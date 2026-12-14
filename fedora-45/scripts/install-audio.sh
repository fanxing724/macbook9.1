#!/bin/bash
set -euo pipefail
k=7.2.11-300.fc45.x86_64
[[ $EUID == 0 && $# == 1 ]] || {
    echo "Usage: sudo $0 MODULE.ko | --rollback" >&2
    exit 2
}
[[ $(cat /sys/class/dmi/id/product_name) == MacBook9,1 ]]
repo=$(cd "$(dirname "$0")/../.." && pwd)
cfg=$repo/ubuntu/config/macbook91-four-slot
module=snd-hda-codec-cs420x
dst=/usr/lib/modules/$k/updates/$module.ko
rule=/etc/wireplumber/wireplumber.conf.d/52-macbook91-4ch.conf
acp=/usr/share/macbook91-cs4208/acp
override=/etc/depmod.d/macbook91-cs4208.conf
pci=/sys/bus/pci/drivers/snd_hda_intel
device=0000:00:1f.3
undo() {
    rm -f "$dst" "$rule" "$override" "$acp/macbook91-cs4208.conf" "$acp/macbook91-output-speaker.conf"
    # Remove only an empty profile directory so a reinstall can pass preflight.
    rmdir --ignore-fail-on-non-empty "$acp" 2>/dev/null || true
    if [[ -d /usr/lib/modules/$k/kernel ]]; then depmod -a "$k"; fi
}
if [[ ${1:-} == --rollback ]]; then
    grep -Fxq "override $module $k updates" "$override"
    # A kernel upgrade may already have removed the module.
    if [[ -e $dst ]]; then
        [[ $(modinfo -F name "$dst") == snd_hda_codec_cs420x ]]
    fi
    undo
    echo 'Reboot to activate the original module.'
    exit
fi
[[ $(uname -r) == "$k" ]] || { echo "Requires kernel $k" >&2; exit 1; }
grep -qx 'Subsystem Id: 0x106b6500' /proc/asound/card0/codec#0
[[ -e $pci/$device && ! -e $dst && ! -e $rule && ! -e $override && ! -e $acp ]]
[[ $(modinfo -F name "$1") == snd_hda_codec_cs420x ]]
[[ $(modinfo -F vermagic "$1" | cut -d' ' -f1) == "$k" ]]
recover() {
    trap - ERR
    set +e
    if [[ $replaced == yes ]]; then
        if [[ -e $pci/$device ]]; then echo "$device" > "$pci/unbind"; fi
        modprobe -r "$module"
    fi
    undo
    modprobe "$module"
    if [[ ! -e $pci/$device ]]; then echo "$device" > "$pci/bind"; fi
    exit 1
}
replaced=no
trap recover ERR
install -Dm644 "$1" "$dst"
install -Dm644 "$cfg/52-macbook91-4ch.conf" "$rule"
install -Dm644 -t "$acp" "$cfg"/acp/*.conf
echo "override $module $k updates" > "$override"
restorecon -R "$dst" "$rule" "$acp" "$override"
depmod -a "$k"
test "$(realpath "$(modinfo -n "$module")")" = "$dst"
echo "$device" > "$pci/unbind"
modprobe -r "$module"
replaced=yes
modprobe "$module"
echo "$device" > "$pci/bind"
udevadm settle
# Codec probe can complete after PCI bind returns.
for attempt in {1..100}; do
    if [[ -c /dev/snd/pcmC0D0p ]]; then
        cat /proc/asound/cards
        exit 0
    fi
    sleep 0.1
done
echo "No playback device after 10 seconds" >&2
recover
