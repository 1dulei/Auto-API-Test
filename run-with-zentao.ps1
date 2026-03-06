# Auto-API-Test with Zentao Integration
# 带禅道集成的自动化测试

param(
    [string]$OpenAPI = ".\api-docs.json",
    [string]$TechDoc = ".\L3-tech-doc.md",
    [string]$FocusModule = "advanced",
    [string]$ReportName = "AUTO_API_TEST_REPORT.md",
    [switch]$AutoCreateBugs,
    [switch]$DryRun
)

Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   Auto-API-Test with Zentao Integration                   ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""

# ============================================================================
# 阶段 1: 执行测试
# ============================================================================

Write-Host "[阶段 1/3] 执行接口测试"
Write-Host ""

& "$PSScriptRoot\scripts\simple-runner.ps1" `
    -OpenAPI $OpenAPI `
    -TechDoc $TechDoc `
    -FocusModule $FocusModule `
    -ReportName $ReportName

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ 测试执行失败" -ForegroundColor Red
    exit 1
}

Write-Host ""

# ============================================================================
# 阶段 2: 分析结果
# ============================================================================

Write-Host "[阶段 2/3] 分析测试结果"
Write-Host ""

if (-not (Test-Path "AUTO_API_RESULTS.json")) {
    Write-Host "✗ 未找到测试结果文件" -ForegroundColor Red
    exit 1
}

$results = Get-Content "AUTO_API_RESULTS.json" | ConvertFrom-Json
$failedCount = ($results | Where-Object { -not $_.success }).Count
$totalCount = $results.Count
$failureRate = [Math]::Round(($failedCount / $totalCount) * 100, 2)

Write-Host "测试结果:"
Write-Host "  总端点数: $totalCount"
Write-Host "  失败数: $failedCount"
Write-Host "  失败率: $failureRate%"
Write-Host ""

# ============================================================================
# 阶段 3: 创建禅道 BUG（可选）
# ============================================================================

if ($AutoCreateBugs -or $failureRate -ge 20) {
    Write-Host "[阶段 3/3] 创建禅道 BUG"
    Write-Host ""
    
    if ($DryRun) {
        Write-Host "⚠ DRY RUN 模式：不会实际创建 BUG" -ForegroundColor Cyan
        Write-Host ""
    }
    
    # 检查禅道配置
    $zentaoConfig = "$PSScriptRoot\integrations\zentao\zentao-config.json"
    
    if (-not (Test-Path $zentaoConfig)) {
        Write-Host "⚠ 禅道配置文件不存在" -ForegroundColor Yellow
        Write-Host "  请复制模板并配置:"
        Write-Host "  cp $PSScriptRoot\integrations\zentao\zentao-config.template.json $zentaoConfig"
        Write-Host "  然后编辑 $zentaoConfig 填入 Token"
        Write-Host ""
        Write-Host "跳过 BUG 创建"
    } else {
        # 调用智能 BUG 生成器
        $bugGenParams = @{
            TestResultsJson = "AUTO_API_RESULTS.json"
            ConfigFile = $zentaoConfig
        }
        
        if ($DryRun) {
            $bugGenParams.DryRun = $true
        }
        
        & "$PSScriptRoot\integrations\zentao\smart-bug-generator.ps1" @bugGenParams
    }
} else {
    Write-Host "[阶段 3/3] 跳过 BUG 创建（失败率低于阈值）"
    Write-Host ""
}

Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   测试完成                                                 ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""
Write-Host "报告: $ReportName"
Write-Host "结果: AUTO_API_RESULTS.json"

if (Test-Path "created-bugs.json") {
    Write-Host "BUG: created-bugs.json"
}
