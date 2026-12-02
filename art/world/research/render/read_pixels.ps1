param([string]$Image, [string]$Samples, [string]$Out, [int]$Half = 2)
# Reads the rendered colour at each sample point of a Studio capture: the per-channel median of a
# (2*Half+1) x (2*Half+1) patch, to ride over JPEG noise. Samples: "biome kind x y" separated by commas.
Add-Type -AssemblyName System.Drawing
$bmp = New-Object System.Drawing.Bitmap($Image)
$rows = New-Object System.Collections.Generic.List[string]
$rows.Add("biome,kind,x,y,r,g,b")
$text = (Get-Content -Raw $Samples).Trim()
foreach ($item in $text.Split(',')) {
    $f = $item.Trim().Split(' ')
    if ($f.Count -lt 4) { continue }
    $x = [int]$f[2]; $y = [int]$f[3]
    $rs = @(); $gs = @(); $bs = @()
    for ($dy = -$Half; $dy -le $Half; $dy++) {
        for ($dx = -$Half; $dx -le $Half; $dx++) {
            $px = $x + $dx; $py = $y + $dy
            if ($px -ge 0 -and $py -ge 0 -and $px -lt $bmp.Width -and $py -lt $bmp.Height) {
                $c = $bmp.GetPixel($px, $py)
                $rs += $c.R; $gs += $c.G; $bs += $c.B
            }
        }
    }
    if ($rs.Count -eq 0) { continue }
    $mid = [int][math]::Floor($rs.Count / 2)
    $r = ($rs | Sort-Object)[$mid]; $g = ($gs | Sort-Object)[$mid]; $b = ($bs | Sort-Object)[$mid]
    $rows.Add("$($f[0]),$($f[1]),$x,$y,$r,$g,$b")
}
$bmp.Dispose()
$rows | Set-Content -Encoding ascii $Out
"read $($rows.Count - 1) samples from $($bmp.Width)x$($bmp.Height)"
