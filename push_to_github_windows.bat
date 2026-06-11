@echo off
chcp 65001 >nul
echo Uploading APKTool project to GitHub...

git --version >nul 2>nul
if errorlevel 1 (
  echo Git is not installed or not added to PATH.
  echo Please install Git for Windows first: https://git-scm.com/download/win
  pause
  exit /b 1
)

git init
git add README.md WINDOWS_UPLOAD_GUIDE.md config.example.env scripts docs .gitignore push_to_github_windows.bat
git commit -m "Add APKTool repack workflow"
git branch -M main
git remote add origin https://github.com/Ropzrz/apktool-repack-helloworld.git 2>nul
if errorlevel 1 (
  git remote set-url origin https://github.com/Ropzrz/apktool-repack-helloworld.git
)
git push -u origin main

echo Done. Open: https://github.com/Ropzrz/apktool-repack-helloworld
pause
