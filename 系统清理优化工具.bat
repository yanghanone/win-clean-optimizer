@echo off
setlocal EnableExtensions EnableDelayedExpansion
set "PATH=%SystemRoot%\system32;%SystemRoot%;%SystemRoot%\System32\Wbem;%SystemRoot%\System32\WindowsPowerShell\v1.0;%PATH%"
chcp 936 >nul
set "HAVEPS=0"
if exist "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" set "HAVEPS=1"
where powershell >nul 2>nul && set "HAVEPS=1"
title 系统清理与优化工具 v7.0
color 0B

set "ADM=0"
set "ADMSESS=0"
set "ADMREG=0"
set "ADMTOK=0"
REM  权限判定只看真能力：能不能写注册表、net session 通不通。
REM  完整性级别 High 不能当管理员证据（实测有 High 但管理员组只用于拒绝的令牌）。
net session >nul 2>&1
if not errorlevel 1 set "ADMSESS=1"
reg add "HKLM\SOFTWARE\__SysCleanProbe" /f >nul 2>&1
if not errorlevel 1 set "ADMREG=1"
reg delete "HKLM\SOFTWARE\__SysCleanProbe" /f >nul 2>&1
if "%ADMSESS%"=="1" set "ADM=1"
if "%ADMREG%"=="1" set "ADM=1"
whoami /groups | findstr /i "S-1-16-12288" >nul 2>&1
if not errorlevel 1 set "ADMTOK=1"
if not exist "%~dp0logs" md "%~dp0logs" >nul 2>&1
echo [%DATE% %TIME%] ADM=%ADM% SESSION=%ADMSESS% REGADD=%ADMREG% HIGHLABEL=%ADMTOK% >> "%~dp0logs\admin_check.txt"
whoami /groups | findstr /i "S-1-5-32-544" >> "%~dp0logs\admin_check.txt" 2>&1
if "%ADM%"=="1" goto ADMOK
goto NEEDADMIN
:ADMOK
del "%TEMP%\__sysclean_relaunch.flag" >nul 2>&1

