# BLAST Output Formatter - Adds underscores for Excel delimiting

# Get the input file
$inputFile = Read-Host "Enter the BLAST output filename (or press Enter for 'output.txt')"
if ($inputFile -eq "") {
    $inputFile = "output.txt"
}

if (-not (Test-Path $inputFile)) {
    Write-Host "File '$inputFile' not found!" -ForegroundColor Red
    exit
}

# Create output filename
$outputFile = $inputFile -replace '\.(txt|tsv)$', '_formatted.$1'
if ($outputFile -eq $inputFile) {
    $outputFile = $inputFile + "_formatted.txt"
}

Write-Host "Processing: $inputFile"
Write-Host "Output will be: $outputFile"

# Read all lines
$lines = Get-Content $inputFile

$formattedLines = @()

foreach ($line in $lines) {
    # Skip empty lines
    if ($line.Trim() -eq "") {
        $formattedLines += $line
        continue
    }
    
    # Skip header lines that don't look like BLAST output
    if ($line -match "^BLAST|^Results|^=+|^-+") {
        $formattedLines += $line
        continue
    }
    
    # Split the line by tabs (BLAST output is tab-delimited)
    $columns = $line -split "`t"
    
    if ($columns.Count -ge 7) {
        # Replace underscores in the GI/GB ID (column 1) with dashes
        if ($columns.Count -gt 1) {
            $columns[1] = $columns[1] -replace '_', '-'
        }
        
        # Replace spaces in the description (last column) with dots
        if ($columns.Count -gt 6) {
            $columns[6] = $columns[6] -replace ' ', '.'
        }
        
        # Replace tabs with underscores to create delimited format
        $formattedLine = $columns -join "_"
        $formattedLines += $formattedLine
        
        Write-Host "Processed: $($columns[0])" -ForegroundColor Green
    } else {
        # Keep non-BLAST lines as-is
        $formattedLines += $line
    }
}

# Write to output file
$formattedLines | Out-File -FilePath $outputFile -Encoding UTF8

Write-Host "`nDone! Formatted $($formattedLines.Count) lines"
Write-Host "Output saved to: $outputFile" -ForegroundColor Green
Write-Host "`nNow you can:"
Write-Host "1. Copy the content from $outputFile"
Write-Host "2. Paste into Excel"
Write-Host "3. Use Data > Text to Columns with underscore (_) as delimiter" -ForegroundColor Yellow