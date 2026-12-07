<#
    校验脚本：核对 SHA256SUMS.txt 中每个文件的完整性

    用法（PowerShell，仓库根目录执行）：
        powershell -ExecutionPolicy Bypass -File tools\verify-checksums.ps1

    退出码：
        0 = 全部通过
        1 = 存在校验失败或文件缺失
#>

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

$listFile = Join-Path (Get-Location) 'SHA256SUMS.txt'
if (-not (Test-Path $listFile)) {
    Write-Host "找不到 SHA256SUMS.txt，请确认在仓库根目录执行本脚本。" -ForegroundColor Red
    exit 1
}

$ok = 0
$fail = 0
$missing = 0

# 逐行读取，逐字节剥掉行尾的 CR / LF，避免文件名被误带上回车符
$lines = [System.IO.File]::ReadAllLines($listFile)
foreach ($line in $lines) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }

    # 格式：<64位哈希> *<路径>
    if ($line -notmatch '^([0-9a-fA-F]{64})\s+\*(.+)$') { continue }
    $expected = $Matches[1].ToLowerInvariant()
    $relPath  = $Matches[2]

    if (-not (Test-Path -LiteralPath $relPath)) {
        Write-Host ("  [缺失] {0}" -f $relPath) -ForegroundColor Yellow
        $missing++
        continue
    }

    $actual = (Get-FileHash -LiteralPath $relPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -eq $expected) {
        Write-Host ("  [通过] {0}" -f $relPath) -ForegroundColor DarkGreen
        $ok++
    } else {
        Write-Host ("  [不符] {0}" -f $relPath) -ForegroundColor Red
        Write-Host ("         期望 {0}" -f $expected) -ForegroundColor DarkGray
        Write-Host ("         实际 {0}" -f $actual) -ForegroundColor DarkGray
        $fail++
    }
}

Write-Host ""
Write-Host ("通过 {0} 个，失败 {1} 个，缺失 {2} 个。" -f $ok, $fail, $missing)
if ($fail -gt 0 -or $missing -gt 0) {
    Write-Host "完整性校验未通过。" -ForegroundColor Red
    exit 1
}
Write-Host "全部文件完整性校验通过。" -ForegroundColor Green
exit 0
