# Quality / Qualidade
RC4 evidence (19 December 2026): 35 distinct Pester 6.3.0 cases (25 regression, 10 security), 35/35 on each Windows runtime (5.1.26100.10248 and 7.7.1); 20/20 interactive denial/approval scenarios across both. Total 90/90 planned executions, not code coverage. AST 5/5 on both; PSScriptAnalyzer 1.25.0 zero errors, two ShouldProcess warnings accepted for in-memory constructors New-JVFinding and New-JVModuleResult. Package integrity 14/14; 17 regex rules, one reviewed temporary-file deletion indicator. No Authenticode signatures. Linux/macOS untested. No security certification. INC-010 auxiliary AST syntax corrected and verified; no module change.

## Stable 1.0.0 — 19 December 2026 / 19 de dezembro de 2026

| Execution / Execução | Windows PowerShell 5.1.26100.10248 | PowerShell 7.7.1 |
|---|---:|---:|
| Regression / Regressão | 25/25 | 25/25 |
| Security / Segurança | 10/10 | 10/10 |
| Interactive / Interativos | 10/10 | 10/10 |
| Total | 45/45 | 45/45 |

Stable: 90/90 planned executions; RC4 + Stable: 180 successful executions, not distinct cases or code coverage. Five writing functions were tested with denial and approval. AST 5/5 in both runtimes; PSScriptAnalyzer 1.25.0 on PS7: zero errors and two accepted ShouldProcess warnings (in-memory constructors). Validation ZIP: 18/18 files, 17/17 checksums. Evidence supplied by maintainer; no independent certification.

Stable: 90/90 execuções planejadas; RC4 + Stable: 180 execuções aprovadas, não casos distintos nem cobertura de código. Cinco funções de escrita testadas com recusa e autorização. AST 5/5 nos dois ambientes; PSScriptAnalyzer 1.25.0 no PS7: zero erros e dois avisos aceitos (construtores em memória). ZIP de validação: 18/18 arquivos, 17/17 checksums. Evidências fornecidas pelo mantenedor; sem certificação independente.

21/12/2026: documentation-only repackaging authorized. All five PowerShell files (including manifest, example and tests) preserved byte for byte. No new runtime execution performed for this repackaging. / Reempacotamento exclusivamente documental autorizado; cinco arquivos PowerShell preservados byte a byte. Nenhuma nova execução realizada nesta etapa.

Module SHA-256: `7A718E33373FE193B47F0CDB6F3F17F5772812E63FF894BD007A8E298F38AF36`.
