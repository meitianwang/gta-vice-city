@echo off
setlocal
cd /d "%~dp0"
if exist "C:\tmp\godot4\Godot_v4.3-stable_win64.exe" (
    start "" "C:\tmp\godot4\Godot_v4.3-stable_win64.exe" --path .
    exit /b 0
)
where godot4 >nul 2>&1
if %errorlevel%==0 (
    start "" godot4 --path .
    exit /b 0
)
where godot >nul 2>&1
if %errorlevel%==0 (
    start "" godot --path .
    exit /b 0
)
echo Please open project.godot with Godot 4.3+ (Forward+ Vulkan).
pause
