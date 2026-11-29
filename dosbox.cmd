@echo off
setlocal
set ROOT=%~dp0
set CONF=%TEMP%\zx_rel.conf
taskkill /im dosbox-x.exe /f > nul 2>&1
del "%ROOT%out\done.flg" > nul 2>&1
>  "%CONF%" echo [sdl]
>> "%CONF%" echo autolock=false
>> "%CONF%" echo output=headless
>> "%CONF%" echo [autoexec]
>> "%CONF%" echo mount c %ROOT:~0,-1%
>> "%CONF%" echo c:
>> "%CONF%" echo make
start "" "%ROOT%dosbox-x\dosbox-x.exe" -conf "%CONF%"
set /a CNT=0
:wait
if exist "%ROOT%out\done.flg" goto done
set /a CNT+=1
if %CNT% geq 120 goto done
ping -n 2 127.0.0.1 > nul
goto wait
:done
taskkill /im dosbox-x.exe /f > nul 2>&1
del "%CONF%" > nul
if not exist "%ROOT%out\zx.com" (
    echo RESULT: BUILD FAILED
    exit /b 1
)
fc /b "%ROOT%out\zx.com" "%ROOT%ZOOM.COM" > nul
if errorlevel 1 (
    echo RESULT: DIFFER
    exit /b 2
)
echo RESULT: IDENTICAL (byte-for-byte)
endlocal
