# JV.Assessment.Core 1.0.0
Founder & Maintainer: Júlio Carlos Sanchez Vaz. MIT for authorized project code.

Shared utilities for assessment runs, structured logs, CSV/JSON/HTML reports, findings and module results. Version 1.0.0 passed 45/45 planned executions on each Windows runtime (Windows PowerShell 5.1.26100.10248 and PowerShell 7.7.1) on 19 December 2026. Publication authorization and repository security setup remain pending as of 21 December 2026. No runtime modules are bundled.

```powershell
Import-Module ./JV.Assessment.Core.psd1 -ErrorAction Stop
./Examples/Example-Assessment.ps1 -OutputRoot (Join-Path $env:TEMP 'JV-Assist-Demo')
```
Use trusted local directories, synthetic data and least privilege. Run `Invoke-Pester -Path ./Tests -Output Detailed` with Pester 6.3.0 in a lab. JSON and new logs are UTF-8 without BOM; read with explicit UTF8 on Windows PowerShell 5.1. CSV and HTML retain BOM. CSV mitigation converts values to text and may prefix negative numbers with an apostrophe. See SECURITY.md, QUALITY.md and RELEASE-CHECKLIST.md.

The module is unsigned; Linux/macOS and code coverage have not been validated. Verify the package SHA-256 against a trusted release record before use. See [Português](README.pt-BR.md).
