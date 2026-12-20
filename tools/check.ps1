$ErrorActionPreference='Stop'
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
function Get-ProjectTool([string]$ToolName) {
 $path=Join-Path (Get-Location) ".bin/$ToolName.exe"
 if(Test-Path -LiteralPath $path){return $path}
 return (Get-Command $ToolName -CommandType Application).Source
}
$luau=Get-ProjectTool 'luau'
$compiler=Get-ProjectTool 'luau-compile'
$analyzer=Get-ProjectTool 'luau-analyze'
$rojo=Get-ProjectTool 'rojo'
& $compiler --null src tests
if ($LASTEXITCODE) {throw 'Luau compile'}
& $analyzer src/shared src/server/Rules.luau src/server/Exchange.luau
if ($LASTEXITCODE) {throw 'Luau analysis'}
foreach($suite in 'math','core','social','progress','commerce','trading','balance','locale','catalog','income') {
 & $luau "tests/$suite.luau"
 if ($LASTEXITCODE) {throw "Test failed $suite"}
}
& $rojo build -o MiningClans_Actual.rbxl
if ($LASTEXITCODE) {throw 'Rojo build'}

