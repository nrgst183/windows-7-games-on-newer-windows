<#
.SYNOPSIS
Patches your own copy of the Windows 7 games for high refresh rates, display scaling and Windows 10/11,
and installs them if you want.

.PARAMETER Source
Your original 64-bit Windows 7 games, in any of these forms. They are only read, never changed.
  - a Windows 7 ISO (needs 7-Zip)
  - a folder with the games, in subfolders or all together
  - one or more of the game .exe files (their .dll files and language folder must be next to them)
Without it, the "Original Games" folder next to this script is used.

.PARAMETER Destination
Where the patched games go. Default: a "Microsoft Games" folder next to this script.

.PARAMETER Install
Also install the patched games, with Start menu shortcuts. Windows asks for administrator rights.

.EXAMPLE
.\Patch-Win7Games.ps1 "D:\Win7_SP1_x64.iso" -Install

.EXAMPLE
.\Patch-Win7Games.ps1 "D:\OldPC\Program Files\Microsoft Games"
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)][string[]]$Source,
    [string]$Destination,
    [switch]$Install
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Destination) { $Destination = Join-Path $here 'Microsoft Games' }
$Destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination).TrimEnd('\')
if (-not $Source) { $Source = @(Join-Path $here 'Original Games') }

# The .dll files each game cannot run without.
$needs = @{
    'Solitaire.exe' = @('CardGames.dll'); 'FreeCell.exe' = @('CardGames.dll'); 'SpiderSolitaire.exe' = @('CardGames.dll')
    'Hearts.exe' = @('CardGames.dll'); 'Chess.exe' = @('Chess.dll'); 'Mahjong.exe' = @('Mahjong.dll')
    'MineSweeper.exe' = @('MineSweeper.dll'); 'PurblePlace.exe' = @('PurblePlace.dll', 'PurblePlace2.dll')
}

function Get-Sha256([byte[]]$Data) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { [BitConverter]::ToString($sha.ComputeHash($Data)).Replace('-', '') } finally { $sha.Dispose() }
}

function Find-SevenZip {
    $cmd = Get-Command 7z.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    foreach ($root in $env:ProgramFiles, ${env:ProgramFiles(x86)}) {
        if ($root) { $p = Join-Path $root '7-Zip\7z.exe'; if (Test-Path -LiteralPath $p) { return $p } }
    }
    throw 'Reading an ISO needs 7-Zip (https://www.7-zip.org). Install it, or point -Source at a folder with the games.'
}

# Copies the games out of the ISO into $To and returns the folder they are in.
function Expand-FromIso([string]$Iso, [string]$To) {
    $7z = Find-SevenZip
    $wasMounted = (Get-DiskImage -ImagePath $Iso).Attached
    if (-not $wasMounted) { Mount-DiskImage -ImagePath $Iso -Access ReadOnly | Out-Null }
    try {
        $letter = (Get-DiskImage -ImagePath $Iso | Get-Volume).DriveLetter
        if (-not $letter) { throw 'Windows did not give the ISO a drive letter.' }
        $wim = $null
        foreach ($n in 'install.wim', 'install.esd') { $p = "${letter}:\sources\$n"; if (Test-Path -LiteralPath $p) { $wim = $p; break } }
        if (-not $wim) { throw 'No sources\install.wim in this ISO. A 64-bit Windows 7 ISO is needed.' }
        Write-Host 'Looking for the games in the Windows image...'
        $hits = @(& $7z l -ba -slt $wim '-ir!Solitaire.exe' | Where-Object { $_ -match '^Path = (.*)Program Files\\Microsoft Games\\Solitaire\\Solitaire\.exe$' } |
            ForEach-Object { $_ -replace '^Path = (.*)Program Files\\Microsoft Games\\Solitaire\\Solitaire\.exe$', '$1' })
        if (-not $hits) { throw 'The games are not in this ISO.' }
        $prefix = $hits[-1]   # the last edition in the image has the most games
        Write-Host 'Copying the original games...'
        & $7z x -y -bso0 -bsp0 "-o$To" $wim "${prefix}Program Files\Microsoft Games" "${prefix}Windows\System32\CardGames.dll"
        if ($LASTEXITCODE) { throw "7-Zip failed with code $LASTEXITCODE." }
        return (Join-Path $To "${prefix}Program Files\Microsoft Games")
    } finally {
        if (-not $wasMounted) { Dismount-DiskImage -ImagePath $Iso | Out-Null }
    }
}

