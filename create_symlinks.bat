@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ========== 参数处理 ==========
set "path_param=%~1"
set "keywords=%~2"
set "filetypes=%~3"

REM 默认值
if "%keywords%"=="" set "keywords= JL "
if "%filetypes%"=="" set "filetypes=.pptx"

REM 检查路径参数
if "%path_param%"=="" (
    echo 错误: 路径参数不能为空！
    echo.
    echo 用法: %~nx0 [路径] [关键字] [文件类型]
    echo   [路径]     - 要搜索的文件夹路径，必填
    echo   [关键字]   - 文件名需包含的关键字，多个以逗号分隔（且关系），默认 " JL "
    echo   [文件类型] - 目标文件扩展名，多个以逗号分隔（或关系），默认 ".pptx"
    echo.
    echo 示例: %~nx0 "D:\Documents" "JL,2024" ".pptx,.docx"
    echo.
    pause
    exit /b 1
)

REM 检查路径是否存在
if not exist "%path_param%" (
    echo 错误: 路径不存在 - "%path_param%"
    pause
    exit /b 1
)

REM 当前文件夹（运行脚本时的工作目录）
set "current_dir=%cd%"

echo 搜索路径: %path_param%
echo 关键字: %keywords% （且关系）
echo 文件类型: %filetypes% （或关系）
echo 软链接创建位置: %current_dir%
echo.

set "link_count=0"
set "skip_count=0"

REM 遍历指定路径下所有文件（含子文件夹）
for /r "%path_param%" %%f in (*) do (
    set "filename=%%~nxf"
    set "filepath=%%f"
    set "ext=%%~xf"
    
    REM 检查文件类型（或关系）
    set "type_match=0"
    for %%t in (%filetypes%) do (
        set "ft=%%~t"
        if not "!ft:~0,1!"=="." set "ft=.!ft!"
        if /i "!ext!"=="!ft!" set "type_match=1"
    )
    
    if !type_match!==1 (
        REM 检查关键字（且关系）- 文件名必须包含所有关键字
        set "keyword_match=1"
        for %%k in (%keywords%) do (
            set "kw=%%~k"
            echo !filename! | findstr /i /c:"!kw!" >nul 2>&1
            if errorlevel 1 set "keyword_match=0"
        )
        
        if !keyword_match!==1 (
            REM 检查软链接是否已存在
            if exist "!current_dir!\!filename!" (
                echo [跳过] 已存在: !filename!
                set /a skip_count+=1
            ) else (
                mklink "!current_dir!\!filename!" "!filepath!" 2>nul
                if !errorlevel! equ 0 (
                    echo [创建] !filename!
                    set /a link_count+=1
                ) else (
                    echo [失败] 无法创建软链接: !filename! - 可能需要管理员权限或启用开发者模式
                )
            )
        )
    )
)

echo.
echo ========== 完成 ==========
echo 新建软链接: !link_count! 个
echo 跳过已存在: !skip_count! 个
echo.
echo 提示: 创建软链接需要管理员权限，或 Windows 10/11 开发者模式
echo.
pause
