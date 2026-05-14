## TV Naming Convention Audit

This script serves as a quality control auditor for media shares. It recursively scans TV directories to identify video files that do not adhere to the standard `SXXEXX` (Season/Episode) naming convention. This ensures that media indexers like Plex, Sonarr, or Jellyfin can correctly identify and scrape metadata for all content.

---

### Core Functionality
* **Pattern Matching:** Utilizes Regular Expressions (Regex) to detect the presence of the `S01E01` style format within filenames.
* **Format Filtering:** Restricts the audit to common video containers (.mkv, .mp4, .avi, .ts, .m4v) to avoid flagging non-media files like subtitles or artwork.
* **Automated Logging:** Generates dated log files to track non-compliant files over time and maintains a separate error log for system-level failures.
* **Recursive Scanning:** Drills down through all subdirectories (Series > Season > Episode) starting from the root share.

---

### Configuration Variables
These settings define the operational parameters on the host machine.

| Variable | Description | Value |
| :--- | :--- | :--- |
| $ScanRoot | The root directory containing the TV library. | C:\TV Shows |
| $LogDir | The directory where audit results are stored. | C:\Logs |
| $Pattern | The Regex pattern used for validation. | S\d{2}E\d{2} |
| $VideoExtensions | List of file types to be audited. | .mkv, .mp4, .avi, etc. |

---

### Technical Logic Overview

1.  **Regex Validation:** The script uses the pattern `"S\d{2}E\d{2}"`. 
    - `S` matches the literal letter S.
    - `\d{2}` matches exactly two digits (e.g., 01, 12).
    - `E` matches the literal letter E.
    - `\d{2}` matches the second set of digits.
2.  **Audit Loop:** It iterates through the file collection using `Get-ChildItem`. For every file found, it executes a `-notmatch` comparison. 
3.  **Reporting:** Any file that fails the Regex check is flagged as `[NON-COMPLIANT]`. The full system path is printed to the console in yellow and appended to the daily log file.
4.  **Error Handling:** A `try/catch` block prevents the script from crashing if a directory is locked or inaccessible, instead logging a specific `[ALERT]` to the `Audit_Errors.log`.

---

### Requirements
* **OS:** Windows with PowerShell 5.1+.
* **Environment:** The script host must have a persistent connection to the media directory
* **Permissions:** Read access to the media drive and Write access to the log drive.

---

### Deployment Recommendation
This script is a maintenance tool used to maintain library integrity:
* **Trigger:** Weekly or Monthly (e.g., Saturday at 01:00 AM).
* **Usage:** Review the generated `.log` file to identify files requiring manual renaming or thrid party renaming tools.
* **Command:** `powershell.exe -ExecutionPolicy Bypass -File "C:\script\naming_audit.ps1"`
