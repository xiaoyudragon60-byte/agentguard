# AgentGuard 项目申报书

## 项目简介
基于 MoonBit 的 AI Agent 工具调用参数校验与安全护栏。LLM 生成的工具参数常出现字段缺失、类型错误、数值越界、非法枚举甚至路径穿越等危险操作，本项目在工具执行前完成强类型 Schema 校验与安全策略拦截，输出带字段路径和修复建议的结构化错误报告，让 Agent 自我修正，形成生成-校验-反馈-修正闭环。

## 项目方向与通用性
AI Agent 基础设施/开源开发者工具，适用于 Function Calling、MCP 等工具调用场景。

## 使用场景
1. Agent 读文件时拦截 ../../etc/passwd 路径穿越
2. 参数越界（如 max_lines=5000）给出可修正提示
3. 未知字段（如 sudo）拒绝执行
4. 删除类操作需人工审批

## 核心功能
Schema 子集校验（必填/类型/枚举/范围/嵌套/未知字段）、安全策略三级决策（允许/需审批/拒绝）、LLM-Friendly 错误诊断、Mock 沙箱执行器、CLI 退出码、完整单元测试。

## 技术方案
MoonBit 强类型与模式匹配实现校验引擎，分 Schema/Validator/Policy/Feedback 四模块，提供核心库与 Native CLI。
