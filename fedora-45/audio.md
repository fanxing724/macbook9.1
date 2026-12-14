# Fedora 45 内置扬声器

仅适用于 MacBook9,1、CS4208 子系统 ID `106b:6500` 和内核 `7.2.11-300.fc45.x86_64`。原生模块下，桌面播放测试正常退出，硬件流为 S32_LE、双声道、48000 Hz，实听两侧无声。

2026-12-14，加载本次模块并重启 WirePlumber 后，同一播放测试的硬件流为 S16_LE、4 声道、44100 Hz。用户确认扬声器出声，尚未分别验收各物理单元、耳机切换和睡眠恢复。

## 从源码构建

使用[已含四声道补丁的源码](../ubuntu/drivers/macbook91-cs4208/)和[配套配置](../ubuntu/config/macbook91-four-slot/)。Fedora 构建脚本只在临时副本中把旧回调字段改为 `.remove`。本次源包的 Fedora 补丁未涉及 sound/hda。

在仓库根目录运行。构建无需 root，建议先检查脚本。开启 Secure Boot 的系统需自行完成模块签名和密钥登记，本机未启用。

```bash
set -e
repo=$PWD
work=$(mktemp -d)
cd "$work"
sudo dnf install gcc make elfutils-libelf-devel cpio xz curl kmod "kernel-devel-$(uname -r)"
curl -fLO https://kojipkgs.fedoraproject.org/packages/kernel/7.2.11/300.fc45/src/kernel-7.2.11-300.fc45.src.rpm
rpm2cpio kernel-7.2.11-300.fc45.src.rpm | cpio -id '*.tar.xz'
echo '223bb02226cf116e5e6babe25ffd420589db568154616765889287299775cdbf  linux-7.2.11.tar.xz' | sha256sum -c -
tar -xJf linux-7.2.11.tar.xz --wildcards '*/sound/hda/*'
"$repo/fedora-45/scripts/build-audio.sh" linux-7.2.11 build
```

## 安装和检查

保存音频工作，关闭通话和播放器。安装会重新绑定声卡，暂时中断声音。原生模块保留，新增模块位于当前内核的 updates 目录。沿用上面的终端变量。

```bash
sudo "$repo/fedora-45/scripts/install-audio.sh" "$work/build/cirrus/snd-hda-codec-cs420x.ko"
systemctl --user restart wireplumber
sleep 3
pactl list short sinks
wpctl set-volume @DEFAULT_AUDIO_SINK@ 20%
speaker-test -D default -c 2 -t wav -l 1 &
pid=$!
sleep 1
cat /proc/asound/card0/pcm0p/sub0/hw_params
wait "$pid"
```

检查硬件流是否为 S16_LE、4 声道、44100 Hz，并分别听左右提示音。播放进程退出码不能证明扬声器出声。

## 回退

从仓库根目录执行以下命令，然后保存工作并重启。脚本只移除本方案安装的模块、优先级规则与音频配置。未配置 DKMS，升级内核前应先回退，以免全局四声道配置继续作用于原生模块。若已经升级，也可用同一命令清理旧版本配置。

```bash
sudo ./fedora-45/scripts/install-audio.sh --rollback
```
