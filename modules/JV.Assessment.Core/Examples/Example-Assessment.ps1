param([Parameter(Mandatory)][string]$OutputRoot)
Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'JV.Assessment.Core.psd1') -ErrorAction Stop
$run = New-JVAssessmentRun -OutputRoot $OutputRoot
$data = @(New-JVFinding -Id 'DEMO-01' -Severity Info -Message 'Synthetic example')
Write-JVLog -Path (Join-Path $run.Path 'events.jsonl') -Message 'Demo started'
Export-JVCsv -Data $data -Path (Join-Path $run.Path 'findings.csv')
Export-JVJson -Data $data -Path (Join-Path $run.Path 'findings.json')
New-JVHtmlReport -Title 'JV Assist demo' -Data $data -Path (Join-Path $run.Path 'report.html')
New-JVModuleResult -Name Demo -Status Success -RecordCount $data.Count
