Add-Type -AssemblyName System.Drawing
$fg = [System.Drawing.Bitmap]::FromFile('d:\AttendanceNew\android\app\src\main\res\drawable-xxxhdpi\ic_launcher_foreground.png')
$bg = [System.Drawing.Bitmap]::FromFile('d:\AttendanceNew\android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png')
Write-Host "Foreground size: $($fg.Width)x$($fg.Height)"
Write-Host "Main icon size: $($bg.Width)x$($bg.Height)"
$fg.Dispose()
$bg.Dispose()
