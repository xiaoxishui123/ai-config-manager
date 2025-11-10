# AI 配置管理器 - Claude Code 代理切换专家

> 📘 **快速上手**: [用户手册](./用户手册.md)

## 🔄 **最新更新 (2025-11-10)** ⭐⭐⭐⭐⭐

**服务重启完成**: 所有核心服务已成功重启并验证通过！

### 重启内容
- ✅ **Web控制台**: 端口7000，守护进程运行正常
- ✅ **claude-code-router**: 端口3456，API版本1.0.28运行正常
- ✅ **进程清理**: 清理了僵尸进程和冗余Claude进程

### 服务状态
- ✅ Web控制台 (PID: 285013) - http://localhost:7000
- ✅ claude-code-router (PID: 284528) - http://127.0.0.1:3456
- ✅ 所有端口监听正常
- ✅ API接口响应正常

**快速管理**:
```bash
# 重启Web控制台
bash /home/ai-config-manager/启动CC-Switch完整版.sh restart

# 重启claude-code-router
cd /home/ai-config-manager/claude-code-router && bash start.sh restart

# 查看服务日志
tail -f /root/.ai-configs/logs/ccswitch.out
tail -f /home/ai-config-manager/claude-code-router/logs/ccr.log
```

---

## 📖 简介

**AI 配置管理器** 是一个专为 **Claude Code 中转代理切换** 设计的强大工具。

参考桌面版 **CC-Switch** 的优秀设计，增强了以下核心功能：
- ⚡ **快速切换** 不同中转代理（一条命令搞定）
- 🔍 **健康检查** 自动检测代理是否在线可用
- 🚀 **速度测试** 测试响应速度，推荐最快代理
- 🌐 **Web 控制台** 可视化管理，一键切换
- 📊 **实时状态** 显示所有代理的在线状态和速度
- 🎯 **四大代理** 整合主流代理配置（88code、AgentRouter、Code Router、Claude Code Router）⭐NEW

**特别适合**：需要在多个 Claude Code 中转代理之间频繁切换的用户！

---

## 🎉 **Claude Code Router 已修复！** ⭐⭐⭐⭐⭐ NEW!

**最新消息 (2025-11-08 23:01)**: claude-code-router 配置问题已修复！

### 修复内容
- ✅ **API Key 问题**: 已修复 APIKEY 配置不匹配问题
- ✅ **PROXY_URL**: 已清空错误的代理配置
- ✅ **服务状态**: 已重启并验证通过
- ✅ **速度最快**: 8ms 响应时间（其他代理的10-100倍）

### 测试结果
- ✅ API 验证通过
- ✅ 模型正常响应
- ✅ 配置完全匹配
- ✅ 无 88code 错误

**快速开始**:
```bash
ccr-status-fixed   # 查看服务状态
ccr-start-fixed    # 启动服务（如需要）
claude             # 启动 Claude Code
```

**详细文档**: 
- 📋 [快速使用指南](/home/.claude-code-router/快速使用指南.md)
- 🔧 [最新修复报告](/home/ai-config-manager/claude-code-router修复报告.md) ⭐ NEW
- 🔧 [别名冲突修复](/home/.claude-code-router/修复完成报告.md)
- 📊 [修复总结](/home/ai-config-manager/claude-code-router-修复总结.md)

---

## 🎯 **绕过 Cursor 使用指南** ⭐⭐⭐⭐⭐

**发现**: Claude Code 在 Cursor IDE 内运行时,配置可能不生效?

**原因**: 
- OAuth 认证优先级最高(会忽略自定义配置)
- 在 Cursor 集成终端运行时,Cursor 接管通信

**解决**: 
✅ **完全可以绕过 Cursor!** 我们提供了 **6 大解决方案**

### 快速开始

```bash
# 方式1: 查看快速参考卡(最简洁)
cat /home/ai-config-manager/快速参考-绕过Cursor.txt

# 方式2: 运行交互式配置工具(最方便)
bash /home/ai-config-manager/绕过Cursor配置指南.sh

# 方式3: 阅读完整指南(最详细)
cat /home/ai-config-manager/绕过Cursor完全指南.md
```

### 最简单方案: 独立终端 + 88code

```bash
# 1. 打开独立SSH终端(不要用Cursor集成终端!)
# 2. 更新快捷命令
bash /home/ai-config-manager/更新别名.sh
source ~/.bashrc

# 3. 一键启动
88code
```

