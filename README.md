# Virtual Desktop Streamer 简体中文汉化补丁

为 Windows PC 端 **Virtual Desktop Streamer** 提供简体中文界面补丁。

> 当前主要针对 Virtual Desktop Streamer **1.34.21.0** 开发与测试。

## 功能

- 一键汉化 Virtual Desktop Streamer
- 自动寻找 `VirtualDesktop.Streamer.exe`
- 自动识别程序版本
- 修改前自动创建原版备份
- 汉化后生成详细日志
- 支持后续新版再次运行补丁
- 不依赖 Python、.NET Runtime 等额外运行环境

## 使用方法

1. 下载 Release 中的 `VD汉化补丁.exe`
2. 将 EXE 放到 Virtual Desktop Streamer 根目录，通常是：
   `C:\Program Files\Virtual Desktop Streamer\`
3. 关闭 Virtual Desktop Streamer
4. 双击 `VD汉化补丁.exe`
5. 程序会自动备份原版、执行汉化并生成日志。

原版备份文件会保存在同目录，并带有版本号，方便恢复。

## 兼容性

补丁采用文本特征匹配方式，而不是依赖固定文件偏移，因此不需要为每一个小版本单独制作 EXE。

但是，不能保证未来所有版本都能 100% 无修改使用。如果 Virtual Desktop 更换 UI 框架、资源结构、字符串编码或修改大量界面文本，需要更新翻译规则。

程序会把未匹配的项目写入 `VD汉化补丁.log`，不会因为找不到文本而盲目修改未知数据。

## 恢复英文原版

使用补丁前自动创建的 `.bak.<版本>` 文件即可恢复原版 `VirtualDesktop.Streamer.exe`。

## 安全说明

汉化会修改官方 EXE，因此原有数字签名不再有效。Windows Defender / SmartScreen 可能会提示文件来自未知发布者，这是修改后的预期现象。

请仅从本项目 GitHub Release 获取补丁，并自行检查 SHA-256。

## 免责声明

本项目是非官方第三方本地化工具，与 Virtual Desktop 官方开发者无关。使用前建议保留官方原版备份。

## 开源文件

- `VD汉化补丁.exe`：独立 Windows 补丁工具
- `VD汉化补丁.ps1`：核心补丁脚本
- `vd_patch_launcher.go`：启动器源码

欢迎提交 Issue / Pull Request 来补充新的翻译或适配新版本。
