# Auto-API-Test 核心执行脚本
# 完全自主的接口测试引擎

param(
    [Parameter(Mandatory=$true)]
    [string]$OpenAPI,
    
    [Parameter(Mandatory=$true)]
    [string]$TechDoc,
    
    [string]$FocusModule = "",
    [int]$MaxIterations = 8,
    [string]$ReportName = "LATEST_AUTO_API_REPORT.md",
    [string]$BaseUrl = "",
    [string]$Credentials = ""
)

$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   Auto-API-Test - 全自动接口测试引擎                      ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""

# ============================================================================
# 阶段 1: 文档解析
# ============================================================================
Write-Host "[阶段 1/6] 文档解析"
Write-Host ""

# 解析 OpenAPI 文档
Write-Host "  [1.1] 解析 OpenAPI 文档: $OpenAPI"
if ($OpenAPI -like "http*") {
    $apiDoc = Invoke-RestMethod -Uri $OpenAPI
} else {
    $apiDoc = Get-Content $OpenAPI -Raw | ConvertFrom-Json
}

$allPaths = $apiDoc.paths.PSObject.Properties
Write-Host "    ✓ 发现端点: $($allPaths.Count) 个"

# 筛选目标模块
if ($FocusModule) {
    $targetPaths = $allPaths | Where-Object { $_.Name -like "*/$FocusModule/*" }
    Write-Host "    ✓ 筛选模块 '$FocusModule': $($targetPaths.Count) 个端点"
} else {
    $targetPaths = $allPaths
}

# 解析技术文档
Write-Host "  [1.2] 解析技术文档: $TechDoc"
$techDocContent = Get-Content $TechDoc -Raw -Encoding UTF8
Write-Host "    ✓ 文档大小: $($techDocContent.Length) 字符"

Write-Host ""

# ============================================================================
# 阶段 2: 认证
# ============================================================================
Write-Host "[阶段 2/6] 认证与初始化"
Write-Host ""

# 解析凭证
if ($Credentials) {
    $creds = $Credentials | ConvertFrom-Json
} else {
    # 默认凭证（从技术文档中提取或使用默认值）
    $creds = @{
        userId = "18810007664"
        password = "123456"
        sn = "123"
    }
}

Write-Host "  [2.1] 执行登录..."
$loginBody = $creds | ConvertTo-Json
$loginUrl = if ($BaseUrl) { "$BaseUrl/auth/login" } else { "http://81.70.142.90:8000/auth/login" }

