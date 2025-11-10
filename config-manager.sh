#!/bin/bash

# ===========================================
# AI 编码工具配置管理脚本
# 用于管理和切换 Claude Code 和 Codex 的配置
# 功能：类似 CC-Switch，但完全基于命令行
# ===========================================

# 配置存储目录
CONFIG_DIR="$HOME/.ai-configs"
CLAUDE_DIR="$HOME/.claude"
CODEX_DIR="$HOME/.codex"

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 初始化配置目录
init_config() {
    mkdir -p "$CONFIG_DIR/claude"
    mkdir -p "$CONFIG_DIR/codex"
    mkdir -p "$CLAUDE_DIR"
    mkdir -p "$CODEX_DIR"
    echo -e "${GREEN}✓${NC} 配置目录已初始化"
}

# 列出所有已保存的配置
list_configs() {
    echo -e "\n${BLUE}=== Claude Code 配置 ===${NC}"
    if [ -d "$CONFIG_DIR/claude" ] && [ "$(ls -A $CONFIG_DIR/claude 2>/dev/null)" ]; then
        ls -1 "$CONFIG_DIR/claude" | sed 's/.json$//' | nl
    else
        echo "  无配置"
    fi
    
    echo -e "\n${BLUE}=== Codex 配置 ===${NC}"
    if [ -d "$CONFIG_DIR/codex" ] && [ "$(ls -A $CONFIG_DIR/codex 2>/dev/null)" ]; then
        ls -1 "$CONFIG_DIR/codex" | nl
    else
        echo "  无配置"
    fi
}

# 保存当前配置
save_config() {
    local name=$1
    local tool=$2
    
    if [ -z "$name" ] || [ -z "$tool" ]; then
        echo -e "${RED}✗${NC} 用法: $0 save <配置名称> <claude|codex>"
        return 1
    fi
    
    case $tool in
        claude)
            if [ -f "$CLAUDE_DIR/settings.json" ]; then
                cp "$CLAUDE_DIR/settings.json" "$CONFIG_DIR/claude/${name}.json"
                echo -e "${GREEN}✓${NC} Claude 配置已保存为: ${name}"
            elif [ -f "$CLAUDE_DIR/claude.json" ]; then
                cp "$CLAUDE_DIR/claude.json" "$CONFIG_DIR/claude/${name}.json"
                echo -e "${GREEN}✓${NC} Claude 配置已保存为: ${name}"
            else
                echo -e "${RED}✗${NC} 未找到 Claude 配置文件"
                echo -e "  请确保已配置: $CLAUDE_DIR/settings.json"
            fi
            ;;
        codex)
            if [ -f "$CODEX_DIR/auth.json" ]; then
                mkdir -p "$CONFIG_DIR/codex/${name}"
                cp "$CODEX_DIR/auth.json" "$CONFIG_DIR/codex/${name}/auth.json"
                if [ -f "$CODEX_DIR/config.toml" ]; then
                    cp "$CODEX_DIR/config.toml" "$CONFIG_DIR/codex/${name}/config.toml"
                fi
                echo -e "${GREEN}✓${NC} Codex 配置已保存为: ${name}"
            else
                echo -e "${RED}✗${NC} 未找到 Codex 配置文件"
                echo -e "  请确保已配置: $CODEX_DIR/auth.json"
            fi
            ;;
        *)
            echo -e "${RED}✗${NC} 工具类型必须是 claude 或 codex"
            return 1
            ;;
    esac
}