**详细文档**: 
- 📋 [绕过Cursor完全指南.md](./绕过Cursor完全指南.md) - 6大方案详解
- 🛠️ [绕过Cursor配置指南.sh](./绕过Cursor配置指南.sh) - 交互式工具
- 📝 [快速参考-绕过Cursor.txt](./快速参考-绕过Cursor.txt) - 速查卡片

---

## 🌟 核心功能（参考 CC-Switch 优化）

### 1️⃣ Web 控制台（最强大！）⭐⭐⭐⭐⭐

**可视化管理所有代理！**

```bash
# 后台守护启动（推荐）
bash /home/ai-config-manager/启动CC-Switch完整版.sh start

# 或使用快捷命令（执行过 更新别名.sh 后）
ai-web-start
```

然后在浏览器打开 `http://localhost:7000`

如需管理进程与查看日志：
```bash
ai-web-status   # 查看运行状态
ai-web-restart  # 重启服务
ai-web-logs     # 查看最新日志
ai-web-stop     # 停止服务
```
日志路径：`~/.ai-configs/logs/ccswitch.out`（端口固定为 `7000`）

**功能特性**：
- 📊 显示所有代理及其状态（在线/离线）
- ⚡ 实时速度测试和评级
- 🔄 一键切换代理
- 📈 可视化速度对比图表
- 🎨 现代化美观界面
- 📱 支持移动端访问

![Web控制台截图]

#### 桌面快捷方式（可选）
- 快捷方式源文件：`/home/ai-config-manager/桌面快捷方式-CC-Switch.desktop`
- 复制到桌面并赋权：
```bash
mkdir -p ~/Desktop
cp /home/ai-config-manager/桌面快捷方式-CC-Switch.desktop ~/Desktop/CC-Switch-后台启动.desktop
chmod +x ~/Desktop/CC-Switch-后台启动.desktop
```
双击即以后台方式启动并自动打开 `http://127.0.0.1:7000/`。

### 1.5️⃣ **智能模型切换（新功能！）** ⭐⭐⭐⭐⭐⭐

**一个配置，多个模型，快速切换！**

现在您可以在一个代理配置中定义多个模型变体，并快速切换：

```bash
# 命令行切换
aiconf switch 88code claude --model haiku    # 快速版
aiconf switch 88code claude --model sonnet   # 强力版

# Web界面切换
# 在代理卡片上直接点击模型按钮即可切换
```

**优势**：
- ✅ **减少重复配置** - 同一服务商只需一个配置
- ✅ **一键切换模型** - 无需手动编辑配置文件
- ✅ **清晰的模型管理** - 每个模型都有名称和描述
- ✅ **Web + 命令行** - 双重支持，随心选择

**配置示例**：
```json
{
  "model_variants": {
    "haiku": {
      "name": "Haiku 4.5 (快速版)",
      "model": "claude-haiku-4-5-20251001",
      "description": "快速响应，适合日常开发"
    },
    "sonnet": {
      "name": "Sonnet 4.5 (强力版)",
      "model": "claude-sonnet-4-5-20250929",
      "description": "强大能力，适合复杂任务"
    }
  }
}
```

### 2️⃣ 健康检查工具（最专业！）⭐⭐⭐⭐⭐

**自动检测代理状态和速度！**

```bash
# 检查所有代理
bash /home/ai-config-manager/check-proxy.sh check

# 查看代理状态
bash /home/ai-config-manager/check-proxy.sh status

# 推荐最快的代理
bash /home/ai-config-manager/check-proxy.sh fastest
```

**功能特性**：
- ✅ 自动检测每个代理是否在线
- ⚡ 测试响应速度（多次测试取平均值）
- 🏆 智能推荐最快的代理
- 💾 缓存结果，避免重复测试
- 📊 生成详细的检测报告

### 3️⃣ 命令行工具（最快速！）⭐⭐⭐⭐

**一条命令切换代理！**

```bash
# 查看所有代理
aiconf list

# 切换代理
aiconf switch 88code-claude claude

# 查看当前配置
aiconf show claude
```

---

## 🎯 功能对比（vs CC-Switch）

