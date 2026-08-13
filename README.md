# DiskCleaner — macOS 磁盘清理工具

轻量原生 SwiftUI 桌面应用，扫描并清理开发缓存、浏览器缓存、Xcode 构建产物等。

## 快速启动

双击桌面上的 **「启动 DiskCleaner.command」**，或在终端执行：

```bash
cd ~/Desktop/DiskCleaner
./scripts/run.sh
```

首次运行会编译（约 30 秒～2 分钟），之后启动很快。

## 功能

- 显示磁盘总容量 / 已用 / 可用
- 分类扫描常见可清理目录（安全 / 谨慎 / 大项）
- 勾选后一键清理，默认推荐安全项；清理只作用于当前选项卡
- 下载文件夹仅统计、禁止误删
- 右键可在 Finder 中打开路径
- 支持跟随系统、简体中文、English 三种语言
- 内置 DiskCleaner macOS 应用图标

## 打包应用

```bash
./scripts/build_app.sh
```

输出为 `build/DiskCleaner.app`。未设置 `CODESIGN_IDENTITY` 时生成未签名包，仅适合本机验证。

## 上架

完整的 Mac App Store / Developer ID 分发流程，以及当前版本的 App Sandbox 注意事项，见 [APP_STORE_RELEASE.md](APP_STORE_RELEASE.md)。

## 安全说明

- 只操作当前用户目录（`~` 下）
- 不会修改 macOS 系统只读分区
- 「大项」如模拟器、DeviceSupport、Docker、Android SDK 需手动勾选
- 清理后首次编译/打开网页可能稍慢（缓存重建）

## 企业微信

已内置企微清理项（分类「企业微信」）：

| 项 | 默认 | 说明 |
|----|------|------|
| CEF 浏览器缓存 `cefcache` | 勾选 | 安全 |
| 各企业 Profile `Caches` | 勾选 | 安全，不含聊天 |
| WeMail / Wedoc 缓存 | 勾选 | 安全 |
| 日志 / Temp / UpgradeBeta | 勾选 | 安全 |
| Publishsys 资源包 | 不勾选 | 谨慎 |
| 账号 Backup | 不勾选 | 谨慎 |
| Messages1 聊天媒体 | **禁止勾选** | 仅展示体积，防误删 |

清理前建议**完全退出企业微信**。

## 你这台机器上较大的可清理项（扫描快照）

| 大小 | 路径 | 建议 |
|------|------|------|
| ~26 GB | CoreSimulator | 大项，可用 `xcrun simctl delete unavailable` |
| ~14 GB | Chrome Service Worker 缓存 | 安全 |
| ~9 GB | Gradle caches | 谨慎 |
| ~8 GB | Xcode iOS DeviceSupport | 大项 |
| ~7 GB | Xcode DerivedData | 谨慎（推荐清） |
| ~7 GB | ~/.npm | 安全 |
| ~4 GB | Docker Data | 大项，优先 `docker system prune` |
| ~4 GB | ~/.m2/repository | 谨慎 |

数据盘曾接近 **97% 满**、仅约 **13 GB** 可用，建议优先清理「安全」+ DerivedData + 旧模拟器。
