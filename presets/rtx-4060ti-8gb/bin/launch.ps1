# Starts the game with the program in this folder, in its window, and waits for it to end. Started by
# series-x.cmd (the game sees an Xbox Series X) and series-s.cmd (which passes -SeriesS); both hand on
# -Intro, which keeps the game's intro video.
#
# The game's folder is read from game-dir.txt (configure.cmd writes it), the frame-rate cap and the
# stream budget from options.ini, both in the package's folder, at each launch. The shader cache, the
# game's saves and settings, and the log stay there too: cache\, data\, logs\play.log (written anew at
# each launch).
param([switch]$Intro, [switch]$SeriesS, [string]$Resolution = '', [string]$DefaultStreamBudget = '')
$ErrorActionPreference = 'Stop'
$bin = $PSScriptRoot
$here = Split-Path -Parent $bin

$gameFile = Join-Path $here 'game-dir.txt'
if (-not (Test-Path $gameFile)) { throw 'no game-dir.txt: run configure.cmd first' }
$gameDir = (Get-Content $gameFile -TotalCount 1).Trim()
$title = Join-Path $gameDir 'game_scarlett_master.exe'
if (-not (Test-Path $title)) { throw "no game at ${title}: run configure.cmd again" }

# options.ini: `key = value` lines, `;` starts a comment. A key left out keeps the value below.
$ini = Join-Path $here 'options.ini'
$opt = @{ frame_rate = '60'; stream_budget = 'default' }
if (Test-Path $ini) {
    foreach ($line in Get-Content $ini) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if (-not $t) { continue }
        $k, $v = $t -split '=', 2 | ForEach-Object { $_.Trim().ToLowerInvariant() }
        if ($null -eq $v -or -not $opt.ContainsKey($k)) { throw "${ini}: not an option: $line" }
        $opt[$k] = $v
    }
}
if ($opt['frame_rate'] -notin '30', '40', '60') {
    throw "${ini}: frame_rate is 30, 40 or 60, not $($opt['frame_rate'])"
}
if ($opt['stream_budget'] -notmatch '^(default|[1-9][0-9]{0,6})$') {
    throw "${ini}: stream_budget is default or a number of MB (as 2000), not $($opt['stream_budget'])"
}
if ($DefaultStreamBudget -and $DefaultStreamBudget -notmatch '^[1-9][0-9]{0,6}$') {
    throw "DefaultStreamBudget must be a number of MB (as 2200), not $DefaultStreamBudget"
}
$effectiveStreamBudget = if ($opt['stream_budget'] -ne 'default') {
    $opt['stream_budget']
} elseif ($DefaultStreamBudget) {
    $DefaultStreamBudget
} else {
    'default'
}

# Only these switches: none taken over from the shell this is started in.
Get-ChildItem env:LARP_* | ForEach-Object { Remove-Item "env:$($_.Name)" }
$env:LARP_CACHE_DIR = Join-Path $here 'cache'
$env:LARP_DATA_DIR = Join-Path $here 'data'
$env:LARP_FRAME_RATE = $opt['frame_rate']
$env:LARP_DLSS_PATH = Join-Path $bin 'dlss'
$env:LARP_FSR_PATH = Join-Path $bin 'fsr'
$env:LARP_TRAINER = '1'

# Mando GameSir (distribucion Xbox / XInput) - cambiar LARP_CONTROLS a 'auto' si usas teclado+mouse
$env:LARP_CONTROLS = 'pad'
$env:LARP_PROMPTS = 'xbox'
$env:LARP_DS_TRIGGERS = '0'

# Pantalla: Borderless Fullscreen 1080p 144Hz (y resolucion explicita si el lanzador la pasa)
$env:LARP_DISPLAY_MODE = 'borderless'
if ($Resolution) { $env:LARP_RESOLUTION = $Resolution }

# Optimizaciones RTX 4060 Ti 8GB + Ryzen 5 7600 + 32GB DDR5 + SSD SATA
$env:LARP_DSTORAGE_CACHE_GB = '16'
$env:LARP_DSTORAGE_STAGING_MB = '64'
$env:LARP_PIPELINE_WAIT_MS = '8'
$env:LARP_KEEP_WORLD_LOAD = '1'
$env:LARP_AUDIO_LOCK = '1'
$env:LARP_KEPT_MIPS_MB = '256'
$env:LARP_DESCRIPTOR_STRIPES = '1'
# Optional: uncomment to enable MFGUnlocker (DLSS FG on RTX 30-series) or HDR10 output:
# $env:LARP_MFG_UNLOCKER = '1'
# $env:LARP_HDR = '1'

$logs = Join-Path $here 'logs'
New-Item -ItemType Directory -Force $env:LARP_CACHE_DIR, $env:LARP_DATA_DIR, $logs | Out-Null
$log = Join-Path $logs 'play.log'
Set-Location $here
$args_ = @('run', "`"$title`"", '--execute')
if ($SeriesS) { $args_ += @('--console', 'series-s') }
if ($effectiveStreamBudget -ne 'default') { $args_ += @('--stream-budget', $effectiveStreamBudget) }
$args_ += '--'
if (-not $Intro) { $args_ += '-skipToIIS' }
# LarpCity build line
$buildFile = Join-Path $here 'BUILD.txt'
if (Test-Path -LiteralPath $buildFile) { Write-Host ((Get-Content -LiteralPath $buildFile -TotalCount 1) + ' - official builds: github.com/larpcity/larp/releases') }
$resLabel = if ($Resolution) { $Resolution } else { 'console default' }
Write-Host "game: $title, as an Xbox Series $(if ($SeriesS) { 'S' } else { 'X' }) ($resLabel)"
Write-Host "options.ini: $($opt['frame_rate']) frames a second, stream budget $effectiveStreamBudget"
Write-Host "log:  $log"
$p = Start-Process -FilePath (Join-Path $bin 'larp.exe') -ArgumentList $args_ -NoNewWindow -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$null = $p.Handle
$p.WaitForExit()
Get-Content "$log.err" | Add-Content $log
Remove-Item -LiteralPath "$log.err"
Write-Host "exit $($p.ExitCode)"
exit $p.ExitCode
