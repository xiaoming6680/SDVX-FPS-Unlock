# Run in a fresh Windows PowerShell 5.1 process. No game files or real profiles needed.
param([string]$Installer = (Join-Path $PSScriptRoot '..\install.ps1'))

$ErrorActionPreference = 'Stop'
$Installer = (Resolve-Path -LiteralPath $Installer).Path
if ('SdvxDisplays' -as [type]) { throw 'Run this script in a new powershell.exe process.' }
Add-Type 'public class SdvxDisplays { public static object Screen; public static object Get() { return Screen; } }'
$screen = [pscustomobject]@{ Name = '\\.\DISPLAY1'; Primary = $true; Width = 2560; Height = 1440; Hz = 170
    Rates = @(60,120,144,170); GameRates = @(60,120,144) }
[SdvxDisplays]::Screen = $screen
$model = 'VG27AQ1A'
function Get-CimInstance { [pscustomobject]@{ Active = $true; UserFriendlyName = [Text.Encoding]::ASCII.GetBytes($model) } }
function Get-Process([string[]]$Name) {
    if ($running -and $Name -contains 'LazyBootstrap') { [pscustomobject]@{ Path = $exe } }
}
function Read-Host { $answer }
function Assert-Check($ok, $label) {
    if (-not $ok) { throw "FAILED: $label" }
    Write-Host "PASS  $label"
}
function Write-Fixture($path, $text) { [IO.File]::WriteAllText($path, $text, [Text.UTF8Encoding]::new($true)) }
function Invoke-TestInstall([int]$hz = 170, [switch]$Restore, [int]$Expected = 0, [string]$answer = '') {
    $global:LASTEXITCODE = 0
    $result = & $Installer -GameDir $testDir -Fps $hz -Restore:$Restore -Yes:(!$answer) 6>&1 | Out-String
    if ($LASTEXITCODE -ne $Expected) { throw "Exit $LASTEXITCODE, expected $Expected. $result" }
}
function Read-Rate($file = $xml) {
    ([xml][IO.File]::ReadAllText($file)).SelectSingleNode('/games/game[@name="Sound Voltex"]/options/option[@name="graphics-force-refresh"]').value
}

