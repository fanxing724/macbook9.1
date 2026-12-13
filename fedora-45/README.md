# MacBook9,1 · Fedora 45

[返回系统目录](../README.md) · 记录于 2026-12-14，内核 `7.2.11-300.fc45.x86_64`。

## 硬件状态

| 设备 | 本机检测结果 | 待验证 |
| --- | --- | --- |
| 内置音频 | 已加载 `snd_hda_codec_cs420x` | 左右声道播放 |
| 蓝牙 | 已加载 `hci_uart`，系统已识别 `hci0` | 配对与重连 |
| FaceTime HD | 未发现 `/dev/video*` 设备 | 构建驱动、加载固件、预览画面 |

## 中文虚拟终端

本机使用 KMSCON 和 [Noto Sans Mono CJK SC 字体配置](config/kmscon.conf)。通过 `Ctrl+Alt+F3` 切换到 TTY3，登录后执行以下命令检查显示效果。

```bash
printf '\u4e2d\u6587\u663e\u793a\u6d4b\u8bd5\n'
journalctl -b -u kmsconvt@tty3.service | grep font_freetype
```

第一行应显示“中文显示测试”。若日志仍显示旧字体，保存工作并退出 TTY3 后，从桌面终端执行 `sudo systemctl restart kmsconvt@tty3.service`。该操作会结束 TTY3 中的会话。字体配置仅处理显示，中文输入需单独配置。

## 摄像头构建

[构建工作流](../.github/workflows/camera-fedora45.yml) 固定了驱动源码版本和目标内核。修改 `fedora-45` 分支上的该工作流并推送即可触发构建。

[首次构建](https://github.com/fanxing724/macbook9.1/actions/runs/49131401841) 未进入编译阶段，暂无已验证的 Fedora 驱动包。成功后可从 Actions 下载构建产物，在解压目录中核对完整性和内核版本。

```bash
sha256sum -c SHA256SUMS
modinfo -F vermagic ./facetimehd.ko
uname -r
```

确认 `vermagic` 第一列与当前内核版本一致。构建产物不含摄像头固件。
