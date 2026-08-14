# ``AssistantCore``

用于构建 AI Native iOS Assistant 的请求模型和 LLM 客户端基础层。

## Overview

`AssistantCore` 把 Provider 无关的请求模型、响应模型和网络传输拆开，方便后续加入重试、取消、Streaming 以及不同 Provider 的适配。

## Topics

### 请求与响应

- ``LLMMessage``
- ``LLMRequest``
- ``LLMResponse``

### 客户端

- ``LLMClient``
- ``URLSessionLLMClient``
- ``LLMEndpoint``
- ``LLMClientError``
