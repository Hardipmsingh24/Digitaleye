Add-Type -AssemblyName System.Drawing

$sourcePath = "F:\ALLWORK\digitaleye\2026\business  Card\3.png"
$qrPath = "F:\ALLWORK\digitaleye\2026\qrcode.jpg"
$outputPath = "F:\ALLWORK\digitaleye\2026\business  Card\3-updated.png"

$img = [System.Drawing.Bitmap]::FromFile($sourcePath)
$qr = [System.Drawing.Bitmap]::FromFile($qrPath)
$g = [System.Drawing.Graphics]::FromImage($img)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

function Fill-RoundedRect($graphics, [System.Drawing.Brush]$brush, [float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
  $d = $r * 2
  $path.AddArc($x, $y, $d, $d, 180, 90)
  $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $path.CloseFigure()
  $graphics.FillPath($brush, $path)
  $path.Dispose()
}

function Draw-CenteredText($graphics, [string]$text, [System.Drawing.Font]$font, [System.Drawing.Brush]$brush, [float]$x, [float]$y, [float]$w, [float]$h) {
  $format = [System.Drawing.StringFormat]::new()
  $format.Alignment = [System.Drawing.StringAlignment]::Center
  $format.LineAlignment = [System.Drawing.StringAlignment]::Center
  $graphics.DrawString($text, $font, $brush, [System.Drawing.RectangleF]::new($x, $y, $w, $h), $format)
  $format.Dispose()
}

$white = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
$purpleDark = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 56, 11, 69))
$purpleMid = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 92, 28, 108))
$borderPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(255, 170, 95, 184), 2)

# 1. Repaint the top-card website text in white.
$webFont = [System.Drawing.Font]::new("Arial", 27, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$topPillBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 72, 14, 84))
Fill-RoundedRect $g $topPillBrush 618 468 235 40 6
Draw-CenteredText $g "digitaleyeuk.com" $webFont $white 620 470 226 34

# 2. Update the phone number on the lower card.
$phoneCover = [System.Drawing.Rectangle]::new(846, 676, 330, 44)
$g.FillRectangle($purpleDark, $phoneCover)
$phoneFont = [System.Drawing.Font]::new("Arial", 26, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$g.DrawString("073 4511 4511", $phoneFont, $white, [System.Drawing.PointF]::new(850, 685))

# 3. Add the QR code section to the lower card.
# Tidy the previous Wi-Fi service area behind the new QR section.
$cleanBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 250, 250, 250))
Fill-RoundedRect $g $cleanBrush 468 842 188 172 10
$shadow = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(70, 28, 7, 34))
Fill-RoundedRect $g $shadow 483 852 154 156 14
$qrBox = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
Fill-RoundedRect $g $qrBox 476 844 154 156 14
$g.DrawRectangle($borderPen, 476, 844, 154, 156)

$labelFont = [System.Drawing.Font]::new("Arial", 18, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
Draw-CenteredText $g "SCAN ME" $labelFont $purpleMid 476 854 154 24

$qrTarget = [System.Drawing.Rectangle]::new(506, 883, 92, 92)
$g.FillRectangle($white, $qrTarget)
$g.DrawImage($qr, $qrTarget)

$smallFont = [System.Drawing.Font]::new("Arial", 12, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
Draw-CenteredText $g "SAVE CONTACT" $smallFont $purpleMid 476 976 154 18

$img.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)

$smallFont.Dispose()
$labelFont.Dispose()
$phoneFont.Dispose()
$webFont.Dispose()
$topPillBrush.Dispose()
$borderPen.Dispose()
$shadow.Dispose()
$qrBox.Dispose()
$cleanBrush.Dispose()
$purpleMid.Dispose()
$purpleDark.Dispose()
$white.Dispose()
$g.Dispose()
$qr.Dispose()
$img.Dispose()

Write-Output $outputPath