$testDir = Join-Path ([IO.Path]::GetTempPath()) ("sdvx refresh ! " + [guid]::NewGuid().ToString('N'))
$oldProfile = $env:APPDATA
$env:APPDATA = Join-Path $testDir 'profile'
$base = Join-Path $testDir 'contents'
$xml = "$base\lazy\spicetools.xml"
$manager = "$base\lazy\spicetools_patch_manager.json"
$log = "$base\log.txt"
$toml = "$testDir\config.toml"
$exe = "$testDir\launcher\LazyBootstrap.exe"
$running = $false
$bak = '.before-fps-unlock.bak'
try {
    foreach ($d in 'contents\lazy','contents\modules','contents\patches','profile\spice2x','launcher') {
        New-Item -Path (Join-Path $testDir $d) -ItemType Directory -Force | Out-Null
    }
    # A small byte array exercising the installer's existing version and offset checks.
    $dll = New-Object byte[] 512
    $dll[0x3C] = 64; $dll[72] = 1; $dll[104] = 2
    [BitConverter]::GetBytes([double]60).CopyTo($dll, 124)
    ([byte[]](0xBB,0xC0,0xD4,1,0,0x8B,0xD3,0x48,0x8B,0xC8,0xE8)).CopyTo($dll, 200)
    [IO.File]::WriteAllBytes("$base\modules\soundvoltex.dll", $dll)
    $patch = "$base\patches\KFC-00000001_2.json"
    Write-Fixture $patch @'
[
 {"name":"Game FPS Target","gameCode":"KFC","patches":[{"name":"60 FPS","patch":{"offset":130,"data":"4E"}}]},
 {"name":"Note FPS Target","gameCode":"KFC","patches":[{"name":"60 FPS","patch":{"offset":160,"data":"0000000000"}},{"name":"120 FPS","patch":{"offset":160,"data":"B878000000"}}]}
]
'@
    $start = @'
<games>
    <game name="Other"><options><option name="graphics-force-refresh" value="90"/></options></game>
    <game name="Sound Voltex">
        <options>
            <option name="graphics-force-refresh-sub" value="60"/>
            <option name="graphics-force-refresh" value=""/>
        </options>
    </game>
</games>
'@
    $portrait = @'
 -cfgpath lazy/spicetools.xml
 -patchcfgpath lazy/spicetools_patch_manager.json
 -mainmonitor \\.\DISPLAY1
 -graphics-force-refresh 170
 -cmdoverride
M:gpuinfo: device 0 name       : \\.\DISPLAY1 (VG27AQ1A) @ GPU
I:graphics::d3d9: D3D9Ex fullscreen display mode for adapter 0: Width: 1080, Height: 1920, RefreshRate: 120, Format: X
I:graphics::d3d9: force refresh rate: 120 => 170 Hz
I:NvDisplayConfig: GetMainDisplayRefreshRate = 170.000hz
'@
    $played = $portrait + "`r`nM:graphics::d3d9: WrappedIDirect3DSwapChain9::Present"
    Write-Fixture $log $portrait
    Write-Fixture $manager '{}'
    Write-Fixture $xml ($start.Replace('value=""','value="170"'))
    Write-Fixture "$env:APPDATA\spicetools.xml" $start
    Invoke-TestInstall
    Assert-Check ((Read-Rate) -eq 170 -and !(Test-Path -LiteralPath "$xml$bak")) 'unlisted existing 170 is never erased'
    Write-Fixture $xml $start
    Invoke-TestInstall
    Assert-Check ((Read-Rate) -eq '') 'no Present: desktop-only rate not forced'
    Write-Fixture $log $played
    $model = 'A different monitor'
    Invoke-TestInstall
    Assert-Check ((Read-Rate) -eq '') 'different monitor on the same port'
    $model = 'VG27AQ1A'
    $original = (Get-FileHash -LiteralPath $xml).Hash
    Invoke-TestInstall 0
    $installed = (Get-FileHash -LiteralPath $xml).Hash
    Assert-Check ((Read-Rate) -eq '170' -and ([IO.File]::ReadAllText($xml) -ceq $start.Replace('value=""','value="170"'))) 'verified 170 becomes the default, other options intact'
    $cfg = ConvertFrom-Json ([IO.File]::ReadAllText($manager))
    Assert-Check (@($cfg.union_patches_enabled.PSObject.Properties | Where-Object { $_.Value -eq '170 FPS' }).Count -eq 3) 'three 170 FPS selections'
    Invoke-TestInstall
    Assert-Check ((Get-FileHash -LiteralPath $xml).Hash -eq $installed -and (Get-FileHash -LiteralPath "$xml$bak").Hash -eq $original) 'idempotent install and original backup'
    Invoke-TestInstall -Restore
    Assert-Check ((Get-FileHash -LiteralPath $xml).Hash -eq $original) 'XML restored byte for byte'
    $spaced = $start.Replace('<option name="graphics-force-refresh" value=""/>','<option value="120" name="graphics-force-refresh" />')
    Write-Fixture $xml $spaced
    Invoke-TestInstall 144
    Assert-Check ([IO.File]::ReadAllText($xml) -ceq $spaced.Replace('value="120"', 'value="144"')) 'reordered attributes and launcher formatting'
    Write-Fixture $xml ($spaced -replace '(?m)^[ \t]*<option value="120"[^\n]*\n','')
    Invoke-TestInstall -Restore
    Assert-Check ((Read-Rate) -eq 120) 'restore if a launcher removed the option'
    Write-Fixture $xml $start
    Write-Fixture $exe ''
    $settings = @'
[Setting]
use-system-config = "false"
[Display]
displayconfigure = "true"
compatibilitymode = "true" # preserve
mainrefresh = "120"
subrefresh = "60"
[Other]
compatibilitymode = "true"
'@
    Write-Fixture $toml $settings
    $running = $true
    Invoke-TestInstall 144 -Expected 3
    $running = $false
    Invoke-TestInstall 144 -Expected 8 -Answer 'n'
    Assert-Check (!(Test-Path -LiteralPath "$patch$bak") -and [IO.File]::ReadAllText($toml) -ceq $settings) 'launcher running or player declines: no writes'
    Invoke-TestInstall 144 -Answer 'y'
    Assert-Check ([IO.File]::ReadAllText($toml) -ceq $settings.Replace('"true" # preserve','"false" # preserve') -and (Read-Rate) -eq 144) 'switch only display compatibility, confirmed'
    $after = [IO.File]::ReadAllText($toml) -replace '(?m)^mainrefresh[^\n]*\n','' -replace 'subrefresh = "60"','subrefresh = "75"'
    Write-Fixture $toml $after
    Invoke-TestInstall -Restore
    $back = [IO.File]::ReadAllText($toml)
    Assert-Check ($back.Contains('"true" # preserve') -and $back.Contains('mainrefresh = "120"') -and $back.Contains('subrefresh = "75"') -and !(Test-Path -LiteralPath "$toml$bak")) 'restore missing key and keep later edits'
    Write-Fixture $toml ($settings.Replace('displayconfigure = "true"','displayconfigure = "false"'))
    Write-Fixture $log ''
    $inline = '<games><game name="Sound Voltex"><options></options></game></games>'
    Write-Fixture $xml $inline
    $screen.Height = 2560; $screen.Width = 1440
    Invoke-TestInstall 144
    Assert-Check ((Read-Rate) -eq 144 -and (Read-Rate "$env:APPDATA\spicetools.xml") -eq '' -and !(Test-Path -LiteralPath "$toml$bak")) 'no log: local profile, display management off, inline XML'
    Invoke-TestInstall -Restore
    Assert-Check ([IO.File]::ReadAllText($xml) -ceq $inline) 'undo inline insertion'
    Write-Fixture $toml ($settings.Replace('use-system-config = "false"','use-system-config = "true"').Replace('"true" # preserve','"false" # preserve'))
    Write-Fixture "$env:APPDATA\spice2x\spicetools_patch_manager.json" '{}'
    $localHash = (Get-FileHash -LiteralPath $manager).Hash
    Invoke-TestInstall 144
    Assert-Check ((Read-Rate "$env:APPDATA\spicetools.xml") -eq 144 -and [IO.File]::ReadAllText($xml) -ceq $inline -and (Get-FileHash -LiteralPath $manager).Hash -eq $localHash) 'system profile does not modify the local profile'
    Invoke-TestInstall -Restore
    Write-Fixture $toml ($settings.Replace('"true" # preserve','"false" # preserve'))
    Write-Fixture $log ' -cfgpath missing.xml'
    Invoke-TestInstall 144
    Assert-Check ((Read-Rate "$env:APPDATA\spicetools.xml") -eq '' -and [IO.File]::ReadAllText($xml) -ceq $inline) 'missing explicit profile cannot change another XML'
    Invoke-TestInstall -Restore
    Write-Fixture $log ($portrait.Replace('RefreshRate: 120','RefreshRate: 60'))
    Write-Fixture $xml $start
    Invoke-TestInstall 144
    Assert-Check ((Read-Rate) -eq '') 'landscape leaves an empty option alone'
    Invoke-TestInstall -Restore
    Write-Fixture $log $played
    Invoke-TestInstall 144
    Write-Fixture $xml '<games/>'
    Invoke-TestInstall -Restore -Expected 10
    Assert-Check ((Test-Path -LiteralPath "$xml$bak") -and [IO.File]::ReadAllText($xml) -ceq '<games/>') 'unrecognized XML on restore: keep backup and report incomplete'
    Write-Fixture $xml $start
    Invoke-TestInstall -Restore
    $dll[200] = 0
    [IO.File]::WriteAllBytes("$base\modules\soundvoltex.dll", $dll)
    Invoke-TestInstall 144 -Expected 6
    Assert-Check (!(Test-Path -LiteralPath "$patch$bak") -and (Read-Rate) -eq '') 'invalid signature: no writes'
} finally {
    $env:APPDATA = $oldProfile
    $dir = (Resolve-Path -LiteralPath $testDir).Path
    if ((Split-Path -Parent $dir) -eq [IO.Path]::GetTempPath().TrimEnd('\') -and
        (Split-Path -Leaf $dir) -match '^sdvx refresh ! [a-f0-9]{32}$') {
        Remove-Item -LiteralPath $dir -Recurse -Force
    }
}
