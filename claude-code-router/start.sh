#!/bin/bash

# Claude Code Router 启动脚本
# 作者: 系统管理员
# 版本: v1.0

echo "🚀 Claude Code Router 服务管理脚本"
echo "=================================="

# 函数级注释：解析脚本所在目录为绝对路径，确保跨目录调用子脚本与配置文件可靠。
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# 设置基础环境
# 函数级注释：初始化环境变量来源。优先加载仓库内的 `config/env.sh`，
# 以避免在脚本中出现明文密钥；同时提供默认值以保证启动可用。
load_env() {
    # 确保 HOME 与 CCR 配置路径存在（可被环境覆盖）
    export HOME=${HOME:-/home}
    export CCR_CONFIG_PATH=${CCR_CONFIG_PATH:-/home/ai-config-manager/claude-code-router/config.json}

    # 加载仓库内环境变量文件（包含密钥与相关配置）
    local ENV_FILE="$SCRIPT_DIR/config/env.sh"
    if [ -f "$ENV_FILE" ]; then
        # 函数级注释：加载外部环境文件以统一管理密钥与非敏感配置。
        # 使用 source 保持当前 shell 环境。
        . "$ENV_FILE"
        echo "✅ 已加载环境文件: $ENV_FILE"
    else
        echo "⚠️ 未找到环境文件: $ENV_FILE，将使用内置默认值"
    fi

    # 为非敏感配置提供默认值（可被 env.sh 或用户环境覆盖）
    export ANTHROPIC_BASE_URL=${ANTHROPIC_BASE_URL:-http://127.0.0.1:3456}
    export ANTHROPIC_MODEL=${ANTHROPIC_MODEL:-moonshotai/Kimi-K2-Instruct}
    export ANTHROPIC_SMALL_FAST_MODEL=${ANTHROPIC_SMALL_FAST_MODEL:-moonshotai/Kimi-K2-Instruct}
}

# 检查 Node.js 版本
# 函数级注释：检查 Node.js 版本是否满足运行要求（>= v20）。
check_node_version() {
    echo "📋 检查 Node.js 版本..."
    node_version=$(node --version 2>/dev/null)
    if [ $? -eq 0 ]; then
        echo "✅ Node.js 版本: $node_version"
        # 检查版本是否 >= 20
        major_version=$(echo $node_version | sed 's/v\([0-9]*\)\..*/\1/')
        if [ $major_version -ge 20 ]; then
            echo "✅ Node.js 版本符合要求"
            return 0
        else
            echo "❌ Node.js 版本过低，需要 v20+"
            return 1
        fi
    else
        echo "❌ Node.js 未安装"
        return 1
    fi
}

# 检查服务状态
# 函数级注释：调用进程管理脚本查看 CCR 服务运行状态。
check_service_status() {
    echo "📊 检查服务状态..."
    "$SCRIPT_DIR/scripts/process_manager.sh" status
}

# 启动服务
# 函数级注释：通过进程管理脚本启动 CCR 后台服务。
start_service() {
    echo "🚀 启动 Claude Code Router 服务..."
    "$SCRIPT_DIR/scripts/process_manager.sh" start
}

# 停止服务
# 函数级注释：停止所有 CCR 相关进程，清理 PID 文件。
stop_service() {
    echo "🛑 停止 Claude Code Router 服务..."
    "$SCRIPT_DIR/scripts/process_manager.sh" stop
}

# 重启服务
# 函数级注释：在通过版本检查后，优雅地重启服务。
restart_service() {
    echo "🔄 重启 Claude Code Router 服务..."
    "$SCRIPT_DIR/scripts/process_manager.sh" restart
}

# 查看日志
# 函数级注释：展示当前服务日志最后 N 行，便于快速诊断。
view_logs() {
    echo "📝 查看服务日志..."
    if [ -f "logs/ccr.log" ]; then
        echo "最后 20 行日志:"
        tail -20 logs/ccr.log
    else
        echo "❌ 日志文件不存在"
    fi
}

# 实时日志
# 函数级注释：持续跟踪服务日志输出，Ctrl+C 退出。
tail_logs() {
    echo "📝 实时日志监控 (按 Ctrl+C 退出)..."
    "$SCRIPT_DIR/scripts/process_manager.sh" logs
}

# 健康检查
# 函数级注释：执行一系列运行状况检查，覆盖端口监听、API响应、配置文件格式、日志存在性与服务状态，便于在一个命令下判断系统健康。
health_check() {
    echo "🔎 运行健康检查..."

    local total=6
    local passed=0

    # 1) Node.js 版本检查
    if check_node_version; then
        passed=$((passed+1))
    else
        echo "⚠️ Node.js 检查未通过 (需要 v20+)"
    fi

    # 2) 服务状态（调用进程管理脚本）
    echo ""
    echo "📊 服务状态:"
    "$SCRIPT_DIR/scripts/process_manager.sh" status || true

    # 3) 端口监听检查
    if netstat -tlnp 2>/dev/null | grep -q ":3456" || ss -tlnp 2>/dev/null | grep -q ":3456"; then
        echo "✅ 端口 3456 正在监听"
        passed=$((passed+1))
    else
        echo "⚠️ 端口 3456 未监听 (服务可能未启动)"
    fi

    # 4) API 响应检查
    if command -v curl >/dev/null 2>&1; then
        response=$(curl -s http://127.0.0.1:3456 2>/dev/null)
        if echo "$response" | grep -q "LLMs API"; then
            echo "✅ API 响应正常"
            passed=$((passed+1))
        else
            echo "⚠️ API 响应异常"
        fi
    else
        echo "ℹ️ 未安装 curl，跳过 API 测试"
        total=$((total-1))
    fi

    # 5) 配置文件 JSON 格式检查
    if python3 -m json.tool "$CCR_CONFIG_PATH" >/dev/null 2>&1; then
        echo "✅ 配置 JSON 格式正确"
        passed=$((passed+1))
    else
        echo "⚠️ 配置 JSON 格式错误：$CCR_CONFIG_PATH"
    fi

    # 6) 日志文件存在性检查
    if [ -f "$SCRIPT_DIR/logs/ccr.log" ]; then
        echo "✅ 日志文件存在: $SCRIPT_DIR/logs/ccr.log"
        passed=$((passed+1))
    else
        echo "⚠️ 日志文件不存在: $SCRIPT_DIR/logs/ccr.log"
    fi

    echo ""
    echo "📈 健康检查通过项: $passed/$total"
    if [ "$passed" -eq "$total" ]; then
        echo "🎉 所有检查通过，系统运行正常"
        return 0
    else
        echo "⚠️ 部分检查未通过，请按提示修复"
        return 1
    fi
}

# 显示帮助信息
# 函数级注释：打印命令可用项与示例，提供使用指引。
show_help() {
    echo "使用方法: $0 [命令]"
    echo ""
    echo "可用命令:"
    echo "  start     - 启动服务"
    echo "  stop      - 停止服务"
    echo "  restart   - 重启服务"
    echo "  status    - 查看服务状态"
    echo "  logs      - 查看日志"
    echo "  tail      - 实时日志监控"
    echo "  code      - 启动代码分析界面"
    echo "  ui        - 打开Web配置界面"
    echo "  check     - 运行完整健康检查"
    echo "  help      - 显示此帮助信息"
    echo ""
    echo "交互与端口:"
    echo "  Web/API 监听: http://127.0.0.1:3456"
    echo "  代码界面启动: '$0 code'（自动检测 ccr/npx ccr）"
    echo "  Web UI 界面: '$0 ui' 或浏览器访问 http://127.0.0.1:3456"
    echo "  Windows 访问: 'ssh -L 3456:127.0.0.1:3456 <user>@<ip>' 后打开 http://localhost:3456"
    echo "  健康检查: '$0 check' 将检测端口与 API 响应"
    echo ""
    echo "示例:"
    echo "  $0 start    # 启动服务"
    echo "  $0 status   # 查看状态"
    echo "  $0 logs     # 查看日志"
    echo "  $0 code     # 启动代码分析界面并显示访问方式"
    echo "  $0 ui       # 打开Web配置界面"
}

# 主函数
# 函数级注释：根据用户输入分派命令；在执行前加载环境。
main() {
    load_env
    case "$1" in
        "start")
            if check_node_version; then
                start_service
            else
                echo "❌ 环境检查失败，请先升级 Node.js"
                exit 1
            fi
            ;;
        "stop")
            stop_service
            ;;
        "restart")
            if check_node_version; then
                restart_service
            else
                echo "❌ 环境检查失败，请先升级 Node.js"
                exit 1
            fi
            ;;
        "status")
            check_service_status
            ;;
        "logs")
            view_logs
            ;;
        "tail")
            tail_logs
            ;;
        "code")
            if check_node_version; then
                echo "💻 启动代码分析界面..."
                "$SCRIPT_DIR/scripts/process_manager.sh" code
            else
                echo "❌ 环境检查失败，请先升级 Node.js"
                exit 1
            fi
            ;;
        "ui")
            # 函数级注释：打开Web UI配置界面
            echo "🌐 打开 CCR Web 配置界面..."
            
            # 检查服务是否运行
            if ! netstat -tlnp 2>/dev/null | grep -q ":3456.*LISTEN"; then
                echo "⚠️  CCR 服务未运行，正在启动..."
                start_service
                sleep 2
            fi
            
            # 读取配置文件中的 HOST 和 PORT 设置
            local CONFIG_HOST=$(grep -o '"HOST"[[:space:]]*:[[:space:]]*"[^"]*"' "$CCR_CONFIG_PATH" | cut -d'"' -f4)
            local CONFIG_PORT=$(grep -o '"PORT"[[:space:]]*:[[:space:]]*[0-9]*' "$CCR_CONFIG_PATH" | grep -o '[0-9]*')
            # 函数级注释：读取 APIKEY 以便为浏览器 UI 提供令牌注入提示与接口验证示例。
            local CONFIG_APIKEY=$(grep -o '"APIKEY"[[:space:]]*:[[:space:]]*"[^"]*"' "$CCR_CONFIG_PATH" | cut -d'"' -f4)
            local SERVER_IP=$(hostname -I | awk '{print $1}')
            
            echo ""
            echo "📊 Web UI 访问方式："
            
            if [ "$CONFIG_HOST" = "0.0.0.0" ]; then
                echo "  🌍 直接访问（推荐）: http://$SERVER_IP:${CONFIG_PORT:-3456}/ui/"
                echo ""
                echo "💡 或使用 SSH 端口转发："
                echo "  1. 在本地电脑执行: ssh -L ${CONFIG_PORT:-3456}:127.0.0.1:${CONFIG_PORT:-3456} $(whoami)@$SERVER_IP"
                echo "  2. 浏览器打开: http://localhost:${CONFIG_PORT:-3456}/ui/"
            else
                echo "  本地访问: http://127.0.0.1:${CONFIG_PORT:-3456}/ui/"
                echo ""
                echo "💡 Windows远程访问："
                echo "  1. 在PowerShell执行: ssh -L ${CONFIG_PORT:-3456}:127.0.0.1:${CONFIG_PORT:-3456} $(whoami)@$SERVER_IP"
                echo "  2. 浏览器打开: http://localhost:${CONFIG_PORT:-3456}/ui/"
            fi
            echo ""
            
            # 函数级注释：若配置中存在 APIKEY，则为浏览器 UI 提供一键注入令牌（书签/控制台）与接口验证提示，保证按源码的鉴权策略正常访问受限 API。
            if [ -n "$CONFIG_APIKEY" ]; then
                # 计算用于 curl 验证的可达主机
                local TARGET_HOST="$SERVER_IP"
                if [ "$CONFIG_HOST" != "0.0.0.0" ]; then
                    TARGET_HOST="127.0.0.1"
                fi

                echo "🔐 鉴权提示：检测到已配置 APIKEY，受保护接口需要令牌"
                echo "   - Authorization 头：Bearer $CONFIG_APIKEY"
                echo "   - 或使用 x-api-key: $CONFIG_APIKEY"
                echo ""
                echo "🧩 浏览器书签方式（一键注入并刷新）："
                echo "   javascript:(function(){localStorage.setItem('token','${CONFIG_APIKEY}');location.reload();})();"
                echo ""
                echo "🛠 浏览器控制台方式（不刷新，仅注入）："
                echo "   localStorage.setItem('token','${CONFIG_APIKEY}'); true;"
                echo ""
                echo "✅ 接口验证（服务器侧示例）："
                echo "   curl -s -o /dev/null -w '%{http_code}\n' -H 'Authorization: Bearer ${CONFIG_APIKEY}' http://${TARGET_HOST}:${CONFIG_PORT:-3456}/api/transformers"
                echo "   curl -s -o /dev/null -w '%{http_code}\n' -H 'Authorization: Bearer ${CONFIG_APIKEY}' http://${TARGET_HOST}:${CONFIG_PORT:-3456}/api/update/check"
                echo ""
                echo "ℹ️ 说明：受保护接口（如 /api/transformers、/api/update/check）按源码策略要求传递令牌；/api/config 属公开接口无需令牌。"
                echo ""
                echo "🧪 自动注入方案（用户脚本）："
                echo "   - 脚本路径: $SCRIPT_DIR/scripts/ui-token-injector.user.js"
                echo "   - 安装步骤: 在浏览器安装 Tampermonkey → 新建脚本 → 粘贴上述文件内容 → 保存启用"
                echo "   - 生效机制: 首次打开 UI 自动从 /api/config 读取 APIKEY 并写入 localStorage('token') 后刷新，避免初次 401"
            else
                echo "🔓 未配置 APIKEY：受保护接口默认关闭远程访问，建议在 config.json 中设置 'APIKEY' 并按上述方式注入令牌。"
            fi
            
            # 尝试使用 ccr ui 命令（仅在本地环境有效）
            if [ "$CONFIG_HOST" != "0.0.0.0" ] && command -v ccr >/dev/null 2>&1; then
                echo "🚀 尝试自动打开浏览器..."
                ccr ui 2>/dev/null || echo "ℹ️  请手动在浏览器中打开上述地址"
            else
                echo "✅ 服务已启动，请在浏览器中打开上述地址"
            fi
            ;;
        "check")
            # 函数级注释：运行整合后的健康检查，覆盖环境与服务状态。
            health_check
            ;;
        "help"|"")
            show_help
            ;;
        *)
            echo "❌ 未知命令: $1"
            echo "使用 '$0 help' 查看帮助信息"
            exit 1
            ;;
    esac
}

# 执行主函数
main "$@"