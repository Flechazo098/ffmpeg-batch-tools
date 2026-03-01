@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title 图片格式转换

if "%~1"=="" (
    echo 请将文件拖到此脚本上！
    pause
    exit /b
)

echo ==========================================
echo 请输入目标格式后缀 (例如: jpg, png, webp, bmp)
echo ==========================================
set /p targetExt=目标格式: 

:loop
if "%~1"=="" goto end
echo 正在转换 "%~nx1" 为 %targetExt% ...

ffmpeg -i "%~1" -q:v 2 "%~dp1%~n1.%targetExt%" -y

shift
goto loop

:end
echo.
echo 全部转换完成！
pause