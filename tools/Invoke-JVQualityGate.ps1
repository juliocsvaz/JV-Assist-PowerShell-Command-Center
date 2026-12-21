# Quality gate for the immutable Core 1.0.0 baseline.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Join-Path (Split-Path $PSScriptRoot -Parent) 'modules/JV.Assessment.Core'
$expected = @{
    'CHANGELOG.md' = '007CD5CFA903BD04D6E005077ED4F71379EB1276E66A83380EF1CC8C02EC00AD'
    'CODE_OF_CONDUCT.md' = '6E1C241E27FE12368D4AFA2099E1A113CB3B9E38F9ABC6DF87B45E8F6C569B74'
    'CONTRIBUTING.md' = '3AE40D235C9F397039E8E80779543761840BAB4E7EB166F7FCB50126D71CD63D'
    'Examples/Example-Assessment.ps1' = '03158AB7B8B045AA00B649EB56428FB491F7089243D5DD5A77BA935C3D4E3A79'
    'GOVERNANCE.md' = '6E09A8C9D880F35D137E678DEC5E4C97B96BF400022F15E2B8FFC83B78768E1C'
    'JV.Assessment.Core.psd1' = 'D9998FB71F6528DE05CB0C4FB573E5C462DB46FE99ACC9A3620A42F300E66BC9'
    'JV.Assessment.Core.psm1' = '7A718E33373FE193B47F0CDB6F3F17F5772812E63FF894BD007A8E298F38AF36'
    'LICENSE' = '1FEDA98DFB3E96A5FD5FA0FE93586AD305F371FCCF5E67E927120B5992CC7844'
    'QUALITY.md' = '54A90F63ABEA081C679CADE9452D77009540833A9247F9D08FAFF06BE65A1E58'
    'README.md' = '2E3804BE4E03126300380A3B1AEE6112041469DA326B5F40BF96E3177876B59B'
    'README.pt-BR.md' = '5BFDF17D1AECC00AEB27DBDB85901B3D18806E195B464ECDF4DFE8F97E24DFA1'
    'RELEASE-CHECKLIST.md' = '345B51C36F95E6533B273DB080AC1CD1BF786D68BBE8D3BE3AE4F075E6335A3C'
    'RELEASE-NOTES.md' = '0696EF06E70EE9C2B1BF411D6E85CB1900E5DC2D8137A14620CCA06FB5F7E060'
    'SECURITY.md' = '7DC11D45BBB9541B7644F801606646B47AEB8F6EA0429EE9214ED2BADEE090D9'
    'SHA256SUMS.txt' = '497AF9E3CBE5F74014DE0D485ECC960BEFB95CBF31C0B4A64B8EDCBC2CDAE25C'
    'THIRD-PARTY-NOTICES.md' = 'BA0461F68D95A2DB73A39396690A9C9F4AB34113AF3A6C783B8A1E1B2897CA80'
    'Tests/JV.Assessment.Core.Security.Tests.ps1' = '073DC52C93D2A280A9B7CB009391820A540DEF029F79C0FA14FC415594A37B96'
    'Tests/JV.Assessment.Core.Tests.ps1' = '8EC7E9A612FD795C858FA97B7439D13A9E4C6020F13CA305D6D0273073D17014'
}
$files = @(Get-ChildItem -LiteralPath $root -File -Recurse -Force)
if ($files.Count -ne $expected.Count) { throw 'Unexpected Core file count' }
foreach ($name in $expected.Keys) {
    $path = Join-Path $root $name
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $expected[$name]) { throw "Integrity failure: $name" }
}
Write-Host 'Integrity: PASSED (18 files)'
$source = @($files | Where-Object { $_.Extension -in '.ps1','.psm1','.psd1' })
if ($source.Count -ne 5) { throw 'Unexpected source count' }
foreach ($file in @($source) + @(Get-Item -LiteralPath $PSCommandPath)) {
    $tokens = $null; $parseErrors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$parseErrors)
    if ($parseErrors.Count) { throw ($parseErrors | Out-String) }
}
$manifest = Test-ModuleManifest -Path (Join-Path $root 'JV.Assessment.Core.psd1') -ErrorAction Stop
$exports = @('New-JVAssessmentRun','Write-JVLog','Export-JVCsv','Export-JVJson','New-JVFinding','New-JVHtmlReport','New-JVModuleResult')
if ($manifest.Version -ne [version]'1.0.0' -or @(Compare-Object $exports @($manifest.ExportedFunctions.Keys)).Count) { throw 'Manifest mismatch' }
if ($env:JV_CI_MODULES) {
    Import-Module (Join-Path $env:JV_CI_MODULES 'PSScriptAnalyzer/1.25.0/PSScriptAnalyzer.psd1') -ErrorAction Stop
    Import-Module (Join-Path $env:JV_CI_MODULES 'Pester/6.3.0/Pester.psd1') -ErrorAction Stop
} else {
    Import-Module PSScriptAnalyzer -RequiredVersion 1.25.0 -ErrorAction Stop
    Import-Module Pester -RequiredVersion 6.3.0 -ErrorAction Stop
}
$accepted = @()
foreach ($file in $source) {
    $findings = @(Invoke-ScriptAnalyzer -Path $file.FullName -ErrorAction Stop)
    foreach ($finding in $findings) {
        if ($file.Name -eq 'JV.Assessment.Core.psm1' -and $finding.RuleName -eq 'PSUseShouldProcessForStateChangingFunctions' -and [string]$finding.Severity -eq 'Warning' -and $finding.Line -in 154,222) {
            $accepted += $finding.Line
        } else { throw ('Unexpected analyzer finding: ' + ($finding | Out-String)) }
    }
}
if ($accepted.Count -ne 2 -or 154 -notin $accepted -or 222 -notin $accepted) { throw 'Analyzer baseline mismatch' }
Write-Host 'Analyzer: PASSED (two documented exceptions)'
$config = New-PesterConfiguration
$config.Run.Path = Join-Path $root 'Tests'
$config.Run.PassThru = $true
$config.Output.Verbosity = 'Detailed'
$result = Invoke-Pester -Configuration $config
if ($result.TotalCount -ne 35 -or $result.PassedCount -ne 35 -or $result.FailedCount -ne 0 -or $result.Result -ne 'Passed') { throw 'Pester gate failed' }
foreach ($name in $expected.Keys) {
    if ((Get-FileHash -LiteralPath (Join-Path $root $name) -Algorithm SHA256).Hash -ne $expected[$name]) { throw "Post-test integrity failure: $name" }
}
Write-Host "QUALITY GATE PASSED: $($PSVersionTable.PSVersion); 35/35 tests"
