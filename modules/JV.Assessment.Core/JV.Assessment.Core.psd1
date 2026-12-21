@{
    RootModule = 'JV.Assessment.Core.psm1'
    ModuleVersion = '1.0.0'
    GUID = 'e8eac945-826c-47db-ae82-9229d760b59d'
    Author = 'Júlio Carlos Sanchez Vaz'
    CompanyName = 'JV Assist'
    Copyright = '(c) 2026 Júlio Carlos Sanchez Vaz'
    Description = 'Shared assessment utilities for trusted local Windows environments.'
    PowerShellVersion = '5.1'
    FunctionsToExport = @('New-JVAssessmentRun','Write-JVLog','Export-JVCsv','Export-JVJson','New-JVFinding','New-JVHtmlReport','New-JVModuleResult')
    CmdletsToExport = @()
    VariablesToExport = @()
    AliasesToExport = @()
}
