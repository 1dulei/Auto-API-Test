# Auto-API-Test Skill - 快速开始指南

## 🚀 一键触发

### 方式 1: 自然语言（推荐）

直接对 OpenClaw 说：

```
测试 L3 接口
```

或

```
帮我测试一下进阶学习模块的所有接口
```

或

```
跑一下接口测试，文档在 http://api.example.com/doc.html
```

### 方式 2: 命令行

```bash
openclaw run "测试接口 --openapi ./api-docs.json --tech-doc ./spec.md"
```

### 方式 3: 直接运行脚本

```powershell
.\Auto-API-Test\scripts\simple-runner.ps1 `
  -OpenAPI ".\api-docs.json" `
  -TechDoc ".\L3-tech-doc.md" `
  -FocusModule "advanced" `
  -ReportName "MY_TEST.md"
```

---

## 📖 完整使用流程

### 步骤 1: 准备文档

确保你有以下文档：

1. **OpenAPI 文档** (必需)
   - URL: `http://api.example.com/v3/api-docs`
   - 或本地文件: `./api-docs.json`

2. **技术文档** (必需)
   - 包含业务规则、状态机、依赖关系
   - Markdown 格式: `./tech-spec.md`

### 步骤 2: 准备凭证（可选）

如果需要登录，准备凭证：

```json
{
  "userId": "your_username",
  "password": "your_password",
  "sn": "device_serial"
}
```

### 步骤 3: 执行测试

```bash
测试接口 \
  --openapi http://api.example.com/v3/api-docs \
  --tech-doc ./tech-spec.md \
  --credentials '{"userId":"test","password":"123456"}'
```

### 步骤 4: 查看报告

测试完成后，打开生成的报告：

```bash
# Windows
notepad LATEST_AUTO_API_REPORT.md

# macOS/Linux
open LATEST_AUTO_API_REPORT.md

# VS Code
code LATEST_AUTO_API_REPORT.md
```

---

## 🎯 常见场景

### 场景 1: 测试新开发的模块

```bash
测试儿歌接口 --openapi ./api-docs.json --tech-doc ./nursery-spec.md
```

### 场景 2: 回归测试

```bash
全自动接口测试 --openapi http://api.example.com/v3/api-docs --tech-doc ./spec.md
```

### 场景 3: CI/CD 集成

```yaml
# .github/workflows/api-test.yml
- name: Run API Tests
  run: |
    openclaw run "测试接口 \
      --openapi ${{ secrets.API_DOCS_URL }} \
      --tech-doc ./docs/spec.md \
      --credentials '${{ secrets.API_CREDENTIALS }}'"
```

### 场景 4: 指定模块测试

```bash
测试 L3 接口 --openapi ./api-docs.json --tech-doc ./L3-spec.md --focus-module advanced
```

---

## 📁 输出文件

测试完成后，会生成以下文件：

| 文件名 | 说明 | 用途 |
|--------|------|------|
| `LATEST_AUTO_API_REPORT.md` | 完整测试报告 | 查看测试结果、问题分析 |
| `AUTO_API_PARAMS.json` | 提取的参数 | 复现测试、调试 |
| `AUTO_API_RESULTS.json` | 原始测试数据 | 程序化分析 |

---

## 🔧 高级用法

### 自定义报告名称

```bash
测试接口 \
  --openapi ./api-docs.json \
  --tech-doc ./spec.md \
  --report-name MY_CUSTOM_REPORT.md
```

### 指定最大重试次数

```bash
测试接口 \
  --openapi ./api-docs.json \
  --tech-doc ./spec.md \
  --max-iterations 10
```

### 指定 API 基础地址

```bash
测试接口 \
  --openapi ./api-docs.json \
  --tech-doc ./spec.md \
  --base-url http://api.example.com
```

---

## ❓ 常见问题

### Q1: 如何测试需要登录的接口？

A: 提供凭证参数：

```bash
测试接口 \
  --openapi ./api-docs.json \
  --tech-doc ./spec.md \
  --credentials '{"userId":"test","password":"123456"}'
```

### Q2: 如何只测试特定模块？

A: 使用 `--focus-module` 参数：

```bash
测试接口 --openapi ./api-docs.json --tech-doc ./spec.md --focus-module advanced
```

### Q3: 测试失败了怎么办？

A: 查看生成的报告，里面有详细的：
- 失败原因
- 根因分析
- 修复建议

### Q4: 如何在 CI/CD 中使用？

A: 参考上面的 CI/CD 集成示例，或查看 `examples/ci-cd.yml`

---

## 📚 更多资源

- **完整文档**: `Auto-API-Test/SKILL.md`
- **使用示例**: `Auto-API-Test/examples/USAGE.md`
- **脚本源码**: `Auto-API-Test/scripts/`

---

## 🎉 快速验证

立即尝试：

```bash
# 测试 L3 进阶学习模块
测试 L3 接口

# 或使用脚本
.\Auto-API-Test\scripts\simple-runner.ps1 -FocusModule "advanced"
```

查看报告：

```bash
notepad DEMO_SKILL_TEST.md
```

---

**就是这么简单！** 🚀

以后测试任何接口模块，只需：

1. 准备 OpenAPI 文档和技术文档
2. 说一句 "测试 [模块名] 接口"
3. 等待自动完成
4. 查看报告

**完全自动化，无需人工干预！**
