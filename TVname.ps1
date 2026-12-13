<#
.SYNOPSIS
Lists TV episode files whose names Sonarr, Plex and Jellyfin may not be able to match.

.DESCRIPTION
Scans a TV folder recursively and reports video files whose names contain neither a
season and episode number (S01E01, S01E100) nor an air date (2024-01-15). Folders that
can't be read are logged and skipped. Results go to the console and to a dated log file.

Exit codes: 0 when every file matches, 1 when some don't, 2 when the folder doesn't exist.

.EXAMPLE
.\TVname.ps1 -ScanRoot "D:\TV Shows"

.EXAMPLE
.\TVname.ps1 -ScanRoot "\\nas\media\TV" -LogDir "D:\Logs"
#>
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$ScanRoot,
    [string]$LogDir = (Join-Path $PSScriptRoot "logs")
)

$VideoExtensions = @(".mkv", ".mp4", ".avi", ".ts", ".m4v")
$EpisodePattern = "S\d{2,4}E\d{2,3}"           # S01E01, S01E100, S2024E05
$DatePattern = "\b\d{4}[.\-_ ]\d{2}[.\-_ ]\d{2}\b"  # 2024-01-15, 2024.01.15

if (-not (Test-Path -LiteralPath $ScanRoot -PathType Container)) {
    Write-Error "Folder not found: $ScanRoot"
    exit 2
}

New-Item -Path $LogDir -ItemType Directory -Force | Out-Null
$LogFile = Join-Path $LogDir "naming_audit_$(Get-Date -Format 'yyyy-MM-dd').log"

function Write-Log([string]$Line, [string]$Color = "Gray") {
    Add-Content -LiteralPath $LogFile -Value $Line -Encoding UTF8
    Write-Host $Line -ForegroundColor $Color
}

Write-Log "Scan of $ScanRoot started $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"

$ScanErrors = @()
$Files = Get-ChildItem -LiteralPath $ScanRoot -File -Recurse -ErrorAction SilentlyContinue -ErrorVariable ScanErrors |
    Where-Object { $VideoExtensions -contains $_.Extension }

$Flagged = 0
foreach ($File in $Files) {
    if ($File.Name -notmatch $EpisodePattern -and $File.Name -notmatch $DatePattern) {
        Write-Log "[NO MATCH] $($File.FullName)" "Yellow"
        $Flagged++
    }
}

foreach ($ScanError in $ScanErrors) {
    Write-Log "[SKIPPED] $($ScanError.TargetObject): $($ScanError.Exception.Message)" "Red"
}

$Checked = @($Files).Count
Write-Log "Checked $Checked video files. No season/episode number or date: $Flagged. Folders skipped: $($ScanErrors.Count)." "Cyan"
Write-Host "Log: $LogFile"

if ($Flagged -gt 0) { exit 1 }
exit 0
