# AgentGuard

基于 MoonBit 的 AI Agent 工具调用参数校验与安全护栏。

LLM 生成的工具参数常出现字段缺失、类型错误、数值越界、非法枚举甚至路径穿越。
AgentGuard 在工具执行前完成 Schema 校验与安全策略拦截，输出带字段路径（如 `$.path`）
和修复建议的结构化错误，让 Agent 能自我修正，形成「生成-校验-反馈-修正」闭环。

## MVP 范围

- `read_file`：必填/类型/未知字段校验，`max_lines` 范围 1–1000，
  `encoding` 枚举（utf-8 / ascii / gbk），嵌套 `options.recursive` 布尔校验，
  拒绝绝对路径与 `..` 路径穿越。
- `delete_file`：参数合法也只返回 `RequireApproval`，删除类操作必须人工审批。
- 三级决策：`Allow` / `RequireApproval(reason)` / `Deny(reason)`。

## 运行

```bash
moon test          # 10 条 MVP 测试
moon run cmd/main  # 可运行示例：一条放行、一条拦截路径穿越
```

## 路线

通用 JSON Schema 子集引擎、更多工具策略、CLI 退出码与 Mock 沙箱执行器。
