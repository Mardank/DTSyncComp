# PowerShell script to compile LaTeX files and clean up temporary files
# Run this script from the plots_globecom directory

Write-Host "Starting LaTeX compilation and cleanup process..." -ForegroundColor Green

# Define the folders and their LaTeX files
$folders = @(
    @{Name="var_bandwidth"; File="combine_var_bandwidth.tex"},
    @{Name="var_complexity"; File="combine_var_complexity.tex"},
    @{Name="var_compratio_max"; File="combine_var_compratio_max.tex"},
    @{Name="var_div"; File="combine_var_div.tex"},
    @{Name="var_K"; File="combine_var_K.tex"},
    @{Name="var_CDT"; File="combine_var_CDT.tex"}
)

# Function to clean up LaTeX temporary files
function Remove-LaTeXTempFiles {
    param([string]$FolderPath)
    
    $tempExtensions = @("*.aux", "*.log", "*.out", "*.toc", "*.fdb_latexmk", "*.fls", "*.synctex.gz", "*.bbl", "*.blg", "*.nav", "*.snm", "*.vrb")
    
    foreach ($ext in $tempExtensions) {
        $files = Get-ChildItem -Path $FolderPath -Filter $ext -ErrorAction SilentlyContinue
        if ($files) {
            $files | Remove-Item -Force
            Write-Host "  Removed $($files.Count) $ext file(s)" -ForegroundColor Yellow
        }
    }
}

# Process each folder
foreach ($folder in $folders) {
    $folderPath = Join-Path $PWD $folder.Name
    $texFile = Join-Path $folderPath $folder.File
    
    Write-Host "`nProcessing $($folder.Name)..." -ForegroundColor Cyan
    
    if (Test-Path $texFile) {
        # Change to the folder directory
        Push-Location $folderPath
        
        try {
            Write-Host "  Compiling $($folder.File)..." -ForegroundColor White
            
            # Run pdflatex twice for proper cross-references
            $result1 = & pdflatex -interaction=nonstopmode $folder.File 2>&1
            $result2 = & pdflatex -interaction=nonstopmode $folder.File 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "  ✓ Compilation successful!" -ForegroundColor Green
                
                # Clean up temporary files
                Write-Host "  Cleaning up temporary files..." -ForegroundColor White
                Remove-LaTeXTempFiles -FolderPath $folderPath
                
                # Check if PDF was created
                $pdfFile = $folder.File -replace '\.tex$', '.pdf'
                if (Test-Path $pdfFile) {
                    $pdfSize = (Get-Item $pdfFile).Length / 1KB
                    Write-Host "  ✓ PDF created: $pdfFile ($([math]::Round($pdfSize, 2)) KB)" -ForegroundColor Green
                } else {
                    Write-Host "  ⚠ Warning: PDF file not found after compilation" -ForegroundColor Yellow
                }
            } else {
                Write-Host "  ✗ Compilation failed!" -ForegroundColor Red
                Write-Host "  Error output:" -ForegroundColor Red
                Write-Host $result1 -ForegroundColor Red
                Write-Host $result2 -ForegroundColor Red
            }
        }
        catch {
            Write-Host "  ✗ Error during compilation: $($_.Exception.Message)" -ForegroundColor Red
        }
        finally {
            # Return to original directory
            Pop-Location
        }
    } else {
        Write-Host "  ⚠ LaTeX file not found: $texFile" -ForegroundColor Yellow
    }
}

Write-Host "`nCompilation and cleanup process completed!" -ForegroundColor Green
Write-Host "`nSummary of generated PDFs:" -ForegroundColor Cyan

# List all generated PDFs
foreach ($folder in $folders) {
    $folderPath = Join-Path $PWD $folder.Name
    $pdfFile = Join-Path $folderPath ($folder.File -replace '\.tex$', '.pdf')
    
    if (Test-Path $pdfFile) {
        $pdfSize = (Get-Item $pdfFile).Length / 1KB
        Write-Host "  ✓ $($folder.Name)\$($folder.File -replace '\.tex$', '.pdf') ($([math]::Round($pdfSize, 2)) KB)" -ForegroundColor Green
    } else {
        Write-Host "  ✗ $($folder.Name)\$($folder.File -replace '\.tex$', '.pdf') - Not found" -ForegroundColor Red
    }
}

Write-Host "`nPress any key to exit..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