| 功能 | CC-Switch | AI 配置管理器 | 说明 |
|------|-----------|--------------|------|
| 图形界面 | ✅ 桌面应用 | ✅ Web 控制台 | 浏览器访问，支持远程 |
| 代理切换 | ✅ | ✅ | 一键切换 |
| 健康检查 | ❌ | ✅ | 自动检测在线状态 |
| 速度测试 | ✅ | ✅ | 响应时间测试 |
| 命令行工具 | ❌ | ✅ | 快速命令切换 |
| MCP 管理 | ✅ | 🔄 计划中 | - |
| 配置备份 | ✅ | ✅ | 自动备份 |
| 服务器使用 | ❌ | ✅ | 专为服务器设计 |

**优势**：
- ✅ **代理健康检查** - CC-Switch 没有的功能
- ✅ **速度测试和推荐** - 自动推荐最快代理
- ✅ **Web + 命令行** - 双模式，灵活使用
- ✅ **服务器友好** - 无需图形界面

## 📦 项目结构

```
/home/ai-config-manager/
│
├── 📂 核心脚本
│   ├── config-manager.sh               # 配置管理核心脚本（命令行工具）
│   ├── check-proxy.sh                  # 健康检查和速度测试脚本
│   ├── import-all-proxies.sh           # 代理批量导入脚本
│   └── install.sh                      # 一键安装脚本
│
├── 📂 Web 界面
│   ├── web-cc-switch-完整版.py          # CC-Switch完整版Web控制台 ⭐
│   └── 启动CC-Switch完整版.sh          # Web控制台启动脚本 ⭐
│
├── 📂 代理配置目录（新增）⭐⭐⭐⭐⭐
│   ├── 88code-claude/                  # 88Code Claude 配置
│   ├── agentrouter-config/             # AgentRouter 配置
│   ├── code-router-config/             # Code Router 配置
│   └── claude-code-router/             # Claude Code Router 智能路由
│
└── 📂 文档指南
    ├── README.md                       # 项目主文档（本文件）
    ├── 代理切换完全指南.md              # 完整使用指南 ⭐
    ├── CC-Switch完整版功能清单.md      # 功能对比文档
    ├── 快速开始.md                     # 快速入门指南
    ├── 88code模型切换指南.md           # 88code专项指南
    └── 实战教程-管理Claude代理.md      # 实战教程
```

## 🎯 四大代理配置说明（新增功能）

本项目现已整合四个主流 Claude 代理配置，方便您根据需求快速切换：

### 1️⃣ 88code-claude
**路径**: `/home/ai-config-manager/88code-claude/`

**特点**:
- ✅ 88code.org 官方中转代理
- ✅ 稳定的 Claude 系列模型支持
- ✅ 一键启动脚本

**快速使用**:
```bash
cd /home/ai-config-manager/88code-claude
bash start.sh
```

**详细文档**: `88code-claude/README.md`

### 2️⃣ agentrouter-config
**路径**: `/home/ai-config-manager/agentrouter-config/`

**特点**:
- ✅ AgentRouter 平台支持
- ✅ 灵活的环境变量配置
- ✅ 支持快速启用/禁用

**快速使用**:
```bash
source /home/ai-config-manager/agentrouter-config/setup-env.sh
claude
```

**详细文档**: `agentrouter-config/README.md`

### 3️⃣ code-router-config
**路径**: `/home/ai-config-manager/code-router-config/`

**特点**:
- ✅ Code Router (codemirror.codes) 平台
- ✅ 自动配置脚本
- ✅ 完整的配置文档和模板

**快速使用**:
```bash
bash /home/ai-config-manager/code-router-config/setup-code-router.sh "你的API密钥"
```

**详细文档**: `code-router-config/Code-Router快速开始.md`

### 4️⃣ claude-code-router
**路径**: `/home/ai-config-manager/claude-code-router/`

**特点**:
- ✅ 智能多模型路由（Claude + Gemini + Kimi）
- ✅ OpenRouter 平台支持
- ✅ 支持代码分析和Web界面

**快速使用**:
```bash
cd /home/ai-config-manager/claude-code-router
./start.sh start
```

**详细文档**: `claude-code-router/README.md` 和 `claude-code-router/部署文档.md`

---

### 💡 如何选择合适的代理？

| 使用场景 | 推荐代理 | 原因 |
|---------|---------|------|
| 日常开发 | 88code-claude | 稳定可靠 |
| 需要灵活切换 | agentrouter-config | 环境变量独立 |
| 团队协作 | code-router-config | 配置规范 |
| 多模型需求 | claude-code-router | 智能路由多模型 |

