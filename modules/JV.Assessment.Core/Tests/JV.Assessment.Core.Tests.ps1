BeforeAll {
    Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'JV.Assessment.Core.psd1') -Force -ErrorAction Stop
}
Describe 'JV Assessment Core' {
    It 'creates distinct run directories' {
        $a = New-JVAssessmentRun -OutputRoot $TestDrive
        $b = New-JVAssessmentRun -OutputRoot $TestDrive
        $a.RunId | Should -Not -Be $b.RunId
        Test-Path -LiteralPath $a.Path | Should -BeTrue
    }
    It 'writes structured logs' {
        $p = Join-Path $TestDrive 'log.jsonl'
        Write-JVLog -Path $p -Message 'sample'
        (Get-Content -LiteralPath $p | ConvertFrom-Json).Message | Should -Be 'sample'
    }
    It 'neutralizes common CSV formula prefixes' {
        $p = Join-Path $TestDrive 'safe.csv'
        Export-JVCsv -Path $p -Data @([pscustomobject]@{Value='=1+1'})
        (Import-Csv -LiteralPath $p).Value | Should -Be "'=1+1"
    }
    It 'does not overwrite reports' {
        $p = Join-Path $TestDrive 'unique.json'
        Export-JVJson -Path $p -Data @([pscustomobject]@{Id=1; Message='Original'})
        $before = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash
        { Export-JVJson -Path $p -Data @([pscustomobject]@{Id=2; Message='Modified'}) } | Should -Throw
        (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash | Should -Be $before
        $raw = Get-Content -LiteralPath $p -Raw
        $raw | Should -Match '^\s*\['
        $records = @($raw | ConvertFrom-Json -ErrorAction Stop)
        $records.Count | Should -Be 1
        $records[0].Id | Should -Be 1
        $records[0].Message | Should -BeExactly 'Original'
    }
    It 'exports an empty JSON array regardless of whitespace' {
        $p = Join-Path $TestDrive 'empty.json'
        Export-JVJson -Path $p -Data @()
        $raw = Get-Content -LiteralPath $p -Raw
        $raw | Should -Match '^\s*\[\s*\]\s*$'
        $null = ConvertFrom-Json -InputObject $raw -ErrorAction Stop
    }
    It 'supports explicit Confirm false for report creation' {
        $p = Join-Path $TestDrive 'confirm-false.json'
        Export-JVJson -Path $p -Data @() -Confirm:$false
        Test-Path -LiteralPath $p -PathType Leaf | Should -BeTrue
    }
    It 'exposes Confirm and WhatIf on all five writing functions' {
        foreach ($name in @('New-JVAssessmentRun','Write-JVLog','Export-JVCsv','Export-JVJson','New-JVHtmlReport')) {
            $command = Get-Command -Name $name -Module JV.Assessment.Core -ErrorAction Stop
            $command.Parameters.ContainsKey('Confirm') | Should -BeTrue
            $command.Parameters.ContainsKey('WhatIf') | Should -BeTrue
        }
    }
    It 'encodes HTML title and cell content' {
        $p = Join-Path $TestDrive 'report.html'
        New-JVHtmlReport -Path $p -Title '<script>' -Data @([pscustomobject]@{Value='<script>'})
        $html = Get-Content -LiteralPath $p -Raw
        $html | Should -Not -Match '<script>'
        $html | Should -Match '&lt;script&gt;'
    }
    It 'creates findings' {
        (New-JVFinding -Id 'T1' -Severity High -Message 'sample').Severity | Should -Be 'High'
    }
    It 'rejects empty success' {
        { New-JVModuleResult -Name DNS -Status Success } | Should -Throw
        (New-JVModuleResult -Name DNS -Status NoData).Status | Should -Be 'NoData'
    }

    It 'does not write log with WhatIf' {
        $p = Join-Path $TestDrive 'whatif.jsonl'
        Write-JVLog -Path $p -Message sample -WhatIf
        Test-Path -LiteralPath $p | Should -BeFalse
    }
    It 'does not write csv with WhatIf' {
        $p = Join-Path $TestDrive 'whatif.csv'
        Export-JVCsv -Path $p -Data @() -WhatIf
        Test-Path -LiteralPath $p | Should -BeFalse
    }
    It 'does not write json with WhatIf' {
        $p = Join-Path $TestDrive 'whatif.json'
        Export-JVJson -Path $p -Data @() -WhatIf
        Test-Path -LiteralPath $p | Should -BeFalse
    }
    It 'does not write html with WhatIf' {
        $p = Join-Path $TestDrive 'whatif.html'
        New-JVHtmlReport -Path $p -Title Sample -Data @() -WhatIf
        Test-Path -LiteralPath $p | Should -BeFalse
    }
    It 'does not create run directory with WhatIf' {
        $before = @(Get-ChildItem -LiteralPath $TestDrive -Directory).Count
        New-JVAssessmentRun -OutputRoot $TestDrive -WhatIf
        @(Get-ChildItem -LiteralPath $TestDrive -Directory).Count | Should -Be $before
    }
    It 'exports JSON records' {
        $p = Join-Path $TestDrive 'records.json'
        Export-JVJson -Path $p -Data @([pscustomobject]@{Name='sample'}) -Confirm:$false
        (Get-Content -LiteralPath $p -Raw | ConvertFrom-Json).Name | Should -Be 'sample'
    }
    It 'rejects unsafe CSV headers' {
        $p = Join-Path $TestDrive 'unsafe.csv'
        { Export-JVCsv -Path $p -Data @([pscustomobject]@{'=bad'='x'}) } | Should -Throw
    }
    It 'encodes HTML headers' {
        $p = Join-Path $TestDrive 'header.html'
        New-JVHtmlReport -Path $p -Title Sample -Data @([pscustomobject]@{'<img>'='x'})
        Get-Content -LiteralPath $p -Raw | Should -Match '&lt;img&gt;'
    }
    It 'reports missing parent directory' {
        $p = Join-Path $TestDrive 'missing-parent/report.json'
        { Export-JVJson -Path $p -Data @() } | Should -Throw
    }
    It 'preserves existing log when WhatIf is used' {
        $p = Join-Path $TestDrive 'existing.jsonl'
        Write-JVLog -Path $p -Message first
        Write-JVLog -Path $p -Message second -WhatIf
        @(Get-Content -LiteralPath $p).Count | Should -Be 1
    }
    It 'neutralizes CSV prefix case 1' {
        $p = Join-Path $TestDrive 'prefix0.csv'
        $value = '+1'
        Export-JVCsv -Path $p -Data @([pscustomobject]@{Value=$value})
        (Import-Csv -LiteralPath $p).Value | Should -Be ("'" + $value)
    }
    It 'neutralizes CSV prefix case 2' {
        $p = Join-Path $TestDrive 'prefix1.csv'
        $value = '-1'
        Export-JVCsv -Path $p -Data @([pscustomobject]@{Value=$value})
        (Import-Csv -LiteralPath $p).Value | Should -Be ("'" + $value)
    }
    It 'neutralizes CSV prefix case 3' {
        $p = Join-Path $TestDrive 'prefix2.csv'
        $value = '@SUM(A1)'
        Export-JVCsv -Path $p -Data @([pscustomobject]@{Value=$value})
        (Import-Csv -LiteralPath $p).Value | Should -Be ("'" + $value)
    }
    It 'neutralizes CSV prefix case 4' {
        $p = Join-Path $TestDrive 'prefix3.csv'
        $value = '  =1'
        Export-JVCsv -Path $p -Data @([pscustomobject]@{Value=$value})
        (Import-Csv -LiteralPath $p).Value | Should -Be ("'" + $value)
    }
    It 'neutralizes CSV prefix case 5' {
        $p = Join-Path $TestDrive 'prefix4.csv'
        $value = "`t=1"
        Export-JVCsv -Path $p -Data @([pscustomobject]@{Value=$value})
        (Import-Csv -LiteralPath $p).Value | Should -Be ("'" + $value)
    }
}
