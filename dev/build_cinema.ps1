# Rebuild the x64 player resource from the official Microsoft WebView2 SDK.
$ErrorActionPreference='Stop'
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
if (!(Test-Path dev/websdk/lib/net462)) {
    Invoke-WebRequest -Uri 'https://api.nuget.org/v3-flatcontainer/microsoft.web.webview2/1.0.3537.50/microsoft.web.webview2.1.0.3537.50.nupkg' -OutFile dev/webview2.zip
    Expand-Archive -LiteralPath dev/webview2.zip -DestinationPath dev/websdk
}
$bin='dev/projector'
New-Item -ItemType Directory -Force -Path $bin | Out-Null
Copy-Item -LiteralPath dev/websdk/lib/net462/Microsoft.Web.WebView2.Core.dll,dev/websdk/runtimes/win-x64/native/WebView2Loader.dll,dev/websdk/LICENSE.txt,dev/websdk/NOTICE.txt -Destination $bin
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /optimize+ /platform:x64 /out:dev/projector/Projection.exe /reference:dev/projector/Microsoft.Web.WebView2.Core.dll /resource:dev/Cinema.html,Cinema.html /resource:dev/Archive.html,Archive.html .\dev\Projection.cs
if ($LASTEXITCODE -ne 0) {throw 'Player compilation failed'}
Compress-Archive -LiteralPath dev/projector/Projection.exe,dev/projector/Microsoft.Web.WebView2.Core.dll,dev/projector/WebView2Loader.dll,dev/projector/LICENSE.txt,dev/projector/NOTICE.txt -DestinationPath dev/projector.zip -Force
Copy-Item -LiteralPath dev/projector.zip -Destination art/projector.bin