set "LOGDIR=%~dp0logs"
if not exist "%LOGDIR%" md "%LOGDIR%" >nul 2>&1
set "DT="
set "DOCS="
for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "$d=Get-Date -Format yyyyMMdd_HHmmss; $p=[Environment]::GetFolderPath('MyDocuments'); [Console]::WriteLine($d); [Console]::WriteLine($p)" 2^>nul`) do if not defined DT (set "DT=%%i") else set "DOCS=%%i"
if not "%DT%"=="" goto DTGET
set "DY="
for /f "tokens=1-3 delims=/-. " %%a in ("%DATE%") do (
  if %%a geq 1000 (set "DY=%%a"& set "DM=%%b"& set "DD=%%c") else (set "DY=%%c"& set "DM=%%a"& set "DD=%%b")
)
set "DM=%DM: =%"
set "DD=%DD: =%"
if 1%DM% gtr 112 set "DY="
if 1%DM% lss 101 set "DM=0%DM%"
if 1%DD% lss 110 set "DD=0%DD%"
set "TH=%TIME:~0,2%"
set "TM=%TIME:~3,2%"
set "TS=%TIME:~6,2%"
set "TH=%TH: =0%"
if "%DY%"=="" goto DTGET
set "DT=%DY%%DM%%DD%_%TH%%TM%%TS%"
:DTGET
if "%DT%"=="" set "DT=R%RANDOM%"
set "SCANROOT=C:\"
if "%DOCS%"=="" set "DOCS=%USERPROFILE%\Documents"
set "LOG=%LOGDIR%\report_%DT%.txt"
echo [%DT%] 工具启动 >> "%LOG%"

:MENU
cls
echo ================================================================
echo             系统清理与优化工具  v7.0
echo      按一下数字键 1-9 或 A B C D 直接进入，按 0 退出，不用回车
echo ================================================================
echo    [1] 扫描C盘垃圾 列出大文件（结尾顺带优化文件读取）
echo    [2] 清理系统缓存  与  微信、QQ 缓存
echo    [3] 检索注册表残留  并  清理
echo    [4] 查看网络信息  并  修复网络
echo    [5] 优化内存占用
echo    [6] 修复DLL与系统文件
echo    [7] 桌面美化：小箭头 + “快捷方式”字样
echo    [8] 系统体检：硬件、异常设备、错误日志、孤儿服务
echo    [9] 深度维护：回收站、组件清理、缓存重建、hosts
echo    [A] 时间与更新修复：时间不准 同步失败 更新缓存占空间 日志吃盘
echo    [B] 卡死与残留修复：打印队列卡住 共享密码错 计划任务指向空 端口被占
echo    [C] 磁盘空间与硬盘健康与优化：空间 硬盘报病 休眠 还原点 磁盘优化
echo    [D] 驱动备份与还原：重装前存一份第三方驱动 之后装回来
echo    [0] 退出
echo ================================================================
echo    需要管理员权限   日志目录：%LOGDIR%
echo.
choice /c 123456789abcd0 /n /m "> "
if errorlevel 14 goto END
if errorlevel 13 goto MD
if errorlevel 12 goto MC
if errorlevel 11 goto MB
if errorlevel 10 goto MA
if errorlevel 9 goto M9
if errorlevel 8 goto M8
if errorlevel 7 goto M7
if errorlevel 6 goto M6
if errorlevel 5 goto M5
if errorlevel 4 goto M4
if errorlevel 3 goto M3
if errorlevel 2 goto M2
if errorlevel 1 goto M1
goto MENU


:NEEDADMIN
if "%ADMTOK%"=="1" goto NEEDADMINRESTRICTED
cls
echo.
if exist "%TEMP%\__sysclean_relaunch.flag" goto NEEDADMINSTOP
echo %TIME% > "%TEMP%\__sysclean_relaunch.flag"
echo   本工具没有拿到管理员权限。
echo   正在请求提权，请在弹窗里点击“是”。
echo.
if "%HAVEPS%"=="1" powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
if not "%HAVEPS%"=="1" echo   本机没有可用的 PowerShell，请关掉本窗口，用任务管理器新建任务的方式运行。
echo.
echo   如果上面没有弹出新的黑色窗口，请看下面的替代方法。
echo.
echo   替代方法：按 Ctrl+Shift+Esc 开任务管理器，文件 - 运行新任务，
echo   勾选“以系统管理权限创建此任务”，输入本工具的完整路径后确定。
echo.
echo   这次判定过程已记到 logs\admin_check.txt。
timeout /t 20 >nul 2>nul
if errorlevel 1 pause >nul
exit /b

:NEEDADMINRESTRICTED
del "%TEMP%\__sysclean_relaunch.flag" >nul 2>nul
cls
echo.
echo   本工具拿不到管理员权限，但系统报告你已经是“高完整性级别”。
echo   这种组合说明：启动本工具的那个程序把管理员权限降成了“只用于拒绝”，
echo   从它这里启动的窗口一律没有管理员权限，右键“以管理员身份运行”也提不出来。
echo.
echo   请改用下面任一方式运行本工具：
echo    1. 按 Ctrl+Shift+Esc 打开任务管理器，文件 - 运行新任务，
echo       勾选“以系统管理权限创建此任务”，输入本工具的完整路径，确定。
echo    2. 换用系统自带的资源管理器打开本文件夹，再双击本工具。
echo.
echo   不想反复弹窗口，所以这里不自动重启。
echo   判定记录在 logs\admin_check.txt，把最后几行发给作者就能定位。
echo.
echo   按任意键关闭本窗口
timeout /t 120 >nul 2>nul
if errorlevel 1 pause >nul
exit /b

:NEEDADMINSTOP
del "%TEMP%\__sysclean_relaunch.flag" >nul 2>nul
cls
echo.
echo   已经试过一次提权，新窗口里仍然拿不到管理员权限。
echo   为了不再反复弹窗口，这里停止自动重启。
echo.
echo   请按 Ctrl+Shift+Esc 打开任务管理器，文件 - 运行新任务，
echo   勾选“以系统管理权限创建此任务”，输入本工具完整路径后确定。
echo.
echo   判定记录在 logs\admin_check.txt，把最后几行发给作者就能定位。
echo.
echo   按任意键关闭本窗口
timeout /t 120 >nul 2>nul
if errorlevel 1 pause >nul
exit /b


REM ============================================================
REM  模块 1  C盘垃圾扫描 + 大文件
REM ============================================================
:M1
cls
echo ================== 模块1  C盘垃圾扫描 ==================
echo   本模块只统计，不删除任何文件。
echo.
echo ---------- 各类缓存与临时文件占用 ----------
set "_FS=%TEMP%\_fslist_out.txt"
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $ErrorActionPreference='SilentlyContinue'; $D=@(@{P=$env:TEMP;N='用户临时文件'},@{P=$env:SystemRoot+'\Temp';N='Windows临时文件'},@{P=$env:LOCALAPPDATA+'\CrashDumps';N='程序崩溃转储'},@{P=$env:SystemRoot+'\SoftwareDistribution\Download';N='Windows更新缓存'},@{P=$env:LOCALAPPDATA+'\Microsoft\Windows\INetCache';N='IE与系统网页缓存'},@{P=$env:LOCALAPPDATA+'\Microsoft\Edge\User Data\Default\Cache';N='Edge缓存'},@{P=$env:LOCALAPPDATA+'\Google\Chrome\User Data\Default\Cache';N='Chrome缓存'},@{P=$env:DOCS+'\WeChat Files';N='微信旧版数据目录'},@{P=$env:DOCS+'\xwechat_files';N='微信新版数据目录'},@{P=$env:DOCS+'\Tencent Files';N='QQ数据目录'}); $t=0; foreach($o in $D){ $k=$o.P; if([string]::IsNullOrWhiteSpace($k)){continue}; if(-not (Test-Path -LiteralPath $k)){ '   -(未创建)  '+$k+'   ['+$o.N+']'; continue }; $s=(Get-ChildItem -LiteralPath $k -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; if(-not $s){$s=0}; $t+=$s; '{0,9:N1} MB  {1}   [{2}]' -f ($s/1MB),$k,$o.N }; '{0,9:N1} MB  合计' -f ($t/1MB)" > "%_FS%" 2>nul
for /f "usebackq delims=" %%a in ("%_FS%") do echo %%a
for /f "usebackq delims=" %%b in ("%_FS%") do echo %%b >> "%LOG%"
del "%_FS%" >nul 2>&1
echo.
echo   注：微信、QQ 目录已包含聊天记录和接收的文件，这里只是报大小，不代表都能删。
echo.
echo ---------- C盘 300MB 以上大文件  前30个 ----------
echo   扫描范围：用户目录、ProgramData、Windows\Installer、C盘根目录（跳过 Windows 和 Program Files，那里没有能删的东西）
echo   一般 10 到 60 秒，文件多的机器更久。要扫整个C盘看模块9。
echo.
set "BF=%LOGDIR%\bigfiles_%DT%.txt"
powershell -NoProfile -Command "$ex='^(pagefile|hiberfil|swapfile)\.sys$'; $f=New-Object System.Collections.ArrayList; $rf=@($env:USERPROFILE, 'C:\ProgramData', ($env:SystemRoot+'\Installer')); foreach($r in $rf){ if(Test-Path -LiteralPath $r){ Get-ChildItem -LiteralPath $r -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Length -ge 314572800 -and $_.Name -notmatch $ex } | ForEach-Object { [void]$f.Add($_) } } }; Get-ChildItem -LiteralPath 'C:\' -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Length -ge 314572800 -and $_.Name -notmatch $ex } | ForEach-Object { [void]$f.Add($_) }; if($f.Count -eq 0){ '   （没有 300MB 以上的大文件）' } else { $f | Sort-Object Length -Descending | Select-Object -First 30 | ForEach-Object { '{0,8:N0} MB  {1:yyyy-MM-dd}  {2}' -f ($_.Length/1MB), $_.LastWriteTime, $_.FullName } }" > "%BF%" 2>nul
if exist "%BF%" type "%BF%"
echo.
echo   大文件只做展示，本工具不会删除任何个人文件。
echo   清单已保存：%BF%
echo.
echo ============ 顺带完成：文件读取速度优化 ============
echo.
echo ---------- 磁盘类型与健康状态 ----------
powershell -NoProfile -Command "try { $d=@(Get-PhysicalDisk -ErrorAction Stop); if($d.Count -eq 0){ '没有读到物理磁盘信息' } else { $d | ForEach-Object { $_.FriendlyName + '  类型:' + $_.MediaType + '  健康:' + $_.HealthStatus + '  运行:' + $_.OperationalStatus } } } catch { '当前系统读不到物理磁盘信息（Storage 组件可能被精简），跳过这一步' }"
echo.
echo ---------- C盘空间 ----------
powershell -NoProfile -Command "$d=Get-PSDrive C; '已用 ' + [math]::Round($d.Used/1GB,1) + ' GB   可用 ' + [math]::Round($d.Free/1GB,1) + ' GB'"
echo.
echo ---------- NTFS 最后访问时间戳 ----------
set "DLA="
for /f "tokens=2 delims==" %%a in ('fsutil behavior query disablelastaccess 2^>nul ^| findstr /i "DisableLastAccess"') do set "DLA=%%a"
if defined DLA for /f "tokens=1" %%b in ("!DLA!") do set "DLA=%%b"
echo   当前值：%DLA%
if "%DLA%"=="" goto M1DLADONE
if "%DLA%"=="1" goto M1DLAOK
if "%DLA%"=="2" goto M1DLAOK
echo.
echo   关掉它可以少记一次磁盘写入，能小幅提升文件读取速度。
choice /c yn /n /m "要关闭记录最后访问时间吗? [Y]关闭  [N]不改: "
if errorlevel 2 goto M1DLADONE
fsutil behavior set disablelastaccess 1
fsutil behavior query disablelastaccess
echo   设置完成，上面是设置后的实际值。
echo   要恢复就执行：fsutil behavior set disablelastaccess 0
goto M1DLADONE
:M1DLAOK
echo   本来就是不记录状态，不做改动。
:M1DLADONE
echo.
echo ---------- 文件系统检查 与 磁盘优化 ----------
echo   这一项最慢：chkdsk 只读检查几分钟，defrag 可能半小时。本模块不跑它，免得你以为卡死。
echo   要检查磁盘：开始菜单搜 cmd，右键"以管理员身份运行"，输入 chkdsk C: /scan
:M1END
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto MENU


REM ============================================================
REM  模块 2  清理缓存
REM ============================================================
:M2
cls
echo ================== 模块2  清理缓存 ==================
echo   将清理以下内容，均是缓存，删除后会自动重建：
echo     · 用户临时文件夹、Windows临时文件夹、崩溃转储
echo     · Edge / Chrome 浏览器缓存
echo     · Windows 更新下载缓存（先停更新服务，清完自动恢复）
echo     · 微信 Cache / Temp / Log 子目录
echo     · QQ   Cache / Temp / Log 子目录
echo.
echo   绝对不会删除：聊天记录、图片、视频、接收的文件、桌面文档
echo   注意：缓存文件是永久删除，不进回收站
echo         建议先退出微信和QQ，被占用的缓存文件删不掉
echo.
echo ---------- 清理前占用 ----------
set "_FS=%TEMP%\_fslist_out.txt"
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $ErrorActionPreference='SilentlyContinue'; $D=@(@{P=$env:TEMP;N='用户临时文件'},@{P=$env:SystemRoot+'\Temp';N='Windows临时文件'},@{P=$env:LOCALAPPDATA+'\CrashDumps';N='程序崩溃转储'},@{P=$env:SystemRoot+'\SoftwareDistribution\Download';N='Windows更新缓存'},@{P=$env:LOCALAPPDATA+'\Microsoft\Windows\INetCache';N='IE与系统网页缓存'},@{P=$env:LOCALAPPDATA+'\Microsoft\Edge\User Data\Default\Cache';N='Edge缓存'},@{P=$env:LOCALAPPDATA+'\Google\Chrome\User Data\Default\Cache';N='Chrome缓存'},@{P=$env:DOCS+'\WeChat Files';N='微信旧版数据目录'},@{P=$env:DOCS+'\xwechat_files';N='微信新版数据目录'},@{P=$env:DOCS+'\Tencent Files';N='QQ数据目录'}); $t=0; foreach($o in $D){ $k=$o.P; if([string]::IsNullOrWhiteSpace($k)){continue}; if(-not (Test-Path -LiteralPath $k)){ '   -(未创建)  '+$k+'   ['+$o.N+']'; continue }; $s=(Get-ChildItem -LiteralPath $k -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; if(-not $s){$s=0}; $t+=$s; '{0,9:N1} MB  {1}   [{2}]' -f ($s/1MB),$k,$o.N }; '{0,9:N1} MB  合计' -f ($t/1MB)" > "%_FS%" 2>nul
for /f "usebackq delims=" %%a in ("%_FS%") do echo %%a
for /f "usebackq delims=" %%b in ("%_FS%") do echo %%b >> "%LOG%"
del "%_FS%" >nul 2>&1
echo.
choice /c yn /n /m "确认开始清理? [Y]开始  [N]取消: "
if errorlevel 2 goto CANCEL
echo.
echo [1/6] 清理用户临时文件...
set "INTEMP=N"
set "SCDIR=%~dp0"
for /f "usebackq delims=" %%a in (`powershell -NoProfile -Command "if($env:SCDIR.ToLower().StartsWith($env:TEMP.ToLower())){'YES'}else{'NO'}"`) do set "INTEMP=%%a"
if /i "%INTEMP%"=="YES" echo       跳过：本工具正在临时目录里运行，清理会删到自身
if /i not "%INTEMP%"=="YES" if not "%TEMP%"=="" del /f /s /q "%TEMP%\*" >nul 2>&1
if /i not "%INTEMP%"=="YES" if not "%TEMP%"=="" for /d %%d in ("%TEMP%\*") do rd /s /q "%%d" >nul 2>&1
echo       完成
echo [2/6] 清理Windows临时文件...
del /f /s /q "%SystemRoot%\Temp\*" >nul 2>&1
for /d %%d in ("%SystemRoot%\Temp\*") do rd /s /q "%%d" >nul 2>&1
del /f /s /q "%LOCALAPPDATA%\CrashDumps\*" >nul 2>&1
echo       完成
echo [3/6] 清理浏览器缓存...
del /f /s /q "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache\*" >nul 2>&1
del /f /s /q "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache\*" >nul 2>&1
del /f /s /q "%LOCALAPPDATA%\Microsoft\Windows\INetCache\*" >nul 2>&1
echo       完成，浏览器会重新生成缓存
echo [4/6] 清理Windows更新下载缓存...
set "WURUN=0"
set "BITRUN=0"
sc query wuauserv 2>nul | find "RUNNING" >nul 2>&1 && set "WURUN=1"
sc query bits 2>nul | find "RUNNING" >nul 2>&1 && set "BITRUN=1"
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
del /f /s /q "%SystemRoot%\SoftwareDistribution\Download\*" >nul 2>&1
for /d %%d in ("%SystemRoot%\SoftwareDistribution\Download\*") do rd /s /q "%%d" >nul 2>&1
if "%WURUN%"=="1" net start wuauserv >nul 2>&1
if "%BITRUN%"=="1" net start bits >nul 2>&1
echo       完成（原来没开的服务不会替你打开）
echo [5/6] 清理微信缓存...
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $R=@($env:DOCS+'\WeChat Files',$env:DOCS+'\xwechat_files',$env:DOCS+'\Tencent Files',$env:LOCALAPPDATA+'\Tencent',$env:APPDATA+'\Tencent'); $N=@('Cache','cache','Temp','temp','Log','log'); foreach($r in $R){ if(-not (Test-Path -LiteralPath $r)){continue}; Get-ChildItem -LiteralPath $r -Recurse -Directory -ErrorAction SilentlyContinue | Where-Object { $N -contains $_.Name } | ForEach-Object { $p=$_.FullName; $z=(Get-ChildItem -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; if(-not $z){$z=0}; Remove-Item -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue; '   已清理 ' + $p + '  (' + [math]::Round($z/1MB,1) + ' MB)' } }"
echo       完成
echo ---------- 清理后占用 ----------
set "_FS=%TEMP%\_fslist_out.txt"
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $ErrorActionPreference='SilentlyContinue'; $D=@(@{P=$env:TEMP;N='用户临时文件'},@{P=$env:SystemRoot+'\Temp';N='Windows临时文件'},@{P=$env:LOCALAPPDATA+'\CrashDumps';N='程序崩溃转储'},@{P=$env:SystemRoot+'\SoftwareDistribution\Download';N='Windows更新缓存'},@{P=$env:LOCALAPPDATA+'\Microsoft\Windows\INetCache';N='IE与系统网页缓存'},@{P=$env:LOCALAPPDATA+'\Microsoft\Edge\User Data\Default\Cache';N='Edge缓存'},@{P=$env:LOCALAPPDATA+'\Google\Chrome\User Data\Default\Cache';N='Chrome缓存'},@{P=$env:DOCS+'\WeChat Files';N='微信旧版数据目录'},@{P=$env:DOCS+'\xwechat_files';N='微信新版数据目录'},@{P=$env:DOCS+'\Tencent Files';N='QQ数据目录'}); $t=0; foreach($o in $D){ $k=$o.P; if([string]::IsNullOrWhiteSpace($k)){continue}; if(-not (Test-Path -LiteralPath $k)){ '   -(未创建)  '+$k+'   ['+$o.N+']'; continue }; $s=(Get-ChildItem -LiteralPath $k -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; if(-not $s){$s=0}; $t+=$s; '{0,9:N1} MB  {1}   [{2}]' -f ($s/1MB),$k,$o.N }; '{0,9:N1} MB  合计' -f ($t/1MB)" > "%_FS%" 2>nul
for /f "usebackq delims=" %%a in ("%_FS%") do echo %%a
for /f "usebackq delims=" %%b in ("%_FS%") do echo %%b >> "%LOG%"
del "%_FS%" >nul 2>&1
echo.
echo 清理完成，各目录前后对比已写入：%LOG%
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto MENU


REM ============================================================
REM  模块 3  注册表
REM ============================================================
:M3
:M3MENU
cls
echo ================== 模块3  注册表 ==================
echo.
echo   [1] 残留卸载项检索与清理：找已卸载软件留下的注册表残渣
echo   [2] 网络相关注册表优化：代理残留 网络探测 Nagle 算法
echo   [0] 返回主菜单
echo.
echo   说明：注册表属于高风险区域，这两项都只做有明确依据的改动，
echo         每一项改动前都先导出 .reg 备份，出问题双击就能还原。
echo.
echo   按数字键 1 或 2，按 0 返回主菜单: 
choice /c 120 /n /m "> "
if errorlevel 3 goto MENU
if errorlevel 2 goto REGNET
if errorlevel 1 goto M3ORIG
goto M3MENU

:M3ORIG
cls
echo ================== 模块3-1  残留卸载项检索 ==================
echo   检索内容：已经卸载、但残留的软件卸载项，判断依据是安装路径不存在
echo.
echo   说明：删除前一定先导出 .reg 备份，出问题可以双击还原。
echo.
choice /c yn /n /m "开始检索? [Y]开始  [N]返回: "
if errorlevel 2 goto M3MENU
echo.
echo 正在导出注册表备份...
set "BK1=%LOGDIR%\uninstall_HKLM64_%DT%.reg"
set "BK2=%LOGDIR%\uninstall_HKLM32_%DT%.reg"
set "BK3=%LOGDIR%\uninstall_HKCU_%DT%.reg"
reg export "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall" "%BK1%" /y >nul 2>&1
reg export "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall" "%BK2%" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall" "%BK3%" /y >nul 2>&1
if not exist "%BK1%" goto BKFAIL
echo   备份完成，位置：%LOGDIR%
echo.
set "RTXT=%LOGDIR%\regscan_%DT%.txt"
echo ---------- 扫描结果（需要几秒，请稍候） ----------
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $r=@('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'); $bad=@(); foreach($b in $r){ Get-ChildItem $b -ErrorAction SilentlyContinue | ForEach-Object { $p=Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue; if($p.DisplayName -and $p.InstallLocation){ $loc=$p.InstallLocation.Trim().Trim([char]34).Trim(); if($loc -ne '' -and -not (Test-Path $loc)){ $bad += ,@($_.PSPath,$p.DisplayName,$loc) } } } }; if($bad.Count -eq 0){ '没有发现安装路径缺失的残留项。' } else { '发现 ' + $bad.Count + ' 个可能残留项：'; $i=0; foreach($x in $bad){ $i++; Write-Output ([string]$i + '. ' + $x[1]); Write-Output ('    路径: ' + $x[2]) } }; $nl=0; foreach($b2 in $r){ Get-ChildItem $b2 -ErrorAction SilentlyContinue | ForEach-Object { $pp=Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue; if($pp.DisplayName -and -not $pp.InstallLocation){ $nl++ } } }; if($nl -gt 0){ '（另有 ' + $nl + ' 个卸载项没填安装路径，无法判断是否残留，未纳入清理）' }" > "%RTXT%" 2>&1
if exist "%RTXT%" type "%RTXT%"
echo.
set "NCNT=1"
findstr /c:"没有发现安装路径缺失" "%RTXT%" >nul 2>&1
if not errorlevel 1 set "NCNT=0"
if "%NCNT%"=="0" goto M3NOTHING
choice /c yn /n /m "是否删除上面列出的残留项? [Y]删除  [N]跳过: "
if errorlevel 2 goto M3SKIP
echo.
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $r=@('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'); $n=0; $fail=@(); foreach($b in $r){ Get-ChildItem $b -ErrorAction SilentlyContinue | ForEach-Object { $p=Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue; if($p.DisplayName -and $p.InstallLocation){ $loc=$p.InstallLocation.Trim().Trim([char]34).Trim(); if($loc -ne '' -and -not (Test-Path $loc)){ $nm=$p.DisplayName; try { Remove-Item -LiteralPath $_.PSPath -Recurse -Force -ErrorAction Stop; Add-Content -LiteralPath $env:LOG -Value ('删除注册表残留: '+$nm+' | '+$loc) -Encoding Default -ErrorAction SilentlyContinue; $n++ } catch { $fail += $nm } } } } }; '已删除残留项数量: '+$n; if($fail.Count -gt 0){ '删除失败 '+$fail.Count+' 项（权限不足，请用管理员运行后重试）:'; $fail }"
echo   已完成。删除记录已写入日志；若没有记录，说明本轮没有删除任何项。
goto M3END

:M3SKIP
echo   已跳过删除，只做了扫描和备份。
goto M3END

:M3NOTHING
echo   没有可清理的残留项，跳过删除步骤。

:M3END
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M3MENU

:BKFAIL
echo   [警告] 注册表备份失败，为保证安全，本轮不做任何删除。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M3MENU


REM ============================================================
REM  模块3 扩展  网络相关注册表优化
REM ============================================================
:REGNET
set "ALLDO=0"
cls
echo ============ 网络相关注册表优化 ============
echo   本项只做有依据的三件事，每一件改完都能还原。
echo   网上常传的释放保留带宽、关闭自动调优、改 MTU，本项不做，
echo   原因在最后一段写明，你看完自己判断。
echo.
echo ---------- 1. 先看现在是什么状态 ----------
set "RGLOG=%LOGDIR%\regnet_%DT%.txt"
if exist "%RGLOG%" del /f /q "%RGLOG%" >nul 2>&1
powershell -NoProfile -Command "$o=@('---------- 代理设置 ----------'); $p='HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'; $k=$null; try{ $k=Get-ItemProperty -LiteralPath $p -ErrorAction Stop }catch{ }; if($k){ $o+='  代理开关 ProxyEnable    = ' + $k.ProxyEnable; $o+='  代理服务器 ProxyServer  = ' + $k.ProxyServer; $o+='  自动配置 AutoConfigURL  = ' + $k.AutoConfigURL; if(($k.ProxyEnable -eq 1) -or $k.AutoConfigURL){ $o+='  结论：有代理或自动配置脚本，建议清理' } else { $o+='  结论：干净，没有残留代理' } } else { $o+='  读不到代理设置' }; $o | Set-Content -LiteralPath $env:RGLOG -Encoding Default"
powershell -NoProfile -Command "$o=@('','---------- 网络探测 NCSI ----------'); $p='HKLM:\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet'; $k=$null; try{ $k=Get-ItemProperty -LiteralPath $p -ErrorAction Stop }catch{ }; if($k){ $o+='  探测主机 = ' + $k.ActiveWebProbeHost; $o+='  探测开关 = ' + $k.EnableActiveProbing; if(($k.EnableActiveProbing -eq 1) -and ($k.ActiveWebProbeHost -eq 'www.msftconnecttest.com')){ $o+='  结论：标准值，不用改' } else { $o+='  结论：不是标准值，建议恢复（网络图标判定晚多半和这个有关）' } } else { $o+='  读不到 NCSI 配置' }; $o | Add-Content -LiteralPath $env:RGLOG -Encoding Default"
powershell -NoProfile -Command "$o=@('','---------- Nagle 算法 ----------'); $k='HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'; $n=0; $s=0; Get-ChildItem $k -ErrorAction SilentlyContinue | ForEach-Object { $n++; $v=(Get-ItemProperty -LiteralPath $_.PSPath -Name 'TcpAckFrequency' -ErrorAction SilentlyContinue).TcpAckFrequency; if($v -eq 1){ $s++ } }; $o+='  网卡接口数 = ' + $n + '   已关闭 Nagle 的接口 = ' + $s; if($s -gt 0){ $o+='  结论：Nagle 已经是关闭状态' } else { $o+='  结论：系统默认，Nagle 开着' }; $o | Add-Content -LiteralPath $env:RGLOG -Encoding Default"
if exist "%RGLOG%" type "%RGLOG%"
echo.
echo ---------- 2. 先导出备份 ----------
set "RB1=%LOGDIR%\regnet_proxy_%DT%.reg"
set "RB2=%LOGDIR%\regnet_ncsi_%DT%.reg"
set "RB3=%LOGDIR%\regnet_tcpip_%DT%.reg"
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" "%RB1%" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet" "%RB2%" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" "%RB3%" /y >nul 2>&1
echo   备份已存到 logs 目录，文件名带 regnet_ 前缀。
echo.
echo   [1] 清理代理残留：关掉代理开关，删掉代理服务器和自动配置脚本
echo   [2] 恢复网络探测为标准值：修网络图标判定晚
echo   [3] 关闭 Nagle：小包延迟略降，代价是带宽利用率下降
echo   [4] 上面三项一起做
echo   [5] 撤销 Nagle，改回系统默认
echo   [0] 返回模块3菜单
echo.
echo   按数字键 1-5，按 0 返回: 
choice /c 123450 /n /m "> "
if errorlevel 6 goto M3MENU
if errorlevel 5 goto RGNNOFF
if errorlevel 4 goto RGNALL
if errorlevel 3 goto RGNNAGLE
if errorlevel 2 goto RGNNCSI
if errorlevel 1 goto RGNPROXY
goto M3MENU

:RGNALL
set "ALLDO=1"
goto RGNPROXY

:RGNPROXY
echo.
echo ---------- 清理代理残留 ----------
echo 正在处理...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable /t REG_DWORD /d 0 /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyServer /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v AutoConfigURL /f >nul 2>&1
netsh winhttp reset proxy >nul 2>&1
echo   回读确认：
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v AutoConfigURL >nul 2>&1
if errorlevel 1 (echo   AutoConfigURL 已删除) else (echo   AutoConfigURL 还在，可能有策略锁定)
echo [%DT%] 代理残留清理 >> "%LOG%"
if "%ALLDO%"=="1" goto RGNNCSI
goto RGNEND

:RGNNCSI
echo.
echo ---------- 恢复网络探测为标准值 ----------
echo 正在写入...
set "NK=HKLM\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet"
reg add "%NK%" /v EnableActiveProbing /t REG_DWORD /d 1 /f >nul 2>&1
reg add "%NK%" /v ActiveWebProbeHost /t REG_SZ /d www.msftconnecttest.com /f >nul 2>&1
reg add "%NK%" /v ActiveWebProbePath /t REG_SZ /d connecttest.txt /f >nul 2>&1
reg add "%NK%" /v ActiveWebProbeContent /t REG_SZ /d "Microsoft Connect Test" /f >nul 2>&1
reg add "%NK%" /v ActiveDnsProbeHost /t REG_SZ /d dns.msftncsi.com /f >nul 2>&1
reg add "%NK%" /v ActiveDnsProbeContent /t REG_SZ /d 131.107.255.255 /f >nul 2>&1
echo   回读确认：
reg query "%NK%" /v ActiveWebProbeHost
reg query "%NK%" /v EnableActiveProbing
echo   这一项要重启电脑才真正生效。
echo [%DT%] 恢复 NCSI 标准值 >> "%LOG%"
if "%ALLDO%"=="1" goto RGNNAGLE
goto RGNEND

:RGNNAGLE
echo.
echo ---------- 关闭 Nagle ----------
echo 正在写入各网卡接口...
powershell -NoProfile -Command "$k='HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'; $n=0; $f=0; Get-ChildItem $k -ErrorAction SilentlyContinue | ForEach-Object { try{ New-ItemProperty -LiteralPath $_.PSPath -Name 'TcpAckFrequency' -Value 1 -PropertyType DWord -Force | Out-Null; New-ItemProperty -LiteralPath $_.PSPath -Name 'TCPNoDelay' -Value 1 -PropertyType DWord -Force | Out-Null; $n++ }catch{ $f++ } }; '已设置接口 ' + $n + ' 个，失败 ' + $f + ' 个'"
echo   这一项要重启电脑才真正生效；觉得没好处，回来按 5 撤销。
echo [%DT%] 关闭 Nagle >> "%LOG%"
goto RGNEND

:RGNNOFF
echo.
echo ---------- 撤销 Nagle，改回系统默认 ----------
powershell -NoProfile -Command "$k='HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'; $n=0; Get-ChildItem $k -ErrorAction SilentlyContinue | ForEach-Object { $p=$_.PSPath; foreach($v in @('TcpAckFrequency','TCPNoDelay')){ try{ Remove-ItemProperty -LiteralPath $p -Name $v -ErrorAction Stop; $n++ }catch{ } } }; '已删除 Nagle 相关值 ' + $n + ' 条'"
echo   重启后完全恢复系统默认。
echo [%DT%] 撤销 Nagle >> "%LOG%"
goto RGNEND

:RGNEND
echo.
echo ---------- 3. 本项不做的事，以及原因 ----------
echo   1 释放保留的 20%% 带宽：那个值只在 QoS 调度时才占用，平时不占你的带宽，改了没有变化。
echo   2 关闭 TCP 自动调优：会让大文件传输明显变慢，属于反向操作，不要做。
echo   3 改 MTU：正常以太网改 MTU 只会添乱，除非你走 PPPoE 拨号。
echo   4 固定 TCP 窗口大小：现代系统窗口是自动调优的，写死更慢。
echo.
echo   改动前的备份在 logs 目录，regnet_ 开头的三个 .reg 双击就能还原。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M3MENU
REM ============================================================
REM  模块 4  网络
REM ============================================================
:M4
cls
echo ================== 模块4  网络信息与修复 ==================
echo ---------- 直接输编号；IP 网关 DNS MAC 在 [1] 体检 和 [6] 局域网扫描 里 ----------
echo.
echo    [1] 网络体检：链路 连通性 DNS 节能 快速启动 开机耗时 一次全查
echo    [2] 常规修复：刷新DNS 重新注册 清ARP 续租IP
echo    [3] 网卡优化：关节能协商 关网卡省电 关快速启动（可用第5项还原）
echo    [4] 深度修复：重置 Winsock 和 TCP/IP（需要重启）
echo    [5] 还原：把第3项做过的网卡与开机改动恢复原样
echo    [6] 局域网扫描：在线设备清单 并给出本机该配的 IP 网关 DNS，可一键写入
echo    [7] 开机连测：逐秒记录链路 IP 网关 DNS 什么时候才通
echo    [8] 网络时间线：不用守着开机，事后从系统日志还原各环节耗时
echo    [9] 固定IP助手：扫全网段 自动挑空闲地址 一键设固定或改回自动
echo    [A] 协议与链路深度优化：修 TCP 参数 关 IPv6 隧道 限更新占上行 等
echo    [0] 返回主菜单
echo.
echo.
echo   按数字键 1-9 或 A，按 0 返回主菜单: 
choice /c 123456789a0 /n /m "> "
if errorlevel 11 goto MENU
if errorlevel 10 goto NNET
if errorlevel 9 goto NETFIXIP
if errorlevel 8 goto NETLOG
if errorlevel 7 goto NET11
if errorlevel 6 goto NET12
if errorlevel 5 goto NET7
if errorlevel 4 goto NET3
if errorlevel 3 goto NETOPT
if errorlevel 2 goto NETFIX
if errorlevel 1 goto NETD
goto MENU

:NETOPT
cls
echo ================== 开机不通网 一键修复（可还原） ==================
echo   将做这几件事：
echo   1 关闭快速启动，断电式干净开机
echo   2 关闭 Gigabit Lite 和三项节能协商
echo   3 把“关机网络唤醒连接速度”从降速改为不降速，并关掉关机唤醒
echo   4 关掉“允许系统关闭网卡省电”
echo.
echo   不改连接速度和双工，避免网线档次不够时直接不通
echo   执行前自动备份到 logs\netbak_*.reg，做完用第 5 项还原
echo   关快速启动要重启电脑才生效
echo.
set "ADM="
for /f "delims=" %%i in ('powershell -NoProfile -Command "if(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){'ADMIN'}else{'NOADMIN'}"') do set "ADM=%%i"
if "%ADM%"=="NOADMIN" (
  echo   [未通过] 当前不是管理员权限，网卡高级设置根本改不动。
  echo   请关闭这个窗口，右键本 bat 文件，选“以管理员身份运行”，再跑第 3 项。
  echo.
  pause
  goto M4
)
echo   权限检查：已具备管理员权限
echo.
choice /c yn /n /m "确认执行修复? [Y]继续  [N]返回: "
if errorlevel 2 goto M4
set "PNPREC=%LOGDIR%\netpnp_%DT%.txt"
set "NBTREC=%LOGDIR%\netboot_%DT%.txt"
echo.
echo 正在备份...
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" "%LOGDIR%\netbak_%DT%.reg" /y >> "%LOG%" 2>&1
if not exist "%LOGDIR%\netbak_%DT%.reg" goto NETOPTEND
powershell -NoProfile -Command "$p=Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -ErrorAction SilentlyContinue; $v=$p.HiberbootEnabled; $s='HiberbootEnabled|NONE'; if($null -ne $v){ $s='HiberbootEnabled|' + $v }; $s | Set-Content -LiteralPath $env:NBTREC -Encoding ASCII" 2>&1
echo   备份完成
echo.
echo [1/4] 关闭快速启动...
powershell -NoProfile -Command "try{ Set-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name 'HiberbootEnabled' -Value 0 -Type DWord -ErrorAction Stop; '    快速启动已关闭，重启后生效' }catch{ '    设置失败' }" 2>&1
echo.
echo [2/4] 关闭 Gigabit Lite 与节能协商...
powershell -NoProfile -Command "foreach($a in (Get-NetAdapterAdvancedProperty -ErrorAction SilentlyContinue | Where-Object { $_.RegistryKeyword -match 'GigaLite|EEE|Green' })){ $dis=@($a.ValidDisplayValues) | Where-Object { $_ -match '关闭|Disab|Off' } | Select-Object -First 1; if(-not $dis){ $dis='Disabled' }; if($a.DisplayValue -eq $dis){ '    ' + $a.Name + '  ' + $a.DisplayName + ' 本来就是关闭'; continue }; try{ Set-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword $a.RegistryKeyword -DisplayValue $dis -NoRestart -ErrorAction Stop; '    ' + $a.Name + '  ' + $a.DisplayName + ' 已关闭' }catch{ '    ' + $a.Name + '  ' + $a.DisplayName + ' 设置失败，原因: ' + $(if($_.Exception.Message){$_.Exception.Message}else{'未返回原因'}) } }" 2>&1
echo.
echo [3/4] 关机降速改为不降速并关掉关机唤醒...
powershell -NoProfile -Command "foreach($a in (Get-NetAdapterAdvancedProperty -ErrorAction SilentlyContinue | Where-Object { $_.RegistryKeyword -eq 'WolShutdownLinkSpeed' })){ try{ Set-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword 'WolShutdownLinkSpeed' -DisplayValue '不降速' -NoRestart -ErrorAction Stop; '    ' + $a.Name + ' 关机连接速度已改为不降速' }catch{ '    ' + $a.Name + ' 关机连接速度改不了，跳过' } }; foreach($a in (Get-NetAdapterAdvancedProperty -ErrorAction SilentlyContinue | Where-Object { $_.RegistryKeyword -eq 'S5WakeOnLan' })){ $dis=@($a.ValidDisplayValues) | Where-Object { $_ -match '关闭|Disab|Off' } | Select-Object -First 1; try{ Set-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword 'S5WakeOnLan' -DisplayValue $dis -NoRestart -ErrorAction Stop; '    ' + $a.Name + ' 关机网络唤醒已关闭' }catch{ '    ' + $a.Name + ' 关机唤醒改不了，跳过' } }" 2>&1
echo.
echo [4/4] 关闭网卡电源管理省电...
powershell -NoProfile -Command "$cls='HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}'; $rec=@(); $n=0; foreach($k in (Get-ChildItem $cls -ErrorAction SilentlyContinue)){ $v=Get-ItemProperty -LiteralPath $k.PSPath -ErrorAction SilentlyContinue; if(-not $v.NetCfgInstanceId){ continue }; $nm=(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.InterfaceGuid -eq $v.NetCfgInstanceId }).Name; if(-not $nm){ continue }; $old=$v.PnPCapabilities; try{ New-ItemProperty -LiteralPath $k.PSPath -Name 'PnPCapabilities' -Value 24 -PropertyType DWord -Force -ErrorAction Stop | Out-Null; if($null -eq $old){ $rec += $k.PSChildName + '|NONE' } else { $rec += $k.PSChildName + '|' + $old }; '    ' + $nm + ' 已禁止系统关闭网卡省电'; $n++ }catch{ '    ' + $nm + ' 设置失败' } }; if($n -eq 0){ '    没有需要设置的网卡' }; $rec | Set-Content -LiteralPath $env:PNPREC -Encoding ASCII" 2>&1
echo.
echo 正在重启网卡...
powershell -NoProfile -Command "$a=Get-NetAdapter | Where-Object { -not $_.Virtual -and $_.Status -eq 'Up' } | Select-Object -First 1; if($a){ try{ Restart-NetAdapter -Name $a.Name -ErrorAction Stop; '    网卡 ' + $a.Name + ' 已重启' }catch{ '    网卡重启失败，请手动禁用再启用' } }" 2>&1
echo.
echo.
echo ---------- 回读校验：上面这些改动到底生效了没有 ----------
powershell -NoProfile -Command "foreach($a in (Get-NetAdapterAdvancedProperty -ErrorAction SilentlyContinue | Where-Object { $_.RegistryKeyword -match 'GigaLite|EEE|Green|S5WakeOnLan|WolShutdownLinkSpeed' } | Sort-Object DisplayName)){ '    ' + $a.DisplayName + ' = ' + $a.DisplayValue }"
powershell -NoProfile -Command "$b=@(Get-NetAdapterAdvancedProperty -ErrorAction SilentlyContinue | Where-Object { $_.RegistryKeyword -match 'GigaLite|EEE|Green' -and $_.DisplayValue -match '开启' }); if($b.Count -gt 0){ '    [不一致] 上面还有 ' + $b.Count + ' 项是开启状态，说明这次没改成功' } else { '    [一致] 节能相关项已确认全部关闭' }"
powershell -NoProfile -Command "$p=Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name HiberbootEnabled -ErrorAction SilentlyContinue; '    快速启动 HiberbootEnabled = ' + $p.HiberbootEnabled"
echo   修复完成。请重启电脑，然后记一次从按下开机到右下角网络图标变正常用了多少秒。
echo   如果还是 30 秒以上，大概率是交换机端口放行慢或路由器 DHCP 慢，把网线直连路由器试。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4

:NETOPTEND
echo   [警告] 备份失败，为安全起见已中止。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4


REM ============================================================
:NETFIX
cls
echo ================= 常规修复：DNS 与 IP 一条龙 =================
echo   1 刷新 DNS 缓存
echo   2 重新注册 DNS
echo   3 清空 ARP 缓存
echo   4 续租 IP（会断网 3 到 10 秒，可选）
echo.
set "ADM="
for /f "delims=" %%i in ('powershell -NoProfile -Command "if(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){'ADMIN'}else{'NOADMIN'}"') do set "ADM=%%i"
if not "%ADM%"=="ADMIN" (
  echo   [未通过] 需要管理员权限。请右键本 bat 选“以管理员身份运行”再来。
  echo.
  pause
  goto M4
)
choice /c yn /n /m "确认执行常规修复? [Y]继续  [N]返回: "
if errorlevel 2 goto M4
echo.
echo [1/4] 刷新 DNS 缓存...
"%SystemRoot%\System32\ipconfig.exe" /flushdns
echo [2/4] 重新注册 DNS...
"%SystemRoot%\System32\ipconfig.exe" /registerdns
echo [3/4] 清空 ARP 缓存...
"%SystemRoot%\System32\netsh.exe" interface ip delete arpcache >nul 2>&1
echo    完成
echo.
echo [4/4] 续租 IP
choice /c yn /n /m "现在续租吗? 会断网几秒 [Y]续租  [N]跳过: "
if errorlevel 2 goto NETFIXEND
"%SystemRoot%\System32\ipconfig.exe" /release
"%SystemRoot%\System32\ipconfig.exe" /renew
echo    续租完成，如果这里报错或一直拿不到地址，重启一次电脑即可恢复
:NETFIXEND
echo.
echo ---------- 修完马上测一下 ----------
powershell -NoProfile -Command "$cfg=Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1; $gw=$cfg.IPv4DefaultGateway.NextHop; '本机IP  : ' + $cfg.IPv4Address.IPAddress; '网关    : ' + $gw + '   通 ' + (Test-Connection -ComputerName $gw -Count 2 -Quiet); $sw=[System.Diagnostics.Stopwatch]::StartNew(); $r=$null; try{ $r=Resolve-DnsName 'www.baidu.com' -DnsOnly -QuickTimeout -ErrorAction Stop }catch{}; $sw.Stop(); if($r){ '域名解析: 成功   ' + $sw.ElapsedMilliseconds + ' ms' } else { '域名解析: 失败，建议用第 3 项或第 6 项看 DNS' }"
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4

:NETD
cls
echo ================= 网络体检：一次查完五个方面 =================
echo   大约 20 到 30 秒，只读检测，不改任何设置。
echo.
set "CKLOG=%LOGDIR%\netcheck_%DT%.txt"
if exist "%CKLOG%" del /f /q "%CKLOG%" >nul 2>&1
echo [1/5] 本机网卡与链路...
powershell -NoProfile -Command "$cfg=Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1; $na=Get-NetAdapter | Where-Object { -not $_.Virtual } | Select-Object -First 1; if($na){ '网卡    : ' + $na.Name + '   状态 ' + $na.Status + '   链路 ' + $na.LinkSpeed } else { '没有找到物理网卡' }; if($cfg){ '本机IP  : ' + $cfg.IPv4Address.IPAddress + '/' + $cfg.IPv4Address.PrefixLength; '默认网关: ' + $cfg.IPv4DefaultGateway.NextHop; '本机DNS : ' + ((Get-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias -AddressFamily IPv4).ServerAddresses -join ', ') } else { '本机还没拿到地址或网关' }" >> "%CKLOG%" 2>&1
echo [2/5] 连通性 与 DNS 耗时...
powershell -NoProfile -Command "$cfg=Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1; $gw=$cfg.IPv4DefaultGateway.NextHop; $sw=[System.Diagnostics.Stopwatch]::StartNew(); $pg=$false; if($gw){ $pg=Test-Connection -ComputerName $gw -Count 2 -Quiet }; $sw.Stop(); '网关  ' + $gw + '   通 ' + $pg + '   耗时 ' + $sw.ElapsedMilliseconds + ' ms'" >> "%CKLOG%" 2>&1
powershell -NoProfile -Command "$sw=[System.Diagnostics.Stopwatch]::StartNew(); $ex=Test-Connection -ComputerName '223.5.5.5' -Count 2 -Quiet; $sw.Stop(); '外网  223.5.5.5   通 ' + $ex + '   耗时 ' + $sw.ElapsedMilliseconds + ' ms'" >> "%CKLOG%" 2>&1
powershell -NoProfile -Command "$dns=@((Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.ServerAddresses.Count -gt 0 } | ForEach-Object { $_.ServerAddresses }) | Select-Object -Unique); if($dns.Count -eq 0){ '没有配置 DNS 服务器' }; foreach($s in $dns){ $sw=[System.Diagnostics.Stopwatch]::StartNew(); $r=$null; try{ $r=Resolve-DnsName 'www.baidu.com' -Server $s -DnsOnly -QuickTimeout -ErrorAction Stop }catch{}; $sw.Stop(); if($r){ '系统DNS  ' + $s + '   解析成功   ' + $sw.ElapsedMilliseconds + ' ms' } else { '系统DNS  ' + $s + '   解析失败或超时' } }" >> "%CKLOG%" 2>&1
powershell -NoProfile -Command "$sw=[System.Diagnostics.Stopwatch]::StartNew(); $r=$null; try{ $r=Resolve-DnsName 'www.baidu.com' -Server '223.5.5.5' -DnsOnly -QuickTimeout -ErrorAction Stop }catch{}; $sw.Stop(); if($r){ '公共DNS  223.5.5.5   解析成功   ' + $sw.ElapsedMilliseconds + ' ms' } else { '公共DNS  223.5.5.5   解析失败' }; $sw=[System.Diagnostics.Stopwatch]::StartNew(); $t=Test-NetConnection -ComputerName 'www.baidu.com' -Port 443 -WarningAction SilentlyContinue; $sw.Stop(); '网页443端口   通 ' + $t.TcpTestSucceeded + '   耗时 ' + $sw.ElapsedMilliseconds + ' ms'" >> "%CKLOG%" 2>&1
echo [3/5] 节能协商 与 电源管理...
powershell -NoProfile -Command "foreach($a in (Get-NetAdapterAdvancedProperty -ErrorAction SilentlyContinue | Where-Object { $_.RegistryKeyword -match 'GigaLite|EEE|Green|S5WakeOnLan|WolShutdownLinkSpeed|SpeedDuplex' } | Sort-Object DisplayName)){ '  ' + $a.DisplayName + ' = ' + $a.DisplayValue }; $cls='HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}'; foreach($k in (Get-ChildItem $cls -ErrorAction SilentlyContinue)){ $v=Get-ItemProperty -LiteralPath $k.PSPath -ErrorAction SilentlyContinue; if(-not $v.NetCfgInstanceId){ continue }; $nm=(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.InterfaceGuid -eq $v.NetCfgInstanceId }).Name; if(-not $nm){ continue }; if($null -eq $v.PnPCapabilities){ '  电源管理 ' + $nm + ' = 未设置，允许系统关网卡省电' } else { '  电源管理 ' + $nm + ' = PnPCapabilities ' + $v.PnPCapabilities } }" >> "%CKLOG%" 2>&1
echo [4/5] 快速启动 与 开机耗时...
powershell -NoProfile -Command "$p=Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -ErrorAction SilentlyContinue; if($null -eq $p.HiberbootEnabled){ '快速启动 = 未设置，等同开启' } elseif($p.HiberbootEnabled -eq 0){ '快速启动 = 已关闭' } else { '快速启动 = 已开启' }; $b=(Get-CimInstance Win32_OperatingSystem).LastBootUpTime; '本次开机 = ' + $b.ToString('yyyy-MM-dd HH:mm:ss'); '现在     = ' + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); '已开机   = ' + [math]::Round(((Get-Date) - $b).TotalMinutes, 1) + ' 分钟'" >> "%CKLOG%" 2>&1
powershell -NoProfile -Command "try{ $e=Get-EventLog -LogName System -Newest 300 -ErrorAction Stop | Where-Object { $_.Source -match 'Dhcp|Tcpip' } | Select-Object -First 4; if($e){ '最近网络事件:'; foreach($x in $e){ '  ' + $x.TimeGenerated.ToString('MM-dd HH:mm:ss') + '  ' + $x.Source + '  事件 ' + $x.EventID } } else { '没有找到网络事件记录' } }catch{ '读事件日志失败，跳过' }" >> "%CKLOG%" 2>&1
echo [5/5] 汇总...
echo.
echo ================== 体检结果 ==================
type "%CKLOG%"
echo.
echo ---------- 怎么读 ----------
echo 网关不通：链路还没起来，查网线、交换机口、网卡驱动
echo 网关通 但系统DNS 超过 3000ms 或失败：DNS 是元凶，用第 2 项修，或改公共 DNS
echo Gigabit Lite 与三项节能都写着开启：会让协商反复，用第 3 项关掉
echo 快速启动写着已开启：用第 3 项关掉再重启试
echo 开机到拿地址超过 15 秒：等 DHCP 慢，用第 6 项扫描后设固定 IP
echo 样样正常 开机还是等几十秒：多半是交换机端口放行慢，把网线直连路由器对比一次
echo.
echo   报告已存到 logs\netcheck_%DT%.txt
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4

:NET3
echo.
echo   深度修复会重置网络协议栈，效果等同于网卡恢复出厂设置：
echo     · 静态IP、自定义DNS 会被清空
echo     · 虚拟网卡、VPN、代理软件的设置可能需要重配
echo     · 必须重启电脑才能生效
echo.
choice /c yn /n /m "确认执行深度修复? [Y]继续  [N]返回: "
if errorlevel 2 goto M4
echo.
echo 正在重置 Winsock...
netsh winsock reset >> "%LOG%" 2>&1
echo 正在重置 TCP/IP...
netsh int ip reset "%LOGDIR%\ipreset_%DT%.log" >> "%LOG%" 2>&1
echo 正在重置 IPv4 设置...
netsh int ipv4 reset >> "%LOG%" 2>&1
echo 正在刷新 DNS...
ipconfig /flushdns >nul 2>&1
echo.
echo   完成，请重启电脑后再生效。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4

:NET7
cls
echo ================== 模块4  还原网卡与开机设置 ==================
set "NBK="
for /f "delims=" %%i in ('dir /b /od "%LOGDIR%\netbak_*.reg" 2^>nul') do if not defined NBK set "NBK=%%i"
if not defined NBK goto NET7NONE
echo   找到最早备份(第一次动手前的状态): %NBK%
echo   导入后会把网卡节能、电源管理、DNS 等全部恢复成做优化之前的样子
echo.
choice /c yn /n /m "确认还原? [Y]继续  [N]返回: "
if errorlevel 2 goto M4
"%SystemRoot%\System32\reg.exe" import "%LOGDIR%\%NBK%" >> "%LOG%" 2>&1
if errorlevel 1 (echo   还原失败，请手工导入 logs\%NBK%) else (echo   还原完成)
set "PNP=netpnp_%NBK:netbak_=%"
set "PNP=%PNP:.reg=.txt%"
if not exist "%LOGDIR%\%PNP%" goto NET7PNPEND
set "PNPREC=%LOGDIR%\%PNP%"
powershell -NoProfile -Command "$cls='HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}'; foreach($l in (Get-Content -LiteralPath $env:PNPREC)){ $a=$l.Split([char]124); if($a.Count -lt 2){ continue }; $p=$cls + '\' + $a[0]; if($a[1] -eq 'NONE'){ Remove-ItemProperty -LiteralPath $p -Name 'PnPCapabilities' -ErrorAction SilentlyContinue; '    已移除 ' + $a[0] + ' 里新增的省电设置' } else { New-ItemProperty -LiteralPath $p -Name 'PnPCapabilities' -Value ([int]$a[1]) -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null; '    已恢复 ' + $a[0] + ' 原值 ' + $a[1] } }" 2>&1
:NET7PNPEND
set "BTR=netboot_%NBK:netbak_=%"
set "BTR=%BTR:.reg=.txt%"
if not exist "%LOGDIR%\%BTR%" goto NET7BEND
set "NBTREC=%LOGDIR%\%BTR%"
powershell -NoProfile -Command "$ln=(Get-Content -LiteralPath $env:NBTREC -ErrorAction SilentlyContinue | Select-Object -First 1); if(-not $ln){ return }; $a=$ln.Split([char]124); if($a.Count -lt 2){ return }; $k='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power'; if($a[1] -eq 'NONE'){ Remove-ItemProperty -LiteralPath $k -Name 'HiberbootEnabled' -ErrorAction SilentlyContinue; '    快速启动设置已移除，恢复原样' } else { Set-ItemProperty -LiteralPath $k -Name 'HiberbootEnabled' -Value ([int]$a[1]) -Type DWord -ErrorAction SilentlyContinue; '    快速启动已恢复为原值 ' + $a[1] }" 2>&1
:NET7BEND
set "DNSREC=netdns_%NBK:netbak_=%"
set "DNSREC=%DNSREC:.reg=.txt%"
if not exist "%LOGDIR%\%DNSREC%" goto NET7DNSEND
set "DNSRECF=%LOGDIR%\%DNSREC%"
powershell -NoProfile -Command "foreach($l in (Get-Content -LiteralPath $env:DNSRECF -ErrorAction SilentlyContinue)){ $a=$l.Split([char]124); if($a.Count -lt 2){ continue }; $n=$a[0]; $sv=@($a[1].Split([char]44)); try{ Set-DnsClientServerAddress -InterfaceAlias $n -ServerAddresses $sv -ErrorAction Stop; '    ' + $n + '  DNS 已恢复为 ' + ($sv -join ',') }catch{ '    ' + $n + '  DNS 恢复失败: ' + $(if($_.Exception.Message){$_.Exception.Message}else{'未返回原因'}) } }" 2>&1
:NET7DNSEND
echo.
echo 正在重启网卡让还原生效...
powershell -NoProfile -Command "$a=Get-NetAdapter | Where-Object { -not $_.Virtual -and $_.Status -eq 'Up' } | Select-Object -First 1; if($a){ try{ Restart-NetAdapter -Name $a.Name -ErrorAction Stop; '    网卡 ' + $a.Name + ' 已重启' }catch{ '    网卡重启失败，请手动禁用再启用' } }" 2>&1
echo.
echo   如果还不生效，重启一次电脑。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4

:NET7NONE
echo   没有找到备份文件，说明还没执行过一键优化。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4


REM ============================================================
REM  模块4 扩展  开机后要等几十秒才通网  诊断与修复
REM ============================================================
:NET11
cls
echo ================= 开机连测：从开机到通网 逐秒记录 =================
echo   用法：开机后、网络还在转圈的时候立刻跑本项。
echo   连续采样 30 次，每次间隔 2 秒，总共约 60 到 90 秒。
echo   只读检测，不改任何设置，中途别关窗口。
echo.
set "BTLOG=%LOGDIR%\boottrace_%DT%.txt"
if exist "%BTLOG%" del /f /q "%BTLOG%" >nul 2>&1
powershell -NoProfile -Command "$log=$env:BTLOG; $t0=Get-Date; $fg=-1; $fd=-1; for($i=0;$i -lt 31;$i++){ $el=[int]((New-TimeSpan -Start $t0).TotalSeconds); $cfg=Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1; $na=Get-NetAdapter | Where-Object { -not $_.Virtual } | Select-Object -First 1; $ip=$cfg.IPv4Address.IPAddress; $g=$cfg.IPv4DefaultGateway.NextHop; $ls='无网卡'; if($na){ $ls=$na.Status + '/' + $na.LinkSpeed }; $pg=$false; if($g){ $pg=Test-Connection -ComputerName $g -Count 1 -Quiet }; $sw=[System.Diagnostics.Stopwatch]::StartNew(); $dok=$false; try{ $null=Resolve-DnsName 'www.baidu.com' -DnsOnly -QuickTimeout -ErrorAction Stop; $dok=$true }catch{}; $sw.Stop(); if($pg -and $fg -lt 0){ $fg=$el }; if($dok -and $fd -lt 0){ $fd=$el }; $line='第 ' + $el + ' 秒   链路:' + $ls + '   IP:' + $ip + '   网关通:' + $pg + '   DNS解析:' + $dok + '  解析耗时 ' + $sw.ElapsedMilliseconds + ' ms'; $line | Tee-Object -FilePath $log -Append; Start-Sleep -Seconds 2 }; '' | Tee-Object -FilePath $log -Append; ('小结：网关第一次通 = 第 ' + $fg + ' 秒      DNS 第一次解析成功 = 第 ' + $fd + ' 秒') | Tee-Object -FilePath $log -Append" 2>&1
echo.
echo ---------- 时间线怎么读 ----------
echo  1 网关第 0 到 8 秒就通、DNS 却要 30 秒以后：卡在 DNS 或上层，不是网卡链路
echo  2 网关也要 30 秒以上才通：卡在链路协商，重点查网线、交换机端口、网卡节能
echo  3 链路一直显示 Down 或 10 Mbps，后来突然变 100 Mbps：就是降速协商在反复，第 3 项必须执行成功
echo  4 网关和 DNS 都很早就通，但图标还在转圈：网络其实通了，是图标状态刷新慢，不影响上网
echo  5 前几秒 IP 为空，后面才出现：等等看 DHCP，若超过 15 秒才拿到，考虑固定 IP
echo.
echo   记录已存到 logs\boottrace_%DT%.txt，把这个文件发出来就能定位。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4

:NET12
cls
echo ============== 局域网扫描：谁在线 网关是谁 该配什么 ==============
echo   扫描本机所在网段的 1 到 254 号地址，大约 30 到 90 秒，设备多的网络更久。
echo   只读扫描，不改设置（除非你在最后选择设置）。
echo.
set "LANCSV=%LOGDIR%\lan_%DT%.csv"
set "LANLOG=%LOGDIR%\lan_%DT%.txt"
set "LANBESTF=%LOGDIR%\lanbest.txt"
if exist "%LANCSV%" del /f /q "%LANCSV%" >nul 2>&1
echo ---------- 1. 扫描在线设备 ----------
powershell -NoProfile -Command "& { $cfg=Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1; $ip=$cfg.IPv4Address.IPAddress; if(-not $ip){ '没有找到已联网的网卡，请先接通网络'; exit }; $pfx=($ip -split '\.')[0..2] -join '.'; '扫描网段: ' + $pfx + '.1 到 ' + $pfx + '.254'; $job=@(); foreach($i in 1..254){ $p=New-Object System.Net.NetworkInformation.Ping; $t=$p.SendPingAsync($pfx + '.' + $i, 900); $job += [pscustomobject]@{ IP=$pfx + '.' + $i; T=$t } }; [System.Threading.Tasks.Task[]]$ta=@($job | ForEach-Object { $_.T }); [void][System.Threading.Tasks.Task]::WaitAll($ta); $live=@($job | Where-Object { $_.T.Result.Status -eq 'Success' } | ForEach-Object { $_.IP }); '在线设备 ' + $live.Count + ' 台'; $nb=@{}; foreach($n in (Get-NetNeighbor -AddressFamily IPv4 -ErrorAction SilentlyContinue)){ if($n.LinkLayerAddress -and $n.LinkLayerAddress -ne '00-00-00-00-00-00'){ $nb[$n.IPAddress]=$n.LinkLayerAddress } }; $me=Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.InterfaceAlias -eq $cfg.InterfaceAlias } | Select-Object -First 1; if($me -and -not $nb.ContainsKey($ip)){ $nb[$ip]=$me.MacAddress }; $out=@(); $k=0; foreach($a in $live){ $mac='-'; if($nb.ContainsKey($a)){ $mac=$nb[$a] }; $nm='-'; if($k -lt 60){ try{ $r=Resolve-DnsName $a -Type PTR -QuickTimeout -ErrorAction Stop; $h=($r | Where-Object { $_.NameHost } | Select-Object -First 1).NameHost; if($h){ $nm=$h } }catch{}; $k++ }; $out += [pscustomobject]@{ IP=$a; MAC=$mac; NAME=$nm } }; $out | Sort-Object { [int](($_.IP -split '\.')[3]) } | Export-Csv -LiteralPath $env:LANCSV -NoTypeInformation -Encoding UTF8; $out | Sort-Object { [int](($_.IP -split '\.')[3]) } | ForEach-Object { '  ' + $_.IP.PadRight(16) + $_.MAC.PadRight(20) + $_.NAME } } 2>&1 | Tee-Object -FilePath $env:LANLOG"
echo.
echo ---------- 2. 对照本机配置 并 给建议 ----------
powershell -NoProfile -Command "& { $cfg=Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1; $ifn=$cfg.InterfaceAlias; $ip=$cfg.IPv4Address.IPAddress; $plen=$cfg.IPv4Address.PrefixLength; $gw=$cfg.IPv4DefaultGateway.NextHop; $dns=@((Get-DnsClientServerAddress -InterfaceAlias $ifn -AddressFamily IPv4).ServerAddresses); $rows=@(); if(Test-Path -LiteralPath $env:LANCSV){ $rows=@(Import-Csv -LiteralPath $env:LANCSV) }; $pfx=($ip -split '\.')[0..2] -join '.'; $used=@($rows | ForEach-Object { $_.IP }); '本机网卡  : ' + $ifn; '本机地址  : ' + $ip + ' /' + $plen; '默认网关  : ' + $gw; '本机 DNS  : ' + ($dns -join ', '); '所在网段  : ' + $pfx + '.0/24'; '在线设备  : ' + $rows.Count + ' 台'; ''; $mymac=''; $meA=Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.InterfaceAlias -eq $ifn } | Select-Object -First 1; if($meA){ $mymac=$meA.MacAddress }; $selfr=@($rows | Where-Object { $_.IP -eq $ip }); if($selfr.Count -gt 0 -and $mymac -and $selfr[0].MAC -ne '-' -and $selfr[0].MAC -ne $mymac){ '  警告: 本机IP ' + $ip + ' 被另一块网卡占用 MAC ' + $selfr[0].MAC + '，这是IP地址冲突，必须马上改本机IP' } else { '  冲突检查: 没发现本机IP被别人占用' }; $gwr=@($rows | Where-Object { $_.IP -eq $gw }); if($gwr.Count -gt 0){ '网关在线  : 是    MAC ' + $gwr[0].MAC } else { '网关在线  : 没回 ping，有些路由器默认禁 ping，不代表不通' }; $g53=$false; try{ $g53=(Test-NetConnection -ComputerName $gw -Port 53 -WarningAction SilentlyContinue).TcpTestSucceeded }catch{}; if($g53){ '网关DNS   : 开着 53 端口，DNS 可以直接指向网关 ' + $gw } else { '网关DNS   : 53 端口不通，DNS 应指向公共服务器' }; ''; $free=@(); foreach($i in 20..240){ $a=$pfx + '.' + $i; if($used -notcontains $a){ $free += $a } }; '空闲地址  : ' + (($free | Select-Object -First 6) -join ', ') + ' 等'; ''; '---------- 建议怎么配 ----------'; $best='223.5.5.5'; if($g53){ $best=$gw }; '  IP    : ' + $ip + '   （本机在用且没冲突，保持不动最稳）'; '  掩码  : 255.255.255.0'; '  网关  : ' + $gw; '  DNS   : ' + $best + ' , 119.29.29.29'; '  备选IP: ' + (($free | Select-Object -First 1)); ''; '可直接复制的命令:'; $q=[char]34; 'netsh interface ipv4 set address name=' + $q + $ifn + $q + ' static ' + $ip + ' 255.255.255.0 ' + $gw; 'netsh interface ipv4 set dnsservers name=' + $q + $ifn + $q + ' static ' + $best + ' primary'; 'netsh interface ipv4 add dnsservers name=' + $q + $ifn + $q + ' 119.29.29.29 index=2'; $best | Set-Content -LiteralPath $env:LANBESTF -Encoding ASCII } 2>&1 | Tee-Object -FilePath $env:LANLOG -Append"
echo.
echo   什么时候需要设固定 IP：开机后要等很久才通、IP 老是变、路由器 DHCP 不稳定。
echo   现在上网正常就别改，改了反而多一层麻烦。
echo.
echo.
set "IF3=%LOGDIR%\_ifname.txt"
set "IF1=%LOGDIR%\_ifip.txt"
set "IF2=%LOGDIR%\_ifgw.txt"
if exist "%IF3%" del /f /q "%IF3%" >nul 2>&1
if exist "%IF1%" del /f /q "%IF1%" >nul 2>&1
if exist "%IF2%" del /f /q "%IF2%" >nul 2>&1
powershell -NoProfile -Command "$c=Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1; if(-not $c){ exit }; Set-Content -LiteralPath '%IF3%' -Value $c.InterfaceAlias -Encoding Default; Set-Content -LiteralPath '%IF1%' -Value $c.IPv4Address.IPAddress -Encoding Default; Set-Content -LiteralPath '%IF2%' -Value $c.IPv4DefaultGateway.NextHop -Encoding Default" >nul 2>&1
set "IFN="
set "CIP="
set "CGW="
if exist "%IF3%" set /p IFN=<"%IF3%"
if exist "%IF1%" set /p CIP=<"%IF1%"
if exist "%IF2%" set /p CGW=<"%IF2%"
echo.
if "%IFN%"=="" echo   没读到网卡名，请先接通网络再进本项。
if not "%IFN%"=="" echo   网卡名 %IFN%   当前 IP %CIP%   网关 %CGW%
echo   下面按 1 就把这套配置直接写进本机，不用再手敲命令。
if "%IFN%"=="" echo   没读到网卡名，这一项跳过，先确认网线插好。
if "%IFN%"=="" goto NET12END
if "%CIP%"=="" echo   没读到当前 IP，这一项跳过。
if "%CIP%"=="" goto NET12END
if "%CGW%"=="" echo   没读到网关，这一项跳过。
if "%CGW%"=="" goto NET12END
echo.
echo   准备写入   IP %CIP%   掩码 255.255.255.0   网关 %CGW%
echo              DNS 223.5.5.5 和 119.29.29.29
echo   [1] 写进本机   [2] 先不改，只看结果
choice /c 12 /n /m "> "
if errorlevel 2 goto NET12END
set "CAND=%CIP%"
goto NETSTAP

:NET12END
echo   记录已存到 logs\lan_%DT%.txt
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4

REM ============================================================
REM  模块4 扩展  网络时间线  事后从事件日志还原开机过程
REM ============================================================
:NETLOG
cls
echo ========== 网络时间线：从系统日志还原这次开机 ==========
echo   不用在开机时守着跑，开机之后任何时候进本项都能看。
echo   原理：读系统自己记的事件日志，按开机时刻换算成相对秒数。
echo.
echo   正在读取，大约 10 到 20 秒...
set "TLLOG=%LOGDIR%\nettime_%DT%.txt"
if exist "%TLLOG%" del /f /q "%TLLOG%" >nul 2>&1
powershell -NoProfile -Command "$b=(Get-CimInstance Win32_OperatingSystem).LastBootUpTime; $o=@(); $o+='开机时刻 '+$b; $o+='已开机 '+[math]::Round(((Get-Date)-$b).TotalSeconds,0)+' 秒'; $o+=''; $o+='===== 网络连接与网络识别 ====='; try{ $e=@(Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-NetworkProfile/Operational';StartTime=$b}) }catch{ $e=@() }; if($e.Count -eq 0){ $o+='  没有记录' } else { foreach($x in ($e|Sort-Object TimeCreated|Select-Object -First 25)){ $o+='  +'+[math]::Round((($x.TimeCreated-$b).TotalSeconds),1)+' 秒  '+$x.Id+'  '+($x.Message -split '\r|\n')[0] } }; $o|Set-Content -LiteralPath $env:TLLOG -Encoding Default"
powershell -NoProfile -Command "$b=(Get-CimInstance Win32_OperatingSystem).LastBootUpTime; $o=@('','===== 互联网连通判定 NCSI（图标什么时候变正常）====='); try{ $e=@(Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-NCSI/Operational';StartTime=$b}) }catch{ $e=@() }; if($e.Count -eq 0){ $o+='  没有记录' } else { foreach($x in ($e|Sort-Object TimeCreated|Select-Object -First 15)){ $o+='  +'+[math]::Round((($x.TimeCreated-$b).TotalSeconds),1)+' 秒  '+$x.Id+'  '+($x.Message -split '\r|\n')[0] } }; Add-Content -LiteralPath $env:TLLOG -Value $o -Encoding Default"
powershell -NoProfile -Command "$b=(Get-CimInstance Win32_OperatingSystem).LastBootUpTime; $o=@('','===== DHCP 拿地址 ====='); try{ $e=@(Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Dhcp-Client/Admin';StartTime=$b}) }catch{ $e=@() }; if($e.Count -eq 0){ $o+='  没有记录（用固定 IP 时通常没有）' } else { foreach($x in ($e|Sort-Object TimeCreated|Select-Object -First 10)){ $o+='  +'+[math]::Round((($x.TimeCreated-$b).TotalSeconds),1)+' 秒  '+$x.Id+'  '+($x.Message -split '\r|\n')[0] } }; Add-Content -LiteralPath $env:TLLOG -Value $o -Encoding Default"
powershell -NoProfile -Command "$o=@('','===== NCSI 探测配置（精简系统常被改过）====='); $p='HKLM:\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet'; try{ $k=Get-ItemProperty -LiteralPath $p -ErrorAction Stop; $o+='  ActiveWebProbeHost    = ' + $k.ActiveWebProbeHost; $o+='  ActiveWebProbePath    = ' + $k.ActiveWebProbePath; $o+='  ActiveWebProbeContent = ' + $k.ActiveWebProbeContent; $o+='  EnableActiveProbing   = ' + $k.EnableActiveProbing; $o+='  ActiveDnsProbeHost    = ' + $k.ActiveDnsProbeHost; $o+='  ActiveDnsProbeContent = ' + $k.ActiveDnsProbeContent }catch{ $o+='  读不到 NCSI 配置：' + $_.Exception.Message }; $o | Add-Content -LiteralPath $env:TLLOG -Encoding Default"
powershell -NoProfile -Command "$o=@('','===== 现在实测两条探测通道 ====='); $u='http://www.msftconnecttest.com/connecttest.txt'; try{ $r=Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 8; $o+='  HTTP 探测  成功  ' + $r.StatusCode + '  返回 ' + $r.Content.Trim() }catch{ $o+='  HTTP 探测  失败  ' + $_.Exception.Message }; try{ $d=@(Resolve-DnsName 'dns.msftncsi.com' -Type A -ErrorAction Stop | Where-Object { $_.IPAddress }); if($d.Count -gt 0){ $o+='  DNS  探测  成功  ' + (($d | ForEach-Object { $_.IPAddress }) -join ',') } else { $o+='  DNS  探测  失败  没有解析结果' } }catch{ $o+='  DNS  探测  失败  ' + $_.Exception.Message }; $o | Add-Content -LiteralPath $env:TLLOG -Encoding Default"
powershell -NoProfile -Command "$b=(Get-CimInstance Win32_OperatingSystem).LastBootUpTime; $o=@('','===== 阶段小结 ====='); try{ $e=@(Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-NetworkProfile/Operational';StartTime=$b}) }catch{ $e=@() }; $c=@($e | Where-Object { $_.Id -eq 10000 } | Sort-Object TimeCreated | Select-Object -First 1); if($c.Count -gt 0){ $o+='  网络已连接              +' + [math]::Round((($c[0].TimeCreated-$b).TotalSeconds),1) + ' 秒' } else { $o+='  网络已连接              没有记录' }; $o | Add-Content -LiteralPath $env:TLLOG -Encoding Default"
powershell -NoProfile -Command "$b=(Get-CimInstance Win32_OperatingSystem).LastBootUpTime; $o=@(); try{ $n=@(Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-NCSI/Operational';StartTime=$b}) }catch{ $n=@() }; $f=@($n | Where-Object { $_.Message -match 'ActiveHttpProbeFailed' } | Sort-Object TimeCreated); if($f.Count -eq 0){ $o+='  HTTP 探测失败            一次都没有' } else { $o+='  HTTP 探测失败            ' + $f.Count + ' 次，第一次 +' + [math]::Round((($f[0].TimeCreated-$b).TotalSeconds),1) + ' 秒' }; $i=@($n | Where-Object { $_.Message -match 'PassivePacketHops' } | Sort-Object TimeCreated); if($i.Count -gt 0){ $o+='  靠被动包判定可上网      +' + [math]::Round((($i[0].TimeCreated-$b).TotalSeconds),1) + ' 秒' } else { $o+='  靠被动包判定可上网      没有记录' }; $o | Add-Content -LiteralPath $env:TLLOG -Encoding Default"
echo.
if exist "%TLLOG%" type "%TLLOG%"
echo.
echo ---------- 怎么读 ----------
echo 1 出现 10000 网络已连接、4002 已识别网络：这是系统认为网络可用的时刻
echo 2 出现 NCSI 的功能 Internet 原因 ActiveDnsProbeSucceeded：这是图标变正常、能上网的时刻
echo 3 上面两个都在开机后 10 秒内：网络没问题，图标晚只是视觉问题
echo 4 10000 出现得很晚：链路或 DHCP 真的慢，用第 3 项优化，或第 6 项设固定 IP
echo 5 某一段写着 没有记录：那条日志在这台机被关掉了，先启用再测
echo 6 HTTP 探测一直失败、最后靠被动包判定：系统探测地址可能被改过，看上面 NCSI 配置那一段
echo 7 EnableActiveProbing 是 0 或探测地址不是 msftconnecttest：这是图标晚亮的直接原因
echo.
echo   记录已存到 logs\nettime_%DT%.txt
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4


REM ============================================================
REM  模块4 扩展  固定IP助手  扫全网段 自动挑空闲地址
REM ============================================================
:NETFIXIP
cls
echo ========== 固定IP助手：扫全网段 自动挑一个空闲地址 ==========
echo   什么情况用本项：开机后要等十几秒才通网，多半是 DHCP 发地址慢。
echo   本项先扫全网段看谁在用地址，再自动挑一个没人用的，最后你按 1 才真的改。
echo   前面全是只读扫描，扫完你还能取消，什么都不动。
echo.
set "FW=%LOGDIR%\_fixip"
if exist "%FW%" rmdir /s /q "%FW%" >nul 2>&1
mkdir "%FW%" >nul 2>&1
echo   正在读本机网络配置，稍等几秒...
powershell -NoProfile -Command "$c=Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1; if(-not $c){ exit }; $d='%FW%'; Set-Content -LiteralPath ($d+'\ifn.txt') -Value $c.InterfaceAlias -Encoding Default; Set-Content -LiteralPath ($d+'\ip.txt') -Value $c.IPv4Address.IPAddress -Encoding Default; Set-Content -LiteralPath ($d+'\gw.txt') -Value $c.IPv4DefaultGateway.NextHop -Encoding Default; Set-Content -LiteralPath ($d+'\dh.txt') -Value $c.IPv4Address.PrefixOrigin -Encoding Default"
powershell -NoProfile -Command "$c=Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1; if(-not $c){ exit }; $s=@((Get-DnsClientServerAddress -InterfaceAlias $c.InterfaceAlias -AddressFamily IPv4).ServerAddresses); Set-Content -LiteralPath ('%FW%\dns.txt') -Value ($s -join ',') -Encoding Default"
set "IFN="
set "CIP="
set "CGW="
set "CDH="
set "CDNS="
if exist "%FW%\ifn.txt" set /p IFN=<"%FW%\ifn.txt"
if exist "%FW%\ip.txt" set /p CIP=<"%FW%\ip.txt"
if exist "%FW%\gw.txt" set /p CGW=<"%FW%\gw.txt"
if exist "%FW%\dh.txt" set /p CDH=<"%FW%\dh.txt"
if exist "%FW%\dns.txt" set /p CDNS=<"%FW%\dns.txt"
echo.
if "%IFN%"=="" echo   没读到已联网的网卡。请先插好网线、能上网，再进本项。
if not "%IFN%"=="" echo   网卡名 %IFN%
if not "%IFN%"=="" echo   当前IP %CIP%    网关 %CGW%
if not "%IFN%"=="" echo   地址来源 %CDH%    当前DNS %CDNS%
echo.
echo   [1] 扫描全网段 自动挑空闲地址 设为固定 IP
echo   [2] 改回自动获取（DHCP）
echo   [0] 返回模块4
echo.
echo   按数字键 1 或 2，按 0 返回: 
choice /c 120 /n /m "> "
if errorlevel 3 goto NETFIPEND
if errorlevel 2 goto NETDHCP
if not "%IFN%"=="" goto NETSTA
echo.
echo   没有网卡，做不了，3 秒后回模块4菜单
timeout /t 3 >nul
goto M4

:NETFIPEND
echo.
echo   没有做任何改动。看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4

REM ---------- 扫描并自动挑地址 ----------
:NETSTA
cls
echo ========== 第1步 扫描网段 1 到 254 ==========
echo   大约 8 到 20 秒，等它扫完，中间不用按键。
echo.
powershell -NoProfile -Command "$q=@(Get-Content '%FW%\ip.txt')[0]; $p=$q.Split('.'); $pre=$p[0]+'.'+$p[1]+'.'+$p[2]; $t=@(); foreach($i in 1..254){ $x=New-Object System.Net.NetworkInformation.Ping; $t+=$x.SendPingAsync($pre+'.'+$i,700) }; foreach($x in $t){ [void]$x.Wait(3000) }; $r=@('127.0.0.1'); foreach($x in $t){ if($x.Result.Status -eq 'Success'){ $r+=$x.Result.Address.ToString() } }; $r | Sort-Object -Unique | Set-Content -LiteralPath ('%FW%\live.txt') -Encoding Default"
echo   再记上 ARP 表里最近真通信过的设备（有的机器不回 ping）...
powershell -NoProfile -Command "$q=@(Get-Content '%FW%\ip.txt')[0]; $p=$q.Split('.'); $pre=$p[0]+'.'+$p[1]+'.'+$p[2]; $a=@(); try{ $n=@(Get-NetNeighbor -AddressFamily IPv4 -ErrorAction Stop) }catch{ $n=@() }; foreach($x in $n){ if($x.IPAddress -like ($pre+'.*') -and $x.LinkLayerAddress -and ($x.State -eq 'Reachable' -or $x.State -eq 'Permanent')){ $a+=$x.IPAddress } }; $a | Sort-Object -Unique | Set-Content -LiteralPath ('%FW%\arp.txt') -Encoding Default"
echo   合并两份清单...
powershell -NoProfile -Command "$u=@(); if(Test-Path '%FW%\live.txt'){ $u+=@(Get-Content '%FW%\live.txt') }; if(Test-Path '%FW%\arp.txt'){ $u+=@(Get-Content '%FW%\arp.txt') }; $u=@($u | Where-Object { $_ -match '^\d+\.\d+\.\d+\.\d+$' } | Sort-Object -Unique); $u | Set-Content -LiteralPath ('%FW%\used.txt') -Encoding Default; Set-Content -LiteralPath ('%FW%\cnt.txt') -Value $u.Count -Encoding Default"
echo   挑地址：先挑 250 到 200 这段，再到 199 到 20...
powershell -NoProfile -Command "$u=@(Get-Content '%FW%\used.txt'); $q=@(Get-Content '%FW%\ip.txt')[0]; $sp=$q.Split('.'); $pre=$sp[0]+'.'+$sp[1]+'.'+$sp[2]; $cand=''; $list=@(); foreach($i in 250..200){ $list+=$i }; foreach($i in 199..20){ $list+=$i }; foreach($i in $list){ $a=$pre+'.'+$i; if($u -contains $a){ continue }; $p1=New-Object System.Net.NetworkInformation.Ping; if($p1.Send($a,450).Status -eq 'Success'){ continue }; $p2=New-Object System.Net.NetworkInformation.Ping; if($p2.Send($a,450).Status -eq 'Success'){ continue }; $cand=$a; break }; Set-Content -LiteralPath ('%FW%\cand.txt') -Value $cand -Encoding Default"
powershell -NoProfile -Command "$u=@(Get-Content '%FW%\used.txt'); $q=@(Get-Content '%FW%\ip.txt')[0]; $sp=$q.Split('.'); $pre=$sp[0]+'.'+$sp[1]+'.'+$sp[2]; $f=@(); foreach($i in 250..200){ $a=$pre+'.'+$i; if($u -notcontains $a){ $f+=$a } }; if($f.Count -gt 8){ $f=@($f | Select-Object -First 8) }; Set-Content -LiteralPath ('%FW%\free.txt') -Value ($f -join ' ') -Encoding Default"
echo.
set "CAND="
set "NCNT="
set "FREEL="
if exist "%FW%\cand.txt" set /p CAND=<"%FW%\cand.txt"
if exist "%FW%\cnt.txt" set /p NCNT=<"%FW%\cnt.txt"
if exist "%FW%\free.txt" set /p FREEL=<"%FW%\free.txt"
echo ---------- 2. 扫到什么 ----------
echo   网段里查到的在用地址 %NCNT% 个（含本机、网关、路由器、其它电脑手机）
echo   250 到 200 这段里空着的 %FREEL%
echo.
if exist "%FW%\used.txt" type "%FW%\used.txt"
echo.
echo ---------- 3. 建议设成这个地址 ----------
if "%CAND%"=="" echo   从 250 一路往下到 20 都占满了，这种情况不要设固定 IP。
if not "%CAND%"=="" echo   IP    %CAND%
if not "%CAND%"=="" echo   掩码  255.255.255.0
if not "%CAND%"=="" echo   网关  %CGW%
if not "%CAND%"=="" echo   DNS   223.5.5.5  和  119.29.29.29
if not "%CAND%"=="" echo   依据  扫描时没人用，另外单独 ping 两次也没回应
echo.
if "%CAND%"=="" goto NETFIPEND
echo   设成固定 IP 的好处：开机带着地址起来，不用等 DHCP 那十几秒。
echo   设完立刻生效，不用重启；想改回去随时进本项按 2。
echo   [1] 设成固定 IP   [2] 不设 回菜单
choice /c 12 /n /m "> "
if errorlevel 2 goto NETFIPEND

:NETSTAP
echo.
echo ---------- 4. 正在设置 ----------
netsh interface ipv4 set address name="%IFN%" static %CAND% 255.255.255.0 %CGW%
echo.
netsh interface ipv4 set dnsservers name="%IFN%" static 223.5.5.5 primary
netsh interface ipv4 add dnsservers name="%IFN%" 119.29.29.29 index=2
ipconfig /flushdns >nul 2>&1
echo.
echo ---------- 5. 回读确认 ----------
ipconfig | findstr /i "IPv4"
echo.
echo   测网关 %CGW%
ping -n 2 %CGW%
echo.
echo   测公网 223.5.5.5
ping -n 2 223.5.5.5
echo.
echo [%DT%] 设固定IP %CAND% 网卡 %IFN% 网关 %CGW% >> "%LOG%"
echo [%DT%] 设固定IP %CAND% 网卡 %IFN% 网关 %CGW% >> "%LOGDIR%\fixip_%DT%.txt"
echo   到底成没成，看上面回读的 IP 和 ping 结果；记录已存到 logs\fixip_%DT%.txt
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4

REM ---------- 改回自动获取 ----------
:NETDHCP
cls
echo ========== 改回自动获取（DHCP） ==========
echo   网卡名 %IFN%
echo.
netsh interface ipv4 set address name="%IFN%" source=dhcp
netsh interface ipv4 set dnsservers name="%IFN%" source=dhcp
echo.
echo   正在重新申请地址，稍等...
ipconfig /release >nul 2>&1
ipconfig /renew
echo.
ipconfig | findstr /i "IPv4"
echo [%DT%] 改回DHCP 网卡 %IFN% >> "%LOGDIR%\fixip_%DT%.txt"
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M4
REM ============================================================
REM  模块4 扩展  协议与链路深度优化
REM ============================================================
:NNET
cls
echo ========== 协议与链路深度优化 ==========
echo   这里只放别人实测有用、而且能还原的几项。
echo   要写注册表的地方，改前都会导出备份到 logs 目录。
echo.
echo   [1] 体检：协议栈参数 隧道 DNS hosts 网卡清单 一次看完
echo   [2] 修复 TCP 全局参数：把被优化软件改坏的自动调优和 RSS 改回默认
echo   [3] 关闭 IPv6 隧道：Teredo 6to4 ISATAP，减少开机探测等待
echo   [4] 还原 IPv6 隧道为系统默认
echo   [5] 清 DNS 缓存，并测一次解析速度
echo   [6] 限制更新分发：P2P 只走局域网，不占外网上行
echo   [7] 还原更新分发为系统默认
echo   [8] 关 PCIe 链路电源管理：网卡唤醒慢、待机掉线的机器用
echo   [0] 返回模块4菜单
echo.
echo   按数字键 1-8，按 0 返回: 
choice /c 123456780 /n /m "> "
if errorlevel 9 goto M4
if errorlevel 8 goto NPIC
if errorlevel 7 goto NDOOFF
if errorlevel 6 goto NDO
if errorlevel 5 goto NDNS
if errorlevel 4 goto NTUNOFF
if errorlevel 3 goto NTUN
if errorlevel 2 goto NTCP
if errorlevel 1 goto NINFO
goto M4

:NINFO
set "NF=%LOGDIR%\netdeep_%DT%.txt"
if exist "%NF%" del /f /q "%NF%" >nul 2>&1
echo.
echo 正在体检，要十几秒，请稍候...
powershell -NoProfile -Command "$o=@('---------- 协议栈全局参数 ----------'); $o+=netsh int tcp show global 2>&1; $o+=''; $o+='---------- IPv6 隧道 ----------'; foreach($n in @('teredo','6to4','isatap')){ $l=@(netsh int $n show state 2>&1) | Where-Object { $_ -match '状态|State' } | Select-Object -First 1; if(-not $l){ $l='读不到' }; $o+=('  ' + $n + ' : ' + ([string]$l).Trim()) }; $o | Set-Content -LiteralPath $env:NF -Encoding Default"
powershell -NoProfile -Command "$o=@(); $o+=''; $o+='---------- DNS 服务器 ----------'; Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.ServerAddresses.Count -gt 0 } | ForEach-Object { $o+=('  ' + $_.InterfaceAlias + ' : ' + ($_.ServerAddresses -join ', ')) }; $o | Add-Content -LiteralPath $env:NF -Encoding Default"
powershell -NoProfile -Command "$o=@(); $o+=''; $o+='---------- hosts 文件 ----------'; $h=Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'; if(Test-Path $h){ $e=@(Get-Content $h -ErrorAction SilentlyContinue | Where-Object { $_.Trim() -ne '' -and $_.Trim() -notmatch '^#' }); $o+=('  有效条目数 = ' + $e.Count); foreach($x in $e){ $o+=('  ' + $x) } } else { $o+='  读不到 hosts 文件' }; $o | Add-Content -LiteralPath $env:NF -Encoding Default"
powershell -NoProfile -Command "$o=@(); $o+=''; $o+='---------- 网卡清单 ----------'; Get-NetAdapter -ErrorAction SilentlyContinue | Sort-Object Name | ForEach-Object { $o+=('  [' + $_.Status + '] ' + $_.Name + ' | ' + $_.InterfaceDescription) }; $o | Add-Content -LiteralPath $env:NF -Encoding Default"
powershell -NoProfile -Command "$o=@(); $o+=''; $o+='---------- DNS 解析速度 ----------'; try{ $t=Measure-Command { Resolve-DnsName www.msftconnecttest.com -Type A -ErrorAction Stop | Out-Null }; $o+=('  解析用了 ' + [int]$t.TotalMilliseconds + ' 毫秒') }catch{ $o+='  解析失败：' + $_.Exception.Message }; $o | Add-Content -LiteralPath $env:NF -Encoding Default"
powershell -NoProfile -Command "$o=@(); $o+=''; $o+='---------- 更新分发 P2P ----------'; $k='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config'; $v=(Get-ItemProperty -LiteralPath $k -ErrorAction SilentlyContinue).DODownloadMode; $q='HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization'; $w=(Get-ItemProperty -LiteralPath $q -ErrorAction SilentlyContinue).DODownloadMode; if($null -eq $v){$v='未设置'}; if($null -eq $w){$w='未设置'}; $o+=('  系统值 = ' + $v + '   策略值 = ' + $w); $o+='  0 只用 HTTP  1 只局域网  3 互联网 P2P'; $o | Add-Content -LiteralPath $env:NF -Encoding Default"
if exist "%NF%" type "%NF%"
goto NNETEND

:NTCP
echo.
echo 正在把 TCP 全局参数恢复默认...
netsh int tcp set global autotuninglevel=normal
netsh int tcp set global rss=enabled
echo.
echo 回读下面这段，自动调优级别要是 normal，接收方缩放要是 enabled：
netsh int tcp show global
goto NNETEND

:NTUN
echo.
echo 正在关闭 IPv6 隧道...
netsh int teredo set state disabled
netsh int 6to4 set state disabled
netsh int isatap set state disabled
echo.
echo 回读三段状态，状态一栏是 disabled 就成了：
netsh int teredo show state
netsh int 6to4 show state
netsh int isatap show state
goto NNETEND

:NTUNOFF
echo.
echo 正在把 IPv6 隧道还原为系统默认...
netsh int teredo set state default
netsh int 6to4 set state default
netsh int isatap set state default
echo   已改回 default，重启后完全按系统策略走。
goto NNETEND

:NDNS
echo.
echo 正在清空 DNS 缓存并测速度...
ipconfig /flushdns
powershell -NoProfile -Command "try{ $t=Measure-Command { Resolve-DnsName www.msftconnecttest.com -Type A -ErrorAction Stop | Out-Null }; '清缓存后解析耗时 ' + [int]$t.TotalMilliseconds + ' 毫秒' }catch{ '解析失败：' + $_.Exception.Message }"
echo.
echo   判读：几十毫秒正常；上千毫秒说明首选 DNS 不可达，需要换 DNS。
goto NNETEND

:NDO
echo.
echo 正在把更新分发限制成只走局域网...
set "DOBK=%LOGDIR%\deliveryopt_%DT%.reg"
reg export "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization" "%DOBK%" /y >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v DODownloadMode /t REG_DWORD /d 1 /f
echo.
echo 回读：
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v DODownloadMode 2>nul
if errorlevel 1 (echo   写入没成功，请确认是用管理员身份运行) else (echo   已设为 1，只用 HTTP 加局域网对等)
echo   不再对外网上传，上行不会被更新分发占用。
echo   要还原就按 7。
echo [%DT%] 更新分发设为局域网 >> "%LOG%"
goto NNETEND

:NDOOFF
echo.
echo 正在还原更新分发为系统默认...
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v DODownloadMode /f
echo   已删除策略值，系统回到默认的 3。
echo [%DT%] 更新分发还原默认 >> "%LOG%"
goto NNETEND

:NPIC
echo.
echo 正在关闭 PCIe 链路电源管理...
powercfg /setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0
powercfg /setdcvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0
powercfg /setactive SCHEME_CURRENT
echo.
echo   已写入当前电源计划。本项适合网卡唤醒慢、待机后掉线的机器；
echo   普通台式机默认就是关，改完看不出差别是正常的。
echo [%DT%] 关闭 PCIe 链路电源管理 >> "%LOG%"
goto NNETEND

:NNETEND
echo.
echo   做完了。备份和记录都在 logs 目录。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto NNET
REM  模块 5  内存
REM ============================================================
:M5
cls
echo ================== 模块5  优化内存占用 ==================
echo ---------- 内存占用前10的进程 ----------
powershell -NoProfile -Command "Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 10 | ForEach-Object { '{0,8:N0} MB  {1}' -f ($_.WorkingSet64/1MB), $_.ProcessName }"
echo.
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; '优化前  可用物理内存: ' + [math]::Round($o.FreePhysicalMemory/1MB,2) + ' GB  /  共 ' + [math]::Round($o.TotalVisibleMemorySize/1MB,2) + ' GB'"
echo.
choice /c yn /n /m "是否执行内存整理? [Y]继续  [N]返回: "
if errorlevel 2 goto CANCEL
echo.
echo 正在整理各进程工作集，大约需要 10~30 秒...
powershell -NoProfile -Command "$q=[char]34; $cd='[DllImport(' + $q + 'psapi.dll' + $q + ')] public static extern bool EmptyWorkingSet(IntPtr h);'; try { Add-Type -MemberDefinition $cd -Name MemApi -Namespace Tool -ErrorAction Stop } catch { '内存接口加载失败，跳过整理：' + $_.Exception.Message }; $n=0; $c=0; foreach($p in Get-Process -ErrorAction SilentlyContinue){ $c++; try { if([Tool.MemApi]::EmptyWorkingSet($p.Handle)){ $n++ } } catch {} }; '已整理进程数: ' + $n + ' / 共 ' + $c + ' 个进程'"
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; '优化后  可用物理内存: ' + [math]::Round($o.FreePhysicalMemory/1MB,2) + ' GB  /  共 ' + [math]::Round($o.TotalVisibleMemorySize/1MB,2) + ' GB'"
echo.
echo   说明：这一步是让空闲进程把内存还给系统，效果是暂时的。
echo         如果内存常年吃紧，真正有效的是关掉不用的后台程序和浏览器标签页。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto MENU


REM ============================================================
REM  模块 6  DLL 与系统文件修复
REM ============================================================
:M6
cls
echo ================== 模块6  DLL 与系统文件修复 ==================
echo   说明：本模块只修系统自带的 DLL 和系统文件，
echo         不注册第三方 DLL，也不删除任何文件。
echo.
echo   [1] 检查关键系统 DLL 是否缺失
echo   [2] 重新注册微软核心组件 DLL
echo   [3] 运行系统文件完整性检查 sfc /scannow
echo   [4] 修复组件存储 DISM RestoreHealth
echo   [0] 返回主菜单
echo.
echo.
echo   按数字键 1-4，按 0 返回主菜单: 
choice /c 12340 /n /m "> "
if errorlevel 5 goto MENU
if errorlevel 4 goto M6D
if errorlevel 3 goto M6C
if errorlevel 2 goto M6B
if errorlevel 1 goto M6A
goto M6

:M6A
cls
echo ---------- 关键系统 DLL 存在性检查 ----------
echo.
set "DLLTXT=%LOGDIR%\dllcheck_%DT%.txt"
powershell -NoProfile -Command "$dl='jscript.dll','vbscript.dll','mshtml.dll','urlmon.dll','actxprxy.dll','shell32.dll','ole32.dll','oleaut32.dll','shdocvw.dll','browseui.dll','msi.dll','scrrun.dll','wintrust.dll','softpub.dll','cryptdlg.dll','mssip32.dll','comsvcs.dll','imgutil.dll','mshtmled.dll','inseng.dll','occache.dll','dxtrans.dll','dxtmsft.dll','msxml3.dll','msxml6.dll','hlink.dll'; $a=$env:SystemRoot+'\System32'; $b=$env:SystemRoot+'\SysWOW64'; $miss=0; foreach($x in $dl){ $p=Join-Path $a $x; $q=Join-Path $b $x; $s1=$(if(Test-Path -LiteralPath $p){(Get-Item -LiteralPath $p).Length}else{'缺失'}); $s2=$(if(Test-Path -LiteralPath $q){(Get-Item -LiteralPath $q).Length}else{'缺失'}); '{0,-16} 64位={1,-10} 32位={2}' -f $x,$s1,$s2; if(-not (Test-Path -LiteralPath $p)){$miss++} }; '' ; '64位目录缺失数量: '+$miss" > "%DLLTXT%" 2>&1
if exist "%DLLTXT%" type "%DLLTXT%"
echo.
echo   说明：64位指 System32，32位指 SysWOW64，个别项某一侧缺失是正常的。
echo   结果已写入：%DLLTXT%
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M6

:M6B
cls
echo ---------- 重新注册微软核心组件 DLL ----------
echo.
echo   只注册微软自带组件，不碰第三方 DLL，全程静默不弹窗，约需 30 秒。
echo.
choice /c yn /n /m "开始注册? [Y]开始  [N]返回: "
if errorlevel 2 goto M6
echo [%DT%] 模块6 重新注册组件 DLL >> "%LOG%"
set "AGTTXT=%LOGDIR%\regdll_%DT%.txt"
powershell -NoProfile -Command "$dl='actxprxy.dll','jscript.dll','vbscript.dll','mshtml.dll','mshtmled.dll','urlmon.dll','shdocvw.dll','browseui.dll','oleaut32.dll','ole32.dll','shell32.dll','msi.dll','scrrun.dll','wintrust.dll','softpub.dll','cryptdlg.dll','mssip32.dll','comsvcs.dll','imgutil.dll','inseng.dll','occache.dll','dxtrans.dll','dxtmsft.dll','msxml3.dll','msxml6.dll','hlink.dll'; $reg=Join-Path $env:SystemRoot 'System32\regsvr32.exe'; $ok=0; $skip=0; $fail=@(); foreach($x in $dl){ $p=Join-Path $env:SystemRoot ('System32\'+$x); if(-not (Test-Path -LiteralPath $p)){ $skip++; continue }; $r=Start-Process -FilePath $reg -ArgumentList ('/s '+$p) -Wait -PassThru; if($r.ExitCode -eq 0){ $ok++ } else { $fail += ($x+' 退出码 '+$r.ExitCode) } }; '注册成功: '+$ok+'   跳过(文件不存在): '+$skip; if($fail.Count -eq 0){ '失败: 无' } else { '失败 '+$fail.Count+' 项:'; $fail }" > "%AGTTXT%" 2>&1
if exist "%AGTTXT%" type "%AGTTXT%"
echo.
echo   结果已写入：%AGTTXT%
echo   说明：退出码非0通常表示该组件在当前系统无需注册，不影响使用。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M6

:M6C
cls
echo ---------- 系统文件完整性检查 sfc /scannow ----------
echo.
echo   这项检查会比对全部系统文件，通常要 5 到 20 分钟。
echo   期间别关窗口，可以干别的。
echo.
choice /c yn /n /m "开始检查? [Y]开始  [N]返回: "
if errorlevel 2 goto M6
echo [%DT%] 模块6 sfc /scannow 开始 >> "%LOG%"
sfc /scannow
echo [%DT%] 模块6 sfc /scannow 结束 >> "%LOG%"
echo.
echo   检查结束。详细日志在 C:\Windows\Logs\CBS\CBS.log
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M6

:M6D
cls
echo ---------- 修复组件存储 DISM ----------
echo.
echo   这是修系统映像的底层操作，需要联网取修复源。
echo   通常要 10 到 40 分钟，进度走到 100%% 才算完成。
echo.
choice /c yn /n /m "开始修复? [Y]开始  [N]返回: "
if errorlevel 2 goto M6
echo [%DT%] 模块6 DISM RestoreHealth 开始 >> "%LOG%"
DISM /Online /Cleanup-Image /RestoreHealth
echo [%DT%] 模块6 DISM RestoreHealth 结束 >> "%LOG%"
echo.
echo   修复结束。建议再用 [3] 跑一次 sfc /scannow 确认。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M6

REM ============================================================
REM  模块 7  桌面美化
REM ============================================================
:M7
cls
echo ============ 模块7  桌面美化（小箭头 + 快捷方式字样） ============
echo.
echo   [1] 一键去掉：小箭头  和  “快捷方式”字样
echo   [2] 一键恢复：两样都还原成系统默认
echo   [3] 重启资源管理器（手动，一般用不到）
echo   [4] 修复桌面图标显示异常（万一花了用这个）
echo   [0] 返回主菜单
echo.
echo   只改注册表设置和文件名，不删任何文件。
echo.
echo.
echo   按数字键 1-4，按 0 返回主菜单: 
choice /c 12340 /n /m "> "
if errorlevel 5 goto MENU
if errorlevel 4 goto M7E
if errorlevel 3 goto M7D
if errorlevel 2 goto M7B
if errorlevel 1 goto M7A
goto M7

:M7A
cls
echo ---------- 一键去掉：小箭头 和 “快捷方式”字样 ----------
echo.
echo   做法：删除 lnkfile / piffile 的 IsShortcut（纯注册表，不生成图标文件）
echo         再把桌面、公共桌面上已有的快捷方式改名
echo   副作用：快捷方式左下角的对话框小标记会一起消失，
echo           个别系统上“固定到任务栏”可能失效，用 [2] 随时能还原。
echo.
choice /c yn /n /m "确认执行? [Y]继续  [N]返回: "
if errorlevel 2 goto M7
echo.
echo 正在备份注册表...
reg export "HKLM\SOFTWARE\Classes\lnkfile" "%LOGDIR%\lnkfile_hklm_%DT%.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Classes\lnkfile" "%LOGDIR%\lnkfile_hkcu_%DT%.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Classes\piffile" "%LOGDIR%\piffile_hklm_%DT%.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Classes\piffile" "%LOGDIR%\piffile_hkcu_%DT%.reg" /y >nul 2>&1
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" "%LOGDIR%\explorer_hkcu_%DT%.reg" /y >nul 2>&1
echo   备份放在：%LOGDIR%
echo.
echo 正在去掉小箭头...
reg delete "HKLM\SOFTWARE\Classes\lnkfile" /v IsShortcut /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Classes\lnkfile" /v IsShortcut /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\piffile" /v IsShortcut /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Classes\piffile" /v IsShortcut /f >nul 2>&1
reg query "HKCR\lnkfile" /v IsShortcut >nul 2>&1
if errorlevel 1 (echo   [OK] 小箭头已去掉) else (echo   [提示] HKCR 里还能查到 IsShortcut，说明还有别的副本)
echo.
echo 正在设置新建快捷方式不带后缀...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v link /t REG_BINARY /d 00000000 /f >nul 2>&1
if errorlevel 1 (echo   [注意] 设置失败，可能需要管理员权限) else (echo   [OK] 已设置)
echo.
echo 正在给已有快捷方式改名...
set "RLOG=%LOGDIR%\rename_%DT%.txt"
set "LOGD=%LOGDIR%"
powershell -NoProfile -Command "$n=0;$s=0;$dirs=@([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('CommonDesktopDirectory'));foreach($d in $dirs){if(-not(Test-Path -LiteralPath $d)){continue};foreach($x in (Get-ChildItem -LiteralPath $d -Force -ErrorAction SilentlyContinue | Where-Object { $_.Extension -eq '.lnk' -or $_.Extension -eq '.url' })){$nm=$x.BaseName;$nn=$nm;if($nn.EndsWith(' - 快捷方式')){$nn=$nn.Substring(0,$nn.Length-' - 快捷方式'.Length).TrimEnd()};if($nn.EndsWith(' 快捷方式')){$nn=$nn.Substring(0,$nn.Length-' 快捷方式'.Length).TrimEnd()};if($nn.StartsWith('快捷方式 to ')){$nn=$nn.Substring('快捷方式 to '.Length).Trim()};if($nn.StartsWith('快捷方式 - ')){$nn=$nn.Substring('快捷方式 - '.Length).Trim()};if($nn.EndsWith(' -')){$nn=$nn.Substring(0,$nn.Length-2).TrimEnd()};if($nn -ne $nm -and $nn -ne ''){$ext=$x.Extension;$tg=Join-Path $d ($nn+$ext);if(Test-Path -LiteralPath $tg){'  跳过重名: '+$x.Name;$s++}else{try{Rename-Item -LiteralPath $x.FullName -NewName ($nn+$ext) -ErrorAction Stop;Add-Content -LiteralPath $env:RLOG -Value ($x.FullName+'|'+$tg) -Encoding Default;'  改名: '+$x.Name+'  ->  '+$nn+$ext;$n++}catch{'  改名失败: '+$x.Name}}}}};'  完成：改名 '+$n+' 个，跳过 '+$s+' 个'"
echo.
echo 正在重启资源管理器让改动生效...
taskkill /f /im explorer.exe >nul 2>&1
ping -n 3 127.0.0.1 >nul
start "" explorer.exe
ping -n 4 127.0.0.1 >nul
"%SystemRoot%\System32\ie4uinit.exe" -show >nul 2>&1
echo   完成。桌面已经刷新好了。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M7

:M7B
cls
echo ---------- 一键恢复：小箭头 和 “快捷方式”字样 ----------
echo.
echo   会把注册表设置还原，并按改名记录把快捷方式名字改回去。
echo.
choice /c yn /n /m "确认恢复? [Y]继续  [N]返回: "
if errorlevel 2 goto M7
echo.
echo 正在恢复小箭头...
reg add "HKLM\SOFTWARE\Classes\lnkfile" /v IsShortcut /t REG_SZ /f >nul 2>&1
reg add "HKCU\SOFTWARE\Classes\lnkfile" /v IsShortcut /t REG_SZ /f >nul 2>&1
reg add "HKLM\SOFTWARE\Classes\piffile" /v IsShortcut /t REG_SZ /f >nul 2>&1
reg add "HKCU\SOFTWARE\Classes\piffile" /v IsShortcut /t REG_SZ /f >nul 2>&1
reg query "HKCR\lnkfile" /v IsShortcut >nul 2>&1 && echo   [OK] 小箭头已恢复 || echo   [注意] 小箭头没恢复成功
echo.
echo 正在还原新建快捷方式的后缀...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v link /f >nul 2>&1
echo   [OK] 已还原
echo.
echo 正在清理旧版空白图标法留下的东西...
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Shell Icons" /v 29 /f >nul 2>&1
if exist "%ProgramData%\SysCleanTool" rd /s /q "%ProgramData%\SysCleanTool" >nul 2>&1
echo   [OK] 已清理
echo.
echo 正在把快捷方式名字改回去...
set "LOGD=%LOGDIR%"
powershell -NoProfile -Command "$lf=Get-ChildItem -LiteralPath $env:LOGD -Filter 'rename_*.txt' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1;if(-not $lf){'  没有找到改名记录，只恢复了注册表设置'}else{$c=0;foreach($ln in (Get-Content -LiteralPath $lf.FullName -Encoding Default)){$a=$ln -split '\|';if($a.Count -eq 2){if((Test-Path -LiteralPath $a[1]) -and -not(Test-Path -LiteralPath $a[0])){try{Rename-Item -LiteralPath $a[1] -NewName (Split-Path -Path $a[0] -Leaf) -ErrorAction Stop;$c++}catch{}}}};'  已恢复名字 '+$c+' 个（依据 '+$lf.Name+'）'}"
echo.
echo 正在重启资源管理器让改动生效...
taskkill /f /im explorer.exe >nul 2>&1
ping -n 3 127.0.0.1 >nul
start "" explorer.exe
ping -n 4 127.0.0.1 >nul
"%SystemRoot%\System32\ie4uinit.exe" -show >nul 2>&1
echo   完成。桌面已经刷新好了。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M7

:M7D
cls
echo ---------- 重启资源管理器 ----------
echo.
echo   会关闭所有文件夹窗口，任务栏会闪一下然后自动恢复。
echo.
choice /c yn /n /m "现在重启资源管理器? [Y]继续  [N]返回: "
if errorlevel 2 goto M7
echo 正在关闭资源管理器...
taskkill /f /im explorer.exe >nul 2>&1
ping -n 3 127.0.0.1 >nul
echo 正在重新启动资源管理器...
start "" explorer.exe
ping -n 2 127.0.0.1 >nul
echo   完成。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M7

:M7E
cls
echo ---------- 修复桌面图标显示异常 ----------
echo.
echo   桌面图标变白、变花、显示成别的程序样子时用这一项。
echo   会关闭所有文件夹窗口，任务栏会闪一下。
echo.
choice /c yn /n /m "现在重建图标缓存? [Y]继续  [N]返回: "
if errorlevel 2 goto M7
echo 正在关闭资源管理器...
taskkill /f /im explorer.exe >nul 2>&1
ping -n 3 127.0.0.1 >nul
echo 正在删除旧的图标缓存...
del /f /q "%LOCALAPPDATA%\IconCache.db" >nul 2>&1
del /f /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1
del /f /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
echo 正在重启资源管理器...
start "" explorer.exe
ping -n 4 127.0.0.1 >nul
"%SystemRoot%\System32\ie4uinit.exe" -show >nul 2>&1
echo.
echo   完成。图标会重新生成，头几秒可能显示得慢一点。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M7
REM ============================================================
REM  模块 8  系统体检
REM ============================================================
:M8
cls
echo ============ 模块8  系统体检（以只读为主） ============
echo.
echo   [1] 系统与硬件总览
echo   [2] 设备管理器里的异常设备
echo   [3] 最近的系统错误记录
echo   [4] 检查孤儿服务：服务指向的程序已不存在，可一键设成禁用
echo   [5] 检查残留计划任务：任务指向的程序已不存在
echo   [0] 返回主菜单
echo.
echo.
echo   按数字键 1-5，按 0 返回主菜单: 
choice /c 123450 /n /m "> "
if errorlevel 6 goto MENU
if errorlevel 5 goto M8E
if errorlevel 4 goto M8D
if errorlevel 3 goto M8C
if errorlevel 2 goto M8B
if errorlevel 1 goto M8A
goto M8

:M8A
cls
echo ---------- 系统与硬件总览 ----------
echo.
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; $c=Get-CimInstance Win32_ComputerSystem; $p=Get-CimInstance Win32_Processor | Select-Object -First 1; $b=Get-CimInstance Win32_BaseBoard; $m=Get-CimInstance Win32_PhysicalMemory | ForEach-Object { [math]::Round($_.Capacity/1GB,0) }; '系统版本: ' + $o.Caption + '  ' + $o.Version + '  内部版本 ' + $o.BuildNumber; '安装日期: ' + $(if($o.InstallDate){ $o.InstallDate.ToString('yyyy-MM-dd') } else { '未知' }); '计算机名: ' + $c.Name; '处理器  : ' + $p.Name.Trim() + '  ' + $p.NumberOfCores + ' 核 ' + $p.NumberOfLogicalProcessors + ' 线程'; '内存合计: ' + [math]::Round($c.TotalPhysicalMemory/1GB,2) + ' GB  内存条: ' + ($m -join ' + '); '显卡    : ' + ((Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name }) -join '、'); '主板    : ' + $b.Manufacturer + ' ' + $b.Product; '开机时间: ' + $o.LastBootUpTime.ToString('yyyy-MM-dd HH:mm') + '  已运行 ' + [math]::Round(((Get-Date)-$o.LastBootUpTime).TotalHours,1) + ' 小时'"
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M8

:M8B
cls
echo ---------- 设备管理器里的异常设备 ----------
echo.
powershell -NoProfile -Command "try { $d=@(Get-PnpDevice -ErrorAction Stop | Where-Object { $_.Present -and $_.Status -ne 'OK' }); if($d.Count -eq 0){ '设备管理器里没有异常设备，全部正常。' } else { '发现 ' + $d.Count + ' 个异常设备：'; $d | Sort-Object Status | ForEach-Object { '  [' + $_.Status + '] ' + $_.Class + ' / ' + $_.FriendlyName } } } catch { '当前系统读不到设备状态（PowerShell 组件可能被精简），请直接打开设备管理器查看' }"
echo.
echo   处理建议：状态为 Error 的先重装驱动；Unknown 的多是插过没装好驱动的设备。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M8

:M8C
cls
echo ---------- 最近的系统错误记录 ----------
echo.
powershell -NoProfile -Command "try { $e=@(Get-EventLog -LogName System -EntryType Error -Newest 10 -ErrorAction Stop); if($e.Count -eq 0){ '系统日志里没有错误记录。' } else { '最近 ' + $e.Count + ' 条系统错误，时间倒序：'; $e | ForEach-Object { $m=''; try { $x=$_.Message; if($x){ $m=($x -split [Environment]::NewLine)[0]; if($m.Length -gt 70){ $m=$m.Substring(0,70) } } } catch { $m='（消息无法解析）' }; $_.TimeGenerated.ToString('MM-dd HH:mm') + '  ' + $_.Source + '  ID=' + $_.EventID + '   ' + $m } } } catch { '读取系统日志失败：' + $_.Exception.Message }"
echo.
echo   说明：ID 41、7000、7001 这类多半是断电或驱动问题；反复出现的才值得追。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M8

:M8D
cls
echo ---------- 孤儿服务检查 ----------
echo   判断依据：服务登记的可执行文件路径已经不存在
echo   典型例子：软件升级换了文件名，旧服务留在系统里
echo.
echo 正在逐个核对，请稍候...
echo.
set "SVCTXT=%LOGDIR%\svcscan_%DT%.txt"
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $q=[char]34; $L=@(); Get-CimInstance Win32_Service | ForEach-Object { $pn=$_.PathName; if(-not $pn){ return }; $pn=$pn.Trim(); if($pn.StartsWith($q)){ $exe=($pn.Substring(1) -split $q)[0] } elseif($pn -match '^(.+?\.exe)(\s|$)'){ $exe=$Matches[1] } else { $exe=$null }; if(-not $exe){ return }; $exe=[Environment]::ExpandEnvironmentVariables($exe.Trim()); if(-not (Test-Path -LiteralPath $exe)){ $L += ,@($_.Name,$_.DisplayName,$_.StartMode,$exe) } }; if($L.Count -eq 0){ '没有发现孤儿服务，所有服务指向的程序都存在。' } else { '发现 ' + $L.Count + ' 个孤儿服务：'; $i=0; foreach($x in $L){ $i++; [string]$i + '. ' + $x[1] + '   服务名=' + $x[0]; '   启动方式: ' + $x[2]; '   指向    : ' + $x[3] } }" > "%SVCTXT%" 2>&1
if exist "%SVCTXT%" type "%SVCTXT%"
echo.
set "SN=1"
findstr /c:"没有发现孤儿服务" "%SVCTXT%" >nul 2>&1
if not errorlevel 1 set "SN=0"
if "%SN%"=="0" goto M8DNONE
choice /c yn /n /m "把它们设成禁用吗? 只改启动方式，不删服务 [Y]设禁用  [N]跳过: "
if errorlevel 2 goto M8DEND
echo.
echo 正在逐项备份注册表并设成禁用...
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $q=[char]34; $n=0; $f=@(); Get-CimInstance Win32_Service | ForEach-Object { $pn=$_.PathName; if(-not $pn){ return }; $svc=$_; $pn=$pn.Trim(); if($pn.StartsWith($q)){ $exe=($pn.Substring(1) -split $q)[0] } elseif($pn -match '^(.+?\.exe)(\s|$)'){ $exe=$Matches[1] } else { $exe=$null }; if(-not $exe){ return }; $exe=[Environment]::ExpandEnvironmentVariables($exe.Trim()); if(-not (Test-Path -LiteralPath $exe)){ $nm=$svc.Name; try { $bk=Join-Path $env:LOGDIR ('svcBK_'+$nm+'_'+$env:DT+'.reg'); $null = & reg.exe export ('HKLM\SYSTEM\CurrentControlSet\Services\'+$nm) $bk /y 2>&1; Set-Service -Name $nm -StartupType Disabled -ErrorAction Stop; Add-Content -LiteralPath $env:LOG -Value ('禁用孤儿服务: '+$nm+' | '+$exe) -Encoding Default; $n++ } catch { $f += $nm } } }; '已设禁用: ' + $n; if($f.Count -gt 0){ '失败 ' + $f.Count + ' 项:'; $f }"
echo.
echo   说明：设成禁用后重启也不再自动启动，注册表已逐项备份在日志目录。
echo   要恢复就执行：sc config 服务名 start= demand
goto M8DEND
:M8DNONE
echo.
echo   没有需要处理的孤儿服务。
:M8DEND
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M8

:M8E
cls
echo ---------- 残留计划任务检查 ----------
echo   判断依据：任务要启动的程序路径已经不存在
echo.
powershell -NoProfile -Command "$q=[char]34; $L=@(); Get-ScheduledTask -ErrorAction SilentlyContinue | ForEach-Object { $t=$_; foreach($a in $t.Actions){ $e=$a.Execute; if(-not $e){ continue }; $e=[Environment]::ExpandEnvironmentVariables($e.Trim()).Trim($q); if($e -match '[\\/]'){ if(-not (Test-Path -LiteralPath $e)){ $L += ,@(($t.TaskPath+$t.TaskName),$e) } } } }; if($L.Count -eq 0){ '没有发现指向已删除程序的计划任务。' } else { '发现 ' + $L.Count + ' 个疑似残留任务（只提示，不删除）：'; $i=0; foreach($x in $L){ $i++; [string]$i + '. ' + $x[0]; '   指向: ' + $x[1] } }"
echo.
echo   要清理的话：开始菜单搜“任务计划程序”，按上面的名称找到后删除。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M8

REM ============================================================
REM  模块 9  深度维护
REM ============================================================
:M9
cls
echo ============ 模块9  深度维护 ============
echo.
echo   [1] 清空回收站：只清当前账户，和资源管理器效果一样
echo   [2] 深度清空回收站：连旧系统和其他账户的残留一起清，占空间大头
echo   [3] 清理组件存储旧版本：DISM，通常能释放几个G
echo   [4] 重建字体缓存与缩略图缓存
echo   [5] 查看并备份 hosts 文件
echo   [0] 返回主菜单
echo.
echo.
echo   按数字键 1-5，按 0 返回主菜单: 
choice /c 123450 /n /m "> "
if errorlevel 6 goto MENU
if errorlevel 5 goto M9D
if errorlevel 4 goto M9C
if errorlevel 3 goto M9B
if errorlevel 2 goto M9A2
if errorlevel 1 goto M9A
goto M9

:M9A
cls
echo ---------- 清空回收站 ----------
echo.
powershell -NoProfile -Command "$s=(New-Object -ComObject Shell.Application).Namespace(10).Items(); $t=0; foreach($x in $s){ $t+=$x.Size }; '回收站内项目: ' + @($s).Count + ' 个，合计 ' + [math]::Round($t/1MB,1) + ' MB'"
echo.
echo   注意：清空是永久删除，不进回收站，删了找不回。
echo.
choice /c yn /n /m "确认要清空回收站? [Y]继续  [N]返回: "
if errorlevel 2 goto M9
choice /c yn /n /m "再确认一次，删了找不回 [Y]清空  [N]算了: "
if errorlevel 2 goto M9
echo.
echo 正在清空...
powershell -NoProfile -Command "try { Clear-RecycleBin -Force -ErrorAction Stop; '已清空。' } catch { '清空未完成：' + $_.Exception.Message; '如果一直报错，改用本菜单第 2 项深度清空。' }"
echo [%DT%] 清空回收站 >> "%LOG%"
echo.
echo   完成。可用空间：
powershell -NoProfile -Command "$d=Get-PSDrive C; 'C盘可用 ' + [math]::Round($d.Free/1GB,1) + ' GB'"
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M9

:M9A2
cls
echo ---------- 深度清空回收站 ----------
echo   资源管理器只清当前账户；旧系统重装前留下的、其他账户的残留，
echo   右键清空根本清不掉，这些往往才是占空间的大头。
echo.
echo 正在统计各盘回收站占用...
powershell -NoProfile -Command "$t=0; foreach($r in @('C:\','D:\','E:\','F:\')){ $p=$r+'$Recycle.Bin'; if(Test-Path -LiteralPath $p){ $s=(Get-ChildItem -LiteralPath $p -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum); '  ' + $r + '  ' + [math]::Round($s.Sum/1MB,1) + ' MB  （' + $s.Count + ' 个文件）'; $t+=$s.Sum } }; '  合计 ' + [math]::Round($t/1MB,1) + ' MB'"
echo.
echo 占用最大的前 10 个残留文件：
powershell -NoProfile -Command "$a=@(); foreach($r in @('C:\','D:\','E:\','F:\')){ $p=$r+'$Recycle.Bin'; if(Test-Path -LiteralPath $p){ Get-ChildItem -LiteralPath $p -Recurse -Force -File -ErrorAction SilentlyContinue | ForEach-Object { $a += $_ } } }; if($a.Count -eq 0){ '  没有残留文件。' } else { $a | Sort-Object Length -Descending | Select-Object -First 10 | ForEach-Object { '  ' + [math]::Round($_.Length/1MB,1) + ' MB  ' + $_.Directory.Name + '\' + $_.Name } }"
echo.
echo   注意：这一步是永久删除，删了找不回。
echo         只清各盘的 回收站 目录，不碰其他位置的任何文件。
echo.
choice /c yn /n /m "确认深度清空? [Y]清空  [N]返回: "
if errorlevel 2 goto M9
choice /c yn /n /m "再确认一次，删了找不回 [Y]清空  [N]算了: "
if errorlevel 2 goto M9
echo.
echo 正在清理，文件多时需要一两分钟，别关窗口...
powershell -NoProfile -Command "$ok=0; $bad=0; $freed=0; foreach($r in @('C:\','D:\','E:\','F:\')){ $p=$r+'$Recycle.Bin'; if(-not (Test-Path -LiteralPath $p)){ continue }; foreach($d in (Get-ChildItem -LiteralPath $p -Force -Directory -ErrorAction SilentlyContinue)){ $s=(Get-ChildItem -LiteralPath $d.FullName -Recurse -Force -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' } | Measure-Object Length -Sum).Sum; try { Get-ChildItem -LiteralPath $d.FullName -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction Stop }; $ok++; $freed+=$s } catch { $bad++ } } }; '清理完成：成功 ' + $ok + ' 个账户目录，失败 ' + $bad + ' 个，释放 ' + [math]::Round($freed/1MB,1) + ' MB'"
echo [%DT%] 深度清空回收站 >> "%LOG%"
echo.
echo 处理后的回收站占用：
powershell -NoProfile -Command "$t=0; foreach($r in @('C:\','D:\','E:\','F:\')){ $p=$r+'$Recycle.Bin'; if(Test-Path -LiteralPath $p){ $s=(Get-ChildItem -LiteralPath $p -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum); $t+=$s.Sum } }; '  剩余 ' + [math]::Round($t/1MB,1) + ' MB'"
echo.
echo   说明：只清回收站里的文件，账户目录和 desktop.ini 都保留，
echo         清完回收站功能照旧可用，不会出现“回收站已损坏”的提示。
echo         失败数不为 0 的话，通常是文件正被某个程序占用，关掉再试一次。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M9

:M9B
cls
echo ---------- 清理组件存储旧版本 ----------
echo.
echo   作用：删掉系统更新留下的旧版本组件，常见能释放 1~5 GB
echo   影响：不影响日常使用；代价是以后不能再卸载历史更新
echo   耗时：5 到 20 分钟，进度走到 100 才算完成
echo.
choice /c yn /n /m "开始清理? [Y]开始  [N]返回: "
if errorlevel 2 goto M9
echo.
echo 清理前 C盘空间：
powershell -NoProfile -Command "$d=Get-PSDrive C; '可用 ' + [math]::Round($d.Free/1GB,1) + ' GB'"
echo [%DT%] 组件存储清理 开始 >> "%LOG%"
echo.
DISM /Online /Cleanup-Image /StartComponentCleanup
echo [%DT%] 组件存储清理 结束 >> "%LOG%"
echo.
echo 清理后 C盘空间：
powershell -NoProfile -Command "$d=Get-PSDrive C; '可用 ' + [math]::Round($d.Free/1GB,1) + ' GB'"
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M9

:M9C
cls
echo ---------- 重建字体缓存与缩略图缓存 ----------
echo.
echo   适用：字体显示发虚、图片缩略图花掉、图标显示成别的程序
echo   会重启资源管理器，任务栏闪一下，文件夹窗口会关掉
echo.
choice /c yn /n /m "现在重建? [Y]继续  [N]返回: "
if errorlevel 2 goto M9
echo 正在关闭资源管理器...
taskkill /f /im explorer.exe >nul 2>&1
ping -n 3 127.0.0.1 >nul
echo 正在停止字体缓存服务...
net stop FontCache >nul 2>&1
echo 正在删除旧缓存...
del /f /q "%SystemRoot%\ServiceProfiles\LocalService\AppData\Local\FontCache\*" >nul 2>&1
del /f /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
del /f /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1
echo 正在恢复字体缓存服务...
net start FontCache >nul 2>&1
echo 正在重启资源管理器...
start "" explorer.exe
ping -n 4 127.0.0.1 >nul
"%SystemRoot%\System32\ie4uinit.exe" -show >nul 2>&1
echo.
echo   完成。缓存会重新生成，头几秒可能显示慢一点。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M9

:M9D
cls
echo ---------- hosts 文件 ----------
echo   路径：%SystemRoot%\System32\drivers\etc\hosts
echo.
set "HST=%SystemRoot%\System32\drivers\etc\hosts"
if not exist "%HST%" goto M9DNOHOST
echo ---------- 当前生效的自定义条目（# 开头是注释，不生效） ----------
powershell -NoProfile -Command "$p=$env:SystemRoot+'\System32\drivers\etc\hosts'; $l=Get-Content -LiteralPath $p -ErrorAction SilentlyContinue | Where-Object { $_.Trim() -ne '' -and -not $_.Trim().StartsWith('#') }; if(-not $l){ '没有任何自定义条目，hosts 是干净的。' } else { '自定义条目共 ' + @($l).Count + ' 行：'; $l }"
echo.
set "HBK=%LOGDIR%\hosts_bk_%DT%.txt"
copy /y "%HST%" "%HBK%" >nul 2>&1
if exist "%HBK%" echo   已备份到：%HBK%
echo.
choice /c yn /n /m "要还原成系统默认 hosts 吗? 会清掉所有自定义条目 [Y]还原  [N]返回: "
if errorlevel 2 goto M9
echo.
echo 正在写入默认内容，原文件已备份...
powershell -NoProfile -Command "$p=$env:SystemRoot+'\System32\drivers\etc\hosts'; $t=@('# Default hosts file restored by SysCleanTool','127.0.0.1  localhost','::1  localhost'); try { Set-Content -LiteralPath $p -Value $t -Encoding ASCII -ErrorAction Stop; '已还原为默认 hosts。' } catch { '写入失败：' + $_.Exception.Message }"
echo [%DT%] hosts 还原 >> "%LOG%"
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M9

:M9DNOHOST
echo   [注意] 没找到 hosts 文件，系统可能被精简掉了。
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto M9

REM ============================================================
REM ============================================================
REM  模块A  时间与更新修复
REM ============================================================
:MA
cls
echo ============ 模块A  时间与更新修复 ============
echo   这一组治的是常见小毛病：时间乱、同步失败、更新占空间、日志吃盘。
echo.
echo   [1] 时间体检：当前时间 时区 时间服务状态 上次同步情况 同步源
echo   [2] 重注册时间服务并立即同步：指定国内时间源，同步一次
echo   [3] 清空 Windows 更新下载缓存：治更新失败和占空间，先报大小
echo   [4] 限制事件日志上限为 32MB：防止日志把 C 盘吃掉
echo   [0] 返回主菜单
echo.
echo   按数字键 1-4，按 0 返回主菜单: 
choice /c 12340 /n /m "> "
if errorlevel 5 goto MENU
if errorlevel 4 goto MAD
if errorlevel 3 goto MAC
if errorlevel 2 goto MAB
if errorlevel 1 goto MAA
goto MA

:MAA
cls
echo ============ 模块A-1  时间体检 ============
echo.
echo ---------- 当前时间与时区 ----------
powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss'; (Get-TimeZone).DisplayName"
echo.
echo ---------- 时间服务 W32Time ----------
sc query w32time | findstr /i "STATE"
sc qc w32time | findstr /i "START_TYPE"
echo.
sc query w32time | findstr /i "RUNNING" >nul
if errorlevel 1 goto MAASTART
echo   服务状态：正在运行
goto MAAQ
:MAASTART
echo   服务状态：没在运行，先启动再查（下面第 2 项会把它设成自动启动）
net start w32time >nul 2>&1
ping -n 3 127.0.0.1 >nul
:MAAQ
echo.
echo ---------- 上次同步情况 ----------
w32tm /query /status
echo.
echo ---------- 现在用哪个时间源 ----------
w32tm /query /peers
echo.
echo   判读：偏差几百毫秒以内正常；几秒以上会出现证书报错、登录失败、时间戳错乱。
goto MAEND

:MAB
cls
echo ============ 模块A-2  重注册时间服务并同步 ============
echo.
echo 正在重注册时间服务...
net stop w32time >nul 2>&1
w32tm /unregister >nul 2>&1
w32tm /register >nul 2>&1
sc config w32time start= auto
net start w32time
ping -n 4 127.0.0.1 >nul
echo.
echo 正在指定国内时间源并同步...
w32tm /config /manualpeerlist:"ntp.aliyun.com,0x8 ntp1.aliyun.com,0x8 ntp.tencent.com,0x8" /syncfromflags:manual /reliable:no /update
w32tm /resync /rediscover
echo.
echo 回读同步状态：
w32tm /query /status
echo.
echo   如果还报错，多半是 123 端口被防火墙或路由器挡了，本机修不好。
echo [%DT%] 重注册时间服务并同步 >> "%LOG%"
goto MAEND

:MAC
cls
echo ============ 模块A-3  清空更新下载缓存 ============
echo.
echo 清理前的大小：
powershell -NoProfile -Command "$p=Join-Path $env:SystemRoot 'SoftwareDistribution\Download'; if(Test-Path $p){ $s=(Get-ChildItem $p -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; '  下载缓存约 ' + [math]::Round($s/1MB,1) + ' MB' } else { '  目录不存在' }"
echo.
choice /c yn /n /m "确认清空? [Y]清空  [N]返回: "
if errorlevel 2 goto MA
echo.
echo 正在停止更新相关服务...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
echo 正在清空下载目录...
powershell -NoProfile -Command "$p=Join-Path $env:SystemRoot 'SoftwareDistribution\Download'; Get-ChildItem $p -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue; $n=@(Get-ChildItem $p -Force -ErrorAction SilentlyContinue).Count; '  剩余条目数 ' + $n"
echo 正在恢复服务...
net start wuauserv >nul 2>&1
net start bits >nul 2>&1
sc query wuauserv | findstr /i "STATE"
echo [%DT%] 清空更新下载缓存 >> "%LOG%"
goto MAEND

:MAD
cls
echo ============ 模块A-4  限制事件日志上限 ============
echo.
echo 现在的大小上限（字节）：
wevtutil gl System | findstr /i maxSize
wevtutil gl Application | findstr /i maxSize
wevtutil gl Security | findstr /i maxSize
echo.
echo   三个日志各限到 32MB，只是设上限，不删历史记录。
choice /c yn /n /m "确认处理? [Y]处理  [N]返回: "
if errorlevel 2 goto MA
echo.
powershell -NoProfile -Command "$n=0; foreach($g in @('System','Application','Security')){ $v=[int]((wevtutil gl $g | Select-String 'maxSize').ToString().Split(':')[1].Trim()); if($v -gt 33554432){ wevtutil sl $g /ms:33554432; '  ' + $g + ' 原来 ' + [math]::Round($v/1MB) + ' MB，已限到 32 MB'; $n++ } else { '  ' + $g + ' 现在 ' + [math]::Round($v/1MB) + ' MB，不超过 32 MB，没动' } }; if($n -eq 0){ '  三个日志都在上限内，本项不用执行。' }"
echo [%DT%] 限制事件日志上限 >> "%LOG%"
goto MAEND

:MAEND
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto MA

REM ============================================================
REM  模块B  卡死与残留修复
REM ============================================================
:MB
cls
echo ============ 模块B  卡死与残留修复 ============
echo   这一组治的是：打印机任务清不掉、共享打不开、计划任务指向空、端口被谁占。
echo.
echo   [1] 打印队列卡死修复：停后台服务 清打印队列 再启服务
echo   [2] 清掉已保存的网络共享连接：共享提示密码错时用
echo   [3] 扫描指向不存在文件的计划任务：只列出，不删除
echo   [4] 端口与连接占用：谁占了端口、机器在连谁（只读）
echo   [5] 程序安装失败修复：装不上、弹“无法打开要写入的文件”时用
echo   [0] 返回主菜单
echo.
echo   按数字键 1-5，按 0 返回主菜单: 
choice /c 123450 /n /m "> "
if errorlevel 6 goto MENU
if errorlevel 5 goto MBE
if errorlevel 4 goto MBD
if errorlevel 3 goto MBC
if errorlevel 2 goto MBB
if errorlevel 1 goto MBA
goto MB

:MBA
cls
echo ============ 模块B-1  打印队列卡死修复 ============
echo.
echo 后台服务当前状态：
sc query spooler | findstr /i "STATE"
echo.
echo 队列里现在的文件：
powershell -NoProfile -Command "$p=Join-Path $env:SystemRoot 'System32\spool\PRINTERS'; if(Test-Path $p){ $f=@(Get-ChildItem $p -Force -ErrorAction SilentlyContinue); '  文件数 ' + $f.Count; foreach($x in $f){ '  ' + $x.Name + '  ' + $x.Length + ' 字节' } } else { '  目录不存在' }"
echo.
echo   清理会取消所有正在排队的打印任务。
choice /c yn /n /m "确认清理? [Y]清理  [N]返回: "
if errorlevel 2 goto MB
echo.
net stop spooler >nul 2>&1
powershell -NoProfile -Command "$p=Join-Path $env:SystemRoot 'System32\spool\PRINTERS'; Get-ChildItem $p -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue; $n=@(Get-ChildItem $p -Force -ErrorAction SilentlyContinue).Count; '  清理后剩余文件数 ' + $n"
net start spooler
echo 回读服务状态：
sc query spooler | findstr /i "STATE"
echo [%DT%] 清理打印队列 >> "%LOG%"
goto MBEND

:MBB
cls
echo ============ 模块B-2  清理网络共享连接 ============
echo.
echo 当前已连接的共享：
net use
echo.
echo   共享提示密码错误、或者明明改了密码还是进不去，多半是这里留着旧连接。
echo   清理只是断开连接，不会删除对方服务器上的任何文件。
choice /c yn /n /m "全部断开? [Y]断开  [N]返回: "
if errorlevel 2 goto MB
echo.
net use * /delete /y
echo.
echo 回读：
net use
echo [%DT%] 断开网络共享连接 >> "%LOG%"
goto MBEND

:MBC
cls
echo ============ 模块B-3  扫描残留计划任务 ============
echo   判断依据：任务要运行的程序路径已经不存在。
echo   本项只列出，不删除；要删请到任务计划程序里手动处理。
echo.
powershell -NoProfile -Command "$o=@(); Get-ScheduledTask -ErrorAction SilentlyContinue | ForEach-Object { $t=$_; foreach($a in $t.Actions){ $e=$a.Execute; if($e -and $e -match '^[A-Za-z]:' -and -not (Test-Path -LiteralPath $e)){ $o+=('  ' + $t.TaskPath + $t.TaskName + ' -> ' + ($e -replace '\s','?')) } } }; if($o.Count -eq 0){ '  没有发现指向不存在文件的计划任务' } else { '  发现 ' + $o.Count + ' 个，只列出不删除:'; $o }"
goto MBEND

:MBD
cls
echo ============ 模块B-4  端口与连接占用 ============
echo   装软件报端口被占，或者想看看机器在连谁，用这一项。
echo   只读，不结束任何进程。要结束进程请到任务管理器按 PID 找。
echo.
echo ---------- 正在监听的端口（前 20 个） ----------
powershell -NoProfile -Command "Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Sort-Object LocalPort | Select-Object -First 20 | ForEach-Object { $p=Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue; '  ' + $_.LocalAddress + ':' + $_.LocalPort + '   PID ' + $_.OwningProcess + '   ' + $p.ProcessName }"
echo.
echo ---------- 已建立的对外连接（前 20 个） ----------
powershell -NoProfile -Command "Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue | Where-Object { $_.RemoteAddress -ne '127.0.0.1' -and $_.RemoteAddress -ne '::1' } | Sort-Object RemoteAddress | Select-Object -First 20 | ForEach-Object { $p=Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue; '  ' + $_.RemoteAddress + ':' + $_.RemotePort + '   PID ' + $_.OwningProcess + '   ' + $p.ProcessName }"
echo.
echo   判读：127.0.0.1 上的监听是本机自己在用，正常。
echo         碰上不认识的进程在连境外地址，要查清它是哪个软件。
echo         端口被占时看 PID 对应的程序名，决定是关它还是换端口。
goto MBEND
REM ============================================================
REM  模块B-5  程序安装失败修复
REM ============================================================
:MBE
cls
echo ============ 模块B-5  程序安装失败修复 ============
echo   症状：装软件弹“无法打开要写入的文件，install.7z”，点重试还是不行。
echo   常见就三种情况：安装目录留着上次失败的半截文件、旧进程还占着这些文件、安全软件拦了对 Program Files 的写入。
echo   本项按 先查 再清 再装 的顺序走，每一步都先问你。
echo.
echo ---------- 第1步 查 ----------
set "MK="
set /p "MK=  输入软件名或关键字，直接回车用 Tencent: "
if not defined MK set "MK=Tencent"
echo   当前关键字：%MK%
set "OUT=%LOGDIR%\installfix_%DT%.txt"
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $ErrorActionPreference='SilentlyContinue'; $q=$env:MK; $root=@($env:ProgramFiles,${env:ProgramFiles(x86)},$env:ProgramData,$env:LOCALAPPDATA); '  一、常见安装与数据目录里名字含关键字的目录'; $list=@(); foreach($d in $root){ if($d -and (Test-Path -LiteralPath $d)){ $list += @(Get-ChildItem -LiteralPath $d -Directory -Force | Where-Object { $_.Name -like ('*'+$q+'*') }) } }; if($list.Count -eq 0){ '  没有找到名字含 ' + $q + ' 的目录' } else { foreach($i in $list){ $sz=(Get-ChildItem -LiteralPath $i.FullName -Recurse -File -Force | Measure-Object Length -Sum).Sum; if(-not $sz){$sz=0}; '{0,9:N1} MB  {1}' -f ($sz/1MB), $i.FullName } }" > "%OUT%" 2>nul
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $ErrorActionPreference='SilentlyContinue'; $q=$env:MK; '  二、路径落在这些目录里的进程'; $p=@(Get-Process | Where-Object { $_.Path -and ($_.Path -like ('*'+$q+'*')) }); if($p.Count -eq 0){ '  没有进程占着相关目录' } else { foreach($x in $p){ '  PID ' + $x.Id + '  ' + $x.ProcessName + '  ' + $x.Path } }" >> "%OUT%" 2>nul
for /f "usebackq delims=" %%a in ("%OUT%") do echo %%a
echo.
choice /c yn /n /m "  第2步 清：结束上面这些进程，再删除上面列出的残留目录? [Y]执行 [N]跳过: "
if errorlevel 2 goto MBEINSTALL
echo.
echo ---------- 结束进程 ----------
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $ErrorActionPreference='SilentlyContinue'; $q=$env:MK; $p=@(Get-Process | Where-Object { $_.Path -and ($_.Path -like ('*'+$q+'*')) }); if($p.Count -eq 0){ '  没有需要结束的进程' } else { foreach($x in $p){ try{ Stop-Process -Id $x.Id -Force -ErrorAction Stop; '  已结束 ' + $x.ProcessName + ' PID ' + $x.Id } catch { '  结束失败 ' + $x.ProcessName + ' PID ' + $x.Id } } }; Start-Sleep -Milliseconds 1500"
echo.
echo ---------- 删除残留目录 ----------
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $ErrorActionPreference='SilentlyContinue'; $q=$env:MK; $root=@($env:ProgramFiles,${env:ProgramFiles(x86)},$env:ProgramData,$env:LOCALAPPDATA); $list=@(); foreach($d in $root){ if($d -and (Test-Path -LiteralPath $d)){ $list += @(Get-ChildItem -LiteralPath $d -Directory -Force | Where-Object { $_.Name -like ('*'+$q+'*') }) } }; if($list.Count -eq 0){ '  没有可删的残留目录' } else { foreach($i in $list){ try{ Remove-Item -LiteralPath $i.FullName -Recurse -Force -ErrorAction Stop; '  已删除 ' + $i.FullName } catch { '  删不掉，可能仍被占用 ' + $i.FullName } } }"
echo.
echo ---------- 回读 ----------
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $ErrorActionPreference='SilentlyContinue'; $q=$env:MK; $root=@($env:ProgramFiles,${env:ProgramFiles(x86)},$env:ProgramData,$env:LOCALAPPDATA); $list=@(); foreach($d in $root){ if($d -and (Test-Path -LiteralPath $d)){ $list += @(Get-ChildItem -LiteralPath $d -Directory -Force | Where-Object { $_.Name -like ('*'+$q+'*') }) } }; if($list.Count -eq 0){ '  相关目录已清空' } else { foreach($i in $list){ '  仍存在 ' + $i.FullName } }"

:MBEINSTALL
echo.
echo ---------- 第3步 装 ----------
echo   给一个安装包路径，工具先把它复制到本机临时目录，再按打包方式选参数静默安装，装完回读结果。
echo   留空直接回车就跳过安装，只保留上面的清理结果。
set "PK="
set /p "PK=  安装包完整路径，可把文件直接拖进这个窗口: "
if not defined PK goto MBEEND
set "PK=%PK:"=%"
if exist "%PK%" goto MBEPACK
echo   找不到这个文件，跳过安装：%PK%
goto MBEEND

:MBEPACK
set "TMPF=%LOGDIR%\pk_%DT%.tmp"
powershell -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $s=[IO.File]::OpenRead($env:PK); $b=New-Object byte[] (2097152); $f=@{}; while(($n=$s.Read($b,0,$b.Length)) -gt 0){ $t=[Text.Encoding]::ASCII.GetString($b,0,$n); if($t.Contains('Nullsoft')){$f['N']=1}; if($t.Contains('Inno Setup')){$f['I']=1}; if($t.Contains('InstallShield')){$f['S']=1} }; $s.Close(); if($f['N']){'NSIS'} elseif($f['I']){'INNO'} elseif($f['S']){'IS'} else {'UNKNOWN'}" > "%TMPF%" 2>nul
set "PACKER="
set /p "PACKER=" < "%TMPF%"
if not defined PACKER set "PACKER=UNKNOWN"
powershell -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $i=Get-Item -LiteralPath $env:PK; $dl=$i.PSDrive.Name; $t=''; try{ $t=(Get-Volume -DriveLetter $dl).DriveType }catch{}; if($t -eq 'Removable'){ $o=Join-Path $env:TEMP ('pkg_'+$i.Name); Copy-Item -LiteralPath $env:PK -Destination $o -Force; $o } else { $i.FullName }" > "%TMPF%" 2>nul
set "PK2="
set /p "PK2=" < "%TMPF%"
if not defined PK2 set "PK2=%PK%"
echo   打包方式：%PACKER%
echo   实际使用：%PK2%
set "ARGS="
if /i "%PACKER%"=="NSIS" set "ARGS=/S"
if /i "%PACKER%"=="INNO" set "ARGS=/SILENT /SP-"
if not defined ARGS goto MBEMANUAL
echo   静默参数：%ARGS%
choice /c yn /n /m "  开始静默安装? [Y]安装 [N]跳过: "
if errorlevel 2 goto MBEMANUAL
echo.
echo   正在安装，界面可能不出现，属正常，请等它跑完。
start "" /wait "%PK2%" %ARGS%
echo   安装程序已返回，等 8 秒再回读。
timeout /t 8 /nobreak >nul
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936); $ErrorActionPreference='SilentlyContinue'; $q=$env:MK; $root=@($env:ProgramFiles,${env:ProgramFiles(x86)}); $list=@(); foreach($d in $root){ if($d -and (Test-Path -LiteralPath $d)){ $list += @(Get-ChildItem -LiteralPath $d -Directory -Force | Where-Object { $_.Name -like ('*'+$q+'*') }) } }; if($list.Count -eq 0){ '  还是没看到相关目录，安装可能没成功，建议双击安装包手动装一次' } else { foreach($i in $list){ '  目录 ' + $i.FullName; $ex=@(Get-ChildItem -LiteralPath $i.FullName -Recurse -File -Filter *.exe -ErrorAction SilentlyContinue | Select-Object -First 6); foreach($e in $ex){ '    ' + $e.Name + '  版本 ' + $e.VersionInfo.FileVersion } } }"
goto MBEEND

:MBEMANUAL
echo.
echo   没有自动装，两种情况：安装包不是 NSIS 或 Inno 打包，或者你选了跳过。
echo   手动装的时候注意两点：先把后台残留进程退干净，再双击安装包，弹出报错不要点重试。
goto MBEEND

:MBEEND
echo.
echo   本次关键字：%MK%
echo   按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
echo [%DT%] 模块B-5 程序安装失败修复 关键字 %MK% >> "%LOG%"
del "%OUT%" >nul 2>&1
goto MB
:MBEND
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto MB
REM ============================================================
REM  模块C  磁盘空间与硬盘健康
REM ============================================================
:MC
cls
echo ============ 模块C  磁盘空间与硬盘健康 ============
echo   这一组看的是：空间还剩多少 硬盘有没有报病 休眠文件占多少 以及怎么优化磁盘。
echo.
echo   [1] 分区剩余空间与硬盘健康状态（只读）
echo   [2] 系统盘各目录占用前 15 名（只读，可能要几分钟）
echo   [3] 休眠文件：查看大小，可关可开
echo   [4] 还原点占用与数量，可手动创建还原点
echo   [5] 磁盘与硬盘优化：介质类型、TRIM、系统优化、在线扫描
echo   [6] 硬盘运行数据：通电小时、温度、读写错误、磨损（只读）
echo   [0] 返回主菜单
echo.
echo   按数字键 1-6，按 0 返回主菜单: 
choice /c 1234560 /n /m "> "
if errorlevel 7 goto MENU
if errorlevel 6 goto MCF
if errorlevel 5 goto MCE
if errorlevel 4 goto MCD
if errorlevel 3 goto MCC
if errorlevel 2 goto MCB
if errorlevel 1 goto MCA
goto MC

:MCA
cls
echo ============ 模块C-1  分区空间与硬盘健康 ============
echo.
echo ---------- 分区 ----------
powershell -NoProfile -Command "Get-Volume | Where-Object { $_.DriveLetter } | Sort-Object DriveLetter | ForEach-Object { '  ' + $_.DriveLetter + ': ' + ('{0,8:N1}' -f ($_.SizeRemaining/1GB)) + ' GB 可用 / ' + ('{0,8:N1}' -f ($_.Size/1GB)) + ' GB 共  ' + $_.FileSystemLabel }"
echo.
echo ---------- 硬盘 ----------
powershell -NoProfile -Command "Get-PhysicalDisk | ForEach-Object { '  ' + $_.FriendlyName + ' | ' + $_.MediaType + ' | 健康:' + $_.HealthStatus + ' | 状态:' + $_.OperationalStatus + ' | ' + [math]::Round($_.Size/1GB) + ' GB' }"
echo.
echo   判读：可用空间低于总量一成，系统会明显变卡；
echo         健康状态不是 Healthy，说明硬盘已经在报病，尽早备份换盘。
goto MCEND

:MCB
cls
echo ============ 模块C-2  系统盘目录占用前 15 名 ============
echo   只统计 C 盘顶层的每个目录，不改动任何文件。
echo   正在统计，机械硬盘可能要几分钟，请稍候...
echo.
powershell -NoProfile -Command "$r=@(); Get-ChildItem 'C:\' -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object { $n=$_.Name; $s=(Get-ChildItem $_.FullName -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; if(-not $s){ $s=0 }; $r+=[pscustomobject]@{N=$n;M=[math]::Round($s/1MB)} }; $r | Sort-Object M -Descending | Select-Object -First 15 | ForEach-Object { '  ' + ('{0,10:N0}' -f $_.M) + ' MB   C:\' + $_.N }"
echo.
echo   想腾空间，先看这几个大目录里哪个是软件缓存，再到模块1 和模块9 里对应清理。
goto MCEND

:MCC
cls
echo ============ 模块C-3  休眠文件 ============
echo.
powershell -NoProfile -Command "$f=@(Get-ChildItem 'C:\' -Force -Filter 'hiberfil.sys' -ErrorAction SilentlyContinue); if($f.Count -gt 0){ '  休眠文件存在，占用 ' + [math]::Round($f[0].Length/1GB,2) + ' GB' } else { '  当前没有休眠文件，休眠是关的' }"
echo.
echo   [1] 关闭休眠并删掉休眠文件（省出上面那个体积）
echo   [2] 重新打开休眠
echo   [0] 返回
echo.
echo   注意：关掉休眠会同时失去快速启动，开机会慢一点；模块4 第3项本来就建议关快速启动。
choice /c 120 /n /m "> "
if errorlevel 3 goto MC
if errorlevel 2 goto MCCON
if errorlevel 1 goto MCCOFF
goto MC

:MCCOFF
echo.
echo 正在关闭休眠...
powercfg /h off
echo 回读：
if exist "C:\hiberfil.sys" (echo   休眠文件还在，可能是权限不足) else (echo   休眠文件已删除，空间已释放)
echo [%DT%] 关闭休眠 >> "%LOG%"
goto MCEND

:MCCON
echo.
echo 正在打开休眠...
powercfg /h on
echo 回读：
if exist "C:\hiberfil.sys" (echo   休眠文件已重建) else (echo   没有生成休眠文件，检查磁盘空间是否够)
echo [%DT%] 打开休眠 >> "%LOG%"
goto MCEND

:MCD
cls
echo ============ 模块C-4  还原点占用与数量 ============
echo.
echo ---------- 卷影副本存储占用 ----------
vssadmin list shadowstorage
echo.
echo ---------- 还原点数量 ----------
powershell -NoProfile -Command "$c=@(Get-CimInstance Win32_ShadowCopy -ErrorAction SilentlyContinue).Count; '  还原点 ' + $c + ' 个'"
echo.
echo   [1] 创建一个还原点（准备动手清理之前，先建一个能退回去的）
echo   [0] 返回
echo.
choice /c 10 /n /m "> "
if errorlevel 2 goto MC
if errorlevel 1 goto MCDNEW
goto MCD

:MCDNEW
echo.
echo 正在创建还原点，几十秒到一两分钟，别关窗口...
powershell -NoProfile -Command "try { Checkpoint-Computer -Description '系统清理优化工具 手动' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; '  创建完成'; $c=@(Get-ComputerRestorePoint -ErrorAction SilentlyContinue).Count; '  现在共有 ' + $c + ' 个还原点' } catch { '  创建失败: ' + $_.Exception.Message }"
echo.
echo   报 频率限制 是系统默认 24 小时只准建一次，不是工具出错，等一天再来。
echo   报 提供程序加载失败 或 系统保护未启用，都是系统保护没给 C 盘打开。
echo   先去 此电脑右键 属性-系统保护 把 C 盘的保护打开，再回来建。
echo [%DT%] 创建还原点 >> "%LOG%"
goto MCEND

:MCE
cls
echo ============ 模块C-5  磁盘与硬盘优化 ============
echo   用的都是 Windows 自带的手段，不装第三方工具。
echo.
echo ---------- 每块盘的介质类型 ----------
powershell -NoProfile -Command "Get-PhysicalDisk | ForEach-Object { '  ' + $_.FriendlyName + '  ' + $_.MediaType + '  ' + [math]::Round($_.Size/1GB) + ' GB' }"
echo.
echo ---------- TRIM 开关 ----------
fsutil behavior query DisableDeleteNotify
echo.
echo   读法：NTFS 那一行末尾等于 0，表示 TRIM 正在生效，固态盘能自己回收空闲块，长期不掉速。
echo   Windows 在这里会跟一句“已禁用”，它说的是“禁用TRIM这项设置被禁用”，不是 TRIM 被关，别被这个词绕住。
echo   只有读到 1，才表示 TRIM 真被关掉了，固态盘越用越慢，选 1 打开它。
echo.
powershell -NoProfile -Command "$d=@(Get-ChildItem 'C:\' -Force -Filter 'pagefile.sys' -ErrorAction SilentlyContinue); if($d.Count -gt 0){ '  页面文件在 C 盘，占用 ' + [math]::Round($d[0].Length/1GB,2) + ' GB' } else { '  C 盘没有页面文件，可能在别的盘或已关闭' }"
echo.
echo   [1] 打开 TRIM（只在它被关掉的时候有意义）
echo   [2] 做一次系统优化：固态盘重发 TRIM，机械盘整理碎片
echo   [3] 在线扫描 C 盘文件系统错误（只查不改，能边用边扫）
echo   [4] 看页面文件在哪、占多大
echo   [0] 返回
echo.
choice /c 12340 /n /m "> "
if errorlevel 5 goto MC
if errorlevel 4 goto MCE4
if errorlevel 3 goto MCE3
if errorlevel 2 goto MCE2
if errorlevel 1 goto MCE1
goto MCE

:MCE1
echo.
echo 正在打开 TRIM...
fsutil behavior set DisableDeleteNotify 0
echo 回读：
fsutil behavior query DisableDeleteNotify
echo [%DT%] 打开TRIM >> "%LOG%"
goto MCEND

:MCE2
cls
echo ============ 模块C-5-2  系统优化 ============
where defrag >nul 2>nul
if errorlevel 1 goto MCE2NO
echo   固态盘选哪项都只是重发 TRIM，几十秒就完。
echo   机械盘做的是整理碎片，可能要几十分钟，期间别关窗口，按 Ctrl+C 能中断。
echo.
echo   [1] 只优化系统盘 C:
echo   [2] 优化所有卷
echo   [0] 返回
echo.
choice /c 120 /n /m "> "
if errorlevel 3 goto MC
if errorlevel 2 goto MCE2ALL
if errorlevel 1 goto MCE2C
goto MCE2

:MCE2C
echo.
echo 开始优化 C: ...
defrag C: /O
echo.
echo   上面出现 操作成功完成 或 Successfully，就是做完了。
echo [%DT%] 优化C盘 >> "%LOG%"
goto MCEND

:MCE2ALL
echo.
echo 开始优化所有卷...
defrag /C /O
echo.
echo   全部卷处理完了。
echo [%DT%] 优化所有卷 >> "%LOG%"
goto MCEND

:MCE2NO
echo.
echo   这个环境里没有 defrag 命令，这一项跳过。PE 里通常就没有。
goto MCEND

:MCE3
cls
echo ============ 模块C-5-3  在线扫描文件系统 ============
echo   只读扫描，不改动文件，可以边用边扫。大硬盘可能要几分钟。
echo.
chkdsk C: /scan
echo.
echo   扫描结果在上面。要是报了错，先在盘符上右键 属性-工具-检查，让它修。
echo [%DT%] 在线扫描C盘 >> "%LOG%"
goto MCEND

:MCE4
cls
echo ============ 模块C-5-4  页面文件 ============
echo.
powershell -NoProfile -Command "$s=Get-CimInstance Win32_ComputerSystem; if($s.AutomaticManagedPagefile){ '  页面文件由系统自动管理' } else { '  页面文件是手动设的' }; Get-CimInstance Win32_PageFileUsage | ForEach-Object { '  ' + $_.Name + '  已分配 ' + $_.AllocatedBaseSize + ' MB  当前用 ' + $_.CurrentUsage + ' MB  峰值 ' + $_.PeakUsage + ' MB' }"
echo.
echo   页面文件是内存不够时的后备仓库，系统靠它扛住突发占用。
echo   内存 8 GB 以上、又不休眠的机器，页面文件小一点不碍事。
echo   内存 4 GB 以下的机器别关页面文件，关了遇到大程序容易弹内存不足。
echo   要改大小：此电脑右键 属性-高级系统设置-性能设置-高级-更改。
goto MCEND
:MCF
cls
echo ============ 模块C-6  硬盘运行数据 ============
echo   这些数字是硬盘自己记的账，比健康状态那一栏细。
echo.
powershell -NoProfile -Command "$f={param($v) if($null -eq $v){'--'}else{$v}}; Get-PhysicalDisk | ForEach-Object { $d=$_; '  ' + $d.FriendlyName + '  [' + $d.MediaType + ']  ' + [math]::Round($d.Size/1GB) + ' GB'; try { $r=$d | Get-StorageReliabilityCounter -ErrorAction Stop; $tw=''; if($r.Temperature -gt 0){ $tw='   温度 ' + $r.Temperature + ' 度' }; '    通电 ' + (& $f $r.PowerOnHours) + ' 小时   启动 ' + (& $f $r.PowerOnCount) + ' 次' + $tw + '   读错 ' + (& $f $r.ReadErrorsTotal) + '   写错 ' + (& $f $r.WriteErrorsTotal) + '   磨损 ' + (& $f $r.Wear) } catch { '    这块盘不报运行数据，U 盘和虚拟盘常见' } }"
echo.
echo   判读：通电小时上万，说明这块盘年头不少，早点把资料备份出去。
echo         温度长期 50 度以上，机箱通风要查。显示 -- 的项，这块盘不提供这个数字。
echo         读错或写错不是 0，赶紧备份换盘。
echo         磨损值是 0 到 100，越大越接近寿命尽头，只有固态盘会报。
goto MCEND
:MCEND
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto MC

REM ============================================================
REM  模块D  驱动备份与还原
REM ============================================================
:MD
cls
echo ============ 模块D  驱动备份与还原 ============
echo   重装系统或换机器之前，把这台机的第三方驱动存一份，之后能直接装回来。
echo   备份存在本程序旁边的 drivers\计算机名 文件夹，跟着 U 盘走，多台机器互不混。
echo.
echo   [1] 看当前第三方驱动数量与厂商（只读）
echo   [2] 备份全部第三方驱动到 drivers\本机名 文件夹
echo   [3] 从 drivers\本机名 文件夹还原驱动
echo   [0] 返回主菜单
echo.
echo   按数字键 1-3，按 0 返回主菜单: 
choice /c 1230 /n /m "> "
if errorlevel 4 goto MENU
if errorlevel 3 goto MDC
if errorlevel 2 goto MDB
if errorlevel 1 goto MDA
goto MD

:MDA
cls
echo ============ 模块D-1  第三方驱动清单 ============
echo   只读，不改动任何驱动。
if "%HAVEPS%"=="1" goto MDALIST
echo.
echo   这个环境里没有 PowerShell，PE 里很常见。
echo   不依赖 PowerShell 也能看：直接拿 pnputil 的输出自己处理。
set "PNTMP=%TEMP%\pn_%RANDOM%.txt"
if exist "%PNTMP%" del "%PNTMP%" >nul 2>&1
pnputil /enum-drivers > "%PNTMP%" 2>&1
if not exist "%PNTMP%" goto MDAFBERR
set "NCNT=0"
for /f %%a in ('findstr /i /r "oem[0-9]*\.inf" "%PNTMP%" ^| find /c /v ""') do set "NCNT=%%a"
echo.
echo   驱动包数量 = %NCNT%
echo.
echo   厂商清单（相同的只留一条）：
set "NV=0"
set "LASTV="
for /f "tokens=1,* delims=:" %%a in ('findstr /i /r "Provider 提供程序" "%PNTMP%" ^| sort') do call :MDAFBADD "%%b"
if "%NV%"=="0" echo     （这个环境的 pnputil 输出格式取不到厂商名，看数量即可）
echo    （厂商写法不完全一致时会出现几条相似的，不是重复驱动）
del "%PNTMP%" >nul 2>&1
goto MDAFBEND
:MDAFBERR
echo   没能拿到 pnputil 的输出，这一项在这个环境里用不了。
:MDAFBEND
echo.
echo   这些就是重装系统后需要装回来的那批驱动。
echo [%DT%] 驱动清单（无 PowerShell 模式） >> "%LOG%"
goto MDEND
:MDAFBADD
set "V=%~1"
for /f "tokens=* delims= " %%c in ("!V!") do set "V=%%c"
if not defined V goto :eof
if "!V!"=="!LASTV!" goto :eof
echo      !V!
set /a NV+=1
set "LASTV=!V!"
goto :eof
:MDALIST
echo.
powershell -NoProfile -Command "$l=@(pnputil /enum-drivers 2>&1); $c=@($l | Where-Object { $_ -match 'oem\d+\.inf' }).Count; '  驱动包数量 = ' + $c; '  厂商清单：'; $p=@($l | Where-Object { $_ -match 'Provider|提供程序' } | ForEach-Object { ($_ -split ':',2)[1].Trim() } | Sort-Object -Unique); $p | ForEach-Object { '    ' + $_ }"
echo.
echo   这些就是重装系统后需要装回来的那批驱动。
goto MDEND

:MDB
cls
echo ============ 模块D-2  备份第三方驱动 ============
set "DRVBASE=%~dp0drivers"
set "DRVDIR=%DRVBASE%\%COMPUTERNAME%"
echo   备份目标：%DRVDIR%
echo   按计算机名分开存，以后备别的机器不会混进来。
echo.
if "%HAVEPS%"=="1" goto MDBSP
echo   目标盘空间这里不查，自己确认够用：普通机器 2 GB 以上。
goto MDBSPEND
:MDBSP
powershell -NoProfile -Command "$v=Get-Volume -DriveLetter '%~d0'.Substring(0,1) -ErrorAction SilentlyContinue; if($v){ '  目标盘可用空间 ' + [math]::Round($v.SizeRemaining/1GB,1) + ' GB' } else { '  读不到目标盘空间' }"
:MDBSPEND
echo   参考：普通机器 20-30 个包、1-2 GB；装了很多打印机和 OEM 工具的机器可能上百个包。
choice /c yn /n /m "开始备份? [Y]开始  [N]返回: "
if errorlevel 2 goto MD
echo.
if not exist "%DRVDIR%" md "%DRVDIR%" >nul 2>&1
echo 正在导出，请稍候...
pnputil /export-driver * "%DRVDIR%"
echo.
echo 回读：
set "NDRV=0"
for /d %%d in ("%DRVDIR%\*") do set /a NDRV+=1
echo   本机已备份 %NDRV% 个驱动包
if "%HAVEPS%"=="1" powershell -NoProfile -Command "$s=[math]::Round(((Get-ChildItem '%DRVDIR%' -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum)/1MB,1); '  合计 ' + $s + ' MB'"
echo [%DT%] 备份第三方驱动 >> "%LOG%"
goto MDEND

:MDC
cls
echo ============ 模块D-3  从备份还原驱动 ============
echo   本程序所在目录：%~dp0
set "DRVBASE=%~dp0drivers"
if exist "%DRVBASE%\" goto MDCFOUND
set "DRVBASE=%~dp0..\drivers"
:MDCFOUND
if not exist "%DRVBASE%\" goto MDSCAN
set "DRVDIR="
if exist "%DRVBASE%\%COMPUTERNAME%\" set "DRVDIR=%DRVBASE%\%COMPUTERNAME%"
if not "%DRVDIR%"=="" goto MDCPICK
set "NDIRS=0"
for /f "delims=" %%a in ('dir /b /ad "%DRVBASE%" 2^>nul ^| findstr /v /i "\.inf_"') do set /a NDIRS+=1
if "%NDIRS%"=="0" goto MDCROOT
if "%NDIRS%"=="1" goto MDCONE
echo   发现 %NDIRS% 份不同机器的备份：
echo.
for /f "tokens=1* delims=:" %%a in ('dir /b /ad "%DRVBASE%" 2^>nul ^| findstr /v /i "\.inf_" ^| findstr /n "^"') do echo    [%%a] %%b
echo.
if %NDIRS% gtr 9 echo   超过 9 份，只能选前 9 份；不要的先从 drivers 里移走。
choice /c 1234567890 /n /m "输入编号（0 返回）: "
if errorlevel 10 goto MD
set "PICK="
if errorlevel 9 set "PICK=9"
if errorlevel 8 set "PICK=8"
if errorlevel 7 set "PICK=7"
if errorlevel 6 set "PICK=6"
if errorlevel 5 set "PICK=5"
if errorlevel 4 set "PICK=4"
if errorlevel 3 set "PICK=3"
if errorlevel 2 set "PICK=2"
if errorlevel 1 set "PICK=1"
if "%PICK%"=="" goto MD
:MDCPICKSEL
for /f "tokens=1* delims=:" %%a in ('dir /b /ad "%DRVBASE%" 2^>nul ^| findstr /v /i "\.inf_" ^| findstr /n "^"') do if "%%a"=="%PICK%" set "DRVDIR=%DRVBASE%\%%b"
if "%DRVDIR%"=="" goto MD
goto MDCPICK
:MDCONE
for /f "delims=" %%a in ('dir /b /ad "%DRVBASE%" 2^>nul ^| findstr /v /i "\.inf_"') do set "DRVDIR=%DRVBASE%\%%a"
goto MDCPICK
:MDCROOT
set "DRVDIR=%DRVBASE%"
echo.
echo   这次要用的目录：%DRVBASE%
echo   drivers 根目录里直接放着驱动包，没有按机器分目录。
echo   这些可能混着好几台机器的驱动。多余的包只会进驱动库占点空间，
echo   不匹配本机硬件的包不会装到设备上。
echo   如果你确定这些就是这台机器的备份，选 Y 继续就行。
echo.
choice /c yn /n /m "仍用根目录这份混合备份还原? [Y]用  [N]返回: "
if errorlevel 2 goto MD
:MDCPICK
echo   备份目录：%DRVDIR%
echo.
set "INFLIST=%TEMP%\drvinf_%RANDOM%.txt"
if exist "%INFLIST%" del "%INFLIST%" >nul 2>&1
dir /b /s /a-d "%DRVDIR%\*.inf" > "%INFLIST%" 2>nul
set "DRVCNT=0"
for /f %%a in ('type "%INFLIST%" 2^>nul ^| find /c /v ""') do set "DRVCNT=%%a"
echo   找到 %DRVCNT% 个驱动包
if "%DRVCNT%"=="0" goto MDNOINF
echo.
echo   安装会往驱动库里加条目，已经装的驱动再加一次不会坏事，但也用不着。
echo   建议只在新装的系统上跑这一项。
choice /c yn /n /m "开始还原? [Y]开始  [N]返回: "
if errorlevel 2 goto MDDEL
echo.
for /f "usebackq delims=" %%f in ("%INFLIST%") do (
  echo   正在安装 %%~nxf
  pnputil /add-driver "%%f" /install >nul 2>&1
  if errorlevel 1 (echo     失败) else (echo     成功)
)
echo.
echo   全部处理完。有失败项就到设备管理器里手动装那一项。
echo [%DT%] 还原第三方驱动 >> "%LOG%"
:MDDEL
if exist "%INFLIST%" del "%INFLIST%" >nul 2>&1
goto MDEND

:MDSCAN
echo.
echo   程序旁边没有 drivers，我再把每个磁盘扫一遍……
set "SCANL=%TEMP%\drvscan_%RANDOM%.txt"
if exist "%SCANL%" del "%SCANL%" >nul 2>&1
for %%v in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
  if exist "%%v:\" (
    dir /b /ad "%%v:\" >nul 2>&1
    if not errorlevel 1 (
      call :MDCHK "%%v:\drivers"
      for /d %%a in ("%%v:\*") do call :MDCHK "%%a\drivers"
    )
  )
)
set "SCANN=0"
if exist "%SCANL%" for /f "usebackq delims=" %%a in ("%SCANL%") do set /a SCANN+=1
if "%SCANN%"=="0" goto MDNODIR
if not "%SCANN%"=="1" goto MDSPLIST
set /p DRVBASE=<"%SCANL%"
del "%SCANL%" >nul 2>&1
goto MDCFOUND
:MDCHK
if not exist "%~1\" goto :eof
for /f %%n in ('dir /b /s /a-d "%~1\*.inf" 2^>nul ^| find /c /v ""') do if not "%%n"=="0" echo %~1>>"%SCANL%"
goto :eof
:MDSPLIST
echo   在其它磁盘上找到 %SCANN% 个装着驱动包的 drivers 文件夹：
for /f "tokens=1* delims=:" %%a in ('findstr /n "^" "%SCANL%"') do echo    [%%a] %%b
:MDSPSEL
echo.
choice /c 1234567890 /n /m "  请输入编号（0 返回上级）："
set "SPICK=%errorlevel%"
if "%SPICK%"=="10" goto MD
set "DRVBASE="
for /f "tokens=1* delims=:" %%a in ('findstr /n "^" "%SCANL%"') do if "%%a"=="%SPICK%" set "DRVBASE=%%b"
if not exist "%DRVBASE%\." goto MDSPSEL
del "%SCANL%" >nul 2>&1
goto MDCFOUND
:MDNODIR
echo.
echo   找不到 drivers 备份文件夹，我查过这两个位置：
echo     %~dp0drivers
for %%i in ("%~dp0..\drivers") do echo     %%~fi
echo.
echo   上面这些位置我都查过了，各个磁盘根目录和下一层目录也扫过一遍。
echo   要是还没备份过，先做第 2 项。
goto MDEND

:MDNOINF
echo.
echo   上面那个目录里一个 .inf 都没找到。
echo   可能是上次导出没成功，换个位置重做第 2 项更稳。
goto MDEND
:MDEND
echo.
echo   看完按任意键返回
timeout /t 300 >nul 2>nul
if errorlevel 1 pause >nul
goto MD
REM  子过程
REM ============================================================
:CANCEL
echo.
echo   已取消，返回主菜单。
ping -n 3 127.0.0.1 >nul
goto MENU


:END
echo.
echo   已退出。日志保存在：%LOGDIR%
echo.
endlocal
exit /b 0

