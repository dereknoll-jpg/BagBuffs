$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$root=Split-Path -Parent $PSScriptRoot
$media=Join-Path $root 'BagBuffs\Media'
function Save-Tga([Drawing.Bitmap]$bitmap,[string]$file) {
    $header=[byte[]]::new(18); $header[2]=2; $header[16]=32; $header[17]=0x28
    [BitConverter]::GetBytes([uint16]$bitmap.Width).CopyTo($header,12)
    [BitConverter]::GetBytes([uint16]$bitmap.Height).CopyTo($header,14)
    $data=$bitmap.LockBits([Drawing.Rectangle]::new(0,0,$bitmap.Width,$bitmap.Height),[Drawing.Imaging.ImageLockMode]::ReadOnly,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try {
        $pixels=[byte[]]::new($bitmap.Width*$bitmap.Height*4)
        [Runtime.InteropServices.Marshal]::Copy($data.Scan0,$pixels,0,$pixels.Length)
        $stream=[IO.File]::Create($file)
        try { $stream.Write($header,0,18); $stream.Write($pixels,0,$pixels.Length) } finally { $stream.Dispose() }
    } finally { $bitmap.UnlockBits($data) }
}
function Export-Part([Drawing.Image]$source,[Drawing.Rectangle]$crop,[string]$name) {
    $part=[Drawing.Bitmap]::new(32,32,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics=[Drawing.Graphics]::FromImage($part)
    try {
        $graphics.CompositingMode=[Drawing.Drawing2D.CompositingMode]::SourceCopy
        $graphics.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.DrawImage($source,[Drawing.Rectangle]::new(0,0,32,32),$crop,[Drawing.GraphicsUnit]::Pixel)
        Save-Tga $part (Join-Path $media ('BagLeather'+$name+'.tga'))
    } finally { $graphics.Dispose(); $part.Dispose() }
}
$tab=[Drawing.Image]::FromFile((Join-Path $root 'Branding\BagTrim-tab-master.png'))
try { Export-Part $tab ([Drawing.Rectangle]::new(0,0,$tab.Width,$tab.Height)) 'Tab' } finally { $tab.Dispose() }

# The fitted 4x2 pouch is a single lined panel with its own silhouette.
$pouch=[Drawing.Image]::FromFile((Join-Path $root 'Branding\BagTrim-SaddleStitch-4x2.png'))
$surface=[Drawing.Bitmap]::new(512,256,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
$graphics=[Drawing.Graphics]::FromImage($surface)
try {
    $graphics.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.DrawImage($pouch,[Drawing.Rectangle]::new(0,0,512,256))
    Save-Tga $surface (Join-Path $media 'BagSkin4x2.tga')
} finally { $graphics.Dispose(); $surface.Dispose(); $pouch.Dispose() }

& node (Join-Path $PSScriptRoot 'Fit-Saddle.cjs')
if ($LASTEXITCODE -ne 0) { throw 'Fitting Saddle Stitch artwork failed.' }

# Show the shipped texture for each sample at the default icon size and spacing.
$preview=[Drawing.Bitmap]::new(590,375)
$g=[Drawing.Graphics]::FromImage($preview)
$font=[Drawing.Font]::new('Segoe UI',10)
try {
    $g.Clear([Drawing.Color]::FromArgb(29,25,23))
    $g.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    foreach ($sample in @(@(1,8,20,38),@(8,1,92,38),@(3,3,92,146),@(4,2,231,146),@(1,1,421,146),@(2,4,483,146))) {
        $cols,$rows,$x,$y=$sample
        $bytes=[IO.File]::ReadAllBytes((Join-Path $media ("BagSkin${cols}x${rows}.tga")))
        $w=[BitConverter]::ToUInt16($bytes,12); $h=[BitConverter]::ToUInt16($bytes,14)
        $tile=[Drawing.Bitmap]::new($w,$h,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
        try {
            $data=$tile.LockBits([Drawing.Rectangle]::new(0,0,$w,$h),[Drawing.Imaging.ImageLockMode]::WriteOnly,$tile.PixelFormat)
            try { [Runtime.InteropServices.Marshal]::Copy($bytes,18,$data.Scan0,$bytes.Length-18) } finally { $tile.UnlockBits($data) }
            $g.DrawString(("${cols} x ${rows}"),$font,[Drawing.Brushes]::Wheat,$x,($y-24))
            $g.DrawImage($tile,[Drawing.Rectangle]::new($x,$y,(36*$cols+6),(36*$rows+14)))
        } finally { $tile.Dispose() }
    }
    $preview.Save((Join-Path $root 'Branding\BagTrim-fitted-layouts.png'),[Drawing.Imaging.ImageFormat]::Png)
} finally { $font.Dispose(); $g.Dispose(); $preview.Dispose() }
Write-Output 'Exported 64 Saddle Stitch layouts and the settings leatherwork.'
