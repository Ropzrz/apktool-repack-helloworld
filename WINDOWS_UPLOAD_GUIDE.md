# Windows 下上传到 GitHub 的操作说明

本项目的远程仓库地址：

```text
https://github.com/Ropzrz/apktool-repack-helloworld.git
```

## 一、准备 Git

如果电脑没有安装 Git，先安装 Git for Windows。安装完成后，在项目文件夹空白处右键，选择 **Open Git Bash here**。

## 二、上传项目

在 Git Bash 中依次执行：

```bash
git init
git add README.md WINDOWS_UPLOAD_GUIDE.md config.example.env scripts docs .gitignore
git commit -m "Add APKTool repack workflow"
git branch -M main
git remote add origin https://github.com/Ropzrz/apktool-repack-helloworld.git
git push -u origin main
```

如果执行 `git push` 时弹出浏览器登录 GitHub，正常登录并授权即可。

如果提示 `remote origin already exists`，执行：

```bash
git remote set-url origin https://github.com/Ropzrz/apktool-repack-helloworld.git
git push -u origin main
```

如果提示没有配置用户名和邮箱，执行：

```bash
git config --global user.name "Ropzrz"
git config --global user.email "你的GitHub邮箱"
```

然后重新执行 `git commit` 和 `git push`。

## 三、不要上传的内容

不要上传以下内容：

```text
apk/
output/
keystore/
decoded/
config.env
```

这些内容已经写入 `.gitignore`，正常使用上面的 `git add` 命令不会上传。

## 四、运行脚本

Windows 推荐使用 Git Bash 执行脚本：

```bash
cp config.example.env config.env
bash scripts/run_all.sh
```

如果缺少 apktool、adb、zipalign 或 apksigner，需要先安装 Android SDK Platform Tools / Build Tools，并把对应路径加入系统环境变量。
