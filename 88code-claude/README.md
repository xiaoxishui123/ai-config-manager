# 88Code Claude Code 配置目录

## 📁 目录说明

这是 88Code Claude Code 的专用配置目录，与 `/home/.claude-code-router/` 完全独立。

## 📋 文件说明

| 文件 | 说明 |
|------|------|
| `env.sh` | 环境变量配置文件 |
| `start.sh` | 一键启动脚本 |
| `README.md` | 本说明文档 |

## 🚀 快速开始

### 方法一：使用启动脚本（推荐）

```bash
# 进入目录并启动
cd /home/88code-claude
bash start.sh
```

### 方法二：使用别名（更快捷）

在 `~/.bashrc` 中添加别名：
```bash
alias 88code='cd /home/88code-claude && bash start.sh'
```

然后在任意目录直接输入：
```bash
88code
```

### 方法三：手动启动

```bash
# 加载环境变量
source /home/88code-claude/env.sh

# 启动 Claude Code
claude
```

## 🔧 配置信息

### API 配置
- **API Base URL**: `https://www.88code.org/api`
- **API Token**: 已配置在 `env.sh` 中
- **服务提供商**: 88code.org

### Claude Code 版本
- **当前版本**: 2.0.27
- **安装方式**: npm 全局安装

## 📖 使用说明

### 启动后的操作

1. **查看帮助**
   ```
   > /help
   ```

2. **查看状态**
   ```
   > /status
   ```

3. **开始对话**
   ```
   > 你好，请帮我分析一下这段代码
   ```

4. **上传文件分析**
   ```
   > /file /path/to/your/file.py
   > 请分析这个文件的功能
   ```

### 常用命令

| 命令 | 说明 |
|------|------|
| `/help` | 显示帮助信息 |
| `/status` | 显示当前状态 |
| `/clear` | 清除对话历史 |
| `/file <path>` | 加载文件 |
| `/exit` | 退出 Claude Code |
| `Ctrl+C` | 中断当前操作 |

## 🔍 与 Claude Code Router 的区别

| 特性 | 88Code Claude Code | Claude Code Router |
|------|-------------------|-------------------|
| **配置目录** | `/home/88code-claude/` | `/home/.claude-code-router/` |
| **启动命令** | `bash start.sh` | `ccr code` |
| **API 服务** | 88code.org | OpenRouter |
| **支持模型** | Claude 系列 | Claude + Gemini + Kimi |
| **适用场景** | 官方 Claude 体验 | 多模型切换 |

## ✅ 配置检查

### 检查环境变量
```bash
cd /home/88code-claude
source env.sh
echo $ANTHROPIC_BASE_URL
echo $ANTHROPIC_AUTH_TOKEN
```

### 检查 Claude Code 安装
```bash
claude --version
```

### 测试启动
```bash
bash start.sh
```

## 🐛 故障排除

### 问题1: "claude: command not found"
**解决方案**:
```bash
sudo npm install -g @anthropic-ai/claude-code
```

### 问题2: "环境变量未设置"
**解决方案**:
```bash
source /home/88code-claude/env.sh
```

### 问题3: "Permission denied"
**解决方案**:
```bash
chmod +x /home/88code-claude/*.sh
```

### 问题4: "API Error"
**检查步骤**:
1. 验证 API 密钥是否正确
2. 检查网络连接
3. 访问 https://www.88code.org 确认服务状态

## 📞 获取帮助

- **88Code 官方文档**: https://docs.88code.org/
- **Claude Code 文档**: https://docs.anthropic.com/
- **GitHub Issues**: 提交问题反馈

## 📝 更新日志

### v1.0 (2025-10-25)
- ✅ 创建独立配置目录
- ✅ 配置环境变量
- ✅ 创建启动脚本
- ✅ 添加完整文档

---

**🎉 现在您可以开始使用 88Code Claude Code 了！**

使用命令：
```bash
cd /home/88code-claude && bash start.sh
```


