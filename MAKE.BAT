@echo off
if not exist out md out
if not exist log md log
del out\done.flg > nul
echo == TASM 1.0 == > log\build.log
cd src
..\tools\tasm zx.asm ..\out\zx.obj >> ..\log\build.log
if errorlevel 1 goto fail
cd ..
echo == TLINK 2.0 == >> log\build.log
tools\tlink out\zx.obj, out\zx.com /t >> log\build.log
if errorlevel 1 goto fail
echo == OK == >> log\build.log
echo BUILD_OK > out\done.flg
goto end
:fail
cd ..
echo BUILD_FAIL > out\done.flg
:end
