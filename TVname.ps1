# ==============================================================================
# TV NAMING AUDIT
# Purpose: Identifies files missing the S01E01 naming convention.
# ==============================================================================

# Path Configuration
$ScanRoot = "C:\TV Shows"
$LogDir = "C:\Logs"
$LogFile = Join-Path -Path $LogDir -ChildPath "Naming_Audit_$(Get-Date -Format 'yyyyMMdd').log"
$ErrorLog = Join-Path -Path $LogDir -ChildPath "Audit_Errors.log"

# Security Posture: Ensure log directory exists
if (-not (Test-Path $LogDir)) { New-Item -Path $LogDir -ItemType Directory | Out-Null }

# Initialize Log
"--- TV Naming Audit Started: $(Get-Date) ---" | Out-File -FilePath $LogFile
"Scanning: $ScanRoot" | Out-File -FilePath $LogFile -Append

# Regex Pattern for SXXEXX (Case Insensitive)
$Pattern = "S\d{2}E\d{2}"
$VideoExtensions = @(".mkv", ".mp4", ".avi", ".ts", ".m4v")

try {
    # Get all video files recursively
    $Files = Get-ChildItem -Path $ScanRoot -File -Recurse -ErrorAction Stop | Where-Object { $VideoExtensions -contains $_.Extension }

    foreach ($File in $Files) {
        # Check if the filename contains the SXXEXX pattern
        if ($File.Name -notmatch $Pattern) {
            $Entry = "[NON-COMPLIANT] $($File.FullName)"
            $Entry | Out-File -FilePath $LogFile -Append
            Write-Host $Entry -ForegroundColor Yellow
        }
    }
}
catch {
    # Deep13 Security Directive: Log unexpected system behaviors/errors
    $ErrorMessage = "[ALERT] $(Get-Date): Failed to scan $ScanRoot. Error: $($_.Exception.Message)"
    $ErrorMessage | Out-File -FilePath $ErrorLog -Append
    Write-Error $ErrorMessage
}

"--- Audit Complete: $(Get-Date) ---" | Out-File -FilePath $LogFile -Append
Write-Host "Audit finished. Results logged to: $LogFile" -ForegroundColor Cyan