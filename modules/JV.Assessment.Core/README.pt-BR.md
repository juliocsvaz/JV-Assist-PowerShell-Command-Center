# JV.Assessment.Core 1.0.0
Founder & Maintainer: Júlio Carlos Sanchez Vaz. Licença MIT para código autorizado.

Biblioteca de execução de assessments, logs estruturados, relatórios CSV/JSON/HTML, achados e resultados de módulos. A versão 1.0.0 passou em 45/45 execuções planejadas em cada ambiente Windows (Windows PowerShell 5.1.26100.10248 e PowerShell 7.7.1) em 19/12/2026. Em 21/12/2026, a autorização de publicação e a configuração de segurança do repositório permanecem pendentes. Nenhum módulo externo de execução é incluído.

```powershell
Import-Module ./JV.Assessment.Core.psd1 -ErrorAction Stop
./Examples/Example-Assessment.ps1 -OutputRoot (Join-Path $env:TEMP 'JV-Assist-Demo')
```
Use diretórios locais confiáveis, dados fictícios e menor privilégio. Execute `Invoke-Pester -Path ./Tests -Output Detailed` com Pester 6.3.0 em laboratório. JSON e novos logs usam UTF-8 sem BOM; leia com -Encoding UTF8 no Windows PowerShell 5.1. CSV e HTML mantêm BOM. A mitigação CSV converte valores em texto e pode prefixar números negativos com apóstrofo. Consulte SECURITY.md, QUALITY.md e RELEASE-CHECKLIST.md.

O módulo não é assinado; Linux/macOS e cobertura de código não foram validados. Confira o SHA-256 do pacote com um registro de liberação confiável antes do uso. Consulte [English](README.md).
