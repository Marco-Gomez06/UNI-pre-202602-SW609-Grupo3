param([string]$Pptx)
$ErrorActionPreference = "Stop"
$pdf = [System.IO.Path]::ChangeExtension($Pptx, ".pdf")
$app = New-Object -ComObject PowerPoint.Application
try {
  $p = $app.Presentations.Open($Pptx, $true, $false, $false)  # solo lectura, sin ventana
  $p.SaveAs($pdf, 32)  # ppSaveAsPDF
  "Diapositivas: $($p.Slides.Count)"
  $p.Close()
} finally {
  $app.Quit()
  [System.Runtime.InteropServices.Marshal]::ReleaseComObject($app) | Out-Null
}
"PDF: $pdf"
