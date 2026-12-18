<#
.SYNOPSIS
    Downloads and installs a set of Windows forensic tools into <Desktop>\Tools.

.DESCRIPTION
    Automatically installs:
      - Eric Zimmerman's Tools (via Get-ZimmermanTools)
      - RegRipper 3.0 and RegRipper 4.0
      - Sysinternals Suite
      - PhotoRec (TestDisk package)
      - NirSoft BrowsingHistoryView
      - Thumbs Viewer
      - Thumbcache Viewer

    These vendors require a registration form or host files on MEGA, so they
    cannot be downloaded by script. The script makes their folders and opens
    their download pages for you:
      - KAPE (Kroll form)
      - FTK Imager (Exterro form)
      - Arsenal Image Mounter (MEGA links)

.PARAMETER SkipManual
    Do not open the browser pages for the manual-download tools.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\Install-ForensicTools.ps1
#>
[CmdletBinding()]
param(
    [switch]$SkipManual
)

$ErrorActionPreference = 'Stop'
$ProgressPreference    = 'SilentlyContinue'   # makes Invoke-WebRequest much faster on PS 5.1
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Resolves the real Desktop, including OneDrive-redirected Desktops
$Desktop   = [Environment]::GetFolderPath('Desktop')
$ToolsRoot = Join-Path $Desktop 'Tools'
$Downloads = Join-Path $ToolsRoot '_downloads'
New-Item -ItemType Directory -Force -Path $ToolsRoot, $Downloads | Out-Null

$Results = [System.Collections.Generic.List[object]]::new()

function Write-Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }

function Get-File {
    param([string]$Url, [string]$OutFile)
    Write-Host "    Downloading $Url"
    Invoke-WebRequest -Uri $Url -OutFile $OutFile -UseBasicParsing -UserAgent 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'
    Unblock-File -Path $OutFile
}

function Install-Zip {
    param([string]$Name, [string]$Url, [string]$Folder)
    Write-Step $Name
    try {
        $dest = Join-Path $ToolsRoot $Folder
        $zip  = Join-Path $Downloads ([IO.Path]::GetFileName(([Uri]$Url).AbsolutePath))
        Get-File -Url $Url -OutFile $zip
        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        Expand-Archive -Path $zip -DestinationPath $dest -Force
        Get-ChildItem -Path $dest -Recurse -File | Unblock-File
        Write-Host "    Installed to $dest" -ForegroundColor Green
        $Results.Add([pscustomobject]@{ Tool = $Name; Status = 'Installed'; Location = $dest })
    }
    catch {
        Write-Warning "    $Name failed: $($_.Exception.Message)"
        $Results.Add([pscustomobject]@{ Tool = $Name; Status = 'FAILED'; Location = $_.Exception.Message })
    }
}

