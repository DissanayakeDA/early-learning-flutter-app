$ErrorActionPreference = "Stop"

$baseDir = "d:\app\early-learning-flutter-app"
$assetsDir = Join-Path $baseDir "assets\images"
$libDir = Join-Path $baseDir "lib"

$groups = [ordered]@{
    "animals_and_behaviors" = @(
        "bear_*.png", "bee*.png", "bird_*.png", "bunny_*.png", "bunny_*.webp", "butterfly*.png", 
        "camel_*.png", "cat_*.png", "caterpillar*.png", "chick_*.png", "cow_*.png", "crab*.png", 
        "cub_*.png", "deer_*.png", "dog_*.png", "elephant*.png", "fish*.png", "lion*.png", 
        "monkey_*.png", "mouse_*.png", "owl_*.png", "panda*.png", "rabbit*.png", "rooster*.png", 
        "snail*.png", "squirrel*.png", "feed_the_fish.png"
    )
    "f7_activities" = @("f7_*.png")
    "home_games" = @(
        "home_*.png", "living_room_*.png", "simple_home_bg.png", "cluttered_room_*.png", 
        "target_bed.png", "target_bookshelf.png", "target_toybox.png", "target_table.png"
    )
    "school_games" = @(
        "school_*.png", "finding_classroom.png", "luminous_classroom*.png", "sl_classroom.png", 
        "playroom_*.png", "empty_desk_with_books.png", "boy_studying.png"
    )
    "market_games" = @(
        "market_*.png", "target_fruit*.png", "target_veg*.png", "fruit_*.png", "veg_*.png", 
        "food-share.png", "food-laugh.png"
    )
    "items_and_objects" = @(
        "item_*.png", "books_item.png", "chalk_*.png", "pencil_*.png", "school_bag_real.png", 
        "blackboard_real.png", "desk_real.png", "real_school_bell.png", "brain_guide.png", 
        "fairy_guide.png", "star.png", "idea_lightbulb.png", "robot.png", "flower.png", 
        "sweets.png", "betel_leaf.png", "kavum.png", "kokis.png", "oil.jpg", "udalla.png", "boy_with_trophy.png"
    )
    "covers_and_bgs" = @(
        "cover_*.png", "hearth.png", "moon.png", "temple.png", "christmas_map_bg.png", 
        "deepawali_map_bg.png", "vesak_lantern_outline.png"
    )
    "onboarding_and_general" = @(
        "onboarding*.svg", "kids_*.webp", "kids_*.jpg", "learning_meadow_*.png", "finger-gym.png", 
        "finger_path_ref.png", "pinch_and_grow.png", "try-again.png", "not-try.png", "happy_*.png", 
        "thinking_boy.jpg", "culture.mp4", "home-bg.svg", "sorting_bg_purple.png"
    )
    "family_members" = @(
        "elders.png", "father.png", "grandfather.png", "mother.png", "sister.png"
    )
}

$replacements = @{}

Write-Host "Categorizing and moving files..."

foreach ($groupName in $groups.Keys) {
    $targetFolder = Join-Path $assetsDir $groupName
    if (-not (Test-Path $targetFolder)) {
        New-Item -ItemType Directory -Path $targetFolder | Out-Null
    }

    $patterns = $groups[$groupName]
    foreach ($pattern in $patterns) {
        $files = Get-ChildItem -Path $assetsDir -Filter $pattern -File
        foreach ($file in $files) {
            $fileName = $file.Name
            $oldRef = "assets/images/$fileName"
            $newRef = "assets/images/$groupName/$fileName"
            
            # Move file
            Move-Item -Path $file.FullName -Destination (Join-Path $targetFolder $fileName) -Force
            
            # Store replacement
            $replacements[$oldRef] = $newRef
            Write-Host "Moved $fileName to $groupName"
        }
    }
}

Write-Host "Total files moved: $($replacements.Count)"

Write-Host "Updating Dart files..."
$dartFiles = Get-ChildItem -Path $libDir -Recurse -Filter "*.dart"

foreach ($file in $dartFiles) {
    $content = Get-Content $file.FullName -Raw
    $changed = $false
    
    foreach ($oldRef in $replacements.Keys) {
        if ($content -match [regex]::Escape($oldRef)) {
            $content = $content -replace [regex]::Escape($oldRef), $replacements[$oldRef]
            $changed = $true
        }
    }
    
    if ($changed) {
        Set-Content -Path $file.FullName -Value $content -NoNewline
        Write-Host "Updated $($file.FullName)"
    }
}

Write-Host "Done!"
