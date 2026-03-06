# Zentao Bug Creator - Simplified Version
# Usage: .\create-bug-simple.ps1 -Title "Bug Title" -Steps "Bug Steps"

param(
    [string]$Title = "[Auto Test] API Error - /advanced/initStudy",
    [string]$Steps = "1. Call POST /advanced/initStudy`n2. Got 500 error",
    [int]$Severity = 1,
    [string]$ConfigPath = ".\Auto-API-Test\integrations\zentao\zentao-config.json"
)

Write-Host "Creating Zentao Bug..." -ForegroundColor Cyan
Write-Host ""

# Load config
if (-not (Test-Path $ConfigPath)) {
    Write-Host "ERROR: Config file not found: $ConfigPath" -ForegroundColor Red
    exit 1
}

$config = Get-Content $ConfigPath -Raw | ConvertFrom-Json

# Check token
if ($config.token -eq "YOUR_ZENTAO_TOKEN_HERE") {
    Write-Host "ERROR: Token not configured" -ForegroundColor Red
    Write-Host "Please edit: $ConfigPath"
    exit 1
}

Write-Host "Config loaded:"
Write-Host "  URL: $($config.url)"
Write-Host "  Product: $($config.defaultProduct)"
Write-Host ""

Write-Host "Bug info:"
Write-Host "  Title: $Title"
Write-Host "  Severity: $Severity"
Write-Host ""

# Build API URL
$apiUrl = "$($config.url)/api.php?m=bug&f=create&productID=$($config.defaultProduct)"

# Build request body
$body = @{
    title = $Title
    steps = $Steps
    severity = $Severity
    type = "codeerror"
    assignedTo = $config.defaultAssignedTo
    openedBuild = "trunk"
} | ConvertTo-Json

# Set headers
$headers = @{
    "Content-Type" = "application/json"
    "Token" = $config.token
}

try {
    Write-Host "Sending request to Zentao..."
    $response = Invoke-RestMethod -Uri $apiUrl -Method POST -Headers $headers -Body $body -ErrorAction Stop
    
    Write-Host "SUCCESS!" -ForegroundColor Green
    Write-Host "Response: $($response | ConvertTo-Json -Depth 3)"
    
    if ($response.id) {
        $bugUrl = "$($config.url)/bug-view-$($response.id).html"
        Write-Host ""
        Write-Host "Bug created: #$($response.id)"
        Write-Host "URL: $bugUrl"
    }
} catch {
    Write-Host "FAILED: $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.ErrorDetails) {
        Write-Host "Details: $($_.ErrorDetails.Message)"
    }
}
