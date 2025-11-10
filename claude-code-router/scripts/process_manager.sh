#!/bin/bash

# Claude Code Router 进程管理脚本
# 防止重复启动，智能管理进程

# 统一默认路径为项目目录，避免出现多个运行目录导致配置不一致
CCR_CONFIG_PATH="${CCR_CONFIG_PATH:-/home/ai-config-manager/claude-code-router/config.json}"
PIDFILE="${PIDFILE:-/home/ai-config-manager/claude-code-router/logs/ccr.pid}"
LOGFILE="${LOGFILE:-/home/ai-config-manager/claude-code-router/logs/ccr.log}"

# 运行时路径：项目根与所属用户 HOME（用于 ccr 默认 ~/.claude-code-router 回退）
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CCR_HOME="${CCR_HOME:-$(dirname "$PROJECT_ROOT")}" # 例如 /home/ai-config-manager

# 函数级注释：加载仓库环境变量（如 ANTHROPIC_API_KEY），避免脚本出现明文密钥。
load_env() {
    # 函数级注释：加载仓库环境变量（如 ANTHROPIC_API_KEY），避免脚本出现明文密钥。
    # 不强制覆盖系统 HOME，这里仅解析 ENV 文件路径。
    local ENV_FILE="$PROJECT_ROOT/config/env.sh"
    if [ -f "$ENV_FILE" ]; then
        . "$ENV_FILE"
        echo "✅ 已加载环境文件: $ENV_FILE"
    else
        echo "⚠️ 未找到环境文件: $ENV_FILE，将使用默认环境"
    fi
}

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检测 ccr 命令可用性并提供回退
# 函数级注释：检测本机是否安装 `ccr` CLI；若未安装则回退到 `npx ccr`。
# 该函数设置全局变量 `CCR_CMD` 为可用的命令，供后续启动服务与代码界面使用。
detect_ccr_cmd() {
    if command -v ccr >/dev/null 2>&1; then
        CCR_CMD="ccr"
        echo -e "${GREEN}使用 CLI: ccr${NC}"
    elif command -v npx >/dev/null 2>&1; then
        CCR_CMD="npx ccr"
        echo -e "${YELLOW}未检测到 ccr，回退使用: npx ccr${NC}"
    else
        echo -e "${RED}未找到 'ccr' 或 'npx'，请安装 Node.js 及相关 CLI${NC}"
        return 1
    fi
    return 0
}

# 检查进程是否运行
check_process() {
    local pid=$1
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
        return 0
    else
        return 1
    fi
}

# 获取当前运行的CCR进程
# 函数级注释：优先使用 PID 文件与精确的进程签名（ccr start/code），避免误匹配当前管理脚本进程。
get_ccr_processes() {
    local pids=""

    # 1) 从 PID 文件读取（如果存在且有效）
    if [ -f "$PIDFILE" ]; then
        local pid
        pid=$(cat "$PIDFILE" 2>/dev/null)
        if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
            pids="$pid"
        fi
    fi

    # 2) 匹配多种形式的 CCR 进程
    # 说明：支持以下格式：
    #   - ccr start 或 ccr code (直接使用ccr命令)
    #   - npx ccr start 或 npx ccr code (使用npx)
    #   - node .../claude-code-router/dist/cli.js start (实际的node进程)
    local ccr_pids
    # 匹配 'ccr start/code' 或 'npx ccr start/code'
    ccr_pids=$(pgrep -f "ccr (start|code)" 2>/dev/null || true)
    # 匹配 'claude-code-router/dist/cli.js start/code'
    local node_pids
    node_pids=$(pgrep -f "claude-code-router/dist/cli.js (start|code)" 2>/dev/null || true)
    ccr_pids="$ccr_pids $node_pids"
    
    for pid in $ccr_pids; do
        if [ -n "$pid" ] && ! echo "$pids" | grep -q "\b$pid\b"; then
            pids="$pids $pid"
        fi
    done

    # 输出合并后的 PID 列表
    echo "$pids" | xargs -r echo
}

