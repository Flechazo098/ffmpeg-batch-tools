@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul
title 视频压缩工具

:: ==========================
:: 模式说明菜单
:: ==========================
echo ==========================================
echo [1] NVENC HEVC 高质量 (高画质, 速度快, 输出体积适中)
echo [2] NVENC HEVC 平衡型 (最快速度, 输出体积略小)
echo [3] CPU x265 极致压缩 (慢, 压缩比略高, 画质很好)
echo [4] CPU x265 高速模式 (体积最小, 压缩比最高, 速度中等)
echo [5] NVENC H.264 万用格式 (兼容性最高, 输出体积大, 速度快)
echo [6] CPU x264 高压缩 (体积适中, 画质很好, 速度中等)
echo ==========================================
set /p choice=请选择压缩模式 [1-6]: 

:loop
if "%~1"=="" goto end
set "file=%~1"
set "fname=%~dpn1"
echo ------------------------------------------
echo 正在处理: "%~nx1"

:: --------------------------
:: 模式 1：NVENC HEVC 高质量
:: --------------------------
if "%choice%"=="1" (
    echo [模式1] NVENC HEVC 高质量
    ffmpeg -i "%file%" -c:v hevc_nvenc -preset p7 -profile:v main -rc vbr -cq 28 -b:v 0 -pix_fmt yuv420p -c:a aac -b:a 128k -tag:v hvc1 -movflags +faststart "%fname%_hevc_p7.mp4" -y
)

:: --------------------------
:: 模式 2：NVENC HEVC 平衡型
:: --------------------------
if "%choice%"=="2" (
    echo [模式2] NVENC HEVC 平衡型
    ffmpeg -i "%file%" -c:v hevc_nvenc -preset p4 -profile:v main -rc vbr -cq 30 -b:v 0 -pix_fmt yuv420p -c:a aac -b:a 128k -tag:v hvc1 -movflags +faststart "%fname%_hevc_p4.mp4" -y
)

:: --------------------------
:: 模式 3：CPU x265 极致压缩
:: --------------------------
if "%choice%"=="3" (
    echo [模式3] CPU x265 极致压缩
    ffmpeg -i "%file%" -c:v libx265 -crf 24 -preset medium -pix_fmt yuv420p -c:a aac -b:a 128k -tag:v hvc1 -movflags +faststart "%fname%_x265_cpu.mp4" -y
)

:: --------------------------
:: 模式 4：CPU x265 高速模式
:: --------------------------
if "%choice%"=="4" (
    echo [模式4] CPU x265 高速模式
    ffmpeg -i "%file%" -c:v libx265 -crf 26 -preset fast -pix_fmt yuv420p -c:a aac -b:a 128k -tag:v hvc1 -movflags +faststart "%fname%_x265_fast.mp4" -y
)

:: --------------------------
:: 模式 5：NVENC H.264 万用格式
:: --------------------------
if "%choice%"=="5" (
    echo [模式5] NVENC H.264 万用格式
    ffmpeg -i "%file%" -c:v h264_nvenc -preset p7 -rc vbr -cq 26 -b:v 0 -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart "%fname%_h264_nvenc.mp4" -y
)

:: --------------------------
:: 模式 6：CPU x264 高压缩
:: --------------------------
if "%choice%"=="6" (
    echo [模式6] CPU x264 高压缩
    ffmpeg -i "%file%" -c:v libx264 -crf 23 -preset slow -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart "%fname%_x264_cpu.mp4" -y
)

:: --------------------------
:: 下一文件处理
:: --------------------------
shift
goto loop

:end
echo.
echo ==========================================
echo 所有视频处理完成！请查看输出文件。
echo ==========================================
pause
exit /b