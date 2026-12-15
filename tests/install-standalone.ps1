$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
$backupRoot=[IO.Path]::GetFullPath((Join-Path $root 'backups'))
$fixture=[IO.Path]::GetFullPath((Join-Path $backupRoot ('installer-test-'+[Guid]::NewGuid().ToString('N'))))
if (-not $fixture.StartsWith($backupRoot+[IO.Path]::DirectorySeparatorChar)) { throw 'Unexpected fixture path.' }
$installer=Join-Path $root 'scripts\Install-Local.ps1'
function Add-Addon([string]$parent,[string]$name,[string]$title,[string]$author) {
    $folder=Join-Path $parent $name
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    [IO.File]::WriteAllText((Join-Path $folder ($name+'.toc')),"## Title: $title`n## Author: $author`n")
    [IO.File]::WriteAllText((Join-Path $folder 'old-marker.txt'),'keep in backup')
}
$first=Join-Path $fixture 'known\AddOns'
New-Item -ItemType Directory -Path $first -Force | Out-Null
Add-Addon $first 'BagBuffs' 'BagBuffs' 'Derek'
Add-Addon $first 'SatchelSense' 'BagBuffs - SatchelSense Settings Import' 'Derek'
Add-Addon $first 'PocketBuffs' 'BagBuffs - Settings Import' 'Derek'
$guard=Join-Path $fixture 'saved-profile.txt'; [IO.File]::WriteAllText($guard,'settings unchanged')
$guardHash=(Get-FileHash -LiteralPath $guard).Hash
$output=@(& $installer -AddOnsPath $first)
$folders=@(Get-ChildItem -LiteralPath $first -Directory)
if ($folders.Count -ne 1 -or $folders[0].Name -ne 'BagBuffs') { throw 'Import folders remain in standalone install.' }
if ((Get-FileHash -LiteralPath $guard).Hash -ne $guardHash) { throw 'Profile guard changed.' }
$backup=($output | Where-Object { $_ -like 'Previous addon files: *' }) -replace '^Previous addon files: ',''
foreach ($name in @('BagBuffs','SatchelSense','PocketBuffs')) {
    if (-not (Test-Path -LiteralPath (Join-Path $backup ($name+'\old-marker.txt')))) { throw 'Previous addon was not backed up.' }
}
$second=Join-Path $fixture 'unrelated\AddOns'
New-Item -ItemType Directory -Path $second -Force | Out-Null
Add-Addon $second 'PocketBuffs' 'PocketBuffs' 'Someone Else'
$otherManifest=Join-Path $second 'PocketBuffs\PocketBuffs.toc'; $otherHash=(Get-FileHash -LiteralPath $otherManifest).Hash
$null=& $installer -AddOnsPath $second
if ((Get-FileHash -LiteralPath $otherManifest).Hash -ne $otherHash) { throw 'Unrelated addon changed.' }
$third=Join-Path $fixture 'collision\AddOns'
New-Item -ItemType Directory -Path $third -Force | Out-Null
Add-Addon $third 'BagBuffs' 'BagBuffs' 'Someone Else'
Add-Addon $third 'SatchelSense' 'BagBuffs - SatchelSense Settings Import' 'Derek'
$refused=$false
try { $null=& $installer -AddOnsPath $third } catch {
    if ($_.Exception.Message -notlike 'Another addon occupies*') { throw }
    $refused=$true
}
if (-not $refused -or -not (Test-Path -LiteralPath (Join-Path $third 'SatchelSense\old-marker.txt'))) { throw 'Unsafe collision handling.' }
Write-Output 'PASS standalone install, recognized-loader retirement, backups, unrelated addons and collision refusal.'
