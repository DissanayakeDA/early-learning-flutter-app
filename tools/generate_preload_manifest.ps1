<#
.SYNOPSIS
Generates and uploads the per-feature asset preload manifests used by
FeatureLoadingScreen (lib/core/widgets/feature_loading_screen.dart).

For each feature, lists every object under its S3 prefixes and writes a JSON
manifest to s3://<bucket>/assets/preload/<feature>.json. The app downloads
that manifest when the kid taps the feature tile and preloads every listed
asset with a percentage progress bar.

Requires the AWS CLI configured with access to the assets bucket.

.EXAMPLE
.\tools\generate_preload_manifest.ps1                 # all features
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

# Feature key -> S3 prefixes whose objects the feature needs. Add an entry
# here (and wrap the feature's entry screen in FeatureLoadingScreen) to give
# a new feature a download gate.
$features = @{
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
            # Skip zero-byte "folder" placeholder objects and the manifests themselves.
            $paths += $json.Contents | Where-Object { $_.Size -gt 0 } | ForEach-Object { $_.Key }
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
    $manifest | ConvertTo-Json -Depth 4 | Out-File $outFile -Encoding utf8
    Write-Host "Wrote $($paths.Count) assets -> $outFile"

    if (-not $DryRun) {
        aws s3 cp $outFile "s3://$Bucket/assets/preload/$key.json" --content-type "application/json" --cache-control "max-age=300"
        Write-Host "Uploaded s3://$Bucket/assets/preload/$key.json"
    }
}
