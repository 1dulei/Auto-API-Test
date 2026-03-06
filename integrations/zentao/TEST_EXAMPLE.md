# 禅道集成测试示例

## 测试 Mock 数据

这是一个模拟的测试结果，用于验证禅道 BUG 创建功能。

### 模拟测试结果

```json
[
  {
    "index": 1,
    "path": "/advanced/initStudy",
    "method": "POST",
    "operationId": "initStudy_3",
    "success": false,
    "error": "Internal Server Error",
    "msg": "服务器内部错误",
    "url": "http://81.70.142.90:8000/advanced/initStudy?topicId=86&specialType=WORD&moduleType=PREVIEW&userId=kids06057664",
    "timestamp": "2026-02-27 10:20:00"
  },
  {
    "index": 2,
    "path": "/advanced/exitStudy",
    "method": "POST",
    "operationId": "exitStudy_4",
    "success": false,
    "error": "Bad Request",
    "msg": "参数 'startTime' 缺失",
    "url": "http://81.70.142.90:8000/advanced/exitStudy",
    "timestamp": "2026-02-27 10:20:05"
  },
  {
    "index": 3,
    "path": "/advanced/picBookCards",
    "method": "GET",
    "operationId": "getPicBookCards",
    "success": false,
    "error": "Bad Request",
    "msg": "参数 'courseId' 缺失",
    "url": "http://81.70.142.90:8000/advanced/picBookCards?topicId=86",
    "timestamp": "2026-02-27 10:20:10"
  }
]
```

## 测试步骤

### 步骤 1: 创建 Mock 测试结果

```powershell
# 保存上面的 JSON 到文件
$mockResults | Out-File "mock-test-results.json" -Encoding UTF8
```

### 步骤 2: 配置禅道（DryRun 模式）

```powershell
# 创建配置文件（不需要真实 Token）
@"
{
  "url": "https://kidtest.xiaohongben888.com:9999",
  "token": "MOCK_TOKEN_FOR_TESTING",
  "defaultProduct": 1,
  "defaultAssignedTo": "admin",
  "autoCreateThreshold": {
    "minFailureRate": 20
  }
}
"@ | Out-File "Auto-API-Test/integrations/zentao/zentao-config.json" -Encoding UTF8
```

### 步骤 3: 运行智能 BUG 生成器（DryRun）

```powershell
.\Auto-API-Test\integrations\zentao\smart-bug-generator.ps1 `
  -TestResultsJson mock-test-results.json `
  -ConfigFile Auto-API-Test/integrations/zentao/zentao-config.json `
  -DryRun
```

### 预期输出

```
╔════════════════════════════════════════════════════════════╗
║   Smart Bug Generator - 智能 BUG 生成器                   ║
╚════════════════════════════════════════════════════════════╝

✓ 加载配置: zentao-config.json
✓ 加载测试结果: 3 个端点

测试统计:
  总端点数: 3
  失败数: 3
  失败率: 100%

⚠ 失败率超过阈值，准备创建 BUG...

处理失败端点: POST /advanced/initStudy
  标题: [自动测试] 接口异常 - /advanced/initStudy
  严重度: 1
  [DRY RUN] 跳过实际创建

处理失败端点: POST /advanced/exitStudy
  标题: [自动测试] 接口异常 - /advanced/exitStudy
  严重度: 3
  [DRY RUN] 跳过实际创建

处理失败端点: GET /advanced/picBookCards
  标题: [自动测试] 接口异常 - /advanced/picBookCards
  严重度: 3
  [DRY RUN] 跳过实际创建

╔════════════════════════════════════════════════════════════╗
║   BUG 创建完成                                             ║
╚════════════════════════════════════════════════════════════╝

创建的 BUG 数量: 3

  [DRY RUN] [自动测试] 接口异常 - /advanced/initStudy
  [DRY RUN] [自动测试] 接口异常 - /advanced/exitStudy
  [DRY RUN] [自动测试] 接口异常 - /advanced/picBookCards

详细信息已保存到: created-bugs.json
```

## 真实测试（需要 Token）

### 步骤 1: 获取禅道 Token

1. 登录禅道: https://kidtest.xiaohongben888.com:9999
2. 进入 "组织" → "用户" → "个人设置"
3. 找到 "API Token" 或 "访问令牌"
4. 复制 Token

### 步骤 2: 更新配置

```powershell
# 编辑配置文件
notepad Auto-API-Test/integrations/zentao/zentao-config.json

# 将 "MOCK_TOKEN_FOR_TESTING" 替换为真实 Token
```

### 步骤 3: 创建测试 BUG

```powershell
# 手动创建一个测试 BUG
.\Auto-API-Test\integrations\zentao\create-bug.ps1 `
  -Title "[测试] 禅道集成测试 BUG" `
  -Steps "这是一个测试 BUG，用于验证禅道集成功能是否正常工作。" `
  -Severity 4 `
  -ProductId 1 `
  -AssignedTo "admin"
```

### 预期输出

```
╔════════════════════════════════════════════════════════════╗
║   Zentao Bug Creator - 禅道 BUG 自动创建工具              ║
╚════════════════════════════════════════════════════════════╝

✓ 使用配置文件中的 Token

BUG 信息:
  标题: [测试] 禅道集成测试 BUG
  严重度: 4 (轻微)
  产品ID: 1
  指派给: admin

正在创建 BUG...
✓ BUG 创建成功!
  BUG ID: 123
  BUG URL: https://kidtest.xiaohongben888.com:9999/bug-view-123.html
```

### 步骤 4: 验证

1. 打开 BUG URL: https://kidtest.xiaohongben888.com:9999/bug-view-123.html
2. 确认 BUG 已成功创建
3. 检查 BUG 标题、步骤、严重度等信息是否正确

## 完整流程测试

```powershell
# 1. 运行真实的接口测试
.\Auto-API-Test\run-with-zentao.ps1 `
  -OpenAPI .\api-docs.json `
  -TechDoc .\L3-tech-doc.md `
  -FocusModule advanced `
  -AutoCreateBugs

# 2. 查看创建的 BUG
cat created-bugs.json

# 3. 在禅道上验证
# 打开禅道 → BUG → 我的待办
# 查看是否有新创建的 BUG
```

## 故障排查

### 问题 1: Token 无效

```
✗ 请求失败: 401 Unauthorized
```

**解决方案**: 检查 Token 是否正确，重新获取

### 问题 2: 产品 ID 不存在

```
✗ 请求失败: 产品不存在
```

**解决方案**: 登录禅道查看产品列表，使用正确的产品 ID

### 问题 3: 网络连接失败

```
✗ 请求失败: Unable to connect
```

**解决方案**: 检查禅道地址是否正确，网络是否通畅

## 清理

```powershell
# 删除测试文件
Remove-Item mock-test-results.json
Remove-Item created-bugs.json
Remove-Item last-created-bug.json
```
