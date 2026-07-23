Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Bitmap]::FromFile('d:\AttendanceNew\assets\icon\app_logo.png')
Write-Host "Width: $($img.Width) Height: $($img.Height)"
Write-Host "Pixel 0,0: $($img.GetPixel(0,0))"
Write-Host "Pixel center: $($img.GetPixel([int]($img.Width/2), [int]($img.Height/2)))"
$img.Dispose()