---

## 🚀 5分钟快速开始

### 方式A：一键安装（推荐）

```bash
cd /home/ai-config-manager
bash install.sh
source ~/.bashrc
```

安装完成后，你将获得：
- ✅ `aiconf` 命令（配置管理）
- ✅ `check-proxy.sh` 命令（健康检查）
- ✅ Web 控制台（浏览器访问）

### 方式B：手动安装

```bash
# 1. 添加执行权限
chmod +x /home/ai-config-manager/*.sh
chmod +x /home/ai-config-manager/*.py

# 2. 创建别名
echo 'alias aiconf="/home/ai-config-manager/config-manager.sh"' >> ~/.bashrc
source ~/.bashrc

# 3. 初始化
aiconf init
```

---

## ⚡ 快速使用

### 🌟 推荐：CC-Switch 完整版（功能最全）

```bash
# 启动完整版 Web 控制台
bash /home/ai-config-manager/启动CC-Switch完整版.sh
```

访问：**http://8.148.70.18:7000**

**完整功能**：
- ✅ 查看所有供应商（5个已导入）
- ✅ 一键切换供应商
- ✅ 添加新供应商（8个预设模板）
- ✅ 编辑供应商配置
- ✅ 删除供应商
- ✅ 主题切换（深色/浅色）
- ✅ 完全模仿 CC-Switch 设计

### 命令行快速切换

```bash
# 查看所有代理
aiconf list

# 切换代理
aiconf switch 88code claude
aiconf switch agentrouter-config claude
aiconf switch yunwu-ai claude

# 快速切换模型（新功能！）
aiconf switch 88code claude --model haiku    # 快速模式
aiconf switch 88code claude --model sonnet   # 强力模式

# 重启 Claude Code
claude
```

### 健康检查

```bash
# 检查所有代理状态
check-proxy.sh check

# 推荐最快的
check-proxy.sh fastest
```

## 📝 使用教程

### 场景 1: 首次设置

```bash
# 1. 初始化配置目录
aiconf init

# 2. 配置 Claude Code (使用官方 API)
# 编辑配置文件: ~/.claude/settings.json
vim ~/.claude/settings.json

# 3. 保存当前配置
aiconf save 官方API claude

# 4. 配置 Codex (使用代理商 A)
# 编辑配置文件: ~/.codex/auth.json
vim ~/.codex/auth.json

# 5. 保存配置
aiconf save 代理商A codex
```

### 场景 2: 添加新配置

```bash
# 1. 修改 Claude 配置文件为新的 API
vim ~/.claude/settings.json

# 2. 保存为新配置
aiconf save 代理商B claude

# 3. 查看所有配置
aiconf list
```

### 场景 3: 切换配置

```bash
# 列出所有配置
aiconf list

# 切换到"官方API"配置
aiconf switch 官方API claude

# 切换到"代理商A"配置  
aiconf switch 代理商A codex

# 查看当前配置
aiconf show claude
```

### 场景 4: 管理配置

```bash
# 查看所有配置
aiconf list

# 查看当前 Claude 配置
aiconf show claude

# 查看当前 Codex 配置
aiconf show codex

# 删除不需要的配置
aiconf delete 旧配置 claude
```

## 📂 配置文件结构

```
~/.ai-configs/                    # 配置备份目录
├── claude/                       # Claude Code 配置
│   ├── 官方API.json
│   ├── 代理商A.json
│   └── 代理商B.json
└── codex/                        # Codex 配置
    ├── 官方配置/
    │   ├── auth.json
    │   └── config.toml
    └── 代理商A/
        ├── auth.json
        └── config.toml

~/.claude/                        # Claude Code 工作目录
├── settings.json                 # 当前配置
└── settings.json.backup.*        # 自动备份

~/.codex/                         # Codex 工作目录
├── auth.json                     # 当前配置
├── config.toml
└── auth.json.backup.*            # 自动备份
```

## 🔧 命令详解

### init - 初始化
```bash
aiconf init
```
创建必要的配置目录结构。

### list - 列出配置
```bash
aiconf list
```
显示所有已保存的 Claude 和 Codex 配置。

### save - 保存配置
```bash
aiconf save <配置名称> <claude|codex>
```
**示例:**
```bash
aiconf save 官方API claude
aiconf save 代理商A codex
```

