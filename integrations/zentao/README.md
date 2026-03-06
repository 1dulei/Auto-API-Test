# 禅道集成使用指南

## 🎯 功能概述

Auto-API-Test 现已集成禅道 BUG 自动创建功能。当接口测试发现严重问题时，可以自动在禅道上创建 BUG，包含完整的错误信息、复现步骤和测试环境。

## 📋 前置准备

### 1. 获取禅道 Token

**方式 1: 通过禅道 Web 界面**

1. 登录禅道: https://kidtest.xiaohongben888.com:9999
2. 进入 "我的" → "个人设置" → "API"
3. 点击 "生成 Token"
4. 复制生成的 Token

**方式 2: 通过 API 登录**

```powershell
$loginUrl = "https://kidtest.xiaohongben888.com:9999/api.php?m=user&f=login"
$body = @{
    account = "your_username"
    password = "your_password"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri $loginUrl -Method POST -Body $body -ContentType "application/json"
$token = $response.token
```

### 2. 配置禅道信息

复制配置模板并填入你的信息：

```powershell
# 复制模板
Copy-Item ".\Auto-API-Test\integrations\zentao\zentao-config.template.json" `
          ".\Auto-API-Test\integrations\zentao\zentao-config.json"

# 编辑配置文件
notepad ".\Auto-API-Test\integrations\zentao\zentao-config.json"
```

配置文件示例：

```json
{
  "url": "https://kidtest.xiaohongben888.com:9999",
  "token": "YOUR_ACTUAL_TOKEN_HERE",
  "defaultProduct": 1,
  "defaultAssignedTo": "admin",
  "severityMapping": {
    "400": 3,
    "500": 1,
    "timeout": 2
  },
  "autoCreateThreshold": {
    "minFailureRate": 20,
    "criticalEndpoints": [
      "/auth/login",
      "/advanced/initStudy"
    ]
  }
}
```

### 3. 获取产品 ID

如果不确定产品 ID，可以通过 API 查询：

```powershell
$token = "YOUR_TOKEN"
$url = "https://kidtest.xiaohongben888.com:9999/api.php?m=product&f=index"
$headers = @{ "Token" = $token }

$products = Invoke-RestMethod -Uri $url -Method GET -Headers $headers
$products.data | Format-Table id, name
```

## 🚀 使用方式

### 方式 1: 手动创建单个 BUG

```powershell
.\Auto-API-Test\integrations\zentao\create-bug.ps1 `
  -Title "[自动测试] 登录接口异常" `
  -Steps "1. 调用 POST /auth/login`n2. 返回 500 错误" `
  -Severity 1 `
  -ProductId 1 `
  -AssignedTo "admin"
```

### 方式 2: 根据测试结果自动创建 BUG

```powershell
# 先运行测试
.\Auto-API-Test\scripts\simple-runner.ps1 -FocusModule "advanced"

# 然后根据结果创建 BUG
.\Auto-API-Test\integrations\zentao\smart-bug-generator.ps1 `
  -TestResultsJson "AUTO_API_RESULTS.json"
```

### 方式 3: 一键测试 + 自动创建 BUG（推荐）

```powershell
.\Auto-API-Test\scripts\test-with-zentao.ps1 `
  -OpenAPI ".\api-docs.json" `
  -TechDoc ".\L3-tech-doc.md" `
  -FocusModule "advanced" `
  -CreateZentaoBugs
```

### 方式 4: 自然语言触发（通过 OpenClaw）

```
测试 L3 接口并自动创建禅道 BUG
```

## 📊 BUG 创建规则

### 自动创建条件

满足以下任一条件时，会自动创建 BUG：

1. **关键端点失败**
   - 配置在 `criticalEndpoints` 中的端点
   - 例如: `/auth/login`, `/advanced/initStudy`

2. **高严重度错误**
   - 500/502/503 错误 → 严重度 1（致命）
   - 超时错误 → 严重度 2（严重）

3. **失败率超过阈值**
   - 配置在 `minFailureRate` 中
   - 默认: 20%

### 严重度映射

| 错误类型 | HTTP 状态码 | 严重度 | 说明 |
|---------|------------|--------|------|
| 服务器错误 | 500/502/503 | 1 (致命) | 服务不可用 |
| 超时 | timeout | 2 (严重) | 性能问题 |
| 认证错误 | 401/403 | 3 (一般) | 权限问题 |
| 参数错误 | 400/404 | 3 (一般) | 客户端问题 |
| 业务错误 | business_error | 3 (一般) | 业务规则限制 |

### BUG 内容格式

自动创建的 BUG 包含：

1. **标题**: `[自动测试] 接口异常 - /path/to/endpoint`

2. **步骤**:
   - 问题描述
   - 错误信息
   - 严重程度
   - 复现步骤
   - 预期结果 vs 实际结果
   - 测试环境
   - 附加信息

3. **附件**（可选）:
   - 测试参数 JSON
   - 完整测试报告

## 🔧 高级配置

### 自定义严重度映射

编辑 `zentao-config.json`:

```json
{
  "severityMapping": {
    "400": 3,
    "401": 3,
    "403": 2,
    "404": 4,
    "500": 1,
    "502": 1,
    "503": 2,
    "timeout": 2,
    "business_error": 3
  }
}
```

### 自定义关键端点

```json
{
  "autoCreateThreshold": {
    "minFailureRate": 20,
    "criticalEndpoints": [
      "/auth/login",
      "/auth/logout",
      "/advanced/initStudy",
      "/advanced/exitStudy",
      "/payment/create"
    ]
  }
}
```

### 使用环境变量

```powershell
# 设置环境变量
$env:ZENTAO_TOKEN = "your_token_here"

