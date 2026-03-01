@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul
title 图像压缩

:: -------------------------
:: 用户输入
:: -------------------------
set /p maxsize=请输入目标体积上限(KB, 0表示不限制): 
echo ==========================================
echo [1] 原格式优化 (无损/高保真)
echo [2] AVIF 智能压缩 (自动达标)
echo [3] WebP 智能压缩 (自动达标)
echo [4] 终极压缩
echo ==========================================
set /p choice=请输入数字 [1-4]: 

:loop
if "%~1 Bird"==" Bird" goto end
set "file=%~1"
set "fname=%~dpn1"
set "ext=%~x1"
echo.
echo 正在处理: "%~nx1"

:: 初始化压缩参数
set /a avif_crf=30
set /a webp_q=85

:: ------------------------
:: 核心处理逻辑
:: ------------------------
if "%choice%"=="1" (
    if /I "%ext%"==".png" (
        ffmpeg -i "%file%" -compression_level 10 "%fname%_opt.png" -y
    ) else (
        ffmpeg -i "%file%" -qscale:v 3 -pix_fmt yuv420p "%fname%_opt%ext%" -y
    )
)

if "%choice%"=="2" call :smartAVIF "%file%" "%fname%_final.avif"
if "%choice%"=="3" call :smartWebP "%file%" "%fname%_final.webp"
if "%choice%"=="4" call :smartUltimate "%file%"

shift
goto loop

:end
echo.
echo ==========================================
echo 所有任务处理完成！
pause
exit /b

:: ========================================
:: 智能 AVIF 压缩 (从原图重压，动态调整 CRF)
:: ========================================
:smartAVIF
set "in=%~1"
set "out=%~2"
:avif_retry
ffmpeg -i "%in%" -c:v libaom-av1 -crf %avif_crf% -b:v 0 -cpu-used 4 -row-mt 1 -pix_fmt yuv420p "%out%" -y -loglevel quiet
for %%A in ("%out%") do set /a csize=%%~zA/1024
echo [AVIF] CRF:%avif_crf% -^> %csize% KB
if %maxsize% NEQ 0 if %csize% GTR %maxsize% if %avif_crf% LSS 60 (
    set /a avif_crf+=5
    goto avif_retry
)
exit /b

:: ========================================
:: 智能 WebP 压缩 (从原图重压，动态调整 Q)
:: ========================================
:smartWebP
set "in=%~1"
set "out=%~2"
:webp_retry
ffmpeg -i "%in%" -vcodec libwebp -lossless 0 -q:v %webp_q% -pix_fmt yuv420p "%out%" -y -loglevel quiet
for %%A in ("%out%") do set /a csize=%%~zA/1024
echo [WebP] Quality:%webp_q% -^> %csize% KB
if %maxsize% NEQ 0 if %csize% GTR %maxsize% if %webp_q% GTR 10 (
    set /a webp_q-=10
    goto webp_retry
)
exit /b

:: ========================================
:: 终极压缩 (双路对比择优)
:: ========================================
:smartUltimate
call :smartAVIF "%~1" "%~dpn1_temp.avif"
set /a size_avif=%csize%
call :smartWebP "%~1" "%~dpn1_temp.webp"
set /a size_webp=%csize%

if %size_avif% LEQ %size_webp% (
    move /y "%~dpn1_temp.avif" "%~dpn1_final.avif" >nul
    del "%~dpn1_temp.webp" >nul
    echo ==^> 最终选择: AVIF (%size_avif% KB)
) else (
    move /y "%~dpn1_temp.webp" "%~dpn1_final.webp" >nul
    del "%~dpn1_temp.avif" >nul
    echo ==^> 最终选择: WebP (%size_webp% KB)
)
exit /b