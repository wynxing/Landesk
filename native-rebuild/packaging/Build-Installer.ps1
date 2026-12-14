[CmdletBinding()]
param(
    [string]$ReleaseDirectory = '',
    [string]$OutputDirectory = '',
    [string]$WallpaperRuntimeRoot = '',
    [switch]$FastCompression
)
$ErrorActionPreference = 'Stop'
[Console]::InputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

$packagingRoot = $PSScriptRoot
$nativeRoot = (Resolve-Path (Join-Path $packagingRoot '..')).Path
$repoRoot = (Resolve-Path (Join-Path $nativeRoot '..')).Path
if (-not $ReleaseDirectory) {
    $ReleaseDirectory = Join-Path $repoRoot 'build-artifacts\native-rebuild\release'
}
$releaseRoot = (Resolve-Path -LiteralPath $ReleaseDirectory -ErrorAction Stop).Path
if (-not $OutputDirectory) {
    $OutputDirectory = Join-Path $repoRoot 'build-artifacts\native-rebuild\installer'
}

$isccCandidates = @(
    $env:LUME_ISCC,
    (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'),
    (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'),
    (Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe')
) | Where-Object { $_ }
$iscc = $isccCandidates | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
if (-not $iscc) {
    $cmd = Get-Command ISCC.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { $iscc = $cmd.Source }
}
if (-not $iscc -or -not (Test-Path -LiteralPath $iscc -PathType Leaf)) {
    throw "Missing Inno Setup 6 compiler (ISCC.exe)."
}

$versionHeader = Get-Content -LiteralPath (Join-Path $nativeRoot 'core\application_settings\application_settings.h') -Raw
$versionMatch = [regex]::Match($versionHeader, 'CurrentVersion\[\]\s*=\s*"([^"]+)"')
if (-not $versionMatch.Success) { throw 'Failed to parse CurrentVersion from application_settings.h' }
$version = $versionMatch.Groups[1].Value
$outputBase = "LandeskSetup-$version"

$stamp = [DateTime]::Now.ToString('yyyyMMdd-HHmmss-fff')
$workRoot = Join-Path $repoRoot ("build-artifacts\native-rebuild\installer-work\$stamp")
$stage = Join-Path $workRoot 'stage'
New-Item -ItemType Directory -Force -Path $stage, $OutputDirectory | Out-Null

try {
    $products = @(
        'LandeskLauncher.exe', 'LandeskShell.exe', 'LandeskGlass.dll', 'LandeskGlass.NOTICE',
        'LandeskMinimizeHost32.exe', 'LandeskMinimizeHost64.exe',
        'LandeskMinimizeHook32.dll', 'LandeskMinimizeHook64.dll',
        'LumeMinimize.NOTICE.md', 'LumeMinimize.SOURCES.md'
    )
    foreach ($name in $products) {
        $src = Join-Path $releaseRoot $name
        if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw "Missing release binary: $src" }
        Copy-Item -LiteralPath $src -Destination (Join-Path $stage $name) -Force
    }

    $shutdownHelper = Join-Path $releaseRoot 'LandeskSetupShutdown.exe'
    if (-not (Test-Path -LiteralPath $shutdownHelper -PathType Leaf)) { throw "Missing shutdown helper: $shutdownHelper" }

    $notificationRoot = Join-Path $releaseRoot 'notification-identity'
    if (Test-Path -LiteralPath (Join-Path $notificationRoot 'AppxManifest.xml') -PathType Leaf) {
        $idDest = Join-Path $stage 'notification-identity'
        New-Item -ItemType Directory -Force -Path (Join-Path $idDest 'Assets'), (Join-Path $stage 'Assets') | Out-Null
        foreach ($rel in @('AppxManifest.xml', 'identity-config.json', 'README.md', 'Identity-Common.ps1',
                           'Register-NotificationIdentity.ps1', 'Remove-NotificationIdentity.ps1',
                           'Assets\Square44x44Logo.png', 'Assets\Square150x150Logo.png', 'Assets\StoreLogo.png')) {
            Copy-Item -LiteralPath (Join-Path $notificationRoot $rel) -Destination (Join-Path $idDest $rel) -Force
        }
        foreach ($asset in @('Square44x44Logo.png', 'Square150x150Logo.png', 'StoreLogo.png')) {
            Copy-Item -LiteralPath (Join-Path $notificationRoot ("Assets\$asset")) -Destination (Join-Path $stage ("Assets\$asset")) -Force
        }
    }

    $taskbarSrc = Join-Path $releaseRoot 'taskbar-runtime'
    if (-not (Test-Path -LiteralPath $taskbarSrc -PathType Container)) { throw "Missing taskbar-runtime: $taskbarSrc" }
    Copy-Item -LiteralPath $taskbarSrc -Destination (Join-Path $stage 'taskbar-runtime') -Recurse -Force

    $uiManifest = Join-Path $releaseRoot 'ui\payload-manifest.txt'
    if (-not (Test-Path -LiteralPath $uiManifest -PathType Leaf)) { throw "Missing UI manifest: $uiManifest" }
    foreach ($rel in Get-Content -LiteralPath $uiManifest) {
        if (-not $rel) { continue }
        $dst = Join-Path $stage ('ui\' + $rel.Replace('/', '\'))
        New-Item -ItemType Directory -Force -Path (Split-Path $dst -Parent) | Out-Null
        Copy-Item -LiteralPath (Join-Path $releaseRoot ('ui\' + $rel.Replace('/', '\'))) -Destination $dst -Force
    }

    Copy-Item -LiteralPath (Join-Path $nativeRoot 'platform\windows\widget_ui\LICENSE') -Destination (Join-Path $stage 'WidgetUI-LICENSE.txt') -Force
    Copy-Item -LiteralPath (Join-Path $nativeRoot 'platform\windows\widget_ui\SOURCES.md') -Destination (Join-Path $stage 'WidgetUI-SOURCES.md') -Force
    Copy-Item -LiteralPath (Join-Path $nativeRoot 'licenses') -Destination (Join-Path $stage 'licenses') -Recurse -Force

    $musicNoticeDir = Join-Path $stage 'licenses\music-online'
    New-Item -ItemType Directory -Force -Path $musicNoticeDir | Out-Null
    foreach ($pair in @{
        'ONLINE_PROVENANCE.md' = 'platform\windows\music_providers\ONLINE_PROVENANCE.md'
        'FOLIA-PLAYBACK-SOURCES.md' = 'platform\windows\music_providers\FOLIA-PLAYBACK-SOURCES.md'
        'NETEASE-API-LICENSE.txt' = 'platform\windows\music_providers\NETEASE-API-LICENSE.txt'
        'miniz-LICENSE.txt' = 'vendor\miniz\LICENSE'
        'miniz-SOURCES.md' = 'vendor\miniz\SOURCES.md'
    }.GetEnumerator()) {
        Copy-Item -LiteralPath (Join-Path $nativeRoot $pair.Value) -Destination (Join-Path $musicNoticeDir $pair.Key) -Force
    }

    if (-not $WallpaperRuntimeRoot) {
        $candidate = Join-Path $repoRoot 'build-artifacts\native-rebuild\wallpaper-runtime'
        if (Test-Path -LiteralPath (Join-Path $candidate 'mpv.exe') -PathType Leaf) { $WallpaperRuntimeRoot = $candidate }
    }
    $mpvStream = Join-Path $releaseRoot 'landesk-mpv-stream.dll'
    if ($WallpaperRuntimeRoot -and (Test-Path -LiteralPath (Join-Path $WallpaperRuntimeRoot 'mpv.exe') -PathType Leaf)) {
        $wpDst = Join-Path $stage 'wallpaper-runtime'
        New-Item -ItemType Directory -Force -Path $wpDst | Out-Null
        Copy-Item -LiteralPath (Join-Path $WallpaperRuntimeRoot 'mpv.exe') -Destination (Join-Path $wpDst 'mpv.exe') -Force
        if (Test-Path -LiteralPath (Join-Path $WallpaperRuntimeRoot 'd3dcompiler_43.dll') -PathType Leaf) {
            Copy-Item -LiteralPath (Join-Path $WallpaperRuntimeRoot 'd3dcompiler_43.dll') -Destination (Join-Path $wpDst 'd3dcompiler_43.dll') -Force
        }
        if (Test-Path -LiteralPath $mpvStream -PathType Leaf) {
            Copy-Item -LiteralPath $mpvStream -Destination (Join-Path $wpDst 'landesk-mpv-stream.dll') -Force
        }
        'Landesk optional mpv fallback runtime' | Set-Content -LiteralPath (Join-Path $wpDst 'VALIDATION-ONLY.txt') -Encoding utf8
    }

    $notes = Join-Path $stage 'AcceptanceNotes.txt'
    Copy-Item -LiteralPath (Join-Path $packagingRoot 'AcceptanceNotes-seven-features.txt') -Destination $notes -Force
    $commit = (& git -C $repoRoot rev-parse HEAD 2>$null)
    if ($commit) { Add-Content -LiteralPath $notes -Value ("`r`nSource: " + $commit) -Encoding utf8 }
    Add-Content -LiteralPath $notes -Value 'notification-identity=metadata-only-not-user-ready' -Encoding utf8

    $iss = Join-Path $packagingRoot 'LandeskSetup.iss'
    $icon = Join-Path $packagingRoot 'lume.ico'
    $isccArgs = @(
        "/DSourceDir=$stage",
        "/DOutputDir=$OutputDirectory",
        "/DOutputBaseFilename=$outputBase",
        "/DIconFile=$icon",
        "/DShutdownHelperFile=$shutdownHelper",
        '/DNotificationIdentityPackageSha256='
    )
    if ($FastCompression) { $isccArgs += '/DLumeParallelCompression=1' }
    $isccArgs += $iss
    & $iscc @isccArgs
    if ($LASTEXITCODE -ne 0) { throw "ISCC failed with exit code $LASTEXITCODE" }

    $exePath = Join-Path $OutputDirectory ($outputBase + '.exe')
    if (-not (Test-Path -LiteralPath $exePath -PathType Leaf)) { throw "Missing built installer: $exePath" }
    $info = Get-Item -LiteralPath $exePath
    $hash = (Get-FileHash -LiteralPath $exePath -Algorithm SHA256).Hash.ToLowerInvariant()
    Write-Output ("INSTALLER_PATH=" + $exePath)
    Write-Output ("INSTALLER_SIZE=" + $info.Length)
    Write-Output ("INSTALLER_SHA256=" + $hash)
    "$hash  $outputBase.exe" | Set-Content -LiteralPath ($exePath + '.sha256.txt') -Encoding ascii
} finally {
    if (Test-Path -LiteralPath $workRoot) {
        Remove-Item -LiteralPath $workRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
