# AI Native iOS Assistant

一个用于学习、实验和求职沉淀的 AI Native iOS Assistant 工作区。

当前按每天 5～6 小时、28 天第一轮计划推进。工作区同时保存：

- `App/`：iOS App 薄 UI 层
- `Sources/AssistantCore/`：LLM 请求模型、客户端和后续能力的核心层
- `Tests/`：可重复运行的单元测试
- `docs/daily/`：每天的学习笔记和验收记录
- `docs/tasks/`：当前任务与完成状态
- `docs/architecture/`：架构决策和演进记录
- `docs/interviews/`：面试问题与可复用表达
- `docs/reviews/`：阶段复盘、待补知识和下一步
- `docs/roadmap/`：28 天路线

## 当前进度

**Day 4：非 Streaming 对话（进行中）**

Day 3 已完成请求/响应模型、Chat ViewModel、可控的 MockLLMClient、成功/失败/取消/重试流程和 SwiftUI Chat 页面。Day 4 正在把真实 `URLSessionLLMClient` 接入 Chat 流程，同时保持 Provider 配置隔离，不把 API Key 写入项目。

## 打开与验证

如果本机安装了 XcodeGen，先在项目根目录执行：

```bash
xcodegen generate
open AINativeiOSAssistant.xcodeproj
```

也可以直接用 Xcode 打开生成的 `AINativeiOSAssistant.xcodeproj`，运行 App scheme 或 `AssistantCoreTests`。

如果当前没有可用的 iOS Simulator，可以先在项目根目录运行 `swift test`，它会在 macOS 主机上执行 AssistantCore 的请求编码和响应解码测试。

## DocC 文档预览

`AssistantCore` 已配置 DocC 文档目录。打开项目后，在 scheme 下拉菜单选择 `AssistantCoreDocs`，然后执行 `Product > Build Documentation`，Xcode 会打开文档查看器。

文档入口位于 `Sources/AssistantCore/AssistantCore.docc/AssistantCore.md`。DocC 只会编译 `.docc` 目录中的 Markdown；`docs/` 仍作为学习记录目录保留，不会自动出现在 DocC 文档中。

命令行验证方式：

```bash
xcodebuild docbuild \\
  -project AINativeiOSAssistant.xcodeproj \\
  -scheme AssistantCoreDocs \\
  -destination 'generic/platform=iOS' \\
  CODE_SIGNING_ALLOWED=NO
```

## 每日工作约定

每天开始先打开 `docs/tasks/current.md`，当天结束时同步：

1. `docs/daily/day-NN.md`：概念、原理、易错点和实际观察
2. `docs/tasks/current.md`：任务与验收勾选
3. `docs/architecture/`：有设计取舍就新增 ADR 或更新演进记录
4. `docs/interviews/day-NN.md`：整理可复用的面试表达
5. `docs/reviews/day-NN.md`：记录复盘和待补知识

详细规则见 [`docs/WORKSPACE.md`](docs/WORKSPACE.md)。
