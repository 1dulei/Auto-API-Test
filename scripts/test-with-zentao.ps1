# Auto-API-Test with Zentao Integration
# 带禅道集成的全自动接口测试

param(
    [string]$OpenAPI = ".\api-docs.json",
    [string]$TechDoc = ".\L3-tech-doc.md",
    [string]$FocusModule = "advanced",
    [string]$ReportName = "AUTO_API_TEST_REPORT.md",
    [switch]$CreateZentaoBugs,
    [switch]$DryRun
)

Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   Auto-API-Test with Zentao Integration                   ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""

# ============================================================================
# 阶段 1: 执行接口测试
# ============================================================================

Write-Host "[阶段 1/3] 执行接口测试"
Write-Host ""

& ".\Auto-API-Test\scripts\simple-runner.ps1" `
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
# 阶段 2: 分析测试结果
# ============================================================================

Write-Host "[阶段 2/3] 分析测试结果"
Write-Host ""

if (-not (Test-Path "AUTO_API_RESULTS.json")) {
    Write-Host "✗ 测试结果文件不存在" -ForegroundColor Red
    exit 1
}

$results = Get-Content "AUTO_API_RESULTS.json" -Raw | ConvertFrom-Json
$failedCount = ($results | Where-Object { $_.success -eq $false }).Count
$totalCount = $results.Count
$failureRate = [Math]::Round($failedCount / $totalCount * 100, 2)

Write-Host "  总端点数: $totalCount"
Write-Host "  失败数: $failedCount"
Write-Host "  失败率: $failureRate%"
Write-Host ""

# ============================================================================
# 阶段 3: 创建禅道 BUG（如果需要）
# ============================================================================

if ($CreateZentaoBugs) {
    Write-Host "[阶段 3/3] 创建禅道 BUG"
    Write-Host ""
    
    # 检查配置文件
    $configPath = ".\Auto-API-Test\integrations\zentao\zentao-config.json"
    
    if (-not (Test-Path $configPath)) {
        Write-Host "⚠ 禅道配置文件不存在，跳过 BUG 创建" -ForegroundColor Yellow
        Write-Host "  请创建配置文件: $configPath"
        Write-Host "  参考模板: zentao-config.template.json"
    } else {
        $bugGenArgs = @{
            TestResultsJson = "AUTO_API_RESULTS.json"
            ZentaoConfigPath = $configPath
        }
        
        if ($DryRun) {
            $bugGenArgs.DryRun = $true
        }
        
        & ".\Auto-API-Test\integrations\zentao\smart-bug-generator.ps1" @bugGenArgs
    }
} else {
    Write-Host "[阶段 3/3] 跳过禅道 BUG 创建"
    Write-Host ""
    Write-Host "  提示: 使用 -CreateZentaoBugs 参数自动创建 BUG"
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   测试完成！                                               ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""
Write-Host "查看报告: $ReportName"
Write-Host "查看结果: AUTO_API_RESULTS.json"

if ($CreateZentaoBugs -and (Test-Path "created-bugs.json")) {
    Write-Host "查看创建的 BUG: created-bugs.json"
}
