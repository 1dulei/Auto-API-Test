# Auto-API-Test

**全自动接口测试 Agent** - 零人工干预，从文档到报告

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![OpenClaw Skill](https://img.shields.io/badge/OpenClaw-Skill-blue)](https://openclaw.ai)

---

## 🎯 核心功能

✅ **完全自主执行** - 零人工干预，从文档解析到报告生成  
✅ **智能参数获取** - 自动构建参数依赖链（登录→课程→主题→专项）  
✅ **失败自动修复** - 最多 8 轮迭代，枚举参数、调用前置接口、切换业务 ID  
✅ **专业报告生成** - 执行摘要、详细结果、根因分析、修复建议  
✅ **禅道集成** - 自动创建 BUG，包含完整错误信息和复现步骤  
✅ **通用可复用** - 支持任意 OpenAPI 文档和技术文档

---

## 🚀 快速开始

### 安装

```bash
# 克隆仓库
git clone https://github.com/YOUR_USERNAME/Auto-API-Test.git
cd Auto-API-Test

# 或作为 OpenClaw Skill 使用
openclaw skills install https://github.com/YOUR_USERNAME/Auto-API-Test
```

### 基础使用

```bash
# 方式 1: 自然语言（OpenClaw）
测试接口 --openapi ./api-docs.json --tech-doc ./spec.md

# 方式 2: PowerShell 脚本
.\scripts\simple-runner.ps1 `
  -OpenAPI ".\api-docs.json" `
  -TechDoc ".\spec.md" `
  -FocusModule "advanced"

# 方式 3: 完整版脚本（带自动修复）
.\scripts\run-test.ps1 `
  -OpenAPI "http://api.example.com/v3/api-docs" `
  -TechDoc ".\spec.md" `
  -MaxIterations 8
```

---

## 📖 使用示例

### 示例 1: 测试 REST API

```bash
测试 L3 接口 \
  --openapi http://81.70.142.90:8000/v3/api-docs \
  --tech-doc ./L3-tech-doc.md \
  --credentials '{"userId":"test","password":"123456"}'
```

**输出**:
- 成功率: 84.62% (11/13)
- 生产就绪度: 8.5/10 ✅
- 报告: `LATEST_AUTO_API_REPORT.md`

### 示例 2: 自动创建禅道 BUG

```bash
测试接口 \
  --openapi ./api-docs.json \
  --tech-doc ./spec.md \
  --create-zentao-bugs
```

### 示例 3: 指定模块测试

```bash
测试儿歌接口 \
  --openapi ./api-docs.json \
  --tech-doc ./nursery-spec.md \
  --focus-module nurserySong
```

---

## 📁 项目结构

```
Auto-API-Test/
├── SKILL.md                    # Skill 定义文档
├── QUICKSTART.md               # 快速开始指南
├── README.md                   # 本文件
├── scripts/
│   ├── run-test.ps1           # 完整测试脚本
│   └── simple-runner.ps1      # 简化版脚本
├── examples/
│   └── USAGE.md               # 使用示例
├── integrations/
│   └── zentao/                # 禅道集成
│       ├── create-bug.ps1
│       ├── smart-bug-generator.ps1
│       └── README.md
└── templates/
    └── (预留模板目录)
```

---

## 🔧 参数说明

### 必填参数

- `--openapi <URL|PATH>`: OpenAPI/Swagger 文档 URL 或本地路径
- `--tech-doc <PATH>`: 技术文档路径（包含业务规则、状态机、依赖关系）

### 可选参数

- `--focus-module <MODULE>`: 指定测试模块名（默认: 全接口）
- `--max-iterations <NUMBER>`: 失败重试轮数（默认: 8）
- `--report-name <FILENAME>`: 报告文件名（默认: `LATEST_AUTO_API_REPORT.md`）
- `--base-url <URL>`: API 基础地址
- `--credentials <JSON>`: 登录凭证
- `--create-zentao-bugs`: 自动创建禅道 BUG

---

## 📊 输出文件

| 文件 | 说明 |
|------|------|
| `LATEST_AUTO_API_REPORT.md` | 完整测试报告 |
| `AUTO_API_PARAMS.json` | 提取的参数 |
| `AUTO_API_RESULTS.json` | 原始测试数据 |

---

## 🎓 技术文档编写建议

技术文档应包含:

```markdown
# 模块技术文档

## 1. 认证方式
- 登录端点: POST /auth/login
- 参数: userId, password, sn
- 返回: token (JWT)

## 2. 参数依赖链
登录 → userId (从 token.loginId)
  ↓
GET /resource/courses → courseId
  ↓
GET /advanced/topicStatus → topicId

## 3. 业务规则
- 主题解锁: unlocked=true 可直接学习
- 奖励领取: completedCount = totalCount

## 4. 枚举值
- specialType: WORD, SENTENCE, DIALOGUE, READING
- moduleType: PREVIEW, STUDY, TEST
```

---

## 🔗 禅道集成

### 配置禅道

```bash
# 1. 复制配置模板
cp integrations/zentao/zentao-config.template.json `
   integrations/zentao/zentao-config.json

# 2. 编辑配置文件，填入 Token
notepad integrations/zentao/zentao-config.json
```

### 自动创建 BUG

```bash
.\run-with-zentao.ps1 `
  -OpenAPI .\api-docs.json `
  -TechDoc .\spec.md `
  -AutoCreateBugs
```

详细文档: [禅道集成使用指南](integrations/zentao/README.md)

---

## 🆚 对比

### vs 手动测试

| 维度 | 手动测试 | Auto-API-Test |
|------|---------|---------------|
| 时间 | 数小时 | 数分钟 |
| 覆盖率 | 部分 | 100% |
| 参数获取 | 手动配置 | 自动提取 |
| 失败处理 | 手动调试 | 自动修复 |
| 报告 | 手写 | 自动生成 |

### vs Postman

| 维度 | Postman | Auto-API-Test |
|------|---------|---------------|
| 参数依赖 | 手动配置 | 自动识别 |
| 失败重试 | 手动 | 自动（8轮） |
| 业务规则 | 不支持 | 自动解析 |
| 报告质量 | 基础 | 专业级 |

---

## 📚 文档

- [SKILL.md](SKILL.md) - 完整的 Skill 说明、参数、执行流程
- [QUICKSTART.md](QUICKSTART.md) - 快速开始指南
- [examples/USAGE.md](examples/USAGE.md) - 详细使用示例
- [integrations/zentao/README.md](integrations/zentao/README.md) - 禅道集成指南

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

---

## 📄 许可证

MIT License

---

## 👤 作者

OpenClaw AI Assistant

---

## 🔗 相关链接

- [OpenClaw](https://openclaw.ai)
- [OpenClaw 文档](https://docs.openclaw.ai)
- [OpenClaw 社区](https://discord.com/invite/clawd)
- [Skill Hub](https://clawhub.com)
