# 今天吃什么 · Eat What Today

**[▶ 在线预览（GitHub Pages）](https://rosun2004ls.github.io/eat-what-today/)** · [仓库地址](https://github.com/rosun2004ls/eat-what-today)

点一下，随机抽一道菜。共 374 道半小时内能做完的家常菜，附食材清单和做法，专治「今天吃什么」这个每日难题。

纯静态单页：无图片、无网络请求、断网可用，电脑和手机自适应；另有 Android APK 版本。

直接用浏览器打开 index.html 即可离线使用。页面内嵌 10 类、374 道文字菜谱，无图片。

选择分类或搜索菜名，点击菜名查看原料、用量、步骤和提示。点击「返回菜谱」或按 Esc 关闭详情，保留筛选条件。「抽一道」和「换一道」从当前结果中随机选择。焦点在页面正文时也可以按空格键抽菜。

数据取自 [Anduin2017/HowToCook](https://github.com/Anduin2017/HowToCook/tree/060a7433067336951686c23c9c9c0cf0bc87a32b/dishes)（Unlicense），排除了模板和图片。

使用 Node.js 22 运行 npm test 可检查菜谱数据和示例模块。

## 打包成 Android APK

`android-build/` 是一个极简 WebView 壳工程：单 Activity 加载 `assets/index.html`，锁竖屏、状态栏同色、不申请网络权限。

依赖 Android SDK build-tools 29.0.2、platforms/android-26 与 JDK 8（无需 Gradle / Android Studio）：

```powershell
pwsh -File android-build/build.ps1
```

脚本会自动把根目录的 `index.html` 同步进 assets，依次执行 aapt2 → javac → d8 → zipalign → apksigner，产物为根目录的 `今天吃什么.apk`（约 0.27 MB）。

`android-build/eatwhat.keystore` 是自签密钥（口令 `eatwhat123`），已被 .gitignore 排除，请自行备份：丢失后无法再用同一包名覆盖安装。
