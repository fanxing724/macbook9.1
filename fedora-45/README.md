# MacBook9,1 · Fedora 45

[返回系统目录](../README.md) · 记录于 2026-12-14，内核 `7.2.11-300.fc45.x86_64`。

## 硬件状态

| 设备 | 本机检测结果 | 待验证 |
| --- | --- | --- |
| 内置音频 | [CS4208 四声道驱动与回退步骤](audio.md)，实听已出声，硬件流 S16_LE / 4 ch / 44100 Hz | 睡眠恢复、耳机和录音 |
| 蓝牙 | 原生 hci_uart，解除软件禁用后已开启，扫描发现 5 台设备 | 配对与重连，日志仍有未知广播包类型 |
| FaceTime HD | 已加载 facetimehd 和固件 5.60.0，/dev/video0 响应 V4L2 查询 | 实时画面和持续采集 |
| 触控板 | applespi 已加载，本次启动截至 13:03 记录 5 次触点跳跃 | 复现条件和实际影响 |
| Wi-Fi | brcmfmac 已联网，日志提示缺少 clm_blob 和 txcap_blob | 可用信道 |

### 蓝牙和触控板排查

本机蓝牙原先为软件禁用，未替换驱动或安装通用 BCM.hcd。需要打开蓝牙时执行以下命令。解除禁用后可能需要数秒才会显示 Powered 为 yes。

```bash
rfkill unblock bluetooth
bluetoothctl show
bluetoothctl --timeout 6 scan on
```

触控板日志按事件计数，避免把同一条消息里的说明行重复计入。尚未重载键盘和触控板共用的 applespi。

```bash
journalctl -b -g 'Apple SPI Touchpad:.*Touch jump' -o json | wc -l
```

## 中文虚拟终端

本机使用 KMSCON 和 [Noto Sans Mono CJK SC 字体配置](config/kmscon.conf)。通过 `Ctrl+Alt+F3` 切换到 TTY3，登录后执行以下命令检查显示效果。

```bash
printf '\u4e2d\u6587\u663e\u793a\u6d4b\u8bd5\n'
journalctl -b -u kmsconvt@tty3.service | grep font_freetype
```

第一行应显示“中文显示测试”。若日志仍显示旧字体，保存工作并退出 TTY3 后，从桌面终端执行 `sudo systemctl restart kmsconvt@tty3.service`。该操作会结束 TTY3 中的会话。字体配置仅处理显示，中文输入需单独配置。

## 摄像头构建

[构建工作流](../.github/workflows/camera-fedora45.yml)使用上游提交 `6dc8cd85e87993ff21cb01eb333ff42afb058551` 和[退出补丁](../ubuntu/patches/0004-facetimehd-complete-command-on-exit.patch)。本机构建和安装成功。工作流支持手动运行，也可由 main 或 fedora-45 分支上的工作流或补丁变更触发。远程构建需单独核实。

使用[上游提取工具](https://github.com/patjak/facetimehd-firmware)从苹果 macOS 10.12.6 组合更新提取固件和 11 个传感器配置文件。本机加载了 `1675_01XX.dat`。仓库不分发固件。校验固件及下载的模块时，分别在对应目录执行以下命令。

```bash
echo '240ef2e991f1d089d8228ce11d92b66bfa4b3d7289ec4fee228b64a713024330  firmware.bin' | sha256sum -c -
sha256sum -c SHA256SUMS
modinfo -F vermagic ./facetimehd.ko
uname -r
```

确认 `vermagic` 第一列与当前内核版本一致。构建产物不含摄像头固件。