# 停止所有CCR进程
stop_all() {
    echo -e "${YELLOW}正在停止所有CCR进程...${NC}"
    
    # 获取所有CCR相关进程
    local pids=$(get_ccr_processes)
    
    if [ -z "$pids" ]; then
        echo -e "${GREEN}没有发现运行中的CCR进程${NC}"
        return 0
    fi
    
    # 友好停止
    for pid in $pids; do
        echo "正在停止进程 $pid..."
        kill -TERM "$pid" 2>/dev/null
    done
    
    # 等待进程结束
    sleep 3
    
    # 检查是否还有进程运行，强制停止
    local remaining_pids=$(get_ccr_processes)
    if [ -n "$remaining_pids" ]; then
        echo -e "${YELLOW}强制停止剩余进程...${NC}"
        for pid in $remaining_pids; do
            kill -9 "$pid" 2>/dev/null
        done
    fi
    
    # 清理pid文件
    [ -f "$PIDFILE" ] && rm -f "$PIDFILE"
    echo -e "${GREEN}所有CCR进程已停止${NC}"
}

# 启动服务
start_service() {
    echo -e "${BLUE}正在启动CCR服务...${NC}"
    
    # 检查是否已有进程运行
    local existing_pids=$(get_ccr_processes)
    if [ -n "$existing_pids" ]; then
        echo -e "${RED}检测到已有CCR进程运行:${NC}"
        echo "$existing_pids"
        echo -e "${YELLOW}请先运行 './scripts/process_manager.sh stop' 或 './start.sh stop' 停止现有进程${NC}"
        return 1
    fi
    
    # 设置环境变量
    # 函数级注释：启动前加载并导出环境，确保 ccr 读取统一配置与密钥来源。
    load_env
    # 函数级注释：在启动 ccr 前设置 HOME/XDG_CONFIG_HOME，使其默认 ~/.claude-code-router 回退指向所属用户目录。
    mkdir -p "$CCR_HOME/.claude-code-router"
    export HOME="$CCR_HOME"
    export XDG_CONFIG_HOME="$CCR_HOME"
    export CCR_CONFIG_PATH="${CCR_CONFIG_PATH:-$PROJECT_ROOT/config.json}"
    
    # 选择 CLI（ccr 或回退到 npx ccr）
    if ! detect_ccr_cmd; then
        return 1
    fi

    # 启动服务
    cd "$PROJECT_ROOT"
    nohup $CCR_CMD start > "$LOGFILE" 2>&1 &
    local pid=$!
    
    # 保存PID
    echo "$pid" > "$PIDFILE"
    
    # 等待服务启动
    sleep 2
    
    if check_process "$pid"; then
        echo -e "${GREEN}CCR服务启动成功 (PID: $pid)${NC}"
        echo -e "${BLUE}日志文件: $LOGFILE${NC}"
        echo -e "${BLUE}Web界面: http://127.0.0.1:3456${NC}"
    else
        echo -e "${RED}CCR服务启动失败${NC}"
        [ -f "$PIDFILE" ] && rm -f "$PIDFILE"
        return 1
    fi
}

