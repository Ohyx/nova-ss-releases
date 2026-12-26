# Downloads Nova SS, checks it, runs it as administrator, then removes it.
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'   # makes downloads much faster in Windows PowerShell
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $repo = 'Ohyx/nova-ss-releases'
    $base = "https://github.com/$repo/releases/latest/download"
    $dir  = Join-Path $env:TEMP ('nova-' + [guid]::NewGuid().ToString('N'))

    try {
        New-Item -ItemType Directory -Path $dir | Out-Null
        Write-Host 'Downloading Nova SS...'
        Invoke-WebRequest "$base/NovaSS.zip" -OutFile "$dir\NovaSS.zip" -UseBasicParsing
        Invoke-WebRequest "$base/NovaSS.zip.sha256" -OutFile "$dir\NovaSS.zip.sha256" -UseBasicParsing

        $expected = ((Get-Content "$dir\NovaSS.zip.sha256" -Raw).Trim() -split '\s+')[0]
        if ((Get-FileHash "$dir\NovaSS.zip" -Algorithm SHA256).Hash -ne $expected) { throw 'The download does not match its checksum.' }

        Expand-Archive "$dir\NovaSS.zip" -DestinationPath $dir
        Write-Host 'Starting. Accept the administrator prompt. Keep this window open.'
        Start-Process "$dir\NovaSS\NovaSS.exe" -Verb RunAs -Wait
    }
    catch {
        Write-Host "Nova SS could not run: $($_.Exception.Message)" -ForegroundColor Red
    }
    finally {
        Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
