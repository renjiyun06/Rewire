[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string[]]$Files,
    [switch]$ReportOnly
)
# Inspect the raster pixels after Rune layout, including shadows and antialiasing.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
if (-not ('RewirePixelCheck' -as [type])) {
    Add-Type -TypeDefinition @"
public static class RewirePixelCheck {
    public static int CountChroma(byte[] bgra) {
        int count = 0;
        for (int i=0; i<bgra.Length; i+=4) {
            if (bgra[i+3]!=0 && (bgra[i]!=bgra[i+1] || bgra[i+1]!=bgra[i+2])) count++;
        }
        return count;
    }
}
"@
}
$errorsFound = 0
foreach ($file in $Files) {
    $bitmap = [Drawing.Bitmap]::new((Resolve-Path -LiteralPath $file).Path)
    try {
        $bounds=[Drawing.Rectangle]::new(0,0,$bitmap.Width,$bitmap.Height)
        $data=$bitmap.LockBits($bounds,[Drawing.Imaging.ImageLockMode]::ReadOnly,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
        try {
            if ($data.Stride -ne 4*$bitmap.Width) {throw "Unexpected stride in $file"}
            $bytes=[byte[]]::new($data.Stride*$bitmap.Height)
            [Runtime.InteropServices.Marshal]::Copy($data.Scan0,$bytes,0,$bytes.Length)
            $colored=[RewirePixelCheck]::CountChroma($bytes)
            if ($colored) {
                $errorsFound += $colored
                Write-Output "$([IO.Path]::GetFileName($file)) has $colored non-gray pixels"
            }
        } finally { $bitmap.UnlockBits($data) }
    } finally { $bitmap.Dispose() }
}
if ($errorsFound -and !$ReportOnly) {throw "Found $errorsFound non-gray pixels across the supplied images"}
Write-Output "Checked $($Files.Count) images, $errorsFound visible pixels outside the gray scale"
