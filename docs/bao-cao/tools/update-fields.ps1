# Cập nhật mục lục, danh mục hình/bảng, số trang bằng Word hoặc WPS Writer, rồi xuất PDF.
#   powershell -File update-fields.ps1 -Docx <tệp.docx> [-Pdf <tệp.pdf>]
param([Parameter(Mandatory)][string]$Docx, [string]$Pdf)
$ErrorActionPreference = 'Stop'
$progId = 'Word.Application', 'KWPS.Application' |
  Where-Object { [type]::GetTypeFromProgID($_) } | Select-Object -First 1
if (-not $progId) { throw 'Không tìm thấy Word hoặc WPS Writer.' }
$app = New-Object -ComObject $progId
$others = $app.Documents.Count   # tài liệu người dùng đang mở (nếu dùng chung phiên)
try {
  if ($others -eq 0) { $app.Visible = $false }
  $app.DisplayAlerts = 0
  $doc = $app.Documents.Open((Resolve-Path $Docx).Path)
  # Hai lượt: lượt đầu chèn mục lục làm số trang đổi
  foreach ($pass in 1, 2) {
    $doc.Fields.Update() | Out-Null
    foreach ($toc in $doc.TablesOfContents) { $toc.Update() }
    foreach ($tof in $doc.TablesOfFigures) { $tof.Update() }
    $doc.Repaginate()
  }
  "toc=$($doc.TablesOfContents.Count) tof=$($doc.TablesOfFigures.Count) pages=$($doc.ComputeStatistics(2))"
  $doc.Save()
  if ($Pdf) { $doc.ExportAsFixedFormat($Pdf, 17) }
  $doc.Close($false)
}
finally {
  if ($others -eq 0) { $app.Quit() }
  [Runtime.InteropServices.Marshal]::ReleaseComObject($app) | Out-Null
}