### switch - 切换配置
```bash
aiconf switch <配置名称> <claude|codex>
```
**示例:**
```bash
aiconf switch 官方API claude
aiconf switch 代理商A codex
```
⚠️ **注意**: 切换后需要重启终端或重新加载工具。

### show - 查看配置
```bash
aiconf show <claude|codex>
```
**示例:**
```bash
aiconf show claude
aiconf show codex
```

### delete - 删除配置
```bash
aiconf delete <配置名称> <claude|codex>
```
**示例:**
```bash
aiconf delete 旧配置 claude
```
⚠️ **注意**: 需要输入 `yes` 确认删除。

### help - 帮助
```bash
aiconf help
```

## 💡 典型使用场景

### 场景 A: 开发/生产环境切换

```bash
# 保存开发环境配置
aiconf save 开发环境 claude

# 保存生产环境配置  
aiconf save 生产环境 claude

# 切换到开发环境
aiconf switch 开发环境 claude

# 切换到生产环境
aiconf switch 生产环境 claude
```

### 场景 B: 多供应商切换

```bash
# 官方 API
aiconf save 官方 claude

# 代理商 A (便宜但可能慢)
aiconf save 代理商A claude

# 代理商 B (快但贵)
aiconf save 代理商B claude

# 根据需要切换
aiconf switch 代理商A claude
```

### 场景 C: 测试不同 API

```bash
# 保存当前稳定配置
aiconf save 稳定版 claude

# 修改配置文件测试新 API
vim ~/.claude/settings.json

# 测试新配置...

# 如果不行,切回稳定版
aiconf switch 稳定版 claude
```

## 🔒 安全建议

1. **保护配置文件**: 配置文件包含 API Key,请设置适当权限
   ```bash
   chmod 600 ~/.claude/settings.json
   chmod 600 ~/.codex/auth.json
   ```

2. **定期备份**: 定期导出重要配置
   ```bash
   cp -r ~/.ai-configs ~/backup/ai-configs-$(date +%Y%m%d)
   ```

3. **不要提交到 Git**: 确保配置文件在 `.gitignore` 中
   ```bash
   echo "*.json" >> ~/.gitignore
   echo "*.toml" >> ~/.gitignore
   ```

## 🐛 故障排查

### 问题 1: claude-code-router 服务无法启动或连接失败

**✅ 已完全修复！(2025-11-08)**

**原因**: 
- `ccr` 命令被别名覆盖
- 启动脚本使用了相对路径

**解决方案**:
```bash
# 方法1: 使用修复版脚本（推荐）⭐
ccr-start-fixed      # 启动服务
ccr-status-fixed     # 查看状态
ccr-restart-fixed    # 重启服务
ccr-stop-fixed       # 停止服务

# 方法2: 手动启动
cd /home/.claude-code-router
export CCR_CONFIG_PATH=/home/.claude-code-router/config.json
/usr/bin/ccr start > ccr.log 2>&1 &

# 验证服务
curl http://127.0.0.1:3456/
# 应返回: {"message":"LLMs API","version":"1.0.28"}
```

**详细文档**: 
- `/home/.claude-code-router/快速使用指南.md`
- `/home/.claude-code-router/修复完成报告.md`

### 问题 2: claude-code-router 服务启动失败

**原因**: 配置文件中的 PROXY_URL 或其他设置有误

**解决**:
```bash
# 1. 查看错误日志
tail -50 /home/.claude-code-router/ccr.log

# 2. 检查配置文件
cat /root/.claude-code-router/config.json

# 3. 确保 PROXY_URL 设置为空或有效的 URL
# 如果不需要代理，设置为空字符串：
# "PROXY_URL": ""

# 4. 重启服务
cd /home/.claude-code-router
./start.sh restart
```

### 问题 3: 找不到配置文件

**原因**: Claude/Codex 未正确安装或配置

**解决**:
```bash
# 检查配置目录是否存在
ls -la ~/.claude/
ls -la ~/.codex/

# 手动创建配置文件
mkdir -p ~/.claude
touch ~/.claude/settings.json

# 创建 ai-config-manager 配置目录
mkdir -p /home/.ai-configs/claude
```

### 问题 4: 切换后不生效

**原因**: 配置缓存未刷新或需要重启 Claude Code

**解决**:
```bash
# 1. 重启 Claude Code
# 在 VSCode/Cursor 中重新加载窗口

# 2. 或重新加载环境
source ~/.bashrc

# 3. 验证当前配置
aiconf show claude
cat ~/.claude/settings.json
```

