# 安装指南（Huixuexi · 惠学习）

## ⚠️ 重要说明

- **Python 版本**：请使用 **3.10 / 3.11 / 3.12**。更高版本（如 3.13/3.14）可能与
  `pydantic v2` / `chromadb` 等依赖存在兼容性问题。
- 所有敏感配置（数据库口令、API Key）均通过项目根目录的 **`.env`** 注入，
  本文档与代码中**不包含任何明文口令**。

---

## 方案一：使用虚拟环境（推荐）

```bash
# 1. 后端
python -m venv venv
source venv/bin/activate            # Windows: venv\Scripts\activate
pip install --upgrade pip
pip install -r requirements.txt

# 2. 前端
cd webui
npm install
cd ..

# 3. 配置
cp .env.example .env               # Windows: copy .env.example .env
#   编辑 .env 填入 MYSQL_PASSWORD 与至少一个大模型 API Key

# 4. 初始化数据库
python scripts/db/migrate_db.py

# 5. 启动
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
#   另开终端：
cd webui && npm run dev
```

---

## 方案二：使用 Conda

```bash
conda create -n huixuexi python=3.11
conda activate huixuexi
pip install -r requirements.txt

cd webui && npm install && cd ..
cp .env.example .env
python scripts/db/migrate_db.py
python -m uvicorn app.main:app --reload
```

---

## 方案三：Windows 一键脚本

```bat
install_deps.bat     # 安装前后端依赖
start.bat            # 启动后端(8000) + 前端(3000)
```

---

## 大模型配置

### 云端模型（任选其一或多个）

在 `.env` 中填入对应 Key 即可，例如：

```ini
QWEN_API_KEY=sk-xxxx
DEEPSEEK_API_KEY=sk-xxxx
```

### Ollama 本地模型（隐私 / 离线）

```bash
ollama serve
ollama run qwen3:4b
```

无需任何云端 Key 即可体验 RAG 智能答疑。

### 嵌入模型（RAG 必需）

将中文嵌入模型下载到 `models/` 目录（已 gitignore）：

- `shibing624/text2vec-base-chinese`
- `sentence-transformers/all-MiniLM-L6-v2`

下载后开启离线模式：`HF_HUB_OFFLINE=1`、`TRANSFORMERS_OFFLINE=1`。

---

## 访问地址

- 前端页面：http://localhost:3000
- 后端 API：http://localhost:8000
- API 文档：http://localhost:8000/docs

---

## 常见问题

- **MySQL 连接失败**：确认 MySQL 8.0 运行在 `localhost:3306`，且 `.env` 中
  `MYSQL_PASSWORD` 正确；`migrate_db.py` 会自动建库与迁移字段。
- **Redis 未启动**：系统自动降级为本地缓存，不影响核心功能。
- **向量库为空**：在"知识库"页面或调用 API 手动加载 `rag/knowledge_base/raw_text` 语料。
