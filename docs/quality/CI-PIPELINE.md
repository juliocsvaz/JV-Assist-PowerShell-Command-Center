# CI pipeline / Pipeline de CI

Founder & Maintainer: Júlio Carlos Sanchez Vaz. CI qualification evidence, 21 December 2026.

Manual dispatch only for initial qualification. Two sequential Windows jobs, PowerShell 5.1 and 7, with 35 existing tests each. The gate verifies all 18 Core files against the original repository package, parses five Core scripts and the gate itself, checks the manifest and seven exports, analyzes Core scripts, and checks hashes again after testing. The two accepted warnings are PSUseShouldProcessForStateChangingFunctions at lines 154 and 222 of the immutable module (New-JVFinding and New-JVModuleResult). Any other diagnostic fails the gate. The gate ran successfully in CI #3; the gate itself has not undergone PSSA analysis. Future Core versions require reviewed baseline changes. Pinned package versions are not cryptographic package verification. Checkout SHA and signature evidence supplied by maintainer; runner compatibility was demonstrated in CI #3 on the tested Windows runner. No deployment or release.

## Português

Disparo exclusivamente manual na homologação inicial. Dois jobs Windows sequenciais, PowerShell 5.1 e 7, com 35 testes existentes por ambiente. Verifica os 18 arquivos do Core, sintaxe dos cinco arquivos PowerShell e do próprio gate, manifesto, sete exportações, análise estática do Core e hashes após os testes. Somente os dois avisos documentados nas linhas 154 e 222 são aceitos. O gate foi executado com sucesso no CI #3; sua análise pelo PSSA permanece pendente. Mudanças futuras do Core exigem revisão da baseline. Versões fixas de módulos não equivalem a verificação criptográfica dos pacotes. SHA e assinatura do checkout conforme evidência do mantenedor; compatibilidade demonstrada no runner Windows testado no CI #3. Sem deploy ou release. Após homologação, avaliar gatilhos push e pull_request em mudança separada.

## Execution evidence / Evidência de execução

CI #3, commit `97ab5f39c59bfb0a38eb6d8b544ceade36be7ef3`, manual dispatch, 21 December 2026: success in 1m28s. Windows PowerShell 5.1.26100.34029 and PowerShell 7.6.11 each passed 35/35 tests, integrity and analyzer gates. Evidence supplied by the maintainer. CI #1 failed historically; CI #2 cancellation was confirmed on 22 December 2026. Logs for CI #1 and CI #2 were unavailable during the remote audit. No automatic run is expected for documentation commits. The later governance commit did not receive a separate CI run.

CI #3: sucesso em 1m28s, 35/35 testes por ambiente, integridade e análise aprovadas. Evidências fornecidas pelo mantenedor. CI #1 falhou no histórico; cancelamento do CI #2 confirmado em 22 de dezembro de 2026. Os logs do CI #1 e CI #2 estavam indisponíveis durante a auditoria remota. Não há disparo automático para commits de documentação; o commit posterior de governança não recebeu execução própria.
