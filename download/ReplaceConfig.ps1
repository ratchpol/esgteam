$Root = "D:\TEST"
$Old = "Insert your old data"
$New = "Insert your new data"
$LogFile = "D:\Log\update_log.txt"

$Extensions = @(
    ".config",
    ".json",
    ".xml",
    ".cs",
    ".txt",
    ".ini",
    ".yml",
    ".yaml"
)

Write-Host "Scanning files in $Root..." -ForegroundColor Cyan
$Files = Get-ChildItem $Root -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $Extensions -contains $_.Extension.ToLower() }

Write-Host "Found $($Files.Count) files to scan. Processing..." -ForegroundColor Yellow

$LogOutput = @()
$LogOutput += "--- Update Log: $(Get-Date) ---"
$LogOutput += "Target Root: $Root"
$LogOutput += "Replacing: $Old -> $New"
$LogOutput += "----------------------------------------"

$UpdatedCount = 0
$CurrentIndex = 0
$TotalFiles = $Files.Count

$Files | ForEach-Object {
    $File = $_.FullName
    $CurrentIndex++

    Write-Progress -Activity "Processing Files" -Status "Checking ($CurrentIndex/$TotalFiles): $File" -PercentComplete (($CurrentIndex / $TotalFiles) * 100)

    try { 
        $Content = [System.IO.File]::ReadAllText($File) 

        if ($Content.Contains($Old)) { 
            $NewContent = $Content.Replace($Old, $New) 

            [System.IO.File]::WriteAllText( 
                $File, 
                $NewContent, 
                [System.Text.UTF8Encoding]::new($false) 
            ) 

            Write-Host "UPDATED: $File" -ForegroundColor Green
            
            $LogOutput += $File
            $UpdatedCount++
        } 
    } 
    catch { 
        Write-Host "ERROR: $File - $($_.Exception.Message)" -ForegroundColor Red
        $LogOutput += "ERROR: $File - $($_.Exception.Message)"
    } 
}

Write-Progress -Completed -Activity "Processing Files"

$LogOutput += "----------------------------------------"
$LogOutput += "Total updated files: $UpdatedCount"
$LogOutput += "--- End Log ---"

$LogDir = Split-Path $LogFile -Parent
if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
}

$LogOutput | Out-File -FilePath $LogFile -Encoding utf8

Write-Host "Done! Log saved to: $LogFile" -ForegroundColor Green

# --- ส่วนที่เพิ่มเข้ามา: สั่งให้ค้างหน้าจอรอจนกว่าจะกดปุ่ม ---
Write-Host ""
Write-Host "Press any key to exit..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
