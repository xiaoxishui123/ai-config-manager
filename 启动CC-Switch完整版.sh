#!/bin/bash

# ===========================================
# CC-Switch 完整版 Web 控制台 - 守护管理脚本
# 支持: start | stop | status | restart | logs
# 端口: 固定 7000
# ===========================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

SCRIPT="/home/ai-config-manager/web-cc-switch-完整版.py"
HOST="0.0.0.0"
PORT="7000"
CONFIG_DIR="$HOME/.ai-configs"
LOG_DIR="$CONFIG_DIR/logs"
PID_FILE="$CONFIG_DIR/ccswitch.pid"
OUT_LOG="$LOG_DIR/ccswitch.out"

# 函数: 打印标题
print_title() {
  echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗"
  echo -e "║  CC-Switch 完整版 - 守护管理                              ║"
  echo -e "╚════════════════════════════════════════════════════════════╝${NC}\n"
}

# 函数: 打印用法
usage() {
  echo "用法: $(basename "$0") {start|stop|status|restart|logs}"
}

# 函数: 检查并安装依赖
ensure_deps() {
  # Python3
  if ! command -v python3 &> /dev/null; then
    echo -e "${RED}✗${NC} 未检测到 Python3"
    exit 1
  fi
  # Flask
  if ! python3 -c "import flask" 2>/dev/null; then
    echo -e "${YELLOW}!${NC} 未安装 Flask，正在安装..."
    pip3 install --user flask >/dev/null 2>&1 || true
  fi
  mkdir -p "$CONFIG_DIR" "$LOG_DIR"
}

# 函数: 结束占用 7000 端口的进程
kill_port_7000() {
  local pid
  pid=$(ss -tulpn 2>/dev/null | awk '/:7000/ {print $NF}' | sed -E 's/.*pid=([0-9]+).*/\1/' | head -n1)
  if [ -n "$pid" ]; then
    echo -e "${YELLOW}!${NC} 检测到进程占用 7000 端口 (pid=$pid)，正在结束..."
    kill "$pid" 2>/dev/null || true
    sleep 1
  fi
}

# 函数: 启动守护进程
start_daemon() {
  ensure_deps
  # 清理旧 PID
  if [ -f "$PID_FILE" ]; then
    local old_pid
    old_pid=$(cat "$PID_FILE" 2>/dev/null || true)
    if [ -n "$old_pid" ] && ps -p "$old_pid" >/dev/null 2>&1; then
      echo -e "${YELLOW}!${NC} 检测到已运行的实例 (pid=$old_pid)，不重复启动"
      return 0
    fi
    rm -f "$PID_FILE"
  fi
  kill_port_7000
  echo -e "${YELLOW}[启动]${NC} 固定端口 ${PORT}，守护模式..."
  HOST="$HOST" PORT="$PORT" nohup python3 "$SCRIPT" > "$OUT_LOG" 2>&1 &
  echo $! > "$PID_FILE"
  sleep 1
  if ps -p "$(cat "$PID_FILE")" >/dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} 已启动，日志: $OUT_LOG"
  else
    echo -e "${RED}✗${NC} 启动失败，查看日志: $OUT_LOG"
    exit 1
  fi
}

# 函数: 停止守护进程
stop_daemon() {
  if [ ! -f "$PID_FILE" ]; then
    echo -e "${YELLOW}!${NC} 未找到 PID 文件，尝试按端口停止"
    kill_port_7000
    return 0
  fi
  local pid
  pid=$(cat "$PID_FILE")
  if [ -z "$pid" ]; then
    echo -e "${YELLOW}!${NC} PID 文件为空，清理并返回"
    rm -f "$PID_FILE"
    return 0
  fi
  if ps -p "$pid" >/dev/null 2>&1; then
    echo -e "${YELLOW}[停止]${NC} 进程 pid=$pid"
    kill "$pid" 2>/dev/null || true
    sleep 1
    if ps -p "$pid" >/dev/null 2>&1; then
      echo -e "${YELLOW}!${NC} 进程未退出，强制结束"
      kill -9 "$pid" 2>/dev/null || true
      sleep 1
    fi
  fi
  rm -f "$PID_FILE"
  echo -e "${GREEN}✓${NC} 已停止"
}

# 函数: 查看状态
status_daemon() {
  local pid
  if [ -f "$PID_FILE" ]; then
    pid=$(cat "$PID_FILE")
    if [ -n "$pid" ] && ps -p "$pid" >/dev/null 2>&1; then
      echo -e "${GREEN}✓${NC} 运行中 (pid=$pid) - http://127.0.0.1:${PORT}/"
      return 0
    fi
  fi
  # 尝试通过端口检查
  pid=$(ss -tulpn 2>/dev/null | awk '/:7000/ {print $NF}' | sed -E 's/.*pid=([0-9]+).*/\1/' | head -n1)
  if [ -n "$pid" ]; then
    echo -e "${GREEN}✓${NC} 运行中 (pid=$pid) - http://127.0.0.1:${PORT}/"
  else
    echo -e "${YELLOW}!${NC} 未运行"
    return 1
  fi
}

# 函数: 查看日志
tail_logs() {
  if [ -f "$OUT_LOG" ]; then
    echo -e "${CYAN}— 日志: $OUT_LOG —${NC}"
    tail -n 50 "$OUT_LOG"
  else
    echo -e "${YELLOW}!${NC} 尚无日志文件"
  fi
}

print_title

cmd="$1"
case "$cmd" in
  start|"" ) start_daemon ;;
  stop ) stop_daemon ;;
  restart ) stop_daemon; start_daemon ;;
  status ) status_daemon ;;
  logs ) tail_logs ;;
  * ) usage; exit 1 ;;
esac

