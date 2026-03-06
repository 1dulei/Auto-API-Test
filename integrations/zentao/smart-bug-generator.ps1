# Smart Bug Generator
# 智能 BUG 生成器 - 根据测试结果自动创建禅道 BUG

param(
    [Parameter(Mandatory=$true)]
    [string]$TestResultsJson,
    
    [string]$ZentaoConfigPath = ".\Auto-API-Test\integrations\zentao\zentao-config.json",
    [switch]$DryRun
)

$ErrorActionPreference = "Continue"

Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   Smart Bug Generator - 智能 BUG 生成器                   ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""

# ============================================================================
# 加载配置
# ============================================================================

if (-not (Test-Path $ZentaoConfigPath)) {
    Write-Host "✗ 配置文件不存在: $ZentaoConfigPath" -ForegroundColor Red
    Write-Host "请先创建配置文件，参考: zentao-config.template.json"
    exit 1
}

$config = Get-Content $ZentaoConfigPath -Raw | ConvertFrom-Json
Write-Host "✓ 加载配置: $ZentaoConfigPath"

# ============================================================================
# 加载测试结果
# ============================================================================

if (-not (Test-Path $TestResultsJson)) {
    Write-Host "✗ 测试结果文件不存在: $TestResultsJson" -ForegroundColor Red
    exit 1
}

$testResults = Get-Content $TestResultsJson -Raw | ConvertFrom-Json
Write-Host "✓ 加载测试结果: $TestResultsJson"
Write-Host ""

# ============================================================================
# 分析失败端点
# ============================================================================

Write-Host "分析失败端点..."

$failedTests = $testResults | Where-Object { $_.success -eq $false }
$criticalFailures = @()

foreach ($test in $failedTests) {
    # 判断严重度
    $severity = 3  # 默认一般
    
    if ($test.error -match "500|502|503") {
        $severity = 1  # 致命
    } elseif ($test.error -match "timeout|超时") {
        $severity = 2  # 严重
    } elseif ($test.error -match "401|403") {
        $severity = 3  # 一般
    } elseif ($test.error -match "400|404") {
        $severity = 3  # 一般
    }
    
    # 检查是否是关键端点
    $isCritical = $config.autoCreateThreshold.criticalEndpoints -contains $test.path
    
    if ($isCritical -or $severity -le 2) {
        $criticalFailures += @{
            path = $test.path
            method = $test.method
            error = $test.error
            severity = $severity
            isCritical = $isCritical
        }
    }
}

Write-Host "  失败端点总数: $($failedTests.Count)"
Write-Host "  需要创建 BUG: $($criticalFailures.Count)"
Write-Host ""

if ($criticalFailures.Count -eq 0) {
    Write-Host "✓ 没有需要创建 BUG 的失败端点" -ForegroundColor Green
    exit 0
}

# ============================================================================
# 创建 BUG
# ============================================================================

$createdBugs = @()

foreach ($failure in $criticalFailures) {
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    Write-Host "创建 BUG: $($failure.method) $($failure.path)"
    Write-Host ""
    
    # 生成 BUG 标题
    $title = "[自动测试] 接口异常 - $($failure.path)"
    
    # 生成 BUG 步骤
    $steps = @"
## 问题描述

接口 ``$($failure.method) $($failure.path)`` 测试失败

## 错误信息

``````
$($failure.error)
``````

## 严重程度

$($failure.severity) - $(
    switch ($failure.severity) {
        1 { "致命" }
        2 { "严重" }
        3 { "一般" }
        4 { "轻微" }
    }
)

## 复现步骤

1. 发送请求到: ``$($failure.method) $($failure.path)``
2. 使用测试参数（见附件: AUTO_API_PARAMS.json）
3. 观察响应

## 预期结果

接口返回成功响应（success=true）

## 实际结果

接口返回错误: $($failure.error)

## 测试环境

- 测试时间: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
- 测试工具: Auto-API-Test v1.0
- 测试类型: 自动化接口测试

## 附加信息

- 是否关键端点: $(if ($failure.isCritical) { "是" } else { "否" })
- 完整测试报告: 见附件
"@
    
    if ($DryRun) {
        Write-Host "  [DRY RUN] 将创建 BUG:"
        Write-Host "    标题: $title"
        Write-Host "    严重度: $($failure.severity)"
        Write-Host ""
    } else {
        # 调用创建 BUG 脚本
        try {
            $bugId = & ".\Auto-API-Test\integrations\zentao\create-bug.ps1" `
                -Title $title `
                -Steps $steps `
                -Severity $failure.severity `
                -ProductId $config.defaultProduct `
                -AssignedTo $config.defaultAssignedTo `
                -ZentaoUrl $config.url `
                -Token $config.token
            
            if ($bugId) {
                $createdBugs += @{
                    id = $bugId
                    path = $failure.path
                    severity = $failure.severity
                }
                
                Write-Host "  ✓ BUG 创建成功: #$bugId" -ForegroundColor Green
            }
        } catch {
            Write-Host "  ✗ BUG 创建失败: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    Write-Host ""
}

# ============================================================================
# 总结
# ============================================================================

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
Write-Host "总结"
Write-Host ""

if ($DryRun) {
    Write-Host "  [DRY RUN] 将创建 $($criticalFailures.Count) 个 BUG"
} else {
    Write-Host "  成功创建: $($createdBugs.Count) 个 BUG"
    
    if ($createdBugs.Count -gt 0) {
        Write-Host ""
        Write-Host "  创建的 BUG:"
        foreach ($bug in $createdBugs) {
            Write-Host "    - #$($bug.id): $($bug.path) (严重度: $($bug.severity))"
        }
    }
    
    # 保存创建记录
    $createdBugs | ConvertTo-Json -Depth 5 | Out-File "created-bugs.json" -Encoding UTF8
    Write-Host ""
    Write-Host "  ✓ 创建记录已保存: created-bugs.json"
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   完成！                                                   ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
