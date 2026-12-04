param(
    [Parameter(Mandatory = $true)]
    [string]$Path
)

$resolved = Resolve-Path $Path -ErrorAction Stop
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($resolved)
try {
    $entry = $zip.GetEntry('word/document.xml')
    if (-not $entry) {
        throw "Khong tim thay word/document.xml trong $Path"
    }
    $stream = $entry.Open()
    $reader = New-Object System.IO.StreamReader($stream)
    $xml = [xml]$reader.ReadToEnd()
    $reader.Close()
    $stream.Close()

    $ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
    $ns.AddNamespace('w', 'http://schemas.openxmlformats.org/wordprocessingml/2006/main')
    foreach ($p in $xml.SelectNodes('//w:p', $ns)) {
        $line = ($p.SelectNodes('.//w:t', $ns) | ForEach-Object { $_.InnerText }) -join ''
        if ($line.Trim()) {
            Write-Output $line
        }
    }
}
finally {
    $zip.Dispose()
}
