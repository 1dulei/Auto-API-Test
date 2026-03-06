# Mock Test for Zentao Integration
param()

Write-Host "Zentao Integration - Mock Test" -ForegroundColor Cyan
Write-Host ""

# Create Mock test results
Write-Host "[1/4] Creating Mock test results..."

$mockResults = @(
    @{
        index = 1
        path = "/advanced/initStudy"
        method = "POST"
        success = $false
        error = "500 Internal Server Error"
    },
    @{
        index = 2
        path = "/advanced/picBookCards"
        method = "GET"
        success = $false
        error = "400 Bad Request - Missing courseId"
    },
    @{
        index = 3
        path = "/auth/login"
        method = "POST"
        success = $false
        error = "Connection timeout"
    },
    @{
        index = 4
        path = "/advanced/wordCards"
        method = "GET"
        success = $true
        error = $null
    }
)

$mockResults | ConvertTo-Json -Depth 5 | Out-File "MOCK_TEST_RESULTS.json" -Encoding UTF8
Write-Host "  OK: MOCK_TEST_RESULTS.json created"
Write-Host ""

# Show summary
Write-Host "[2/4] Test summary..."
$failed = ($mockResults | Where-Object { $_.success -eq $false }).Count
$total = $mockResults.Count
Write-Host "  Total: $total"
Write-Host "  Failed: $failed"
Write-Host "  Rate: $([Math]::Round($failed/$total*100, 2))%"
Write-Host ""

# Check config
Write-Host "[3/4] Checking Zentao config..."
$configPath = ".\Auto-API-Test\integrations\zentao\zentao-config.json"

if (Test-Path $configPath) {
    $config = Get-Content $configPath -Raw | ConvertFrom-Json
    Write-Host "  OK: Config file exists"
    Write-Host "  URL: $($config.url)"
    
    if ($config.token -eq "YOUR_ZENTAO_TOKEN_HERE") {
        Write-Host "  WARNING: Token not configured - using DRY RUN mode" -ForegroundColor Yellow
        $useDryRun = $true
    } else {
        Write-Host "  OK: Token configured"
        $useDryRun = $false
    }
} else {
    Write-Host "  WARNING: Config not found - using DRY RUN mode" -ForegroundColor Yellow
    $useDryRun = $true
}
Write-Host ""

# Run bug generator
Write-Host "[4/4] Running bug generator..."
Write-Host ""

if ($useDryRun) {
    Write-Host "  [DRY RUN] Preview mode - no actual bugs will be created"
    Write-Host ""
    & ".\Auto-API-Test\integrations\zentao\smart-bug-generator.ps1" `
        -TestResultsJson "MOCK_TEST_RESULTS.json" `
        -ZentaoConfigPath $configPath `
        -DryRun
} else {
    & ".\Auto-API-Test\integrations\zentao\smart-bug-generator.ps1" `
        -TestResultsJson "MOCK_TEST_RESULTS.json" `
        -ZentaoConfigPath $configPath
}

Write-Host ""
Write-Host "Mock test complete!" -ForegroundColor Green
