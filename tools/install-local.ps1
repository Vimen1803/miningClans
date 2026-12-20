$ErrorActionPreference='Stop'
$folder=Join-Path $env:LOCALAPPDATA 'Roblox\Plugins'
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$path=Join-Path $folder 'MiningClansLocal.lua'
$source=Join-Path $PSScriptRoot 'MiningClansLocal.lua'
if((Test-Path -LiteralPath $path) -and (Get-FileHash $path).Hash -ne (Get-FileHash $source).Hash){throw 'Ya existe otra versión de MiningClansLocal.lua'}
Copy-Item -LiteralPath $source -Destination $path
Get-FileHash $path
