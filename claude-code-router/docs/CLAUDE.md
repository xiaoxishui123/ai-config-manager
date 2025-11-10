# CLAUDE 使用说明（补充文档）

本补充文档用于说明 Claude 相关使用要点与模型选择建议，便于快速定位与操作。此前文档已整合进五个主文档，本页提供面向用户的集中入口与说明。

## 适用人群
- 希望快速了解 Claude 家族模型差异与选择的用户
- 需要排查与 Claude 相关接口问题的用户

## 模型选择建议
- `anthropic/claude-sonnet-4`：综合平衡，默认推荐，覆盖大多数编程与分析场景。
- `anthropic/claude-opus-4.1`：高复杂度与高推理质量场景（成本较高）。
- `anthropic/claude-haiku`：轻量快速场景（成本更低，质量适中）。

## 在 Claude Code Router 中的使用方式
1. 服务保持运行：`bash /home/.claude-code-router/start-fixed.sh status`
2. 程序侧直接调用本地路由服务，无需手动选择模型；路由会根据任务类型自动选择最合适模型。
3. 如需指定默认模型，可在 `config.json` 的 `Router.default` 中调整，例如：

```json
{
  "Router": {
    "default": "openrouter,anthropic/claude-sonnet-4"
  }
}
```

修改后执行：`bash /home/.claude-code-router/start-fixed.sh restart` 使配置生效。

## 常见问题速览
- 响应异常或变慢：执行 `restart` 并等待 5 秒后重试。
- 配置修改未生效：确认 `config.json` 语法正确并已重启服务。
- API 连接问题：使用 `curl http://127.0.0.1:3456` 检查服务是否正常响应。

## 延伸阅读
- `docs/03-使用与操作手册.md`：更详细的使用流程与操作案例。
- `docs/04-故障排查与问题解决.md`：排障清单与工具集。

> 更新时间：2025-11-09；状态：与当前路由配置一致。