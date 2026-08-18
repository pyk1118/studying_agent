# 架构设计文档（Huixuexi · 惠学习）

本文档说明多智能体编排与 RAG 检索两条核心链路的设计与数据流。

---

## 1. 分层结构

```
请求入口
  └─ app/main.py            FastAPI 应用 + Auth/限流中间件 + 启动自检
       ├─ app/api/          路由层（按业务域拆分：auth/chat/knowledge/agents/tutor/...）
       ├─ agent/            多智能体（Orchestrator + 专职 Agent）
       ├─ rag/              RAG 子系统（检索 / 向量库 / 语料）
       ├─ app/core/         模型调度 / 安全 / 限流 / 任务管理 / TTS
       └─ app/db/           MySQL / Redis 数据访问
```

设计原则：**路由层只做协议与鉴权，业务逻辑下沉到 agent / rag / core**，
数据访问统一收敛到 `db/`，配置集中由 `config/settings.py` 从 `.env` 读取。

---

## 2. 多智能体链路（Agent）

`OrchestratorAgent` 是调度中心，采用"规划 → 生成 → 审核"流水线：

```mermaid
sequenceDiagram
    participant U as 用户
    participant O as OrchestratorAgent
    participant P as PlannerAgent
    participant G as 生成 Agents
    participant R as ReviewAgent
    participant M as core.model

    U->>O: 主题 / 画像
    O->>P: 制定资源生成计划
    P-->>O: 计划(资源类型列表)
    loop 每种资源
        O->>G: 生成(文档/思维导图/题/代码/动画)
        G->>M: 调用大模型
        M-->>G: 内容
    end
    O->>R: 审核质量与准确性
    R-->>O: 通过 / 退回重生成
    O-->>U: 多类型学习资源
```

| Agent | 职责 |
|-------|------|
| OrchestratorAgent | 编排调度、并行/串行组织生成任务 |
| PlannerAgent | 依据画像与主题制定生成计划 |
| DocumentAgent | 结构化学习文档 |
| MindmapAgent | 知识点思维导图（Markmap） |
| QuizAgent | 选择/填空/简答/编程题 |
| CodeAgent | 代码示例与编程练习 |
| VideoAgent | 交互式 HTML5 教学动画 |
| ReviewAgent | 审核生成内容质量与准确性 |
| ProfileAgent | 对话式构建 6 维度学生画像 |
| TutorAgent | 基于 RAG 的智能辅导答疑 |

---

## 3. RAG 链路（rag/）

```mermaid
flowchart LR
    A[原始语料 raw_text/*.md] --> B[切块 Chunking]
    B --> C[嵌入 text2vec-base-chinese]
    C --> D[(FAISS 向量库)]
    Q[用户问题] --> E[向量化]
    E --> F[top_k 相似检索]
    D --> F
    F --> G[拼接上下文 + Prompt]
    G --> H[大模型生成 + 引用溯源]
```

关键实现点：

- **切块**：`RAG_CONFIG` 控制 `chunk_size=500` / `chunk_overlap=50` / `top_k=5`。
- **向量库**：`rag/faiss_store.py` 为主实现（Windows 稳定），`rag/chroma_store.py`
  提供兼容接口；二者均从 `app/config/settings.py` 读取持久化路径。
- **检索**：`rag/engine.py` 的 `rag_manager` 统一对外暴露 `search_knowledge`。
- **可追溯**：检索结果携带来源文件与原文片段，便于在答案中引用。

---

## 4. 模型调度层（app/core/model.py）

统一封装云端 API 与 Ollama 本地模型：

- 云端：通义千问 / DeepSeek / 豆包 / 星火（环境变量切换）。
- 本地：Ollama（`http://localhost:11434`），断网可用。
- 对外提供同步 `get_model_response` 与流式 `get_model_stream`，Agent 与 API 无感知底层来源。

---

## 5. 安全设计

- **鉴权**：`AuthMiddleware` 校验 `Authorization: Bearer <JWT>`，白名单放行登录/文档。
- **限流**：`SlowAPIMiddleware` 防御接口滥用。
- **口令**：全部来自 `.env`，代码中零明文；迁移脚本从配置读取。
- **缓存降级**：Redis 不可用时自动切换本地缓存，保证可用性。

---

## 6. 启动自检（startup_event）

应用启动时依次检测：MySQL 连接 → 字段迁移 → 默认用户 → 评估表迁移 →
Redis 可用性 → FAISS 异步初始化 → 模型状态，并在日志与 `/health` 暴露。
