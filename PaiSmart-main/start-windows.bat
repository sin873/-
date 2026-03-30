@echo off
chcp 65001 >nul
echo ========================================
echo   智能伴旅 - Windows 快速启动脚本
echo ========================================
echo.

REM 检查Docker是否运行
echo [1/5] 检查Docker状态...
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Docker未安装或未启动！
    echo 请先启动Docker Desktop
    pause
    exit /b 1
)
echo ✅ Docker运行正常
echo.

REM 启动Docker服务
echo [2/5] 启动基础设施服务（MySQL/Redis/MinIO/Kafka/ES）...
docker-compose -f docs/docker-compose-windows.yaml up -d
if %errorlevel% neq 0 (
    echo ❌ 服务启动失败！
    pause
    exit /b 1
)
echo ✅ 服务启动命令已发送，等待服务就绪...
echo.

REM 等待服务启动
echo [3/5] 等待服务启动（约30秒）...
timeout /t 30 /nobreak >nul
echo ✅ 等待完成
echo.

REM 检查服务状态
echo [4/5] 检查服务状态...
docker-compose -f docs/docker-compose-windows.yaml ps
echo.

REM 提示初始化数据库
echo [5/5] 请手动执行数据库初始化：
echo   方式一：mysql -u root -p1234xyzzz ^< create-database.sql
echo   方式二：docker exec -i pai_smart_mysql mysql -u root -p1234xyzzz paismart ^< create-database.sql
echo.

echo ========================================
echo   🎉 基础设施启动完成！
echo ========================================
echo.
echo 服务地址：
echo   - MySQL:     localhost:3306
echo   - Redis:     localhost:6379
echo   - MinIO:     localhost:9000 (控制台: 9001)
echo   - Kafka:     localhost:9092
echo   - Elasticsearch: localhost:9201
echo.
echo 下一步操作：
echo   1. 初始化数据库（见上方）
echo   2. 启动后端：mvn spring-boot:run -Dspring-boot.run.profiles=windows
echo   3. 或在IDEA中运行 SmartPaiApplication，设置 Active profiles = windows
echo.
pause
