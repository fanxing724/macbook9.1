<!-- fanxing-style:start -->
<picture>
  <source media="(prefers-color-scheme: light)" srcset="https://fanxing724.github.io/new-make/fanxing724/projects/macbook9.1/cover.light.svg">
  <img alt="MacBook 9,1 · 修复手记" src="https://fanxing724.github.io/new-make/fanxing724/projects/macbook9.1/cover.svg" width="100%">
</picture>

**旧设备的下一页，写在一次次排查里。**

让一台旧 MacBook 继续工作，需要一点耐心，也需要保留证据。这里记录系统、驱动与硬件的排查过程；实验成功与否，以实际使用结果为准。

<sub>番星 / 星轨手记 · <a href="https://fanxing724.github.io/new-make/fanxing724/projects/style.html">风格样板</a> · <a href="https://fanxing724.github.io/">个人小站</a></sub>
<!-- fanxing-style:end -->

# MacBook9,1 · Linux 硬件修复手记

2016 款 12 英寸 MacBook 的驱动、配置和验证记录。当前系统为 Fedora 45。

| 系统 | 从这里开始 |
| --- | --- |
| [Fedora 45](fedora-45/) | [硬件状态](fedora-45/README.md#硬件状态) · [扬声器](fedora-45/audio.md) · [中文虚拟终端](fedora-45/README.md#中文虚拟终端) · [摄像头构建](fedora-45/README.md#摄像头构建) |
| [Ubuntu 26.04](ubuntu/) | [扬声器](ubuntu/docs/ubuntu26.04-audio-fixed.md) · [蓝牙](ubuntu/docs/ubuntu26.04-bluetooth.md) · [摄像头](ubuntu/docs/ubuntu26.04-camera.md) · [下载与校验文件](ubuntu/downloads/) |
| [Ubuntu 24.04](ubuntu/docs/ubuntu24.04-history.md) | 早期驱动安装和排查记录 |

运行脚本前，先用 `cat /etc/os-release` 和 `uname -r` 核对发行版与内核版本。Ubuntu 文档中的相对路径以 `ubuntu/` 为起点。请勿在 Fedora 上直接安装 Ubuntu 的内核模块。
