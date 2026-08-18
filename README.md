# 惠学习 (Huixuexi) · 多模态 Agent-RAG 个性化学习平台

> 基于 **FastAPI + Ollama + 多智能体协同** 的个性化学习资源生成与智能辅导系统，
> 面向计算机专业学生，提供学习画像构建、多类型资源生成、学习路径规划与 RAG 智能答疑。

<p align="center">
  <img src="https://img.shields.io/badge/Python-3.10%20%7C%203.11%20%7C%203.12-3776AB?logo=python&logoColor=white"/>
  <img src="https://img.shields.io/badge/FastAPI-0.100%2B-009688?logo=fastapi&logoColor=white"/>
  <img src="https://img.shields.io/badge/Ollama-Local%20LLM-000000?logo=ollama&logoColor=white"/>
  <img src="https://img.shields.io/badge/Vue%203-Vite-42b883?logo=vuedotjs&logoColor=white"/>
  <img src="https://img.shields.io/badge/License-MIT-green.svg"/>
</p>

---

## 🌟 项目亮点（面试速览）

- **多智能体协同编排**：`OrchestratorAgent` 调度 8 个专职 Agent（Planner / Document / Mindmap / Quiz / Code / Video / Review / Profile / Tutor），按"规划 → 生成 → 审核"流水线协同产出学习资源。
- **Agent-RAG 双引擎**：通用问答走多智能体规划；学科答疑走 RAG 检索增强（FAISS 向量库 + `text2vec-base-chinese` 中文嵌入），保证答案**可追溯、可引用**。
- **本地隐私推理（Ollama）**：支持通义千问 / DeepSeek / 豆包 / 星火等云端模型，也支持 Ollama 本地模型（`qwen3:4b`），断网环境亦可运行。
- **对话式学习画像**：通过自然语言对话构建 6 维度学生画像，驱动资源生成与路径规划。
- **学习路径 DAG 可视化**：基于 Vue Flow 渲染学习路径有向无环图，支持节点状态流转与掌握度自评。
- **工程完备性**：异步 FastAPI + 中间件鉴权（JWT）+ 限流（SlowAPI）+ Redis 缓存（自动降级）+ 多模型统一调度层 + 单元/集成测试。

---

## 🧱 技术栈

| 层级 | 技术 | 说明 |
|------|------|------|
| Web 框架 | **FastAPI** / Uvicorn | 异步 API、自动 OpenAPI 文档 |
| 智能体 | **LangChain** + 自研 Orchestrator | Planner / Reviewer 等协作模式 |
| 检索 | **FAISS** / Chroma（兼容接口） | 向量相似度检索、中文嵌入 |
| 嵌入 | **sentence-transformers** (`text2vec-base-chinese`) | 中文文本向量化 |
| 推理 | **Ollama** + 云端大模型 API | 本地 / 云端双通道 |
| 数据 | **MySQL** (PyMySQL + 连接池) / **Redis** | 关系存储 + 缓存（可降级） |
| 前端 | **Vue 3** + Vite + Element Plus + Pinia | 组合式 API；ECharts / Markmap / Vue Flow |
| 安全 | **PyJWT** / Passlib(bcrypt) / SlowAPI | 认证、哈希、限流 |
| 语音 | 科大讯飞 TTS（可选，缺省降级浏览器语音） | 多模态输出 |

> 💡 关于 WebUI：当前前端基于 **Vue 3 + Vite** 实现（`webui/`）。
> 若你更希望以 **Streamlit** 作为轻量演示界面，可在 `webui/` 中替换，API 层无需改动。

---

## 🏗️ 系统架构

```mermaid
flowchart TD
    User((学生)) -->|对话 / 上传| WebUI[webui · Vue3]
    WebUI -->|HTTP /api/v1| API[app · FastAPI]
    API --> Auth[Auth 中间件 JWT+限流]
    API --> Agent[agent · 多智能体编排]
    API --> Rag[rag · RAG 检索增强]
    Agent --> OM[OrchestratorAgent]
    OM --> P[Planner] --> D[Document] & M[Mindmap] & Q[Quiz] & C[Code] & V[Video]
    OM --> RV[ReviewAgent]
    Rag --> ES[engine.py] --> FS[faiss_store] --> KB[(knowledge_base)]
    Agent --> MM[core.model · 模型调度]
    MM --> Ollama[Ollama 本地] & Cloud[云端大模型]
    API --> DB[(MySQL)] & Cache[(Redis)]
```

---

## 📂 目录结构

