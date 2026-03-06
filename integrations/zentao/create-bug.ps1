# Zentao Bug Creator
# 禅道 BUG 自动创建工具

param(
    [Parameter(Mandatory=$true)]
    [string]$Title,
    
    [Parameter(Mandatory=$true)]
    [string]$Steps,
    
    [int]$Severity = 3,
    [int]$ProductId = 1,
    [string]$AssignedTo = "admin",
    [string]$Type = "codeerror",
    [string]$ZentaoUrl = "https://kidtest.xiaohongben888.com:9999",
    [string]$Token = ""
)

$ErrorActionPreference = "Continue"

Write-Host "╔════════════════════════════════════════════════════════════╗"
Write-Host "║   Zentao Bug Creator - 禅道 BUG 自动创建工具              ║"
Write-Host "╚════════════════════════════════════════════════════════════╝"
Write-Host ""

# ============================================================================
# 配置
# ============================================================================

# 如果没有提供 Token，尝试从环境变量或配置文件读取
if (-not $Token) {
    if ($env:ZENTAO_TOKEN) {
        $Token = $env:ZENTAO_TOKEN
        Write-Host "✓ 使用环境变量中的 Token"
    } elseif (Test-Path "zentao-config.json") {
        $config = Get-Content "zentao-config.json" | ConvertFrom-Json
        $Token = $config.token
        $ZentaoUrl = $config.url
        Write-Host "✓ 使用配置文件中的 Token"
    } else {
        Write-Host "✗ 未找到 Token，请提供以下任一方式:" -ForegroundColor Red
        Write-Host "  1. 参数: -Token 'your_token'"
        Write-Host "  2. 环境变量: `$env:ZENTAO_TOKEN = 'your_token'"
        Write-Host "  3. 配置文件: zentao-config.json"
        Write-Host ""
        Write-Host "配置文件格式:"
        Write-Host @"
{
  "url": "https://kidtest.xiaohongben888.com:9999",
  "token": "your_token_here",
  "defaultProduct": 1,
  "defaultAssignedTo": "admin"
}
"@
        exit 1
    }
}

# ============================================================================
# 严重度映射
# ============================================================================

$severityMap = @{
    1 = "致命"
    2 = "严重"
    3 = "一般"
    4 = "轻微"
}

Write-Host "BUG 信息:"
Write-Host "  标题: $Title"
Write-Host "  严重度: $Severity ($($severityMap[$Severity]))"
Write-Host "  产品ID: $ProductId"
Write-Host "  指派给: $AssignedTo"
Write-Host ""

# ============================================================================
# 创建 BUG
# ============================================================================

Write-Host "正在创建 BUG..."

# 构建请求 URL
$apiUrl = "$ZentaoUrl/api.php?m=bug&f=create&productID=$ProductId"

# 构建请求体
$bugData = @{
    title = $Title
    steps = $Steps
    severity = $Severity
    type = $Type
    assignedTo = $AssignedTo
    openedBuild = "trunk"
    os = "all"
    browser = "all"
} | ConvertTo-Json

# 设置请求头
$headers = @{
    "Content-Type" = "application/json"
    "Token" = $Token
}

try {
    # 发送请求
    $response = Invoke-RestMethod -Uri $apiUrl -Method POST -Headers $headers -Body $bugData -ErrorAction Stop
    
    if ($response.status -eq "success" -or $response.id) {
        $bugId = if ($response.id) { $response.id } else { $response.data.id }
        $bugUrl = "$ZentaoUrl/bug-view-$bugId.html"
        
        Write-Host "✓ BUG 创建成功!" -ForegroundColor Green
        Write-Host "  BUG ID: $bugId"
        Write-Host "  BUG URL: $bugUrl"
        Write-Host ""
        
        # 保存 BUG 信息
        $bugInfo = @{
            id = $bugId
            url = $bugUrl
            title = $Title
            severity = $Severity
            createdAt = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        }
        
        $bugInfo | ConvertTo-Json | Out-File "last-created-bug.json" -Encoding UTF8
        
        # 返回 BUG ID
        return $bugId
    } else {
        Write-Host "✗ BUG 创建失败" -ForegroundColor Red
        Write-Host "响应: $($response | ConvertTo-Json -Depth 5)"
        exit 1
    }
} catch {
    Write-Host "✗ 请求失败: $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.ErrorDetails) {
        Write-Host "详细信息: $($_.ErrorDetails.Message)"
    }
    
    Write-Host ""
    Write-Host "请检查:"
    Write-Host "  1. Token 是否正确"
    Write-Host "  2. 禅道地址是否可访问: $ZentaoUrl"
    Write-Host "  3. 产品ID是否存在: $ProductId"
    Write-Host "  4. 用户是否有创建BUG的权限"
    
    exit 1
}