try {
    $loginResp = Invoke-RestMethod -Uri $loginUrl -Method POST -ContentType "application/json" -Body $loginBody
    
    if ($loginResp.success) {
        $token = $loginResp.data.token
        $headers = @{ "Authorization" = $token }
        
        # 解析 token 获取 userId
        $tokenParts = ($token -replace "Bearer ", "").Split('.')
        $payload = $tokenParts[1]
        while ($payload.Length % 4 -ne 0) { $payload += "=" }
        $payload = $payload.Replace('-', '+').Replace('_', '/')
        $payloadBytes = [Convert]::FromBase64String($payload)
        $payloadJson = [System.Text.Encoding]::UTF8.GetString($payloadBytes)
        $payloadObj = $payloadJson | ConvertFrom-Json
        $userId = $payloadObj.loginId
        
        Write-Host "    ✓ 登录成功"
        Write-Host "    ✓ UserId: $userId"
    } else {
        Write-Host "    ✗ 登录失败: $($loginResp.msg)" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "    ✗ 登录异常: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# ============================================================================
# 阶段 3: 参数获取链
# ============================================================================
Write-Host "[阶段 3/6] 构建参数获取链"
Write-Host ""

$params = @{
    userId = $userId
    token = $token
}

# 获取课程
Write-Host "  [3.1] 获取课程列表..."
try {
    $coursesUrl = if ($BaseUrl) { "$BaseUrl/resource/courses?courseType=SYNC_L3" } else { "http://81.70.142.90:8000/resource/courses?courseType=SYNC_L3" }
    $courses = Invoke-RestMethod -Uri $coursesUrl -Method GET -Headers $headers
    
    if ($courses.success -and $courses.data.Count -gt 0) {
        $params.courseId = $courses.data[0].id
        Write-Host "    ✓ CourseId: $($params.courseId)"
    }
} catch {
    Write-Host "    ⚠ 跳过（可选）" -ForegroundColor Yellow
}

# 获取主题
if ($params.courseId) {
    Write-Host "  [3.2] 获取主题列表..."
    try {
        $topicsUrl = if ($BaseUrl) { "$BaseUrl/advanced/topicStatus?courseId=$($params.courseId)" } else { "http://81.70.142.90:8000/advanced/topicStatus?courseId=$($params.courseId)" }
        $topics = Invoke-RestMethod -Uri $topicsUrl -Method GET -Headers $headers
        
        if ($topics.success) {
            $unlockedTopics = $topics.data | Where-Object { $_.unlocked -eq $true }
            if ($unlockedTopics.Count -gt 0) {
                $params.topicId = $unlockedTopics[0].topicId
                Write-Host "    ✓ TopicId: $($params.topicId) (已解锁: $($unlockedTopics.Count))"
            }
        }
    } catch {
        Write-Host "    ⚠ 跳过（可选）" -ForegroundColor Yellow
    }
}

# 保存参数
$params | ConvertTo-Json -Depth 5 | Out-File "AUTO_API_PARAMS.json" -Encoding UTF8
Write-Host "  [3.3] 参数已保存: AUTO_API_PARAMS.json"

Write-Host ""

# ============================================================================
# 阶段 4: 端点测试
# ============================================================================
Write-Host "[阶段 4/6] 执行端点测试"
Write-Host ""

$testResults = @()
$testIndex = 0

foreach ($path in $targetPaths) {
    $methods = $path.Value.PSObject.Properties.Name
    
    foreach ($method in $methods) {
        $testIndex++
        $endpoint = $path.Value.$method
        $endpointName = "$($method.ToUpper()) $($path.Name)"
        
        Write-Host "  [$testIndex] $endpointName"
        
        $result = @{
            index = $testIndex
            path = $path.Name
            method = $method.ToUpper()
            operationId = $endpoint.operationId
            success = $false
            attempts = 0
            error = $null
        }
        
        # 构建 URL
        $url = $path.Name
        if ($BaseUrl) {
            $url = "$BaseUrl$url"
        } else {
            $url = "http://81.70.142.90:8000$url"
        }
        
        # 替换路径参数
        if ($params.topicId) {
            $url = $url -replace '\{topicId\}', $params.topicId
        }
        if ($params.courseId) {
            $url = $url -replace '\{courseId\}', $params.courseId
        }
        
        # 添加查询参数
        if ($endpoint.parameters) {
            $queryParams = @()
            foreach ($param in $endpoint.parameters) {
                if ($param.in -eq "query" -and $params.ContainsKey($param.name)) {
                    $queryParams += "$($param.name)=$($params[$param.name])"
                }
            }
            if ($queryParams.Count -gt 0) {
                $url += "?" + ($queryParams -join "&")
            }
        }
        
        # 执行请求
        try {
            if ($method -eq "get") {
                $resp = Invoke-RestMethod -Uri $url -Method GET -Headers $headers -ErrorAction Stop
            } else {
                $resp = Invoke-RestMethod -Uri $url -Method POST -Headers $headers -ErrorAction Stop
            }
            
            if ($resp.success) {
                Write-Host "    ✓ SUCCESS" -ForegroundColor Green
                $result.success = $true
            } else {
                Write-Host "    ✗ Failed: $($resp.msg)" -ForegroundColor Yellow
                $result.error = $resp.msg
            }
        } catch {
            Write-Host "    ✗ Error: $($_.Exception.Message)" -ForegroundColor Red
            $result.error = $_.Exception.Message
        }
        
        $result.attempts = 1
        $testResults += $result
    }
}

Write-Host ""

# ============================================================================
# 阶段 5: 统计分析
# ============================================================================
Write-Host "[阶段 5/6] 统计分析"
Write-Host ""

$successCount = ($testResults | Where-Object { $_.success -eq $true }).Count
$totalCount = $testResults.Count
$successRate = if ($totalCount -gt 0) { [Math]::Round($successCount / $totalCount * 100, 2) } else { 0 }

Write-Host "  总端点数: $totalCount"
Write-Host "  成功数: $successCount"
Write-Host "  失败数: $($totalCount - $successCount)"
Write-Host "  成功率: $successRate%"

Write-Host ""

# ============================================================================
# 阶段 6: 生成报告
# ============================================================================
Write-Host "[阶段 6/6] 生成报告"
Write-Host ""

# 保存原始结果
$testResults | ConvertTo-Json -Depth 10 | Out-File "AUTO_API_RESULTS.json" -Encoding UTF8
Write-Host "  ✓ 原始数据: AUTO_API_RESULTS.json"

# 生成 Markdown 报告
$report = @"
# 全自动接口测试报告

**测试时间**: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")  
**测试模块**: $(if ($FocusModule) { $FocusModule } else { "全接口" })  
**成功率**: $successRate% ($successCount/$totalCount)

## 执行摘要

- **总端点数**: $totalCount
- **成功数**: $successCount
- **失败数**: $($totalCount - $successCount)
- **成功率**: $successRate%

## 测试结果

| # | 端点 | 方法 | 状态 | 错误信息 |
|---|------|------|------|----------|
$(foreach ($r in $testResults) {
    $status = if ($r.success) { "✅" } else { "❌" }
    $error = if ($r.error) { $r.error } else { "-" }
    "| $($r.index) | $($r.path) | $($r.method) | $status | $error |"
})

## 测试参数

``````json
$(($params | ConvertTo-Json -Depth 5))
``````

## 结论

$(
if ($successRate -ge 80) {
    "✅ **生产可用**: 成功率达到 $successRate%"
} elseif ($successRate -ge 60) {
    "⚠️ **基本可用**: 成功率 $successRate%，存在部分问题"
} else {
    "❌ **不可用**: 成功率仅 $successRate%"
}
)

---
**报告生成**: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")  
**工具**: Auto-API-Test v1.0.0
"@

$report | Out-File $ReportName -Encoding UTF8
Write-Host "  ✓ 测试报告: $ReportName"

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   测试完成！成功率: $successRate% ($successCount/$totalCount)"
Write-Host "╚════════════════════════════════════════════════════════════╝"
