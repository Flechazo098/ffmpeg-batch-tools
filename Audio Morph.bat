@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul
title 音频格式互转工具

:: -------------------------
:: 检查是否拖入文件
:: -------------------------
if "%~1"=="" (
    echo 请将音频文件拖入此脚本进行格式转换！
    pause
    exit /b
)

:: -------------------------
:: 用户输入目标格式
:: -------------------------
set /p targetFormat=请输入目标音频格式（支持 mp3 / m4a / ogg / wav）: 
set targetFormat=!targetFormat:~0,4!
echo 将转换为: !targetFormat!

:: -------------------------
:: 批量处理循环
:: -------------------------
:loop
if "%~1"=="" goto :end

set "input=%~1"
set "filename=%~n1"
set "output=%~dp1%filename%.!targetFormat!"

echo ------------------------------------------
echo 正在转换: "%~nx1" -> "%filename%.!targetFormat%"

:: -------------------------
:: 根据目标格式选择编码器
:: -------------------------
if /I "!targetFormat!"=="mp3" (
    ffmpeg -i "%input%" -codec:a libmp3lame -qscale:a 0 "%output%" -y
) else if /I "!targetFormat!"=="m4a" (
    ffmpeg -i "%input%" -c:a aac -b:a 256k "%output%" -y
) else if /I "!targetFormat!"=="ogg" (
    ffmpeg -i "%input%" -c:a libvorbis -q:a 10 "%output%" -y
) else if /I "!targetFormat!"=="wav" (
    ffmpeg -i "%input%" -c:a pcm_s16le "%output%" -y
) else (
    echo 不支持的格式: !targetFormat!，跳过文件
)

:: -------------------------
:: 显示输出文件大小
:: -------------------------
for %%F in ("%output%") do (
    echo 输出文件: %%~nxF
    echo 文件大小: %%~zF bytes
)

:: -------------------------
:: 处理下一个文件
:: -------------------------
shift
goto loop

:end
echo.
echo ==========================================
echo 所有文件已转换完成！
echo ==========================================
pause
exit /b