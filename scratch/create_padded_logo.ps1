Add-Type -AssemblyName System.Drawing
$orig = [System.Drawing.Bitmap]::FromFile('d:\AttendanceNew\assets\icon\app_logo.png')
$canvas = New-Object System.Drawing.Bitmap(1024, 1024)
$g = [System.Drawing.Graphics]::FromImage($canvas)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

# Target size: 65% of 1024 = ~666px
$targetWidth = [int]($orig.Width * 0.65)
$targetHeight = [int]($orig.Height * 0.65)
$offsetX = [int]((1024 - $targetWidth) / 2)
$offsetY = [int]((1024 - $targetHeight) / 2)

$g.DrawImage($orig, $offsetX, $offsetY, $targetWidth, $targetHeight)

$canvas.Save('d:\AttendanceNew\assets\icon\app_logo_foreground.png', [System.Drawing.Imaging.ImageFormat]::Png)

$g.Dispose()
$canvas.Dispose()
$orig.Dispose()
Write-Host "Created app_logo_foreground.png with 65% scale padding."
