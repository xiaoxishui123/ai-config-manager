#!/bin/bash

# ===========================================
# 代理健康检查和速度测试工具
# 检测 Claude Code 代理是否在线，并测试响应速度
# ===========================================

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# 配置目录
CONFIG_DIR="$HOME/.ai-configs"
CACHE_FILE="$CONFIG_DIR/proxy-status.json"

# 创建缓存目录
mkdir -p "$CONFIG_DIR"

# 检查单个代理的健康状态
# 参数: $1 = API Base URL, $2 = API Key
check_proxy_health() {
    local api_url="$1"
    local api_key="$2"
    local timeout=5
    
    # 如果是本地代理，先检查端口是否开放
    if [[ "$api_url" =~ ^http://127\.0\.0\.1:([0-9]+) ]] || [[ "$api_url" =~ ^http://localhost:([0-9]+) ]]; then
        local port="${BASH_REMATCH[1]}"
        if ! nc -z 127.0.0.1 "$port" 2>/dev/null; then
            echo "offline"
            return 1
        fi

        # 本地 claude-code-router 使用 /health 端点
        local health_response=$(curl -s -m "$timeout" "${api_url%/}/health" 2>/dev/null)
        if echo "$health_response" | grep -q '"status":"ok"'; then
            echo "online"
            return 0
        fi
    fi

    # 发送测试请求
    # 使用 Anthropic API 的 models 端点进行健康检查
    local test_url="${api_url%/}/v1/models"
    
    local response=$(curl -s -m "$timeout" \
        -H "x-api-key: $api_key" \
        -H "anthropic-version: 2023-06-01" \
        "$test_url" 2>/dev/null)
    
    # 检查响应
    if [ $? -eq 0 ] && [ ! -z "$response" ]; then
        # 如果响应包含错误，但不是认证错误，说明服务在线
        if echo "$response" | grep -q "error"; then
            # 认证错误也说明服务在线，只是key可能有问题
            echo "online"
            return 0
        elif echo "$response" | grep -q "data"; then
            echo "online"
            return 0
        else
            # 有响应就说明在线
            echo "online"
            return 0
        fi
    else
        echo "offline"
        return 1
    fi
}

# 测试代理响应速度（毫秒）
# 参数: $1 = API Base URL, $2 = API Key
test_proxy_speed() {
    local api_url="$1"
    local api_key="$2"
    local test_url="${api_url%/}/v1/models"

    # 检测本地服务，使用 /health 端点
    local is_local=0
    if [[ "$api_url" =~ ^http://127\.0\.0\.1:([0-9]+) ]] || [[ "$api_url" =~ ^http://localhost:([0-9]+) ]]; then
        is_local=1
        test_url="${api_url%/}/health"
    fi

    # 测试3次取平均值
    local total_time=0
    local success_count=0

    for i in {1..3}; do
        local start_time=$(date +%s%N)
        if [ $is_local -eq 1 ]; then
            # 本地服务不需要认证头
            local response=$(curl -s -m 3 "$test_url" 2>/dev/null)
        else
            # 远程服务需要认证
            local response=$(curl -s -m 3 \
                -H "x-api-key: $api_key" \
                -H "anthropic-version: 2023-06-01" \
                "$test_url" 2>/dev/null)
        fi
        local end_time=$(date +%s%N)

        if [ $? -eq 0 ]; then
            local elapsed=$((($end_time - $start_time) / 1000000))  # 转换为毫秒
            total_time=$(($total_time + $elapsed))
            success_count=$(($success_count + 1))
        fi
    done
    
    if [ $success_count -gt 0 ]; then
        local avg_time=$(($total_time / $success_count))
        echo "$avg_time"
        return 0
    else
        echo "999999"  # 超时或失败
        return 1
    fi
}

# 从配置文件读取代理信息
# 参数: $1 = 配置文件路径
get_proxy_info() {
    local config_file="$1"
    
    if [ ! -f "$config_file" ]; then
        echo "ERROR: Config file not found"
        return 1
    fi
    
    # 使用 Python 解析 JSON（更可靠）
    python3 -c "
import json
import sys

try:
    with open('$config_file', 'r') as f:
        config = json.load(f)
    
    # 获取 API URL
    api_url = config.get('apiBaseUrl', '') or config.get('env', {}).get('ANTHROPIC_BASE_URL', '')
    
    # 获取 API Key
    api_key = config.get('env', {}).get('ANTHROPIC_AUTH_TOKEN', '') or \
              config.get('env', {}).get('ANTHROPIC_API_KEY', '')
    
    print(f'{api_url}|||{api_key}')
except Exception as e:
    print(f'ERROR|||{str(e)}', file=sys.stderr)
    sys.exit(1)
" 2>/dev/null
}

# 获取速度等级描述
get_speed_level() {
    local speed=$1
    
    if [ "$speed" == "999999" ] || [ "$speed" == "N/A" ]; then
        echo "超时"
    elif [ "$speed" -lt 200 ]; then
        echo "极快 ⚡⚡⚡"
    elif [ "$speed" -lt 500 ]; then
        echo "很快 ⚡⚡"
    elif [ "$speed" -lt 1000 ]; then
        echo "较快 ⚡"
    elif [ "$speed" -lt 2000 ]; then
        echo "中等"
    else
        echo "较慢"
    fi
}

# 检查所有配置的代理
check_all_proxies() {
    local claude_config_dir="$CONFIG_DIR/claude"
    
    if [ ! -d "$claude_config_dir" ]; then
        echo -e "${RED}✗${NC} 配置目录不存在: $claude_config_dir"
        return 1
    fi
    
    echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗"
    echo -e "║           Claude Code 代理健康检查和速度测试              ║"
    echo -e "╚════════════════════════════════════════════════════════════╝${NC}\n"
    
    # 创建临时状态文件
    local temp_status=$(mktemp)
    echo "[" > "$temp_status"
    
    local first_entry=true
    local config_count=0
    local online_count=0
    
    # 遍历所有配置
    for config_file in "$claude_config_dir"/*.json; do
        [ -f "$config_file" ] || continue
        
        local config_name=$(basename "$config_file" .json)
        config_count=$((config_count + 1))
        
        echo -e "${BLUE}[${config_count}]${NC} 检查配置: ${YELLOW}${config_name}${NC}"
        
        # 获取代理信息
        local proxy_info=$(get_proxy_info "$config_file")
        if [[ "$proxy_info" == ERROR* ]]; then
            echo -e "   ${RED}✗${NC} 无法读取配置文件"
            continue
        fi
        
        local api_url=$(echo "$proxy_info" | awk -F'\\|\\|\\|' '{print $1}')
        local api_key=$(echo "$proxy_info" | awk -F'\\|\\|\\|' '{print $2}')
        
        if [ -z "$api_url" ]; then
            echo -e "   ${RED}✗${NC} 未找到 API URL"
            continue
        fi
        
        echo -e "   📍 地址: ${CYAN}${api_url}${NC}"
        
        # 检查健康状态
        echo -n "   🔍 检查状态..."
        local status=$(check_proxy_health "$api_url" "$api_key")
        
        if [ "$status" == "online" ]; then
            echo -e "\r   ${GREEN}✓${NC} 状态: ${GREEN}在线${NC}    "
            online_count=$((online_count + 1))
            
            # 测试速度
            echo -n "   ⚡ 测试速度..."
            local speed=$(test_proxy_speed "$api_url" "$api_key")
            local speed_level=$(get_speed_level "$speed")
            
            if [ "$speed" != "999999" ]; then
                echo -e "\r   ${GREEN}✓${NC} 速度: ${GREEN}${speed}ms${NC} (${speed_level})    "
            else
                echo -e "\r   ${YELLOW}!${NC} 速度: ${YELLOW}超时${NC}          "
            fi
        else
            echo -e "\r   ${RED}✗${NC} 状态: ${RED}离线${NC}    "
            speed="N/A"
            speed_level="离线"
        fi
        
        # 保存到状态文件
        if [ "$first_entry" = false ]; then
            echo "," >> "$temp_status"
        fi
        first_entry=false
        
        cat >> "$temp_status" << EOF
  {
    "name": "$config_name",
    "url": "$api_url",
    "status": "$status",
    "speed": "$speed",
    "speed_level": "$speed_level",
    "checked_at": "$(date -Iseconds)"
  }
EOF
        
        echo ""  # 空行分隔
    done
    
    echo "]" >> "$temp_status"
    
    # 保存状态文件
    mv "$temp_status" "$CACHE_FILE"
    
    # 显示总结
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}✓${NC} 检查完成！"
    echo -e "   总计: ${BLUE}${config_count}${NC} 个代理"
    echo -e "   在线: ${GREEN}${online_count}${NC} 个"
    echo -e "   离线: ${RED}$((config_count - online_count))${NC} 个"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
    
    echo -e "${YELLOW}💡 提示:${NC}"
    echo -e "   • 状态已保存到: ${CYAN}$CACHE_FILE${NC}"
    echo -e "   • 使用 ${CYAN}aiconf list${NC} 查看所有配置"
    echo -e "   • 使用 ${CYAN}aiconf switch <配置名> claude${NC} 切换代理\n"
}

# 显示缓存的状态
show_cached_status() {
    if [ ! -f "$CACHE_FILE" ]; then
        echo -e "${YELLOW}!${NC} 暂无缓存数据，请先运行检查: ${CYAN}$0 check${NC}"
        return 1
    fi
    
    echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗"
    echo -e "║              代理状态（缓存数据）                          ║"
    echo -e "╚════════════════════════════════════════════════════════════╝${NC}\n"
    
    python3 -c "
import json
import sys

try:
    with open('$CACHE_FILE', 'r') as f:
        data = json.load(f)
    
    for i, proxy in enumerate(data, 1):
        name = proxy.get('name', 'Unknown')
        url = proxy.get('url', 'N/A')
        status = proxy.get('status', 'unknown')
        speed = proxy.get('speed', 'N/A')
        speed_level = proxy.get('speed_level', 'N/A')
        
        # 状态图标和颜色
        if status == 'online':
            status_icon = '✓'
            status_color = '\033[0;32m'  # GREEN
            status_text = '在线'
        else:
            status_icon = '✗'
            status_color = '\033[0;31m'  # RED
            status_text = '离线'
        
        # 速度显示
        if speed != 'N/A' and speed != '999999':
            speed_text = f'{speed}ms ({speed_level})'
        else:
            speed_text = speed_level
        
        print(f'[\033[0;34m{i}\033[0m] {name}')
        print(f'    📍 {url}')
        print(f'    {status_color}{status_icon}\033[0m 状态: {status_text}')
        if status == 'online':
            print(f'    ⚡ 速度: {speed_text}')
        print()

except Exception as e:
    print(f'\033[0;31m✗\033[0m 读取缓存失败: {str(e)}', file=sys.stderr)
    sys.exit(1)
"
    
    local cache_time=$(stat -c %y "$CACHE_FILE" 2>/dev/null | cut -d. -f1)
    echo -e "${YELLOW}💡 数据更新时间:${NC} $cache_time"
    echo -e "${YELLOW}💡 刷新数据:${NC} ${CYAN}$0 check${NC}\n"
}

# 推荐最快的代理
recommend_fastest() {
    if [ ! -f "$CACHE_FILE" ]; then
        echo -e "${YELLOW}!${NC} 暂无数据，请先运行检查: ${CYAN}$0 check${NC}"
        return 1
    fi
    
    echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗"
    echo -e "║                    推荐最快的代理                          ║"
    echo -e "╚════════════════════════════════════════════════════════════╝${NC}\n"
    
    python3 << 'EOF'
import json

try:
    with open('/root/.ai-configs/proxy-status.json', 'r') as f:
        data = json.load(f)
    
    # 过滤在线且有速度数据的代理
    online_proxies = [
        p for p in data 
        if p.get('status') == 'online' and 
           p.get('speed') not in ['N/A', '999999', None]
    ]
    
    if not online_proxies:
        print('\033[0;31m✗\033[0m 没有找到可用的在线代理')
        exit(1)
    
    # 按速度排序
    sorted_proxies = sorted(online_proxies, key=lambda x: int(x.get('speed', 999999)))
    
    # 显示前3名
    print('\033[0;32m✓\033[0m 速度排名（前3名）:\n')
    
    for i, proxy in enumerate(sorted_proxies[:3], 1):
        medal = ['🥇', '🥈', '🥉'][i-1] if i <= 3 else f'{i}.'
        name = proxy.get('name', 'Unknown')
        speed = proxy.get('speed', 'N/A')
        speed_level = proxy.get('speed_level', 'N/A')
        url = proxy.get('url', 'N/A')
        
        print(f'{medal} \033[1;33m{name}\033[0m')
        print(f'   ⚡ 速度: \033[0;32m{speed}ms\033[0m ({speed_level})')
        print(f'   📍 地址: \033[0;36m{url}\033[0m')
        
        if i == 1:
            print(f'   💡 切换命令: \033[0;36maiconf switch {name} claude\033[0m')
        print()

except Exception as e:
    print(f'\033[0;31m✗\033[0m 分析失败: {str(e)}')
    exit(1)
EOF
}

# 显示帮助
show_help() {
    cat << EOF

${BLUE}╔════════════════════════════════════════════════════════════╗
║         代理健康检查和速度测试工具 v1.0                    ║
║         检测 Claude Code 代理状态和响应速度                ║
╚════════════════════════════════════════════════════════════╝${NC}

${GREEN}用法:${NC}
  $(basename $0) <命令>

${GREEN}命令列表:${NC}
  ${YELLOW}check${NC}        检查所有代理的健康状态和速度
  ${YELLOW}status${NC}       显示缓存的代理状态
  ${YELLOW}fastest${NC}      推荐最快的代理
  ${YELLOW}help${NC}         显示此帮助信息

${GREEN}使用示例:${NC}
  ${BLUE}# 检查所有代理（推荐首次使用）${NC}
  $(basename $0) check

  ${BLUE}# 查看代理状态${NC}
  $(basename $0) status

  ${BLUE}# 获取最快代理推荐${NC}
  $(basename $0) fastest

${GREEN}工作流程:${NC}
  1. 运行 ${CYAN}check${NC} 检查所有代理
  2. 查看 ${CYAN}status${NC} 了解当前状态
  3. 使用 ${CYAN}fastest${NC} 获取推荐
  4. 使用 ${CYAN}aiconf switch${NC} 切换到推荐的代理

${YELLOW}注意事项:${NC}
  • check 命令会测试每个代理 3 次取平均值
  • 状态数据会缓存到 ~/.ai-configs/proxy-status.json
  • 本地代理需要先启动才能检测到
  • 速度测试使用 /v1/models 端点

${GREEN}依赖工具:${NC}
  • curl   - HTTP 请求
  • nc     - 端口检查
  • python3 - JSON 处理

EOF
}

# 主程序
main() {
    case "$1" in
        check)
            check_all_proxies
            ;;
        status)
            show_cached_status
            ;;
        fastest)
            recommend_fastest
            ;;
        help|--help|-h|"")
            show_help
            ;;
        *)
            echo -e "${RED}✗${NC} 未知命令: $1"
            echo "使用 '$(basename $0) help' 查看帮助"
            exit 1
            ;;
    esac
}

main "$@"