$temp = $null
$done = 0; $problems = 0
try {
    # Every file that was handed over, as one list to pick from.
    $found = @()
    foreach ($item in $Source) {
        $path = (Resolve-Path -LiteralPath $item).ProviderPath
        if (Test-Path -LiteralPath $path -PathType Container) {
            $inside = Join-Path $path 'Program Files\Microsoft Games'
            $system = Join-Path $path 'Windows\System32\CardGames.dll'
            if (Test-Path -LiteralPath $inside) {
                $found += Get-ChildItem -LiteralPath $inside -Recurse -File
                if (Test-Path -LiteralPath $system) { $found += Get-Item -LiteralPath $system }
            } else {
                $found += Get-ChildItem -LiteralPath $path -Recurse -File
                $system = Join-Path $path '..\..\Windows\System32\CardGames.dll'
                if (Test-Path -LiteralPath $system) { $found += Get-Item -LiteralPath $system }
            }
        } elseif ($path -like '*.iso') {
            if (-not $temp) {
                $temp = Join-Path ([IO.Path]::GetTempPath()) ('win7games-' + [Guid]::NewGuid().ToString('N'))
                New-Item -ItemType Directory -Path $temp | Out-Null
            }
            Expand-FromIso $path $temp | Out-Null
            $found += Get-ChildItem -LiteralPath $temp -Recurse -File
        } elseif ($path -like '*.exe') {
            # Only this game, with whatever lies next to it.
            $folder = Split-Path -Parent $path
            $found += Get-Item -LiteralPath $path
            $found += Get-ChildItem -LiteralPath $folder -File | Where-Object { $_.Extension -eq '.dll' }
            $found += Get-ChildItem -LiteralPath $folder -Directory | ForEach-Object { Get-ChildItem -LiteralPath $_.FullName -File -Filter *.mui }
        } else { throw "Not an ISO, a folder or an .exe file: $path" }
    }
    # Never take the output folder for the originals.
    $found = @($found | Where-Object { -not $_.FullName.StartsWith($Destination + '\', [StringComparison]::OrdinalIgnoreCase) })

    foreach ($file in Get-ChildItem -LiteralPath (Join-Path $here 'patches') -Filter *.json | Sort-Object Name) {
        $patch = [IO.File]::ReadAllText($file.FullName) | ConvertFrom-Json
        $name = $patch.folder
        $candidates = @($found | Where-Object { $_.Name -eq $patch.file })
        if (-not $candidates) { continue }

        $exe = $null; $new = $null; $already = $false
        foreach ($c in $candidates) {
            $old = [IO.File]::ReadAllBytes($c.FullName)
            $hash = Get-Sha256 $old
            if ($hash -eq $patch.originalSha256) {
                $exe = $c; $already = $false
                $new = New-Object byte[] $patch.patchedSize
                [Array]::Copy($old, $new, $old.Length)
                foreach ($change in $patch.changes) {
                    for ($i = 0; $i -lt $change.bytes.Length; $i += 2) { $new[$change.offset + $i / 2] = [Convert]::ToByte($change.bytes.Substring($i, 2), 16) }
                }
                if ((Get-Sha256 $new) -ne $patch.patchedSha256) { throw "${name}: the result is not what it should be. Nothing was written for this game." }
                break
            }
            if ($hash -eq $patch.patchedSha256 -and -not $exe) { $exe = $c; $new = $old; $already = $true }
        }
        if (-not $exe) { Write-Warning "${name}: not the original 64-bit Windows 7 file, skipped."; $problems++; continue }

        # Take the files that belong to it, nearest to the .exe first.
        $dir = $exe.DirectoryName
        $dlls = @(); $missing = @()
        foreach ($n in $needs[$patch.file]) {
            $d = @($found | Where-Object { $_.Name -eq $n } | Sort-Object { if ($_.DirectoryName -eq $dir) { 0 } else { 1 } }) | Select-Object -First 1
            if ($d) { $dlls += $d } else { $missing += $n }
        }
        $muis = @($found | Where-Object { $_.Name -eq "$($patch.file).mui" -and $_.Directory.Parent.FullName -eq $dir })
        if (-not $muis) { $muis = @($found | Where-Object { $_.Name -eq "$($patch.file).mui" }) }
        if (-not $muis) { $missing += "en-US\$($patch.file).mui (or your language)" }
        if ($missing) { Write-Warning "${name}: skipped, these files are missing too: $($missing -join ', ')"; $problems++; continue }

        $to = Join-Path $Destination $name
        New-Item -ItemType Directory -Force -Path $to | Out-Null
        foreach ($d in $dlls) { Copy-Item -LiteralPath $d.FullName -Destination $to -Force }
        foreach ($m in $muis) {
            $langTo = Join-Path $to $m.Directory.Name
            New-Item -ItemType Directory -Force -Path $langTo | Out-Null
            Copy-Item -LiteralPath $m.FullName -Destination $langTo -Force
        }
        [IO.File]::WriteAllBytes((Join-Path $to $patch.file), $new)
        if ($already) { Write-Host "${name}: was already patched, used as it is" } else { Write-Host "${name}: patched" }
        $done++
    }
    if (-not $done -and -not $problems) { throw 'No Windows 7 games found there. Put them in the "Original Games" folder, or give an ISO, a folder or the .exe files.' }
    if ($done) {
        $installer = Join-Path $Destination 'Install Games.cmd'
        Copy-Item -LiteralPath (Join-Path $here 'installer\Install Games.cmd') -Destination $installer -Force
        Write-Host "`n$done of 8 games are ready in: $Destination"
        if ($Install) {
            Write-Host 'Starting the installer. Windows will ask for administrator rights.'
            Start-Process -FilePath $installer
        } else {
            Write-Host 'Play them from there, or run "Install Games.cmd" in that folder to install them.'
        }
    }
    if ($problems) { Write-Warning "$problems of the games you supplied could not be used, see above." }
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    # Only the folder this run made itself.
    if ($temp -and (Test-Path -LiteralPath $temp)) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
if (-not $done -or $problems) { exit 1 }
exit 0
