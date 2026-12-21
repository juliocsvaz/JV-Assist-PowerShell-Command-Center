BeforeAll {
    Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'JV.Assessment.Core.psd1') -Force -ErrorAction Stop
}
Describe 'JV Assessment Core security' {
    It 'rejects non filesystem provider' {
        { Export-JVJson -Path 'Env:JV_TEST' -Data @() } | Should -Throw
    }
    It 'rejects UNC paths before writing' {
        { Export-JVJson -Path '\\invalid.example\share\report.json' -Data @() } | Should -Throw
    }
    It 'rejects alternate data streams' {
        $p = Join-Path $TestDrive 'report.json:extra'
        { Export-JVJson -Path $p -Data @() } | Should -Throw
    }
    It 'writes JSON without BOM' {
        $p = Join-Path $TestDrive 'nobom.json'
        Export-JVJson -Path $p -Data @()
        [System.IO.File]::ReadAllBytes($p)[0] | Should -Be 91
    }
    It 'preserves Unicode JSON content' {
        $p = Join-Path $TestDrive 'unicode.json'
        $value = [string][char]0x00E9
        Export-JVJson -Path $p -Data @([pscustomobject]@{Value=$value})
        (Get-Content -LiteralPath $p -Raw -Encoding UTF8 | ConvertFrom-Json).Value | Should -BeExactly $value
    }
    It 'mitigates fullwidth formula prefix' {
        $p = Join-Path $TestDrive 'fullwidth.csv'
        $value = ([string][char]0xFF1D) + '1'
        Export-JVCsv -Path $p -Data @([pscustomobject]@{Value=$value})
        (Import-Csv -LiteralPath $p).Value | Should -BeExactly ("'" + $value)
    }
    It 'mitigates converted negative numeric values' {
        $p = Join-Path $TestDrive 'number.csv'
        Export-JVCsv -Path $p -Data @([pscustomobject]@{Value=-1})
        (Import-Csv -LiteralPath $p).Value | Should -BeExactly "'-1"
    }
    It 'rejects fullwidth formula headers' {
        $p = Join-Path $TestDrive 'header.csv'
        $fields = @{}; $fields[([string][char]0xFF1D) + 'bad'] = 'x'
        { Export-JVCsv -Path $p -Data @([pscustomobject]$fields) } | Should -Throw
        Test-Path -LiteralPath $p | Should -BeFalse
    }
    It 'cleans temporary report after collision' {
        $p = Join-Path $TestDrive 'collision.json'
        Export-JVJson -Path $p -Data @()
        { Export-JVJson -Path $p -Data @() } | Should -Throw
        @(Get-ChildItem -LiteralPath $TestDrive -Filter '.jv-*.tmp' -Force).Count | Should -Be 0
    }
    It 'writes UTF8 log without BOM' {
        $p = Join-Path $TestDrive 'utf8.jsonl'
        Write-JVLog -Path $p -Message sample
        [System.IO.File]::ReadAllBytes($p)[0] | Should -Be 123
    }
}