# 无需配置文件即可使用
.\Auto-API-Test\integrations\zentao\create-bug.ps1 `
  -Title "测试 BUG" `
  -Steps "测试步骤"
```

## 📝 使用示例

### 示例 1: 测试 L3 模块并自动创建 BUG

```powershell
.\Auto-API-Test\scripts\test-with-zentao.ps1 `
  -OpenAPI ".\api-docs.json" `
  -TechDoc ".\L3-tech-doc.md" `
  -FocusModule "advanced" `
  -CreateZentaoBugs
```

**输出**:
```
[阶段 1/3] 执行接口测试
  ✓ 测试完成: 84.62% (11/13)

[阶段 2/3] 分析测试结果
  总端点数: 13
  失败数: 2
  失败率: 15.38%

[阶段 3/3] 创建禅道 BUG
  ✓ BUG 创建成功: #123
  ✓ BUG 创建成功: #124

测试完成！
查看报告: AUTO_API_TEST_REPORT.md
查看创建的 BUG: created-bugs.json
```

### 示例 2: 预览模式（不实际创建）

```powershell
.\Auto-API-Test\scripts\test-with-zentao.ps1 `
  -FocusModule "advanced" `
  -CreateZentaoBugs `
  -DryRun
```

### 示例 3: 手动创建特定 BUG

```powershell
.\Auto-API-Test\integrations\zentao\create-bug.ps1 `
  -Title "[紧急] 支付接口返回 500" `
  -Steps @"
## 问题描述
支付接口调用失败

## 复现步骤
1. 调用 POST /payment/create
2. 传入订单ID: 12345
3. 返回 500 错误

## 错误信息
Internal Server Error
"@ `
  -Severity 1 `
  -ProductId 1 `
  -AssignedTo "dev_team"
```

## 🐛 故障排查

### 问题 1: Token 无效

**症状**: "Authentication failed" 或 "Invalid token"

**解决方案**:
1. 检查 Token 是否正确
2. Token 是否过期（重新生成）
3. 用户是否有创建 BUG 的权限

### 问题 2: 产品 ID 不存在

**症状**: "Product not found"

**解决方案**:
1. 查询可用产品: `GET /api.php?m=product&f=index`
2. 更新配置文件中的 `defaultProduct`

### 问题 3: 无法连接禅道

**症状**: "Connection refused" 或 "Timeout"

**解决方案**:
1. 检查禅道地址是否正确
2. 检查网络连接
3. 检查防火墙设置
4. 尝试在浏览器中访问禅道

### 问题 4: 配置文件不存在

**症状**: "配置文件不存在"

**解决方案**:
```powershell
# 复制模板
Copy-Item ".\Auto-API-Test\integrations\zentao\zentao-config.template.json" `
          ".\Auto-API-Test\integrations\zentao\zentao-config.json"

# 编辑配置
notepad ".\Auto-API-Test\integrations\zentao\zentao-config.json"
```

## 📚 API 参考

### create-bug.ps1

创建单个 BUG

**参数**:
- `-Title`: BUG 标题（必需）
- `-Steps`: 重现步骤（必需）
- `-Severity`: 严重度 1-4（默认: 3）
- `-ProductId`: 产品 ID（默认: 1）
- `-AssignedTo`: 指派给（默认: admin）
- `-Type`: BUG 类型（默认: codeerror）
- `-ZentaoUrl`: 禅道地址
- `-Token`: 认证 Token

**返回**: BUG ID

### smart-bug-generator.ps1

根据测试结果智能创建 BUG

**参数**:
- `-TestResultsJson`: 测试结果文件（必需）
- `-ZentaoConfigPath`: 配置文件路径
- `-DryRun`: 预览模式（不实际创建）

**返回**: 创建的 BUG 列表

### test-with-zentao.ps1

执行测试并自动创建 BUG

**参数**:
- `-OpenAPI`: OpenAPI 文档路径
- `-TechDoc`: 技术文档路径
- `-FocusModule`: 测试模块
- `-ReportName`: 报告文件名
- `-CreateZentaoBugs`: 是否创建 BUG
- `-DryRun`: 预览模式

## 🎉 最佳实践

### 1. CI/CD 集成

```yaml
# .github/workflows/api-test.yml
- name: Run API Tests with Zentao
  run: |
    .\Auto-API-Test\scripts\test-with-zentao.ps1 `
      -OpenAPI ${{ secrets.API_DOCS_URL }} `
      -TechDoc ./docs/spec.md `
      -CreateZentaoBugs
  env:
    ZENTAO_TOKEN: ${{ secrets.ZENTAO_TOKEN }}
```

### 2. 定期回归测试

```powershell
# 每日自动测试脚本
$date = Get-Date -Format "yyyy-MM-dd"
.\Auto-API-Test\scripts\test-with-zentao.ps1 `
  -ReportName "DAILY_TEST_$date.md" `
  -CreateZentaoBugs
```

### 3. 关键端点监控

```json
{
  "autoCreateThreshold": {
    "criticalEndpoints": [
      "/auth/login",
      "/payment/create",
      "/order/submit"
    ]
  }
}
```

任何关键端点失败都会立即创建 BUG。

## 📞 支持

如有问题，请查看:
- 完整文档: `Auto-API-Test/SKILL.md`
- 禅道 API 文档: https://www.zentao.net/book/zentaopmshelp/156.html

---

**现在就开始使用禅道集成功能！** 🚀
