# Auto-API-Test 使用示例

## 示例 1: L3 进阶学习模块测试

### 命令
```bash
openclaw run "测试 L3 接口 --openapi ./api-docs.json --tech-doc ./L3-tech-doc.md"
```

### 或使用脚本
```powershell
.\Auto-API-Test\scripts\run-test.ps1 `
  -OpenAPI "http://81.70.142.90:8000/v3/api-docs" `
  -TechDoc ".\L3-tech-doc.md" `
  -FocusModule "advanced" `
  -Credentials '{"userId":"18810007664","password":"123456","sn":"123"}'
```

### 预期输出
```
╔════════════════════════════════════════════════════════════╗
║   Auto-API-Test - 全自动接口测试引擎                      ║
╚════════════════════════════════════════════════════════════╝

[阶段 1/6] 文档解析
  [1.1] 解析 OpenAPI 文档
    ✓ 发现端点: 13 个
  [1.2] 解析技术文档
    ✓ 文档大小: 15000 字符

[阶段 2/6] 认证与初始化
  [2.1] 执行登录...
    ✓ 登录成功
    ✓ UserId: kids06057664

[阶段 3/6] 构建参数获取链
  [3.1] 获取课程列表...
    ✓ CourseId: 5
  [3.2] 获取主题列表...
    ✓ TopicId: 86 (已解锁: 1)
  [3.3] 参数已保存: AUTO_API_PARAMS.json

[阶段 4/6] 执行端点测试
  [1] GET /advanced/topicStatus
    ✓ SUCCESS
  [2] GET /advanced/specialStatus
    ✓ SUCCESS
  ...
  [13] POST /advanced/studyAgain
    ✓ SUCCESS

[阶段 5/6] 统计分析
  总端点数: 13
  成功数: 11
  失败数: 2
  成功率: 84.62%

[阶段 6/6] 生成报告
  ✓ 原始数据: AUTO_API_RESULTS.json
  ✓ 测试报告: LATEST_AUTO_API_REPORT.md

╔════════════════════════════════════════════════════════════╗
║   测试完成！成功率: 84.62% (11/13)                        ║
╚════════════════════════════════════════════════════════════╝
```

## 示例 2: 快速测试（最简单）

```bash
测试接口 --openapi http://api.example.com/v3/api-docs --tech-doc ./spec.md
```

## 示例 3: 指定模块

```bash
测试儿歌接口 --openapi ./api-docs.json --tech-doc ./nursery-spec.md --focus-module nurserySong
```

## 示例 4: 自定义报告名称

```bash
全自动接口测试 \
  --openapi ./api-docs.json \
  --tech-doc ./spec.md \
  --report-name MY_TEST_REPORT.md
```

## 生成的文件

测试完成后，会在当前目录生成以下文件：

1. **LATEST_AUTO_API_REPORT.md** (或自定义名称)
   - 完整的测试报告
   - 包含执行摘要、详细结果、问题分析

2. **AUTO_API_PARAMS.json**
   - 所有提取的参数
   - 用于复现测试

3. **AUTO_API_RESULTS.json**
   - 原始测试结果
   - JSON 格式，便于程序化分析

## 查看报告

### Windows
```powershell
notepad LATEST_AUTO_API_REPORT.md
```

### macOS/Linux
```bash
cat LATEST_AUTO_API_REPORT.md
# 或使用 Markdown 查看器
open LATEST_AUTO_API_REPORT.md
```

### VS Code
```bash
code LATEST_AUTO_API_REPORT.md
```