# 切换配置
switch_config() {
    local name=$1
    local tool=$2
    local model_variant=""
    
    # 解析 --model 参数
    shift 2
    while [[ $# -gt 0 ]]; do
        case $1 in
            --model)
                model_variant="$2"
                shift 2
                ;;
            *)
                shift
                ;;
        esac
    done
    
    if [ -z "$name" ] || [ -z "$tool" ]; then
        echo -e "${RED}✗${NC} 用法: $0 switch <配置名称> <claude|codex> [--model <variant>]"
        return 1
    fi
    
    case $tool in
        claude)
            local config_file="$CONFIG_DIR/claude/${name}.json"
            if [ -f "$config_file" ]; then
                # ✅ 修复：检查并处理 config.json（优先级高于settings.json）
                if [ -f "$CLAUDE_DIR/config.json" ]; then
                    echo -e "${YELLOW}⚠${NC} 检测到 config.json 文件（优先级高于 settings.json）"
                    echo -e "${YELLOW}⚠${NC} 正在备份并删除 config.json 以确保切换生效..."
                    mv "$CLAUDE_DIR/config.json" "$CLAUDE_DIR/config.json.backup.$(date +%Y%m%d_%H%M%S)"
                    echo -e "${GREEN}✓${NC} config.json 已备份并移除"
                fi

                # 备份当前配置
                if [ -f "$CLAUDE_DIR/settings.json" ]; then
                    cp "$CLAUDE_DIR/settings.json" "$CLAUDE_DIR/settings.json.backup.$(date +%Y%m%d_%H%M%S)"
                fi
                
                # 如果指定了模型变体，修改配置
                if [ -n "$model_variant" ]; then
                    # 检查配置是否支持模型变体
                    if grep -q "model_variants" "$config_file"; then
                        # 读取指定变体的模型
                        local variant_model=$(python3 -c "
import json, sys
try:
    with open('$config_file', 'r') as f:
        config = json.load(f)
    variants = config.get('model_variants', {})
    if '$model_variant' in variants:
        print(variants['$model_variant']['model'])
    else:
        print('ERROR:变体不存在', file=sys.stderr)
        sys.exit(1)
except Exception as e:
    print(f'ERROR:{e}', file=sys.stderr)
    sys.exit(1)
" 2>&1)
                        
                        if [[ "$variant_model" == ERROR:* ]]; then
                            echo -e "${RED}✗${NC} ${variant_model#ERROR:}"
                            echo -e "  可用的模型变体:"
                            python3 -c "
import json
with open('$config_file', 'r') as f:
    config = json.load(f)
variants = config.get('model_variants', {})
for key, value in variants.items():
    print(f\"    - {key}: {value.get('name', key)}\")
" 2>/dev/null || echo "    (无)"
                            return 1
                        fi
                        
                    # 应用配置并修改模型（写入多个兼容键）
                    python3 -c "
import json
with open('$config_file', 'r') as f:
    config = json.load(f)
config['env']['ANTHROPIC_DEFAULT_MODEL'] = '$variant_model'
config['env']['ANTHROPIC_MODEL'] = '$variant_model'
with open('$CLAUDE_DIR/settings.json', 'w') as f:
    json.dump(config, f, indent=2, ensure_ascii=False)
"
                        echo -e "${GREEN}✓${NC} 已切换到 Claude 配置: ${name} (模型: ${model_variant})"
                    else
                        echo -e "${YELLOW}!${NC} 配置 ${name} 不支持模型变体，使用默认配置"
                        cp "$config_file" "$CLAUDE_DIR/settings.json"
                        echo -e "${GREEN}✓${NC} 已切换到 Claude 配置: ${name}"
                    fi
                else
                    # 应用新配置
                    cp "$config_file" "$CLAUDE_DIR/settings.json"
                    echo -e "${GREEN}✓${NC} 已切换到 Claude 配置: ${name}"
                fi
                
                echo -e "${YELLOW}!${NC} 请重启终端或重新加载 Claude Code 使配置生效"
            else
                echo -e "${RED}✗${NC} 配置不存在: ${name}"
                echo -e "  可用配置:"
                ls -1 "$CONFIG_DIR/claude" 2>/dev/null | sed 's/.json$//' | sed 's/^/    - /'
            fi
            ;;
        codex)
            local config_dir="$CONFIG_DIR/codex/${name}"
            if [ -d "$config_dir" ]; then
                # 备份当前配置
                if [ -f "$CODEX_DIR/auth.json" ]; then
                    cp "$CODEX_DIR/auth.json" "$CODEX_DIR/auth.json.backup.$(date +%Y%m%d_%H%M%S)"
                fi
                # 应用新配置
                cp "$config_dir/auth.json" "$CODEX_DIR/auth.json"
                if [ -f "$config_dir/config.toml" ]; then
                    cp "$config_dir/config.toml" "$CODEX_DIR/config.toml"
                fi
                echo -e "${GREEN}✓${NC} 已切换到 Codex 配置: ${name}"
                echo -e "${YELLOW}!${NC} 请重启终端或重新加载 Codex 使配置生效"
            else
                echo -e "${RED}✗${NC} 配置不存在: ${name}"
                echo -e "  可用配置:"
                ls -1 "$CONFIG_DIR/codex" 2>/dev/null | sed 's/^/    - /'
            fi
            ;;
        *)
            echo -e "${RED}✗${NC} 工具类型必须是 claude 或 codex"
            return 1
            ;;
    esac
}

