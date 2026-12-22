@echo off
REM ============================================================
REM  一键启动脚本 start.bat
REM  同时拉起前端(Vue/Vite) 与 后端(Spring Boot)，并自动打开网页
REM  本机每次重启 node_modules / target 会被清空，脚本自动重建
REM  前端端口 5173，后端端口 8081，本机访问 http://localhost:5173（自动打开此地址）
REM  局域网其他设备用 http://本机当前IP:5173 访问（前后端均已监听 0.0.0.0，无需改配置）
REM  后端需 MySQL: 127.0.0.1:3306 / login_db / root / 123456（数据库仅本机使用）
REM  已改为监听 0.0.0.0 + localhost 访问，换 IP 无需再改任何配置文件
REM ============================================================
setlocal
REM 清除沙箱/IDE 可能注入的 SERVER__PORT，避免覆盖后端 8081 端口
set "SERVER__PORT="
set "ROOT=%~dp0"
set "FE=%ROOT%login-vue"
set "BE=%ROOT%springBootTest"
set "URL=http://localhost:5173"

echo [1/5] 检查环境 node / java ...
where node >nul 2>&1 || (echo 缺少 node，请先安装 Node.js & pause & exit /b 1)
where java >nul 2>&1 || (echo 缺少 java，请先安装 JDK 17+ & pause & exit /b 1)

echo [2/5] 尝试启动 MySQL 服务(若已安装) ...
net start MySQL   >nul 2>&1
net start MySQL80 >nul 2>&1
net start MySQL57 >nul 2>&1

REM ---- 确保 login_db 与 user 表存在（环境重置后库会被清空，这里自动重建；幂等，不破坏已有账号）----
set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
if not exist "%MYSQL_BIN%" set "MYSQL_BIN=mysql.exe"
REM 关键：必须加 --default-character-set=utf8mb4，否则 Windows 下 mysql 客户端默认 GBK 连接，
REM 中文种子数据会报 Incorrect string value，脚本中断导致功法/宗门榜/论道全部为空
"%MYSQL_BIN%" -uroot -p123456 --default-character-set=utf8mb4 --force < "%ROOT%sql\ensure_db.sql" >nul 2>&1
"%MYSQL_BIN%" -uroot -p123456 --default-character-set=utf8mb4 --force < "%ROOT%sql\home_db.sql" >nul 2>&1
"%MYSQL_BIN%" -uroot -p123456 --default-character-set=utf8mb4 --force < "%ROOT%sql\user_profile.sql" >nul 2>&1
"%MYSQL_BIN%" -uroot -p123456 --default-character-set=utf8mb4 --force < "%ROOT%sql\seed_content.sql" >nul 2>&1
"%MYSQL_BIN%" -uroot -p123456 --default-character-set=utf8mb4 --force < "%ROOT%sql\seed_sect.sql" >nul 2>&1
REM 诡异复苏业务库（6大主页：搜索/任务/诡物/档案/据点/状态），幂等建表+种子
"%MYSQL_BIN%" -uroot -p123456 --default-character-set=utf8mb4 --force < "%ROOT%sql\gx_db.sql" >nul 2>&1

echo [3/5] 前端：安装依赖并启动 Vite(5173) ...
start "login-vue" cmd /k "pushd "%FE%" && (npm ci --prefer-offline --no-audit --no-fund --progress=false || npm install --prefer-offline --no-audit --no-fund --progress=false) && npm run dev"

echo [4/5] 后端：启动 Spring Boot(8081) ...
start "springBoot" cmd /k "pushd "%BE%" && call mvnw.cmd -o -T 1C spring-boot:run -Dmaven.test.skip=true || call mvnw.cmd -T 1C spring-boot:run -Dmaven.test.skip=true"

echo [5/5] 等待前端就绪后自动打开网页 ...
set /a tries=0
:wait5173
netstat -ano | findstr ":5173 " | findstr "LISTENING" >nul 2>&1
if not errorlevel 1 goto openbrowser
set /a tries+=1
if %tries% geq 90 (
  echo 等待前端超时，请手动打开 %URL%
  goto end
)
timeout /t 2 >nul 2>&1
goto wait5173
:openbrowser
start "" "%URL%"
echo 已自动打开网页：%URL%
:end
echo 启动完成。前端窗口与后端窗口已打开；关闭窗口或运行 pause.bat 即可停止。
pause
