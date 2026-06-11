# HelloWorldSelfAware APKTool 解包、修改与重打包脚本项目

本项目用于完成课程作业：选取一个开源 Android 示例应用作为被测应用，使用 APKTool 完成 APK 解包、代码/资源修改、重打包、签名与安装验证，并将过程脚本化后托管到 GitHub。

被测应用采用 **HelloWorldSelfAware**，这是一个 MIT 许可的开源 Android Hello World 示例应用，体积小、依赖少，适合用于 APKTool 解包和重打包练习。

> 说明：本项目仅用于课程实验和自己拥有授权的 APK 分析与修改，不用于破解、绕过付费、移除安全机制或重新分发第三方商业应用。

## 1. 项目目标

通过脚本自动完成以下流程：

1. 从 GitHub Release 下载示例 APK；
2. 使用 `apktool d` 解包原始 APK；
3. 修改解包后的资源与代码：
   - 修改应用显示名称为 `HelloWorld-Repacked`；
   - 在 `AndroidManifest.xml` 中加入验证用 `meta-data` 标记；
   - 尝试向 Launcher Activity 的 smali `onCreate()` 中插入 `Log.d` 验证日志；
4. 使用 `apktool b` 重新打包 APK；
5. 使用 `zipalign` 和 `apksigner` 对 APK 进行对齐和签名；
6. 使用 `adb install` 安装，并通过应用名称或 logcat 结果验证修改生效。

## 2. 目录结构

```text
apktool_repack_helloworld_project/
├── apk/                                  # 自动下载/放置原始 APK，不提交到 Git
│   └── HelloWorldSelfAware.apk
├── docs/
│   └── report_section.md                 # 可直接放入作业报告的过程说明
├── keystore/                             # 自动生成课程演示签名文件，不提交到 Git
├── output/                               # 生成的 APK 输出目录，不提交到 Git
├── scripts/
│   ├── 00_download_sample_apk.sh          # 下载开源示例 APK
│   ├── 00_check_env.sh                    # 检查 apktool/java/keytool/adb 等环境
│   ├── 01_decode.sh                       # APK 解包
│   ├── 02_patch.py                        # 资源、Manifest、smali 修改
│   ├── 02_patch.sh                        # 调用 Python 修改脚本
│   ├── 03_build.sh                        # 重打包
│   ├── 04_sign.sh                         # zipalign + 签名
│   ├── 05_verify_install.sh               # 安装与验证提示
│   └── run_all.sh                         # 一键执行主流程
├── config.example.env                     # 配置模板
├── .gitignore
└── README.md
```

## 3. 环境要求

需要提前安装并能在命令行中调用：

- Java / JDK
- APKTool
- Android SDK Build Tools：`zipalign`、`apksigner`
- Android Platform Tools：`adb`
- Python 3
- curl

## 4. 使用方法

### 4.1 复制配置文件

```bash
cp config.example.env config.env
```

### 4.2 一键执行

```bash
bash scripts/run_all.sh
```

如果 `apk/HelloWorldSelfAware.apk` 不存在，脚本会先尝试从 HelloWorldSelfAware 的 GitHub Release 自动下载 APK。

执行成功后会生成：

```text
output/HelloWorldSelfAware_modified_signed.apk
```

### 4.3 安装与验证

连接 Android 手机或启动模拟器后执行：

```bash
bash scripts/05_verify_install.sh
```

验证方式：

1. 安装后桌面应用名称应变为 `HelloWorld-Repacked`；
2. 启动 App 后执行：

```bash
adb logcat -d | grep APKTOOL_REPACK_DEMO
```

若看到类似日志，说明 smali 修改已生效：

```text
APKTOOL_REPACK_DEMO: HelloWorldSelfAware APK modified and repacked successfully
```

## 5. GitHub 提交流程

初始化并提交：

```bash
git init
git add README.md config.example.env scripts docs .gitignore
git commit -m "Add APKTool repack workflow"
```

关联远程仓库并上传。本项目对应仓库地址为：`https://github.com/Ropzrz/apktool-repack-helloworld.git`

```bash
git branch -M main
git remote add origin https://github.com/Ropzrz/apktool-repack-helloworld.git
git push -u origin main
```

注意：不要提交原始 APK、重打包 APK、签名密钥等文件。`.gitignore` 已经默认忽略这些内容。

## 6. 作业提交说明建议

作业中可以附上：

- GitHub 仓库链接：https://github.com/Ropzrz/apktool-repack-helloworld；
- `README.md` 中的运行截图或命令输出截图；
- APKTool 解包截图；
- 修改 `strings.xml` / `AndroidManifest.xml` / smali 的截图；
- 重打包、签名成功截图；
- 安装后应用名称变化或 logcat 验证截图。
