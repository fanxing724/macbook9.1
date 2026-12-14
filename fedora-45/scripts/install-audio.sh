#!/bin/bash
set -euo pipefail
k=$(uname -r)
[[ $EUID == 0 && $k == 7.2.11-300.fc45.x86_64 ]]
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
    depmod -a "$k"
}
if [[ ${1:-} == --rollback ]]; then
    [[ -f $dst && -f $override ]]
    undo
    echo 'Reboot to activate the original module.'
    exit
fi
grep -qx 'Subsystem Id: 0x106b6500' /proc/asound/card0/codec#0
[[ -e $pci/$device && ! -e $dst && ! -e $rule && ! -e $override && ! -e $acp ]]
[[ $(modinfo -F name "$1") == snd_hda_codec_cs420x ]]
[[ $(modinfo -F vermagic "$1" | cut -d' ' -f1) == "$k" ]]
recover() {
    trap - ERR
    set +e
    undo
    modprobe "$module"
    if [[ ! -e $pci/$device ]]; then echo "$device" > "$pci/bind"; fi
    exit 1
}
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
