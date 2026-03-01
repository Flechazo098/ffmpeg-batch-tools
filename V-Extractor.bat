@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul
title 视频转音频

echo ==========================================
echo 请选择输出音频格式：
echo [1] MP3 高质量
echo [2] AAC 高质量
echo [3] OGG 高质量
echo ==========================================
set /p choice=请输入数字 [1-3]: 

:: ==========================
:: 批量处理循环
:: ==========================
:loop
if "%~1"=="" goto :end

set "input=%~1"
set "fname=%~dpn1"

echo ------------------------------------------
echo 正在处理: "%~nx1"

:: --------------------------
:: 模式 1：MP3 高质量
:: --------------------------
if "%choice%"=="1" (
    echo [模式1] MP3 高质量
    ffmpeg -i "%input%" -q:a 0 -map a "%fname%.mp3" -y
)

:: --------------------------
:: 模式 2：AAC 高质量
:: --------------------------
if "%choice%"=="2" (
    echo [模式2] AAC 高质量
    ffmpeg -i "%input%" -c:a aac -b:a 256k -map a "%fname%.m4a" -y
)

:: --------------------------
:: 模式 3：OGG 高质量
:: --------------------------
if "%choice%"=="3" (
    echo [模式3] OGG 高质量
    ffmpeg -i "%input%" -c:a libvorbis -q:a 10 -map a "%fname%.ogg" -y
)

:: --------------------------
:: 显示输出文件大小和耗时
:: --------------------------
for %%F in ("%fname%.*") do (
    echo 输出文件: %%~nxF
    for %%I in ("%%~fF") do (
        set size=%%~zI
        echo 文件大小: !size! bytes
    )
)

:: --------------------------
:: 处理下一文件
:: --------------------------
shift
goto loop

:end
echo.
echo ==========================================
echo 所有视频已转换完成！请查看输出文件。
echo ==========================================
pause
exit /b