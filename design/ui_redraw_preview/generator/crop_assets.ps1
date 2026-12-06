param([string]$JobFile)
Add-Type -AssemblyName System.Drawing
$cfg = Get-Content $JobFile -Raw | ConvertFrom-Json
$outDir = $cfg.outDir
foreach ($j in $cfg.jobs) {
    $img = [System.Drawing.Image]::FromFile($j.sheet)
    $crop = New-Object System.Drawing.Bitmap($j.w, $j.h)
    $g = [System.Drawing.Graphics]::FromImage($crop)
    $g.DrawImage($img, (New-Object System.Drawing.Rectangle(0, 0, $j.w, $j.h)),
        (New-Object System.Drawing.Rectangle($j.x, $j.y, $j.w, $j.h)), [System.Drawing.GraphicsUnit]::Pixel)
    $g.Dispose()
    $dst = Join-Path $outDir ($j.name + '.png')
    $crop.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
    $semi = 0
    for ($py = 0; $py -lt $j.h; $py++) {
        for ($px = 0; $px -lt $j.w; $px++) {
            $a = $crop.GetPixel($px, $py).A
            if ($a -gt 0 -and $a -lt 255) { $semi++ }
        }
    }
    $c0 = $crop.GetPixel(0, 0).A
    Write-Output ("{0} {1}x{2} cornerA={3} semi={4}" -f $j.name, $j.w, $j.h, $c0, $semi)
    $crop.Dispose(); $img.Dispose()
}