```
huixuexi/
├── app/                  # FastAPI 应用（原 backend/ 的应用层）
│   ├── main.py           # 入口：路由注册、Auth/限流中间件、启动自检
│   ├── api/              # API 路由层（auth/chat/knowledge/agents/tutor/...）
│   ├── config/           # 配置管理（读取 .env）
│   ├── core/             # 核心能力：模型调度 / 安全 / 限流 / 任务管理 / TTS
│   └── db/               # 数据访问：MySQL / Redis
├── agent/                # 多智能体（Orchestrator + 8 个专职 Agent）
├── rag/                  # RAG 子系统（检索 / 向量库 / 语料）
│   ├── engine.py         # 检索编排
│   ├── faiss_store.py     # FAISS 向量存储
│   ├── chroma_store.py    # Chroma 兼容接口
│   └── knowledge_base/    # 35 门课程原始语料（raw_text/）
├── webui/                # 前端（Vue 3 + Vite）
├── docs/                 # 文档（架构 / 发布清单）
├── scripts/              # 工具脚本（知识库构建 / DB 迁移）
├── tests/                # 单元 / 集成测试
├── models/               # 嵌入模型（需自行下载，已 gitignore）
├── requirements.txt
├── .env.example          # 环境变量模板
├── .gitignore
└── README.md
```

---

## 🚀 快速开始

### 环境要求

- Python **3.10 – 3.12**
- Node.js **18+**
- MySQL **8.0+**（Redis 可选，未启动自动降级为本地缓存）
- Ollama（可选，用于本地模型推理）

### 1. 克隆与安装

```bash
git clone https://github.com/<your-username>/huixuexi.git
cd huixuexi

# 后端
python -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt

# 前端
cd webui && npm install && cd ..
```

> Windows 一键安装：`install_deps.bat`；一键启动：`start.bat`

### 2. 配置环境变量

```bash
cp .env.example .env             # Windows: copy .env.example .env
# 编辑 .env，填入 MYSQL_PASSWORD 与至少一个大模型 API Key
```

### 3. 初始化数据库与向量库

```bash
python scripts/db/migrate_db.py   # 建表 / 迁移字段
python -m uvicorn app.main:app --reload --port 8000
```

### 4. 启动

```bash
# 终端 1：后端
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

# 终端 2：前端
cd webui && npm run dev
```

- 前端：http://localhost:3000
- API 文档：http://localhost:8000/docs

> 仅使用本地模型：安装并启动 Ollama（`ollama run qwen3:4b`），无需任何云端 API Key 即可体验 RAG 答疑。

---

## 🎯 核心功能

| 模块 | 能力 |
|------|------|
| 学习画像 | 对话式构建 6 维度画像，驱动个性化生成 |
| 资源中心 | 文档 / 思维导图 / 练习题 / 代码 / 教学动画 多类型生成 |
| 学习路径 | DAG 可视化、节点流转、掌握度自评 |
| 智能辅导 | RAG 增强问答、文件上传、多轮会话 |
| 学习报告 | 六维度评估、历史趋势 |
| 系统设置 | 多模型配置、API Key 管理 |

---

## 💡 项目收获（面试向）

- **复杂系统设计**：将"资源生成"拆解为可编排的多智能体流水线，分离 `规划 / 生成 / 审核` 职责，降低单点复杂度。
- **RAG 工程化**：掌握中文语料切块（chunk_size/overlap）、向量化、混合检索与引用溯源，理解 FAISS 与 Chroma 的取舍。
- **异步与高并发**：基于 FastAPI 异步生态构建 API，使用连接池与缓存降低数据库压力，限流保护接口。
- **模型抽象层**：统一封装云端 API 与 Ollama 本地模型，实现无缝切换与降级。
- **安全与可观测**：JWT 鉴权中间件 + 明文口令零入库 + 限流 + 结构化日志与健康检查。
- **前端工程**：Vue 3 组合式 API、状态管理、ECharts/Markmap/Vue Flow 可视化集成。

---

## 🔒 安全与脱敏说明

- 仓库**已脱敏**：`.env`、密钥、`chroma_db`、模型文件、运行时数据均被 `.gitignore` 忽略。
- 所有口令通过 `.env` 注入，**代码中不存在明文密码**；迁移脚本统一从配置读取。
- 发布前请按 [docs/PUBLISH_CHECKLIST.md](docs/PUBLISH_CHECKLIST.md) 自检。

---

## 📄 License

[MIT](LICENSE) © Huixuexi Contributors