# 启动代码分析界面
start_code() {
    echo -e "${BLUE}正在启动CCR代码分析界面...${NC}"
    
    # 检查后台服务是否运行
    if ! netstat -tlnp 2>/dev/null | grep -q ":3456.*LISTEN"; then
        echo -e "${YELLOW}后台服务未运行，先启动服务...${NC}"
        start_service
        if [ $? -ne 0 ]; then
            return 1
        fi
        sleep 2
    fi
    
    # 设置环境变量
    # 函数级注释：启动交互界面前加载环境，统一配置与密钥来源。
    load_env
    # 函数级注释：清理可能干扰 CLI 的环境变量，避免将目录路径误当作可执行命令。
    # 例如配置中的 `CLAUDE_PATH` 若被某些 shell 或 CLI 解析为命令，可能触发 "Is a directory" 错误。
    unset CLAUDE_PATH
    unset CLAUDE_HOME
    # 函数级注释：启动交互界面前设置 HOME/XDG_CONFIG_HOME，统一默认配置回退位置。
    mkdir -p "$CCR_HOME/.claude-code-router"
    export HOME="$CCR_HOME"
    export XDG_CONFIG_HOME="$CCR_HOME"
    export CCR_CONFIG_PATH="${CCR_CONFIG_PATH:-$PROJECT_ROOT/config.json}"
    
    # 选择 CLI（ccr 或回退到 npx ccr）
    if ! detect_ccr_cmd; then
        return 1
    fi

    # 启动代码分析界面
    cd "$PROJECT_ROOT"
    set +e
    $CCR_CMD code
    local code_exit=$?
    set -e

    # 函数级注释：若直接调用失败且当前命令为 `ccr`，则尝试回退到 `npx ccr code`
    if [ $code_exit -ne 0 ] && [ "$CCR_CMD" = "ccr" ]; then
        if command -v npx >/dev/null 2>&1; then
            echo -e "${YELLOW}ccr code 失败，回退尝试 'npx ccr code'...${NC}"
            set +e
            npx ccr code
            code_exit=$?
            set -e
        fi
    fi

    # 容错：部分环境会输出 "/bin/sh: <目录> Is a directory" 导致非零退出
    # 若端口已监听且接口可达，则视为成功并给出访问提示
    if [ $code_exit -ne 0 ]; then
        if netstat -tlnp 2>/dev/null | grep -q ":3456" || ss -tlnp 2>/dev/null | grep -q ":3456"; then
            if command -v curl >/dev/null 2>&1 && curl -s http://127.0.0.1:3456 | grep -q "LLMs API"; then
                echo -e "${YELLOW}CLI 返回码 ${code_exit}，但界面服务已就绪：${NC}"
                echo -e "${BLUE}请在服务器访问： http://127.0.0.1:3456${NC}"
                echo -e "${BLUE}或在本机使用 SSH 端口转发： ssh -L 3456:127.0.0.1:3456 <user>@<ip>${NC}"
                return 0
            fi
        fi
        echo -e "${RED}代码界面启动失败，退出码: ${code_exit}${NC}"
        echo -e "${YELLOW}建议尝试手动执行： 'npx ccr code' 或 'ccr code'${NC}"
        return $code_exit
    fi
}

# 查看状态
status() {
    echo -e "${BLUE}=== CCR 进程状态 ===${NC}"
    
    local pids=$(get_ccr_processes)
    if [ -z "$pids" ]; then
        echo -e "${YELLOW}没有CCR进程在运行${NC}"
    else
        echo -e "${GREEN}运行中的CCR进程:${NC}"
        for pid in $pids; do
            ps -p "$pid" -o pid,cmd --no-headers
        done
    fi
    
    echo ""
    echo -e "${BLUE}=== 端口状态 ===${NC}"
    netstat -tlnp 2>/dev/null | grep ":3456" || echo "端口3456未被占用"
    
    echo ""
    echo -e "${BLUE}=== 最近日志 ===${NC}"
    if [ -f "$LOGFILE" ]; then
        tail -5 "$LOGFILE"
    else
        echo "日志文件不存在"
    fi
}

# 查看日志
logs() {
    if [ -f "$LOGFILE" ]; then
        tail -f "$LOGFILE"
    else
        echo -e "${YELLOW}日志文件不存在: $LOGFILE${NC}"
    fi
}

# 重启服务
restart() {
    echo -e "${YELLOW}正在重启CCR服务...${NC}"
    stop_all
    sleep 2
    start_service
}

# 主函数
main() {
    case "$1" in
        start)
            start_service
            ;;
        code)
            start_code
            ;;
        stop)
            stop_all
            ;;
        restart)
            restart
            ;;
        status)
            status
            ;;
        logs)
            logs
            ;;
        *)
            echo "用法: $0 {start|code|stop|restart|status|logs}"
            echo ""
            echo "命令说明:"
            echo "  start   - 启动CCR后台服务"
            echo "  code    - 启动CCR代码分析界面"
            echo "  stop    - 停止所有CCR进程"
            echo "  restart - 重启CCR服务"
            echo "  status  - 查看运行状态"
            echo "  logs    - 查看实时日志"
            exit 1
            ;;
    esac
}

main "$@"