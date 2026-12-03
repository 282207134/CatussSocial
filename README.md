# Catuss Social

Catuss 是一个 Android 优先的 Flutter 社交 App。界面来自 Pixso 的《Catuss - Social App UI Kit》，覆盖 `Design` 页的 51 个画板。项目使用样式指南中的 Lato 字体和色板，以及从设计稿提取的插画、照片和头像。

## 主要界面

以下图片均来自 Flutter 应用在 Android 模拟器上的实际运行。点击图片可查看原尺寸。[全部 51 张截图与 Pixso 画板索引](docs/SCREENS.md)

| 首页动态 | 搜索发现 | 个人主页 |
| --- | --- | --- |
| <a href="docs/screenshots/13-home.png"><img src="docs/screenshots/13-home.png" alt="首页动态" width="220"></a> | <a href="docs/screenshots/15-search.png"><img src="docs/screenshots/15-search.png" alt="搜索发现" width="220"></a> | <a href="docs/screenshots/14-profile.png"><img src="docs/screenshots/14-profile.png" alt="个人主页" width="220"></a> |

| 创作预览 | 私信列表 | 聊天 |
| --- | --- | --- |
| <a href="docs/screenshots/19-capture-post.png"><img src="docs/screenshots/19-capture-post.png" alt="创作预览" width="220"></a> | <a href="docs/screenshots/22-direct.png"><img src="docs/screenshots/22-direct.png" alt="私信列表" width="220"></a> | <a href="docs/screenshots/49-chat.png"><img src="docs/screenshots/49-chat.png" alt="聊天" width="220"></a> |

## 可体验的流程

| 模块 | 本地操作 |
| --- | --- |
| 引导与账户 | 浏览引导、登录、注册、显示密码、体验找回密码和验证码流程 |
| 动态与个人主页 | 浏览动态、点赞、收藏、评论、关注、编辑显示名称、查看归档和通知 |
| 搜索 | 浏览图片、搜索账号，切换 Top、Account、Tags、Places 分类 |
| 内容创作 | 切换 Post、Story、Live，选择内置媒体、预览滤镜和贴纸、编辑文案并发布到本地动态 |
| 私信 | 搜索会话、发送文字和内置照片、调整静音状态、体验视频通话预览 |

发布、点赞、收藏、关注和消息保存在应用内存中，进程重启后重置。账户校验、验证码、媒体播放、直播和视频通话均使用本地演示数据。相册由内置设计素材组成。

## 项目结构与架构

```text
CatussSocial/
├── lib/
│   ├── main.dart              # Flutter 入口
│   └── src/
│       ├── app.dart           # 应用主题、路由与本地状态
│       ├── catalog.dart       # 51 个画板、路由和演示数据
│       ├── ui.dart            # 色板、页面容器、按钮、表单和导航
│       ├── auth.dart          # 引导、登录、注册和验证
│       ├── community.dart     # 动态、个人主页、搜索和通知
│       ├── media.dart         # 创作、相册、编辑、故事和直播预览
│       └── messages.dart      # 会话、聊天、设置和通话预览
├── assets/
│   ├── fonts/                # Lato 字重与 OFL 许可
│   └── images/               # Pixso 插画、照片与头像
├── android/                   # Android 宿主与 Gradle 配置
├── test/                      # 逐画板渲染和流程验证
├── tool/capture_screens.py    # 复用已连接 Android 设备截图
└── docs/
    ├── SCREENS.md             # 画板、路由与截图索引
    └── screenshots/           # 运行中的 Flutter 界面
```

`Screen` 将 Pixso 节点映射到命名路由。应用按功能组织 Widget，同一流程的空态、填写态、弹层和分栏状态共用组件。页面通过 `SocialScope` 读取 `SocialState`，由 `ChangeNotifier` 通知关注、动态和消息的变更。表单输入、展开状态和媒体工具选择由各页面管理。运行时只使用 Flutter SDK。

## 本地运行

使用 Flutter 3.47.7、Dart 3.13.5 及已连接的 Android 设备。示例中的设备 ID 是本次使用的 Android 11 x64 模拟器。

```powershell
flutter pub get
flutter devices
flutter run -d emulator-5554
```

引导页可点击 **Skip**，随后输入 `demo@catuss.app` 和至少六位字符的密码。验证页可使用四位演示码 `7648`。

## 验证与重拍

已通过 `flutter analyze` 和 53 项 Flutter 测试，覆盖 51 个画板的渲染以及登录、搜索、发送私信和发帖流程。截图使用已有的 Android 11 x64 模拟器 `emulator-5554`，并在该模拟器上验证了从首页打开私信、进入会话和发送文字。

```powershell
flutter analyze
flutter test --concurrency=1
flutter build apk --release --target-platform android-x64
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" -s emulator-5554 install -r build/app/outputs/flutter-apk/app-release.apk
python tool/capture_screens.py --device emulator-5554
```

截图脚本按画板使用 390 逻辑像素宽度与对应高度，输出 2 倍 PNG。结束后恢复设备原有的尺寸、密度和软键盘设置。使用 `--route home` 可单独重拍某个界面。