### 问题 5: Web 控制台无法访问

**原因**: Python 服务未启动或端口被占用

**解决**:
```bash
# 1. 检查服务是否运行
ps aux | grep "web-cc-switch"

# 2. 检查端口是否被占用
netstat -tuln | grep 7000

# 3. 重新启动 Web 控制台
bash /home/ai-config-manager/启动CC-Switch完整版.sh

# 4. 访问 Web 界面
# http://localhost:7000 或 http://<服务器IP>:7000
```

### 问题 6: OpenRouter 模型报错 "Insufficient credits"

**原因**: OpenRouter 账户余额不足

**解决**:
```bash
# 方案 1: 充值 OpenRouter 账户
# 访问: https://openrouter.ai/settings/credits

# 方案 2: 切换到其他可用的路由（推荐）
# 编辑 claude-code-router 配置，使用 siliconflow 路由
vim /root/.claude-code-router/config.json

# 修改 Router 部分：
# "Router": {
#   "default": "siliconflow,moonshotai/Kimi-K2-Instruct",
#   ...
# }

# 重启服务
cd /home/.claude-code-router
./start.sh restart
```

### 问题 7: 权限错误

**原因**: 脚本没有执行权限

**解决**:
```bash
chmod +x /home/ai-config-manager/*.sh
```

## 📚 配置文件示例

### Claude Code (settings.json)

```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "sk-ant-xxxxx"
  },
  "apiBaseUrl": "https://api.anthropic.com",
  "model": "claude-3-5-sonnet-20241022"
}
```

### Codex (auth.json)

```json
{
  "OPENAI_API_KEY": "sk-xxxxx"
}
```

### Codex (config.toml)

```toml
[api]
base_url = "https://api.openai.com/v1"
model = "gpt-4"
```

## 📚 完整文档

- 📖 **完整使用指南**: [代理切换完全指南.md](./代理切换完全指南.md) ⭐⭐⭐⭐⭐
- ⚡ **88code快速指南**: [88code模型切换指南.md](./88code模型切换指南.md)
- 🌐 **Web界面指南**: [网页界面使用指南.md](./网页界面使用指南.md)
- 🎓 **实战教程**: [实战教程-管理Claude代理.md](./实战教程-管理Claude代理.md)

---

## 🆚 vs CC-Switch 对比

### 借鉴 CC-Switch 的优点
- ✅ 可视化管理界面
- ✅ 一键切换配置
- ✅ 配置自动备份
- ✅ 速度测试功能

### AI 配置管理器的独特优势
- ✅ **代理健康检查** - 自动检测在线状态（CC-Switch 没有）
- ✅ **智能推荐** - 自动推荐最快的代理
- ✅ **Web + 命令行** - 双模式灵活切换
- ✅ **服务器专用** - 无需图形界面，SSH 也能用
- ✅ **批量管理** - 一次检查所有代理

---

## 🎊 优化完成

### 新增功能（参考 CC-Switch）

1. **代理健康检查** ✅
   - 自动检测代理是否在线
   - 本地代理端口检测
   - API 端点测试

2. **速度测试** ✅
   - 测试响应时间
   - 多次测试取平均值
   - 速度等级评估
   - 智能推荐最快代理

3. **增强 Web 控制台** ✅
   - 显示所有代理卡片
   - 实时状态显示（在线/离线）
   - 速度可视化（进度条）
   - 一键切换和测速

4. **缓存机制** ✅
   - 缓存代理状态
   - 避免重复检测
   - 显示最后检查时间

### 使用建议

```bash
# 1. 每天早上检查一次所有代理
check-proxy.sh check

# 2. 查看推荐使用哪个
check-proxy.sh fastest

# 3. 切换到最快的代理
aiconf switch <推荐代理> claude

# 4. 或使用 Web 控制台可视化管理
启动控制台.sh
```

---

## 🔗 相关链接

- **CC-Switch 桌面版**: https://github.com/farion1231/cc-switch（本项目参考来源）
- **Claude Code**: https://claude.ai/code
- **项目地址**: /home/ai-config-manager

## 📄 许可证

本工具为开源工具,供学习和个人使用。

## 🙋 支持

如有问题或建议,请查看脚本内的帮助信息:

```bash
aiconf help
```

---

**享受便捷的 AI 配置管理! 🎉**

