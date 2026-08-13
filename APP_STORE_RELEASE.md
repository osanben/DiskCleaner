# DiskCleaner 上架流程

## 先确认发行渠道

当前版本可以直接访问当前用户目录下的缓存目录，并清理多个应用容器。这种“全盘扫描用户缓存”的能力适合走 **Developer ID + 公证 + DMG 直分发**。

如果目标是 **Mac App Store**，必须先做一次沙盒化改造：Mac App Store 要求启用 App Sandbox，而当前代码使用 `NSHomeDirectory()` 直接扫描 `~/Library`、其他应用容器、`~/.npm` 等目录；启用沙盒后这些路径不会继续拥有当前的无条件读写权限。需要改成“用户通过 Open Panel 选择目录 + security-scoped bookmark 持久授权”，并重新设计可扫描目录清单。参考：[App Sandbox](https://developer.apple.com/documentation/security/app-sandbox) 和 [访问沙盒外文件](https://developer.apple.com/documentation/security/accessing-files-from-the-macos-app-sandbox)。

## Mac App Store 路线

1. 注册 Apple Developer Program。个人账号需要开启双重认证；组织账号还需要法定实体、D‑U‑N‑S 编号和组织网站。会员费和地区价格以 Apple 注册页面为准：[加入 Apple Developer Program](https://developer.apple.com/programs/enroll/)。

2. 在 Certificates, Identifiers & Profiles 中创建 App ID，例如 `com.yourcompany.diskcleaner`，并准备 Mac App Distribution/Apple Distribution 签名能力。把 `scripts/build_app.sh` 里的 `com.example.DiskCleaner` 替换为最终 Bundle ID，且 App Store Connect 中的 Bundle ID 必须完全一致。

3. 建议把当前 Swift Package 接入一个 Xcode macOS App 工程，配置：

   - `CFBundleIdentifier`：最终 Bundle ID
   - `MARKETING_VERSION`：如 `1.0.0`
   - `CURRENT_PROJECT_VERSION`：如 `1`，之后每次上传必须递增
   - `LSMinimumSystemVersion`：当前项目为 macOS 13.0
   - App Sandbox：开启，并只声明实际需要的最小文件权限
   - `NSHumanReadableCopyright`：版权信息
   - App Icon：使用项目里的 `Resources/AppIcon.png`

4. 完成沙盒改造后，在真实用户目录上测试扫描、授权、删除、取消、权限不足和中断恢复。不要在未改造前给当前版本加 App Sandbox；否则扫描结果会大量变成“未找到”，清理也会失败。

5. 在 App Store Connect 创建 macOS App，填写名称、描述、关键词、分类、价格与税务、可用地区、隐私营养标签、支持网址、营销网址、隐私政策网址，以及中文和英文的截图。Apple 的截图上传说明见：[上传 App 预览和截图](https://developer.apple.com/help/app-store-connect/manage-app-information/upload-app-previews-and-screenshots)。

6. 用 Xcode Archive 并上传，或使用 Transporter 上传 `.pkg`/构建产物。Apple 支持通过 Xcode、Transporter、altool 或 API 上传；首次上传后要等待构建处理完成：[上传构建版本](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/)。

7. 在 TestFlight 做内部测试，再邀请外部测试者。Mac TestFlight 需要用 Xcode 13 或更高版本构建；首次外部测试构建可能需要 Beta App Review：[TestFlight 概览](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/)。

8. 在 App Store Connect 的版本页选择一个已处理完成的 Build，完成出口合规问题和审核备注，选择手动或自动发布，然后提交审核：[选择要提交的构建](https://developer.apple.com/help/app-store-connect/manage-builds/choose-a-build-to-submit/)。

9. 审核通过后发布。Apple 的总体流程是选择构建、设置价格/地区、提交审核、处理审核反馈并发布：[发布到 App Store](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/overview-of-publishing-your-app-on-the-app-store)。

## 当前项目可以直接使用的打包命令

```bash
./scripts/build_app.sh
```

该命令会生成：

```text
build/DiskCleaner.app
```

当前脚本默认生成未签名 App，仅用于本机验证。正式发行时需要使用你的签名身份：

```bash
CODESIGN_IDENTITY="Apple Distribution: Your Company (TEAMID)" ./scripts/build_app.sh
```

这一步不能替代 App Store 路线所需的沙盒权限、Provisioning Profile、Archive 和上传流程。

## 如果保持当前“清理用户缓存”能力

建议走 Developer ID 直分发：

1. 使用 Developer ID Application 签名，并启用 Hardened Runtime。
2. 生成 ZIP 或 DMG。
3. 使用 `xcrun notarytool submit` 提交公证，等待成功。
4. 使用 `xcrun stapler staple` 把公证票据嵌回 App。
5. 在一台未安装开发环境的 Mac 上测试 Gatekeeper、首次启动、删除权限和升级。

这个渠道不受 Mac App Store 的 App Sandbox 发布要求限制，但仍然需要清晰的权限说明、稳定的签名和公证。Apple 对 Mac App Store 与站外分发的区别见：[macOS 分发方式](https://developer.apple.com/macos/distribution/)。

## 上架前清单

- [ ] Bundle ID 已从 `com.example.DiskCleaner` 换成你的正式 ID
- [ ] 版本号和 Build 号已设置，且后续 Build 号递增
- [ ] 沙盒版已完成目录授权改造（Mac App Store 路线）
- [ ] 扫描、筛选、当前选项卡删除、多语言、权限失败均已测试
- [ ] 中文/英文应用名、描述、关键词、截图和支持网址已准备
- [ ] 隐私营养标签、出口合规和审核备注已填写
- [ ] TestFlight 内测通过，应用包在干净 Mac 上能启动
- [ ] 已选择正确 Build 并提交 App Review