# 查看当前配置
show_current() {
    local tool=$1
    
    if [ -z "$tool" ]; then
        echo -e "${RED}✗${NC} 用法: $0 show <claude|codex>"
        return 1
    fi
    
    case $tool in
        claude)
            if [ -f "$CLAUDE_DIR/settings.json" ]; then
                echo -e "\n${BLUE}=== 当前 Claude Code 配置 ===${NC}"
                cat "$CLAUDE_DIR/settings.json"
            elif [ -f "$CLAUDE_DIR/claude.json" ]; then
                echo -e "\n${BLUE}=== 当前 Claude Code 配置 ===${NC}"
                cat "$CLAUDE_DIR/claude.json"
            else
                echo -e "${RED}✗${NC} 未找到 Claude 配置文件"
                echo -e "  配置文件应在: $CLAUDE_DIR/settings.json"
            fi
            ;;
        codex)
            echo -e "\n${BLUE}=== 当前 Codex 配置 ===${NC}"
            local found=0
            if [ -f "$CODEX_DIR/auth.json" ]; then
                echo -e "\n${YELLOW}auth.json:${NC}"
                cat "$CODEX_DIR/auth.json"
                found=1
            fi
            if [ -f "$CODEX_DIR/config.toml" ]; then
                echo -e "\n${YELLOW}config.toml:${NC}"
                cat "$CODEX_DIR/config.toml"
                found=1
            fi
            if [ $found -eq 0 ]; then
                echo -e "${RED}✗${NC} 未找到 Codex 配置文件"
                echo -e "  配置文件应在: $CODEX_DIR/auth.json"
            fi
            ;;
        *)
            echo -e "${RED}✗${NC} 工具类型必须是 claude 或 codex"
            return 1
            ;;
    esac
}

# 删除配置
delete_config() {
    local name=$1
    local tool=$2
    
    if [ -z "$name" ] || [ -z "$tool" ]; then
        echo -e "${RED}✗${NC} 用法: $0 delete <配置名称> <claude|codex>"
        return 1
    fi
    
    echo -e "${YELLOW}!${NC} 确定要删除配置 '${name}' 吗? (输入 yes 确认): "
    read confirm
    if [ "$confirm" != "yes" ]; then
        echo "已取消"
        return
    fi
    
    case $tool in
        claude)
            if [ -f "$CONFIG_DIR/claude/${name}.json" ]; then
                rm -f "$CONFIG_DIR/claude/${name}.json"
                echo -e "${GREEN}✓${NC} 已删除 Claude 配置: ${name}"
            else
                echo -e "${RED}✗${NC} 配置不存在: ${name}"
            fi
            ;;
        codex)
            if [ -d "$CONFIG_DIR/codex/${name}" ]; then
                rm -rf "$CONFIG_DIR/codex/${name}"
                echo -e "${GREEN}✓${NC} 已删除 Codex 配置: ${name}"
            else
                echo -e "${RED}✗${NC} 配置不存在: ${name}"
            fi
            ;;
        *)
            echo -e "${RED}✗${NC} 工具类型必须是 claude 或 codex"
            return 1
            ;;
    esac
}