function Get-GitHubAssetUrl {
    param([string]$Repo, [string]$Pattern)
    $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -UseBasicParsing `
                             -Headers @{ 'User-Agent' = 'PowerShell' }
    ($rel.assets | Where-Object name -like $Pattern | Select-Object -First 1).browser_download_url
}

# ---------------------------------------------------------------------------
# Eric Zimmerman's Tools
# ---------------------------------------------------------------------------
Write-Step "Eric Zimmerman's Tools"
try {
    $ezDir = Join-Path $ToolsRoot 'ZimmermanTools'
    $ezZip = Join-Path $Downloads 'Get-ZimmermanTools.zip'
    New-Item -ItemType Directory -Force -Path $ezDir | Out-Null
    Get-File -Url 'https://download.ericzimmermanstools.com/Get-ZimmermanTools.zip' -OutFile $ezZip
    Expand-Archive -Path $ezZip -DestinationPath $ezDir -Force
    $ezScript = Join-Path $ezDir 'Get-ZimmermanTools.ps1'
    Unblock-File $ezScript
    # Run in a child process so its own settings and exit don't affect this script
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $ezScript -Dest $ezDir
    Get-ChildItem -Path $ezDir -Recurse -File | Unblock-File
    Write-Host "    Installed to $ezDir" -ForegroundColor Green
    Write-Host "    Note: most EZ tools need the .NET 9 Desktop Runtime: https://dotnet.microsoft.com/download/dotnet/9.0" -ForegroundColor Yellow
    $Results.Add([pscustomobject]@{ Tool = "Eric Zimmerman's Tools"; Status = 'Installed'; Location = $ezDir })
}
catch {
    Write-Warning "    Zimmerman Tools failed: $($_.Exception.Message)"
    $Results.Add([pscustomobject]@{ Tool = "Eric Zimmerman's Tools"; Status = 'FAILED'; Location = $_.Exception.Message })
}

# ---------------------------------------------------------------------------
# Direct-download tools
# ---------------------------------------------------------------------------
Install-Zip -Name 'RegRipper 3.0' -Folder 'RegRipper3.0' `
    -Url 'https://github.com/keydet89/RegRipper3.0/archive/refs/heads/master.zip'

Install-Zip -Name 'RegRipper 4.0' -Folder 'RegRipper4.0' `
    -Url 'https://github.com/keydet89/RegRipper4.0/archive/refs/heads/main.zip'

Install-Zip -Name 'Sysinternals Suite' -Folder 'SysinternalsSuite' `
    -Url 'https://download.sysinternals.com/files/SysinternalsSuite.zip'

Install-Zip -Name 'PhotoRec (TestDisk 7.2)' -Folder 'PhotoRec' `
    -Url 'https://www.cgsecurity.org/testdisk-7.2.win64.zip'

Install-Zip -Name 'NirSoft BrowsingHistoryView' -Folder 'BrowsingHistoryView' `
    -Url 'https://www.nirsoft.net/utils/browsinghistoryview-x64.zip'

# Thumbs Viewer / Thumbcache Viewer: latest GitHub release, 64-bit build
foreach ($t in @(
    @{ Name = 'Thumbs Viewer';     Repo = 'thumbsviewer/thumbsviewer';         Asset = 'thumbs_viewer_64.zip';     Folder = 'ThumbsViewer' },
    @{ Name = 'Thumbcache Viewer'; Repo = 'thumbcacheviewer/thumbcacheviewer'; Asset = 'thumbcache_viewer_64.zip'; Folder = 'ThumbcacheViewer' }
)) {
    try {
        $url = Get-GitHubAssetUrl -Repo $t.Repo -Pattern $t.Asset
        if (-not $url) { throw "Release asset $($t.Asset) not found" }
        Install-Zip -Name $t.Name -Url $url -Folder $t.Folder
    }
    catch {
        Write-Warning "    $($t.Name) failed: $($_.Exception.Message)"
        $Results.Add([pscustomobject]@{ Tool = $t.Name; Status = 'FAILED'; Location = $_.Exception.Message })
    }
}

# ---------------------------------------------------------------------------
# Tools that need a manual download (registration form or MEGA)
# ---------------------------------------------------------------------------
$Manual = @(
    @{ Name = 'KAPE';                  Folder = 'KAPE';
       Url  = 'https://www.kroll.com/en/services/cyber-risk/incident-response-litigation-support/kroll-artifact-parser-extractor-kape' }
    @{ Name = 'FTK Imager';            Folder = 'FTKImager';
       Url  = 'https://go.exterro.com/l/43312/2023-05-03/fc4b78' }
    @{ Name = 'Arsenal Image Mounter'; Folder = 'ArsenalImageMounter';
       Url  = 'https://arsenalrecon.com/downloads' }
)

Write-Step 'Manual downloads'
foreach ($m in $Manual) {
    $dir = Join-Path $ToolsRoot $m.Folder
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Write-Host "    $($m.Name): download from $($m.Url) and extract/install into $dir" -ForegroundColor Yellow
    if (-not $SkipManual) { Start-Process $m.Url }
    $Results.Add([pscustomobject]@{ Tool = $m.Name; Status = 'MANUAL'; Location = $dir })
}

# ---------------------------------------------------------------------------
# Cleanup and summary
# ---------------------------------------------------------------------------
Remove-Item -Path $Downloads -Recurse -Force -ErrorAction SilentlyContinue

Write-Step 'Summary'
$Results | Format-Table -AutoSize -Wrap
Write-Host "Tools folder: $ToolsRoot" -ForegroundColor Green
Write-Host "Tip: add Microsoft Defender exclusions for $ToolsRoot if any tools are quarantined (NirSoft tools often are)." -ForegroundColor DarkGray
