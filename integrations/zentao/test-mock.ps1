# Mock Test for Zentao Integration
# 使用 Mock 数据测试禅道 BUG 创建功能

Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   Zentao Integration - Mock Test                          ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""

# ============================================================================
# 创建 Mock 测试结果
# ============================================================================

Write-Host "[1/4] 创建 Mock 测试结果"
Write-Host ""

$mockResults = @(
    @{
        index = 1
        path = "/advanced/initStudy"
        method = "POST"
        operationId = "initStudy"
        success = $false
        attempts = 1
        error = "500 Internal Server Error - Database connection failed"
    },
    @{
        index = 2
        path = "/advanced/picBookCards"
        method = "GET"
        operationId = "getPicBookCards"
        success = $false
        attempts = 1
        error = "400 Bad Request - 参数 'courseId' 缺失"
    },
    @{
        index = 3
        path = "/auth/login"
        method = "POST"
        operationId = "login"
        success = $false
        attempts = 1
        error = "Connection timeout after 30 seconds"
    },
    @{
        index = 4
        path = "/advanced/wordCards"
        method = "GET"
        operationId = "getWordCards"
        success = $true
        attempts = 1
        error = $null
    },
    @{
        index = 5
        path = "/advanced/sentenceCards"
        method = "GET"
        operationId = "getSentenceCards"
        success = $true
        attempts = 1
        error = $null
    }
)

$mockResults | ConvertTo-Json -Depth 5 | Out-File "MOCK_TEST_RESULTS.json" -Encoding UTF8
Write-Host "  ✓ Mock 测试结果已创建: MOCK_TEST_RESULTS.json"
Write-Host ""

# ============================================================================
# 显示 Mock 数据
# ============================================================================

Write-Host "[2/4] Mock 测试数据概览"
Write-Host ""

$failedCount = ($mockResults | Where-Object { $_.success -eq $false }).Count
$totalCount = $mockResults.Count

Write-Host "  总端点数: $totalCount"
Write-Host "  失败数: $failedCount"
Write-Host "  失败率: $([Math]::Round($failedCount/$totalCount*100, 2))%"
Write-Host ""

Write-Host "  失败端点:"
foreach ($result in $mockResults | Where-Object { $_.success -eq $false }) {
    Write-Host "    - $($result.method) $($result.path): $($result.error)"
}
Write-Host ""

# ============================================================================
# 检查禅道配置
# ============================================================================

Write-Host "[3/4] 检查禅道配置"
Write-Host ""

$configPath = ".\Auto-API-Test\integrations\zentao\zentao-config.json"

if (Test-Path $configPath) {
    $config = Get-Content $configPath -Raw | ConvertFrom-Json
    
    Write-Host "  ✓ 配置文件存在"
    Write-Host "    禅道地址: $($config.url)"
    Write-Host "    产品ID: $($config.defaultProduct)"
    Write-Host "    指派给: $($config.defaultAssignedTo)"
    
    if ($config.token -eq "YOUR_ZENTAO_TOKEN_HERE") {
        Write-Host ""
        Write-Host "  ⚠ Token 未配置！" -ForegroundColor Yellow
        Write-Host "    请编辑配置文件并填入真实 Token"
        Write-Host "    配置文件: $configPath"
        Write-Host ""
        Write-Host "  将使用 DRY RUN 模式（不实际创建 BUG）"
        $dryRun = $true
    } else {
        Write-Host "  ✓ Token 已配置"
        $dryRun = $false
    }
} else {
    Write-Host "  ✗ 配置文件不存在" -ForegroundColor Red
    Write-Host "    请先创建配置文件: $configPath"
    Write-Host "    参考模板: zentao-config.template.json"
    Write-Host ""
    Write-Host "  将使用 DRY RUN 模式（不实际创建 BUG）"
    $dryRun = $true
}

Write-Host ""

# ============================================================================
# 执行 BUG 创建测试
# ============================================================================

Write-Host "[4/4] 执行 BUG 创建测试"
Write-Host ""

if ($dryRun) {
    Write-Host "  [DRY RUN 模式] 预览将创建的 BUG（不实际创建）"
    Write-Host ""
}

& ".\Auto-API-Test\integrations\zentao\smart-bug-generator.ps1" `
    -TestResultsJson "MOCK_TEST_RESULTS.json" `
    -ZentaoConfigPath $configPath `
    -DryRun:$dryRun

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   Mock 测试完成！                                          ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""

if ($dryRun) {
    Write-Host "提示: 配置真实 Token 后，可以实际创建 BUG"
    Write-Host "配置文件: $configPath"
} else {
    Write-Host "查看创建的 BUG: created-bugs.json"
    Write-Host "或访问禅道查看: $($config.url)"
}
