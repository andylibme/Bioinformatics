# Simple FASTA Sequence Extractor
# Gets 10 longest sequences from each FASTA file

# Find all FASTA files
$files = Get-ChildItem *.fasta, *.fa, *.fas

if ($files.Count -eq 0) {
    Write-Host "No FASTA files found!"
    exit
}

Write-Host "Found $($files.Count) files: $($files.Name -join ', ')"

foreach ($file in $files) {
    Write-Host "`nProcessing: $($file.Name)"
    
    # Read all lines
    $lines = Get-Content $file.FullName
    
    # Parse sequences
    $sequences = @()
    $currentHeader = ""
    $currentSeq = ""
    
    foreach ($line in $lines) {
        if ($line.StartsWith('>')) {
            # Save previous sequence
            if ($currentHeader -ne "" -and $currentSeq -ne "") {
                $sequences += @{
                    Header = $currentHeader
                    Sequence = $currentSeq
                    Length = $currentSeq.Length
                }
            }
            # Start new sequence
            $currentHeader = $line
            $currentSeq = ""
        } else {
            $currentSeq += $line.Trim()
        }
    }
    
    # Don't forget last sequence
    if ($currentHeader -ne "" -and $currentSeq -ne "") {
        $sequences += @{
            Header = $currentHeader
            Sequence = $currentSeq
            Length = $currentSeq.Length
        }
    }
    
    Write-Host "  Found $($sequences.Count) sequences"
    
    if ($sequences.Count -eq 0) {
        Write-Host "  No sequences found, skipping..."
        continue
    }
    
    # Sort by length and take top 10
    $top10 = $sequences | Sort-Object Length -Descending | Select-Object -First 10
    
    # Create output file
    $outputFile = $file.Name -replace '\.(fasta|fa|fas)$', '_10reads.$1'
    
    # Write output
    $output = @()
    foreach ($seq in $top10) {
        $output += $seq.Header
        $output += $seq.Sequence
    }
    
    $output | Out-File -FilePath $outputFile -Encoding ASCII
    
    Write-Host "  Created: $outputFile with $($top10.Count) sequences"
    Write-Host "  Lengths: $($top10.Length -join ', ')"
}