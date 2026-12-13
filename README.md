# TV naming check

A PowerShell script that scans a TV library and lists the video files Sonarr, Plex or Jellyfin may not be able to match to an episode, because their names have neither a season and episode number (`S01E01`) nor an air date (`2024-01-15`).

It only reports; it doesn't rename or move anything.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7
- Read access to the TV folder, and write access to the log folder

## Usage

```powershell
.\TVname.ps1 -ScanRoot "D:\TV Shows"
```

| Parameter | Default | Description |
| --- | --- | --- |
| `-ScanRoot` | required | Folder to scan, including subfolders. A network path works too. |
| `-LogDir` | `logs` next to the script | Where the dated log file goes. Runs on the same day add to the same file. |

Files with these extensions are checked: `.mkv`, `.mp4`, `.avi`, `.ts`, `.m4v`. A name passes if it contains `S` + 2 to 4 digits + `E` + 2 or 3 digits (`S01E01`, `S01E100`, `S2024E05`), or a date written as year, month and day (`2024-01-15`, `2024.01.15`). Matching ignores case.

Example output:

```text
Scan of D:\TV Shows started 2026-12-12 21:40:03
[NO MATCH] D:\TV Shows\Some Show\Season 1\Some Show - Pilot.mkv
[SKIPPED] D:\TV Shows\Private: Access to the path 'D:\TV Shows\Private' is denied.
Checked 4821 video files. No season/episode number or date: 1. Folders skipped: 1.
```

The script exits with 0 when every file passes, 1 when some don't, and 2 when the scan folder doesn't exist.

## Things it doesn't catch

- Anime and other shows named by absolute episode number (`Show - 112.mkv`) are listed even when Sonarr matches them through its anime settings.
- A name with the right pattern can still point at the wrong episode. The script checks the format, not the numbers.

## Running it on a schedule

In Task Scheduler, create a task with a weekly trigger and this action:

- Program: `powershell.exe`
- Arguments: `-NoProfile -ExecutionPolicy Bypass -File "C:\scripts\TVname.ps1" -ScanRoot "D:\TV Shows"`

Task Scheduler's Last Run Result then shows `0x1` when there are files to look at.

## License

[MIT](LICENSE)
