# APKTool 解包、代码修改、重打包与验证过程说明

## 一、被测应用说明

本次练习选取开源 Android 示例应用 **HelloWorldSelfAware** 作为被测应用。该应用是一个轻量级 Hello World Android 应用，主要用于显示设备 Android 版本、API Level 等基础信息。由于该应用体积小、代码结构清晰、无复杂第三方依赖，适合作为 APKTool 解包、修改和重打包练习对象。

## 二、实验目的

本次练习的目标是熟悉 Android APK 的基本结构和 APKTool 的使用流程，掌握通过脚本自动完成 APK 解包、资源或 smali 代码修改、重新构建、签名以及安装验证的方法。为了保证过程可复现，本次练习将所有核心操作整理为脚本，并以小项目形式托管到 GitHub。

## 三、实验环境

实验环境主要包括：

- APKTool：用于 APK 解包与重打包；
- JDK / keytool：用于生成课程演示签名文件；
- Android SDK Build Tools：用于 `zipalign` 与 `apksigner`；
- Android Platform Tools：用于 `adb` 安装和验证；
- Python 3：用于自动修改 Manifest、资源文件和 smali 文件；
- curl：用于下载开源示例 APK。

## 四、脚本化实现过程

项目中将完整流程拆分为多个脚本：

1. `00_download_sample_apk.sh`：从 GitHub Release 下载开源示例 APK；
2. `00_check_env.sh`：检查本地是否已安装 APKTool、Java、keytool、adb 等工具；
3. `01_decode.sh`：调用 `apktool d` 对原始 APK 进行解包；
4. `02_patch.py`：自动修改解包后的资源与代码；
5. `03_build.sh`：调用 `apktool b` 重新构建 APK；
6. `04_sign.sh`：使用 `zipalign` 和 `apksigner` 对 APK 进行对齐与签名；
7. `05_verify_install.sh`：通过 adb 安装重打包后的 APK，并给出验证命令；
8. `run_all.sh`：串联上述步骤，实现一键执行。

## 五、具体修改内容

本次练习进行了三类可验证修改：

第一，修改应用名称。脚本会查找 `res/values/strings.xml` 中的 `app_name` 字段，并将其修改为 `HelloWorld-Repacked`。该修改可以在安装后的桌面图标名称中直接观察到。

第二，在 `AndroidManifest.xml` 中加入验证用的 `meta-data` 标记：

```xml
<meta-data
    android:name="apktool.repack.demo"
    android:value="modified_by_script" />
```

该修改用于证明脚本确实对解包后的 Manifest 文件进行了修改。

第三，脚本会尝试自动定位 Launcher Activity 对应的 smali 文件，并在 `onCreate()` 方法中插入一条 `Log.d` 日志：

```text
APKTOOL_REPACK_DEMO: HelloWorldSelfAware APK modified and repacked successfully
```

应用启动后，可以通过 `adb logcat` 检查该日志是否出现。

## 六、运行命令

首先复制配置文件：

```bash
cp config.example.env config.env
```

然后执行一键脚本：

```bash
bash scripts/run_all.sh
```

若本地不存在 `apk/HelloWorldSelfAware.apk`，脚本会自动尝试从 GitHub Release 下载。脚本执行完成后，会在 `output/` 目录中生成重打包并签名后的 APK：

```text
output/HelloWorldSelfAware_modified_signed.apk
```

## 七、验证方法

连接手机或启动模拟器后，执行：

```bash
bash scripts/05_verify_install.sh
```

安装成功后，可以通过以下方式验证：

1. 查看桌面应用名称是否变为 `HelloWorld-Repacked`；
2. 启动应用后执行：

```bash
adb logcat -d | grep APKTOOL_REPACK_DEMO
```

如果能看到对应日志，说明 smali 代码修改已经生效。如果没有看到日志，但应用名称和 Manifest 标记已变化，也能说明资源和 Manifest 修改、重打包、签名、安装流程已经完成。

## 八、结果总结

通过本次练习，完成了对 HelloWorldSelfAware 应用 APK 的解包、资源修改、Manifest 修改、smali 代码插桩、重打包、签名和安装验证。整个过程被封装为可复现脚本，并整理为一个小型 GitHub 项目。该项目能够较好地展示 APKTool 在 Android 应用分析与课程实验中的基本使用流程，也为后续移动应用测试、安全分析和自动化验证提供了基础。
## 九、项目托管地址

本次练习对应的 GitHub 项目地址为：

```text
https://github.com/Ropzrz/apktool-repack-helloworld
```

