# BLAST ID to Source File Mapper
# Maps sequence IDs back to their original FASTA files and updates BLAST output

Write-Host "BLAST ID to Source File Mapper" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green

# Step 1: Build a mapping of sequence IDs to source files
Write-Host "`nStep 1: Scanning FASTA files to build ID mapping..."

$idToFileMap = @{}
$fastaFiles = Get-ChildItem *.fasta, *.fa, *.fas

foreach ($file in $fastaFiles) {
    Write-Host "  Scanning: $($file.Name)" -ForegroundColor Yellow
    
    $lines = Get-Content $file.FullName
    $sequenceCount = 0
    
    foreach ($line in $lines) {
        if ($line.StartsWith('>')) {
            # Extract the ID (everything after > until first space)
            $id = ($line -replace '^>', '').Split()[0]
            
            # Get filename without extension and remove "_10reads" suffix if present
            $fileName = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
            $fileName = $fileName -replace '_10reads

Write-Host "`nTotal mapped IDs: $($idToFileMap.Count)" -ForegroundColor Cyan

if ($idToFileMap.Count -eq 0) {
    Write-Host "No sequence IDs found! Check your FASTA files." -ForegroundColor Red
    exit
}

# Step 2: Update the BLAST output file
$blastFile = "output_formatted.txt"
if (-not (Test-Path $blastFile)) {
    $blastFile = Read-Host "`nBLAST file 'output_formatted.txt' not found. Enter filename"
    if (-not (Test-Path $blastFile)) {
        Write-Host "File not found: $blastFile" -ForegroundColor Red
        exit
    }
}

Write-Host "`nStep 2: Updating BLAST output file: $blastFile"

$outputFile = $blastFile -replace '\.txt$', '_with_sources.txt'
$lines = Get-Content $blastFile
$updatedLines = @()
$mappedCount = 0
$unmappedCount = 0

foreach ($line in $lines) {
    # Skip empty lines or headers
    if ($line.Trim() -eq "" -or $line -match "^BLAST|^Results|^=+|^-+") {
        $updatedLines += $line
        continue
    }
    
    # Split by underscore (your delimiter)
    $columns = $line -split "_"
    
    if ($columns.Count -ge 7) {
        $originalId = $columns[0]
        
        # Look up the source file for this ID
        if ($idToFileMap.ContainsKey($originalId)) {
            $sourceFile = $idToFileMap[$originalId]
            # Replace the ID with "SourceFile|OriginalId"
            $columns[0] = "${sourceFile}|${originalId}"
            $mappedCount++
            Write-Host "  Mapped: $originalId -> $sourceFile" -ForegroundColor Green
        } else {
            $unmappedCount++
            Write-Host "  Warning: No source found for ID: $originalId" -ForegroundColor Yellow
            # Keep original ID but add "Unknown" prefix
            $columns[0] = "Unknown|${originalId}"
        }
        
        # Rejoin with underscores
        $updatedLine = $columns -join "_"
        $updatedLines += $updatedLine
    } else {
        # Keep non-BLAST lines as-is
        $updatedLines += $line
    }
}

# Write the updated file
$updatedLines | Out-File -FilePath $outputFile -Encoding UTF8

Write-Host "`nStep 3: Results Summary" -ForegroundColor Green
Write-Host "  Successfully mapped: $mappedCount IDs" -ForegroundColor Green
Write-Host "  Unmapped IDs: $unmappedCount" -ForegroundColor $(if ($unmappedCount -gt 0) {"Yellow"} else {"Green"})
Write-Host "  Updated file saved as: $outputFile" -ForegroundColor Cyan

Write-Host "`nNow your BLAST results show:" -ForegroundColor White
Write-Host "  Column 1: SourceFileName|SequenceID" -ForegroundColor White
Write-Host "  You'll know exactly which file each BLAST hit came from!" -ForegroundColor White

# Show a sample of the updated results
Write-Host "`nSample of updated results:" -ForegroundColor Gray
$sampleLines = $updatedLines | Where-Object {$_ -match "_"} | Select-Object -First 3
foreach ($sample in $sampleLines) {
    Write-Host "  $sample" -ForegroundColor Gray
}, ''
            
            # Map this ID to the cleaned source file name
            $idToFileMap[$id] = $fileName
            $sequenceCount++
            
            Write-Host "    Found ID: $id -> $fileName" -ForegroundColor Gray
        }
    }
    
    Write-Host "  Found $sequenceCount sequences in $($file.Name)" -ForegroundColor White
}

Write-Host "`nTotal mapped IDs: $($idToFileMap.Count)" -ForegroundColor Cyan

if ($idToFileMap.Count -eq 0) {
    Write-Host "No sequence IDs found! Check your FASTA files." -ForegroundColor Red
    exit
}

# Step 2: Update the BLAST output file
$blastFile = "output_formatted.txt"
if (-not (Test-Path $blastFile)) {
    $blastFile = Read-Host "`nBLAST file 'output_formatted.txt' not found. Enter filename"
    if (-not (Test-Path $blastFile)) {
        Write-Host "File not found: $blastFile" -ForegroundColor Red
        exit
    }
}

Write-Host "`nStep 2: Updating BLAST output file: $blastFile"

$outputFile = $blastFile -replace '\.txt$', '_with_sources.txt'
$lines = Get-Content $blastFile
$updatedLines = @()
$mappedCount = 0
$unmappedCount = 0

foreach ($line in $lines) {
    # Skip empty lines or headers
    if ($line.Trim() -eq "" -or $line -match "^BLAST|^Results|^=+|^-+") {
        $updatedLines += $line
        continue
    }
    
    # Split by underscore (your delimiter)
    $columns = $line -split "_"
    
    if ($columns.Count -ge 7) {
        $originalId = $columns[0]
        
        # Look up the source file for this ID
        if ($idToFileMap.ContainsKey($originalId)) {
            $sourceFile = $idToFileMap[$originalId]
            # Replace the ID with "SourceFile|OriginalId"
            $columns[0] = "${sourceFile}|${originalId}"
            $mappedCount++
            Write-Host "  Mapped: $originalId -> $sourceFile" -ForegroundColor Green
        } else {
            $unmappedCount++
            Write-Host "  Warning: No source found for ID: $originalId" -ForegroundColor Yellow
            # Keep original ID but add "Unknown" prefix
            $columns[0] = "Unknown|${originalId}"
        }
        
        # Rejoin with underscores
        $updatedLine = $columns -join "_"
        $updatedLines += $updatedLine
    } else {
        # Keep non-BLAST lines as-is
        $updatedLines += $line
    }
}

# Write the updated file
$updatedLines | Out-File -FilePath $outputFile -Encoding UTF8

Write-Host "`nStep 3: Results Summary" -ForegroundColor Green
Write-Host "  Successfully mapped: $mappedCount IDs" -ForegroundColor Green
Write-Host "  Unmapped IDs: $unmappedCount" -ForegroundColor $(if ($unmappedCount -gt 0) {"Yellow"} else {"Green"})
Write-Host "  Updated file saved as: $outputFile" -ForegroundColor Cyan

Write-Host "`nNow your BLAST results show:" -ForegroundColor White
Write-Host "  Column 1: SourceFileName|SequenceID" -ForegroundColor White
Write-Host "  You'll know exactly which file each BLAST hit came from!" -ForegroundColor White

# Show a sample of the updated results
Write-Host "`nSample of updated results:" -ForegroundColor Gray
$sampleLines = $updatedLines | Where-Object {$_ -match "_"} | Select-Object -First 3
foreach ($sample in $sampleLines) {
    Write-Host "  $sample" -ForegroundColor Gray
}