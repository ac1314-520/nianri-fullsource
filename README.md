# 念日 · NianRi — iOS 原生源码工程

这是一个完整的 SwiftUI Xcode 工程骨架，包含 `.xcodeproj`、Swift 源码和 Info.plist。目标是 iPhone/iPad，最低部署版本设为 iOS 17，可在支持目标系统 SDK 的 Xcode 中调整为 iOS 27 SDK 编译。

## 已实现模块
- 首页：最近纪念日、下一项倒计时、快速入口
- 纪念日：新建、编辑、搜索、删除、分类、正/倒计时
- 纪念日详情：文字记录、照片导入与本地展示、照片删除、本地音频导入和播放
- 手帐：每日心情、标题、日记记录和删除
- 回忆：纪念日文字、照片数量、音乐标记汇总
- 我的：系统身份验证入口、本地通知授权入口、JSON 文字数据备份/恢复
- 本地 JSON 数据与媒体文件保存在 App Documents/NianRi，无服务器请求、无账号、无分析 SDK
- 自动跟随系统浅色/深色外观

## 如何编译成 IPA
1. 在 Mac 上用 Xcode 打开 `NianRi.xcodeproj`。
2. 选中 `NianRi` target，将 `PRODUCT_BUNDLE_IDENTIFIER` / Bundle Identifier 改为你自己的唯一 ID（不能保留 com.example）。
3. 在 Signing & Capabilities 中选择你自己的 Team，确认签名配置。
4. 将 Deployment Target 保持为设备支持的版本；使用对应 Xcode SDK 编译。
5. 连接设备或选模拟器先 Build & Run 测试。
6. 需要 IPA 时选择 Any iOS Device (arm64) → Product → Archive → Distribute App，按你的签名/分发方式导出，再用全能签安装。

## 重要注意
- 本工程未在此环境中运行 Xcode 编译或真机测试；不同 Xcode 版本可能要求调整工程设置。
- iOS 27 的 SDK/签名能力取决于 Apple 当前发布的 Xcode 版本；项目最低系统版本暂设 iOS 17，以便兼容较多设备。
- Face ID 入口当前执行系统身份验证，但尚未在 App 每次进入前实现强制锁屏门禁；若要正式启用，应增加启动锁屏和后台回前台锁定逻辑。
- 本版本 JSON 备份恢复纪念日与日记文字数据；照片和音乐文件需另行备份，不能只依靠 JSON 文件恢复媒体。
- 本地通知目前包含权限申请入口，尚未实现每条纪念日自动排程通知。
- 照片以 JPEG 压缩后保存在应用沙盒；卸载 App 会清除本地数据，请定期备份。
