# CI pipeline / Pipeline de CI

Founder & Maintainer: Júlio Carlos Sanchez Vaz. Candidate v1.0.0, 21 December 2026.

Manual dispatch only for initial qualification. Two sequential Windows jobs, PowerShell 5.1 and 7, with 35 existing tests each. The gate verifies all 18 Core files against the original repository package, parses five Core scripts and the gate itself, checks the manifest and seven exports, analyzes Core scripts, and checks hashes again after testing. The two accepted warnings are PSUseShouldProcessForStateChangingFunctions at lines 154 and 222 of the immutable module (New-JVFinding and New-JVModuleResult). Any other diagnostic fails the gate. The gate itself has not undergone PSSA or runtime qualification. Future Core versions require reviewed baseline changes. Pinned package versions are not cryptographic package verification. Checkout SHA and signature evidence supplied by maintainer; runner compatibility remains untested. No deployment or release.

## Português

Disparo exclusivamente manual na homologação inicial. Dois jobs Windows sequenciais, PowerShell 5.1 e 7, com 35 testes existentes por ambiente. Verifica os 18 arquivos do Core, sintaxe dos cinco arquivos PowerShell e do próprio gate, manifesto, sete exportações, análise estática do Core e hashes após os testes. Somente os dois avisos documentados nas linhas 154 e 222 são aceitos. O próprio gate ainda não foi homologado em execução nem por PSSA. Mudanças futuras do Core exigem revisão da baseline. Versões fixas de módulos não equivalem a verificação criptográfica dos pacotes. SHA e assinatura do checkout conforme evidência do mantenedor; compatibilidade do runner pendente. Sem deploy ou release. Após homologação, avaliar gatilhos push e pull_request em mudança separada.
