# GitHub 发布清单（git 推送命令 + 上传自检）

适用于将本项目开源发布到 GitHub 作为面试作品集。请**按顺序**执行并逐项勾选。

---

## 一、Git 推送命令

```bash
# 1. 初始化仓库（若尚未初始化）
git init
git branch -M main

# 2. 添加并提交（.gitignore 会自动排除密钥/向量库/模型等）
git add .
git status                 # 务必确认没有 .env / 大模型文件 / 向量库被加入

# 3. 首次提交
git commit -m "feat: init Huixuexi - multimodal Agent-RAG learning platform"

# 4. 关联远程仓库并推送
git remote add origin https://github.com/<your-username>/huixuexi.git
git push -u origin main

# 5.（可选）打标签
git tag v1.0.0
git push origin v1.0.0
```

> 若远程已存在且需要强制覆盖（仅限你自己的仓库）：
> `git push -u origin main --force`

---

## 二、上传前自检清单 ✅

### 安全 / 脱敏（最关键）

- [ ] `git ls-files | grep -E '\.env$' ` 结果为空（`.env` 未被跟踪）
- [ ] 仓库内**无明文口令**：`grep -rn "MYSQL_PASSWORD\s*=\s*['\"][^'\"]" .` 仅出现在 `.env.example`
- [ ] 迁移脚本 `scripts/db/*.py` 中口令来自环境变量，无 `081204` 等明文
- [ ] 代码中无真实 API Key / Token（仅 `.env.example` 中的占位符）

### 体积 / 依赖

- [ ] `models/`、`rag/knowledge_base/faiss_data/`、`rag/knowledge_base/chroma_data/`、
      `webui/node_modules/`、`__pycache__/`、`logs/`、`upload/`、`output/` 均被忽略
- [ ] `git ls-files | find ... -size` 检查无超大二进制文件被误提交
- [ ] `rag/knowledge_base/raw_text/` 课程语料已纳入（如需随仓库提供）

### 结构与文档

- [ ] 标准目录齐全：`app/ agent/ rag/ webui/ docs/`
- [ ] `README.md` 含：亮点 / 技术栈 / 启动步骤 / 项目收获 / MIT
- [ ] `.env.example` 覆盖所有运行时所需变量
- [ ] `requirements.txt` 与 `install_deps.bat` / `start.bat` 路径正确（后端 `app.main:app`，前端 `webui/`）

### 可运行性

- [ ] `python -m py_compile $(git ls-files '*.py')` 无语法错误
- [ ] `pytest` 可发现 `tests/`（已配置 `pytest.ini` 的 `pythonpath = .`）
- [ ] `cp .env.example .env` 后按 `INSTALL.md` 可本地启动

---

## 三、发布后检查

- [ ] GitHub 仓库 Settings → 确认无 Secret 扫描告警
- [ ] README 渲染正常（Mermaid 图在 GitHub 原生支持）
- [ ] Releases 添加 `v1.0.0` 与简介
- [ ] 如需保护默认分支：Settings → Branches → 开启规则

---

## 四、常见问题

- **误提交了 `.env`**：立即 `git rm --cached .env`，轮换该口令，并强制推送历史重写
  （或采用 `git filter-repo` 清除历史中的密钥）。
- **`node_modules` 被跟踪**：`git rm -r --cached webui/node_modules`，确认 `.gitignore`。
- **向量库过大**：确保 `rag/knowledge_base/faiss_data/` 已被忽略，必要时
  `git rm -r --cached rag/knowledge_base/faiss_data`。
