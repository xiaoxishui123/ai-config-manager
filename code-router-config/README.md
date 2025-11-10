# 📚 Code Router 配置文件夹

本文件夹包含配置 Claude Code 使用 Code Router 平台的所有必要文件。

**Code Router 平台**: https://api.codemirror.codes

---

## 📁 文件清单

### 📖 核心文档（4个）

| 文件名 | 说明 | 推荐度 |
|--------|------|--------|
| `README.md` | 本文件 - 文件夹总览 | ⭐⭐⭐ |
| `快速使用指南.md` | **2分钟快速说明** | ⭐⭐⭐⭐⭐ |
| `Code-Router快速开始.md` | 3步配置指南 | ⭐⭐⭐⭐⭐ |
| `Code-Router配置指南.md` | 完整配置说明与故障排除 | ⭐⭐⭐⭐ |

### 🛠️ 工具（2个）

| 文件名 | 说明 |
|--------|------|
| `setup-code-router.sh` | **一键自动配置脚本** ⭐⭐⭐⭐⭐ |
| `settings.json.template` | 手动配置参考模板 |

### 📚 参考资料（2个）

| 文件名 | 说明 |
|--------|------|
| `Code Router.html` | Code Router 平台安装页面 |
| `Code Router.pdf` | Code Router 平台文档 |

**总计**: 8个文件（已删除 Skill_Seekers 目录，节省 2.3M）

---

## 🚀 快速开始

### 方式一：自动配置（推荐）

```bash
# 1. 从 Code Router 平台获取 API 密钥
# 访问: https://api.codemirror.codes

# 2. 运行配置脚本
bash /home/code-router-config/setup-code-router.sh "你的API密钥"

# 3. 开始使用
claude
```

### 方式二：手动配置

```bash
# 1. 查看快速开始指南
cat /home/code-router-config/Code-Router快速开始.md

# 2. 参考配置模板
cat /home/code-router-config/settings.json.template

# 3. 编辑配置文件
nano ~/.claude/settings.json
```

---

## 📖 推荐阅读顺序

### 首次配置
1. **README.md** ← 你在这里
2. **Code-Router快速开始.md** - 3步配置
3. **运行脚本** - 自动配置

### 遇到问题
1. **Code-Router配置指南.md** - 详细说明
2. **配置完成-最终版.md** - 使用指南

---

## ⚡ 常用命令

### 配置相关
```bash
# 进入配置文件夹
cd /home/code-router-config

# 查看配置
cat ~/.claude/settings.json

# 编辑配置
nano ~/.claude/settings.json

# 验证安装
claude -v
```

### 使用 Claude Code
```bash
# 启动
claude

# 帮助
claude --help

# 继续上次对话
claude --continue
```

---

## 📊 配置要求

### ✅ 环境
- Claude Code v2.0.27 (已安装)
- Node.js >= 18 (已安装: v20.19.4)
- npm >= 8 (已安装: 10.8.2)

### 🔑 需要准备
- Code Router API 密钥
- API 端点: `https://api.codemirror.codes/`

---

## 📝 重要路径

| 项目 | 路径 |
|------|------|
| **配置文件夹** | `/home/code-router-config/` |
| **Claude配置文件** | `~/.claude/settings.json` |
| **配置脚本** | `/home/code-router-config/setup-code-router.sh` |

---

## 💡 快速提示

- 💻 **管理平台**: https://api.codemirror.codes
- 📁 **配置位置**: `~/.claude/settings.json`
- 🚀 **启动命令**: `claude`
- ❓ **获取帮助**: `claude --help`

---

## 📞 获取帮助

### 查看文档
```bash
cd /home/code-router-config
cat Code-Router快速开始.md       # 快速配置
cat Code-Router配置指南.md        # 详细说明
cat 配置完成-最终版.md             # 使用指南
```

### 常见问题
- **API 密钥错误** → 检查 `~/.claude/settings.json`
- **命令未找到** → 重新安装 Claude Code
- **网络问题** → 检查 Code Router 平台状态

---

**创建时间**: 2025年10月25日  
**最后更新**: 2025年10月25日  
**版本**: v2.0 (精简版)
