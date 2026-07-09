<#
.SYNOPSIS
Generates and uploads the asset preload manifests used by the app's download
screens.

Two kinds of manifest are produced:

  * "all"  -> every object under assets/ (except the manifests themselves).
             Downloaded once by InitialAssetDownloadScreen right after the user
             registers / first signs in on a device, so the whole app works
             offline. This is the important one for the register -> download ->
             home flow.
  * per-feature (e.g. "numeracy") -> the subset a single feature needs, still
             used by FeatureLoadingScreen (lib/core/widgets/feature_loading_screen.dart)
             as a lazy fallback.

For each key, lists every object under its S3 prefixes and writes a JSON
manifest to s3://<bucket>/assets/preload/<key>.json.

Requires the AWS CLI configured with access to the assets bucket.

.EXAMPLE
.\tools\generate_preload_manifest.ps1                 # all + every feature
.\tools\generate_preload_manifest.ps1 -Feature all    # just the whole-app manifest
.\tools\generate_preload_manifest.ps1 -Feature numeracy
.\tools\generate_preload_manifest.ps1 -DryRun         # write locally, no upload

.NOTES
After re-uploading a manifest, invalidate it on CloudFront so devices see the
new list immediately (otherwise it refreshes when the CDN TTL expires):
  aws cloudfront create-invalidation --distribution-id <ID> --paths "/assets/preload/*"
#>
param(
    [string]$Feature,
    [switch]$DryRun,
    [string]$Bucket = "smartbuds-assests-prod"
)

$ErrorActionPreference = "Stop"

# The AWS CLI (Python) encodes its stdout with the Windows ANSI code page
# (cp1252) when the output is piped, so any object key with a non-Latin
# character raises a Unicode encode error and corrupts the JSON that
# ConvertFrom-Json then fails to parse. Force UTF-8 for the CLI and for how
# PowerShell decodes the piped output.
$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"
$OutputEncoding = [System.Text.Encoding]::UTF8
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

# Manifest key -> S3 prefixes whose objects it should list.
#
# "all" fronts the entire assets/ tree (objects under assets/preload/ are
# filtered out below so a manifest never lists itself). It powers the one-time
# whole-app download after registration. Add a per-feature entry here (and wrap
# the feature's entry screen in FeatureLoadingScreen) only if you also want a
# lazy per-feature gate.
$features = @{
    "all" = @(
        "assets/"
    )
    "numeracy" = @(
        "assets/images/math-func/"
    )
    # "stories"      = @("assets/videos/stories/", "assets/images/stories/")
    # "sel"          = @("assets/images/sel/", "assets/audio/sel/")
    # "good_habits"  = @("assets/images/good_habits/", "assets/audio/good_habits/")
}

$outDir = Join-Path $PSScriptRoot "preload-manifests"
New-Item -ItemType Directory -Force $outDir | Out-Null

$selected = if ($Feature) { @($Feature) } else { $features.Keys }

foreach ($key in $selected) {
    if (-not $features.ContainsKey($key)) {
        Write-Error "Unknown feature '$key'. Known: $($features.Keys -join ', ')"
    }

    $paths = @()
    foreach ($prefix in $features[$key]) {
        Write-Host "Listing s3://$Bucket/$prefix ..."
        $json = aws s3api list-objects-v2 --bucket $Bucket --prefix $prefix --output json | ConvertFrom-Json
        if ($null -ne $json.Contents) {
            # Skip zero-byte "folder" placeholder objects and the preload
            # manifests themselves (so "all" never lists assets/preload/*.json).
            $paths += $json.Contents |
                Where-Object { $_.Size -gt 0 -and -not $_.Key.StartsWith("assets/preload/") } |
                ForEach-Object { $_.Key }
        }
    }
    $paths = $paths | Sort-Object -Unique

    if ($paths.Count -eq 0) {
        Write-Warning "No objects found for '$key' - manifest not written."
        continue
    }

    $manifest = [ordered]@{
        feature   = $key
        generated = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        assets    = @($paths)
    }

    $outFile = Join-Path $outDir "$key.json"
    # Write UTF-8 WITHOUT a BOM: Out-File -Encoding utf8 (PS 5.1) prepends a BOM,
    # which Dart's jsonDecode chokes on when the app fetches the manifest.
    $jsonText = $manifest | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText(
        $outFile, $jsonText, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "Wrote $($paths.Count) assets -> $outFile"

    if (-not $DryRun) {
        aws s3 cp $outFile "s3://$Bucket/assets/preload/$key.json" --content-type "application/json" --cache-control "max-age=300"
        Write-Host "Uploaded s3://$Bucket/assets/preload/$key.json"
    }
}
