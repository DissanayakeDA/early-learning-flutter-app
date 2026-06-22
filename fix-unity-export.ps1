# fix-unity-export.ps1
#
# Makes a freshly-replaced android/unityLibrary build inside this Flutter app.
# Run once after dropping in any Unity Android export, then `flutter run`.
# Idempotent (safe to re-run).
#
# Fixes:
#   * unityLibrary/gradle.properties -> point unity.androidNdkPath / androidSdkPath
#     at the Android SDK installed on THIS machine (the export bakes in the paths
#     from whatever machine produced it, e.g. Unity's bundled NDK which isn't here).
#   * unityLibrary/build.gradle -> drop the hard-coded `ndkPath "..."` (so AGP finds
#     the NDK via ndkVersion in the SDK) and any pinned AGP `version '...'` (so it
#     inherits this app's AGP instead of conflicting).
#   * unityLibrary/src/main/AndroidManifest.xml -> strip the LAUNCHER/MAIN intent-filter
#     and set the Unity activity android:exported="false". The export defaults
#     UnityPlayerActivity to a launcher entry, which after manifest merge spawns a
#     SECOND app icon that boots straight into Unity. We embed Unity inside the Flutter
#     activity via flutter_embed_unity, so it must not be independently launchable.
#
# Permanent alternative: install "Android SDK & NDK Tools" for Unity 6000.3.11f1 via
# Unity Hub, then the export's baked-in NDK path is valid and the NDK step is a no-op.

$ErrorActionPreference = 'Stop'
$appDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$gpPath = Join-Path $appDir 'android\unityLibrary\gradle.properties'
$bgPath = Join-Path $appDir 'android\unityLibrary\build.gradle'
$noBom  = New-Object System.Text.UTF8Encoding $false

if (-not (Test-Path $gpPath)) { Write-Error "No export found at $gpPath. Replace android/unityLibrary first."; exit 1 }

$sdkRoot = Join-Path $env:LOCALAPPDATA 'Android\Sdk'

# --- gradle.properties: NDK + SDK paths -> this machine's Android SDK ---
$gp  = [IO.File]::ReadAllText($gpPath)
$ver = ([regex]'(?m)^unity\.androidNdkVersion=(.+)$').Match($gp).Groups[1].Value.Trim()
if (-not $ver) { $ver = '27.2.12479018' }
$sdkNdk = Join-Path $sdkRoot "ndk\$ver"
if (-not (Test-Path (Join-Path $sdkNdk 'source.properties'))) {
    Write-Error "NDK $ver not installed at $sdkNdk. Install it via Android Studio's SDK Manager."
    exit 1
}
$sdkNdkFwd  = ($sdkNdk  -replace '\\','/')
$sdkRootFwd = ($sdkRoot -replace '\\','/')
$gp = [regex]::Replace($gp, '(?m)^unity\.androidNdkPath=.*$', "unity.androidNdkPath=$sdkNdkFwd")
$gp = [regex]::Replace($gp, '(?m)^unity\.androidSdkPath=.*$', "unity.androidSdkPath=$sdkRootFwd")
[IO.File]::WriteAllText($gpPath, $gp, $noBom)
Write-Host "  NDK path -> $sdkNdkFwd"
Write-Host "  SDK path -> $sdkRootFwd"

# --- build.gradle: drop hard-coded ndkPath + any AGP version pin ---
$bg = [IO.File]::ReadAllText($bgPath)
$bg = [regex]::Replace($bg, '(?m)^[ \t]*ndkPath[ \t]+"[^"]*".*$', '    // ndkPath removed by fix-unity-export.ps1 (NDK resolved via ndkVersion + Android SDK)')
$bg = [regex]::Replace($bg, "(id 'com\.android\.(?:application|library)') version '[^']*'", '$1')
[IO.File]::WriteAllText($bgPath, $bg, $noBom)
Write-Host "  build.gradle: ndkPath stripped; AGP version pins removed"

# --- AndroidManifest.xml: kill the duplicate launcher icon ---
$mfPath = Join-Path $appDir 'android\unityLibrary\src\main\AndroidManifest.xml'
if (Test-Path $mfPath) {
    $mf = [IO.File]::ReadAllText($mfPath)
    # Drop any intent-filter that turns UnityPlayerActivity into a launcher entry.
    $mf = [regex]::Replace($mf, '(?s)\s*<intent-filter>(?:(?!</intent-filter>).)*?android\.intent\.category\.LAUNCHER(?:(?!</intent-filter>).)*?</intent-filter>', '')
    # Within the Unity activity tag, flip exported -> false (embedded, not launchable).
    $mf = [regex]::Replace($mf, '<activity\b[^>]*UnityPlayerActivity[^>]*>', {
        param($m) $m.Value -replace 'android:exported="true"', 'android:exported="false"'
    })
    [IO.File]::WriteAllText($mfPath, $mf, $noBom)
    Write-Host "  AndroidManifest: launcher intent-filter removed; Unity activity exported=false"
}

Write-Host ""
Write-Host "Patched. Now run:  flutter run"
