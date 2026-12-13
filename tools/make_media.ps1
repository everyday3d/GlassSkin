# Draws GlassSkin's textures as 64x64 uncompressed TGA files in GlassSkin\media:
#   panel.tga  white rounded square, filled      (cut into nine pieces in the game, 16 px corners)
#   edge.tga   white rounded square, outline only (the same nine pieces)
#   soft.tga   white rounded square with a soft blurred edge (shadows and quality glows, 32 px corners)
#   icon.tga   the addon list icon
Add-Type -AssemblyName System.Drawing
$media = Join-Path (Split-Path $PSScriptRoot -Parent) 'GlassSkin\media'
New-Item -ItemType Directory -Force $media | Out-Null

function RR($x, $y, $w, $h, $r) {
    $p = New-Object Drawing.Drawing2D.GraphicsPath; $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure(); $p
}
function Canvas {
    $b = New-Object Drawing.Bitmap(64, 64, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.Clear([Drawing.Color]::Transparent)
    return $b, $g
}
function Save-Tga($bmp, $name) {
    $bytes = New-Object Collections.Generic.List[byte]
    $bytes.AddRange([byte[]](0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 64, 0, 32, 40))     # 40: alpha, top row first
    for ($y = 0; $y -lt 64; $y++) { for ($x = 0; $x -lt 64; $x++) { $c = $bmp.GetPixel($x, $y); $bytes.AddRange([byte[]]($c.B, $c.G, $c.R, $c.A)) } }
    [IO.File]::WriteAllBytes((Join-Path $media $name), $bytes.ToArray())
}

# panel: a filled rounded square, radius 14 so the curve sits inside the 16 px corner pieces
$b, $g = Canvas
$g.FillPath((New-Object Drawing.SolidBrush([Drawing.Color]::White)), (RR 0 0 64 64 14))
Save-Tga $b 'panel.tga'; $g.Dispose(); $b.Dispose()

# edge: the outline of the same shape
$b, $g = Canvas
$g.DrawPath((New-Object Drawing.Pen([Drawing.Color]::White, 2.2)), (RR 1.1 1.1 61.8 61.8 13))
Save-Tga $b 'edge.tga'; $g.Dispose(); $b.Dispose()

# soft: many faint layers, so it fades out towards the edge
$b, $g = Canvas
for ($i = 0; $i -le 15; $i++) {
    $a = [int](8 + $i * 1.2)
    $g.FillPath((New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb($a, 255, 255, 255))), (RR $i $i (64 - 2 * $i) (64 - 2 * $i) ([Math]::Max(4, 22 - $i))))
}
Save-Tga $b 'soft.tga'; $g.Dispose(); $b.Dispose()

# icon: a dark glass pane with a teal edge and a bright glint
$b, $g = Canvas
$g.FillPath((New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(255, 18, 24, 36))), (RR 2 2 60 60 12))
$lg = New-Object Drawing.Drawing2D.LinearGradientBrush((New-Object Drawing.Rectangle(2, 2, 60, 60)), [Drawing.Color]::FromArgb(90, 255, 255, 255), [Drawing.Color]::FromArgb(0, 255, 255, 255), 90)
$g.FillPath($lg, (RR 2 2 60 30 12))
$sheen = New-Object Drawing.Drawing2D.GraphicsPath
$sheen.AddPolygon([Drawing.PointF[]]@((New-Object Drawing.PointF(14, 6)), (New-Object Drawing.PointF(30, 6)), (New-Object Drawing.PointF(16, 58)), (New-Object Drawing.PointF(6, 58))))
$g.FillPath((New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(40, 255, 255, 255))), $sheen)
$g.DrawPath((New-Object Drawing.Pen([Drawing.Color]::FromArgb(255, 127, 224, 212), 3)), (RR 3 3 58 58 11))
$g.FillEllipse((New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(230, 255, 255, 255))), 42, 12, 8, 8)
Save-Tga $b 'icon.tga'; $g.Dispose(); $b.Dispose()
"textures in $media"
