# 我的圣诞树 🎄 Christmas Tree App

深蓝圣诞夜 + 暖金灯光的优雅高级风圣诞树 App（iOS 17+，SwiftUI，零第三方依赖）。

树上可以挂带名字的挂饰，自己设计每一样东西：挂饰形状、颜色、灯光、名字牌样式。点名字牌看心愿，点树顶星星许愿，每天点亮一盏灯，倒数到圣诞节。

> UI 方向已确认：第三版——深蓝圣诞夜、暖金灯光、茂盛的树，不要可爱卡通粉色风。

## 功能清单（v1）

| 功能 | 说明 |
|---|---|
| 漂亮的圣诞树 | SwiftUI 手绘分层松枝、积雪、发光金星、暖金灯串呼吸闪烁、飘雪、挂饰轻摇 |
| 挂带名字的挂饰 | 木牌 / 圆角 / 手写三种名字牌，挂饰可拖动到树上任意位置，点开可编辑、删除 |
| 自定义 | 挂饰形状（星星 / 圆球 / 铃铛 / 雪花）、颜色（绯红 / 暖金 / 香槟 / 墨绿 / 雪白）、灯光效果（暖白 / 彩色 / 闪烁）、名字牌样式、数量、闪烁速度 |
| 许愿祝福 | 点名字牌弹出该人的心愿 / 祝福，可编辑；点树顶星星许下我的心愿 |
| 圣诞倒计时 + 点亮仪式 | 距 2026-12-25 的天数，每天可点亮一盏灯（共 25 盏，每天一次） |
| 照片挂饰 | 用 PhotosPicker 把照片放进金色圆球挂饰（本地压缩保存） |
| 分享 | 用 ImageRenderer 生成圣诞贺卡 / 壁纸图片，用 ShareLink 分享给家人朋友 |
| 氛围 | 摇一摇飘雪、灯光开关、飘雪开关 |

数据全部存在本地（UserDefaults / JSON），无后端、无账号、无联网。

**v1 明确不做：** 家人共享树（需要后端 / CloudKit 多人同步），留作 v2。

## 项目结构

```
christmas-tree-app/
├── ChristmasTreeApp.xcodeproj/     # 手写 project.pbxproj，可用 xcodebuild 编译
├── ChristmasTreeApp/
│   ├── ChristmasTreeAppApp.swift  # App 入口
│   ├── Models.swift                # Ornament / TreeSettings / TreeStore（本地保存）
│   ├── Theme.swift                 # 深蓝+暖金配色、磨砂卡片、飘雪、光斑
│   ├── TreeView.swift              # 手绘圣诞树、灯串、挂饰（可拖动）
│   ├── ContentView.swift           # 主界面（添加 / 设计 / 分享）
│   ├── CustomizeView.swift         # 自定义面板
│   ├── AddOrnamentView.swift       # 挂名字 + 照片挂饰
│   ├── WishView.swift              # 点名字牌看心愿 + 点星星许愿
│   ├── CountdownView.swift         # 倒计时 + 点亮仪式
│   ├── ShareCardView.swift         # 贺卡生成 + 分享
│   ├── Info.plist
│   └── Assets.xcassets/            # AppIcon（深蓝底 + 金星）+ AccentColor
└── .github/workflows/ios.yml       # 云端 Mac 编译未签名 .ipa
```

Bundle ID：`com.chuan.christmastree`，最低 iOS 17.0。

## 推送到 GitHub（仓库名：christmas-tree-app）

> 先在 GitHub 上新建一个空仓库，名字就叫 **`christmas-tree-app`**（不要勾选 README / .gitignore / license，让它保持空仓库）。

然后在本地项目目录执行（把 `<用户名>` 换成你的 GitHub 用户名）：

```bash
cd christmas-tree-app
git init
git add .
git commit -m "Christmas Tree App v1"
git branch -M main
git remote add origin https://github.com/<用户名>/christmas-tree-app.git
git push -u origin main
```

## 下载未签名 .ipa

1. 推送后打开 GitHub 仓库 → **Actions** 标签页 → 等 `Build unsigned IPA` 跑完（约几分钟）。
2. 点进那次运行 → 最下方 **Artifacts** → 下载 `ChristmasTreeApp-unsigned`。
3. 解压得到 `ChristmasTreeApp-unsigned.ipa`（未签名，不能直接安装，需要下一步自签名）。

也可以在 Actions 页面点 **Run workflow** 手动触发一次。

## 自签名安装（简述）

本项目只负责在云端 Mac 上编出**未签名**的 `.ipa`，签名由你自己解决，常见办法：

- 用 **AltStore / Sideloadly** + 自己的 Apple ID 自签名后安装到 iPhone（免费 Apple ID 签名约 7 天有效，到期重签一次）；
- 或在有 Apple 开发者账号的 Mac / Xcode 上用自己的证书重签。

具体用哪种工具、怎么操作，按你已有的签名方案来即可，不需要改代码。

## 本地开发（有 Mac 时）

```bash
open ChristmasTreeApp.xcodeproj
```

选一台 iPhone 真机或模拟器运行即可。无 Mac 时请走上面的 GitHub Actions 路线。

## 验证说明（诚实版）

- 本机是 Linux、没有 Xcode，**没有真正跑过 `xcodebuild`**，无法保证一次编译通过。
- 已做的检查：全部 Swift 文件的括号 / 结构人工核对、文件与 `project.pbxproj` 引用逐一对齐、`Info.plist` / `Assets.xcassets` / `ios.yml` 用 Python 做了 JSON / YAML / plist 格式校验、AppIcon PNG 真实生成。
- 首次在 GitHub Actions 上编译如报错，请把 Actions 日志贴回来，按报错逐项修（最可能出问题的地方见下）。
- 已知风险点：`project.pbxproj` 是手写的（非 Xcode 生成），`ImageRenderer` / `PhotosPicker` / `TimelineView` / `ShareLink(item: Image)` 等 API 的细节、以及摇一摇桥接（`ShakeViewController` 成为 first responder）都需要在真机 / 云端 Mac 编译时验证；已修掉三处明显风险：装饰球改用带 `id` 的结构体（元组不能做 `ForEach` 的 id）、拖动手势不再传 `nil`、提示条不再用 `UIScreen.main` 定位。
