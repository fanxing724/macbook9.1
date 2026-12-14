#!/bin/bash
# Run as a regular user with a fresh build directory.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
k=$(uname -r)
[[ $k == 7.2.11-300.fc45.x86_64 && -f /usr/src/kernels/$k/Makefile ]]
src=${1:?Pass the extracted Fedora kernel tree}
out=${2:?Pass a new output directory}
mkdir -p "$out"
out=$(realpath "$out")
mkdir "$out/cirrus"
cp "$src"/sound/hda/common/*.h "$out/"
cp "$src"/sound/hda/codecs/*.h "$out/"
cp "$repo"/ubuntu/drivers/macbook91-cs4208/patch_cirrus/{cs420x.c,patch_cirrus_a1534_*.h} "$out/cirrus/"
# Linux 7.2 uses .remove in struct hda_codec_ops. Keep Ubuntu sources intact.
sed -i "s/\.free = cs_4208_free_explicit/.remove = cs_4208_free_explicit/" "$out/cirrus/patch_cirrus_a1534_pcm.h"
cat > "$out/cirrus/Makefile" <<'MAKE'
ccflags-y += -I$(src)/..
obj-m := snd-hda-codec-cs420x.o
snd-hda-codec-cs420x-y := cs420x.o
MAKE
make -j2 -C "/usr/src/kernels/$k" M="$out/cirrus" modules
cd "$out/cirrus"
ko=snd-hda-codec-cs420x.ko
test "$(modinfo -F vermagic "$ko" | cut -d' ' -f1)" = "$k"
sha256sum "$ko"
