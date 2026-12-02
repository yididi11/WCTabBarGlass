# 微信底栏玻璃

一款自定义微信底栏外观的 iOS 插件。底栏采用悬浮胶囊样式，保留微信原有的图标、文字和未读角标。

## 功能

- 在支持的环境中使用系统原生液态玻璃，其他环境使用仿玻璃效果。
- 可调整模糊程度和底色强度，适配浅色与深色模式。
- 点击标签或在底栏上左右滑动即可切换页面。

## 使用

安装后重启微信，用两根手指同时长按底栏约半秒，即可打开设置。插件默认关闭，开启后可以实时调整效果。

## 编译

在 macOS 上安装 Theos，配置 iOS SDK 和 `THEOS` 环境变量，在项目根目录运行以下命令生成 Rootless 安装包。

```bash
make clean package FINALPACKAGE=1
```

构建 RootHide 版本时，将 `THEOS` 指向 RootHide 版 Theos，再运行以下命令。安装包均输出到 `packages/`。

```bash
make clean package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=roothide
```

## 声明

- 本项目采用 [MIT](LICENSE) 许可证。
- 仅用于学习研究，如有侵权请联系作者删除。