# 显示帮助
show_help() {
    cat << EOF

${BLUE}╔════════════════════════════════════════════════════════╗
║      AI 配置管理器 - 服务器端版本 v1.0               ║
║      用于管理 Claude Code 和 Codex 的多套配置         ║
╚════════════════════════════════════════════════════════╝${NC}

${GREEN}用法:${NC}
  $(basename $0) <命令> [参数]

${GREEN}命令列表:${NC}
  ${YELLOW}init${NC}                          初始化配置目录
  ${YELLOW}list${NC}                          列出所有已保存的配置
  ${YELLOW}save${NC} <名称> <工具>           保存当前配置
  ${YELLOW}switch${NC} <名称> <工具>         切换到指定配置
  ${YELLOW}show${NC} <工具>                  查看当前配置内容
  ${YELLOW}delete${NC} <名称> <工具>         删除指定配置
  ${YELLOW}help${NC}                          显示此帮助信息

${GREEN}工具类型:${NC}
  ${YELLOW}claude${NC}   - Claude Code
  ${YELLOW}codex${NC}    - Codex

${GREEN}使用示例:${NC}
  ${BLUE}# 1. 初始化配置目录${NC}
  $(basename $0) init

  ${BLUE}# 2. 保存当前配置${NC}
  $(basename $0) save 官方API claude
  $(basename $0) save 代理商A codex
  $(basename $0) save 开发环境 claude
  $(basename $0) save 生产环境 codex

  ${BLUE}# 3. 列出所有配置${NC}
  $(basename $0) list

  ${BLUE}# 4. 切换配置${NC}
  $(basename $0) switch 官方API claude
  $(basename $0) switch 代理商A codex
  
  ${BLUE}# 4.1 切换配置并指定模型变体 (新功能)${NC}
  $(basename $0) switch 88code claude --model haiku
  $(basename $0) switch 88code claude --model sonnet

  ${BLUE}# 5. 查看当前正在使用的配置${NC}
  $(basename $0) show claude
  $(basename $0) show codex

  ${BLUE}# 6. 删除不需要的配置${NC}
  $(basename $0) delete 旧配置 claude

${GREEN}配置文件位置:${NC}
  ${BLUE}Claude Code 配置:${NC}
    • 当前配置: $CLAUDE_DIR/settings.json
    • 备份存储: $CONFIG_DIR/claude/

  ${BLUE}Codex 配置:${NC}
    • 当前配置: $CODEX_DIR/auth.json
                $CODEX_DIR/config.toml
    • 备份存储: $CONFIG_DIR/codex/

${GREEN}工作流程:${NC}
  1. 首次使用执行 init 初始化
  2. 配置好 Claude/Codex 后，用 save 保存配置
  3. 需要切换时，用 switch 命令一键切换
  4. 用 list 查看所有保存的配置
  5. 用 show 查看当前正在使用的配置

${GREEN}快捷使用（可选）:${NC}
  # 添加别名到 ~/.bashrc 或 ~/.zshrc
  alias aiconf='/home/ai-config-manager/config-manager.sh'
  
  # 然后就可以这样使用：
  aiconf list
  aiconf switch 官方API claude

${YELLOW}注意事项:${NC}
  • 切换配置后请重启终端或重新加载工具
  • 每次切换都会自动备份当前配置
  • 配置文件以 JSON/TOML 格式存储
  • 请妥善保管 API Key 信息

EOF
}

# 主程序
main() {
    case "$1" in
        init)
            init_config
            ;;
        list)
            list_configs
            ;;
        save)
            save_config "$2" "$3"
            ;;
        switch)
            # 传递所有参数以支持 --model 等选项
            shift
            switch_config "$@"
            ;;
        show)
            show_current "$2"
            ;;
        delete)
            delete_config "$2" "$3"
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

