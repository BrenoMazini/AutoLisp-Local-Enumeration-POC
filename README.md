# PoC de Auditoria Local via AutoLISP

[English version](README-EN.md)

PoC de auditoria local via AutoLISP no AutoCAD. O objetivo é demonstrar como um arquivo `.lsp`, quando carregado pelo AutoCAD, pode consultar informações locais usando funções documentadas do próprio AutoLISP.

Este projeto tem finalidade educacional e defensiva. Use apenas em laboratório, ambiente próprio ou auditoria autorizada.

## O que este PoC demonstra

O arquivo principal `EnumeracaoAutoLISP.lsp` executa automaticamente ao ser carregado no AutoCAD e gera um relatório TXT em:

```text
C:\Users\<usuário>\Desktop\AuditoriaLocal_Relatorio.txt
```

O script coleta informações locais como:

- Variáveis do AutoCAD relacionadas ao ambiente e à segurança.
- Chaves e valores do Windows Registry acessíveis ao usuário atual.
- Histórico local de `RunMRU` e `TypedPaths`.
- Configurações de `Proxy` do usuário.
- Unidades mapeadas em `HKEY_CURRENT_USER\Network`.
- Pontos de carregamento AutoLISP, como `acad.lsp`, `acaddoc.lsp`, `acadlt.lsp`, `acadltdoc.lsp` e `acad.rx`.
- Arquivos carregáveis pelo AutoCAD em caminhos avaliados, como `.lsp`, `.fas`, `.vlx`, `.mnl`, `.scr`, `.arx`, `.dbx`, `.crx`, `.dll` e `.dvb`.
- Resumo de riscos locais baseado em configurações como `SECURELOAD`, `TRUSTEDPATHS`, `LEGACYCODESEARCH`, `ACADLSPASDOC` e `SECUREREMOTEACCESS`.

## Isto é uma falha do AutoCAD?

Este PoC não deve ser tratado, isoladamente, como uma vulnerabilidade confirmada do AutoCAD ou como um CVE. Ele demonstra uma condição de risco: quando um ambiente permite o carregamento de código AutoLISP sem controles adequados, funções legítimas do AutoCAD podem ser usadas para enumerar informações locais.

O risco real depende da combinação de fatores como:

- Políticas de carregamento de LSP.
- Configuração de `SECURELOAD`.
- Conteúdo de `TRUSTEDPATHS`.
- Uso de caminhos confiáveis amplos, recursivos ou em rede.
- Configuração de `LEGACYCODESEARCH` e `ACADLSPASDOC`.
- Permissões do usuário no Windows.
- ACLs, EDR, AppLocker, WDAC e outras políticas corporativas.

## Regedit bloqueado não torna o Windows Registry inacessível

Uma presunção importante deste PoC é que bloquear `regedit.exe` não necessariamente impede que outros processos autorizados consultem o Windows Registry.

Tecnicamente, não se trata de uma "API do Regedit". O AutoCAD/AutoLISP expõe funções como `vl-registry-read` e `vl-registry-descendents`, que acessam o Windows Registry diretamente dentro do contexto do processo do AutoCAD e das permissões do usuário.

Portanto, uma política que bloqueia o editor `regedit.exe` pode impedir o usuário de abrir a ferramenta gráfica de edição do Registro, mas não necessariamente impede uma aplicação autorizada de consultar o Windows Registry por APIs próprias. Este PoC demonstra essa diferença no contexto do AutoCAD/AutoLISP.

Isso não significa bypass universal. O acesso ainda depende de permissões normais do Windows, políticas de aplicação, controles de segurança e do que o AutoCAD consegue executar no ambiente.

## Fora de escopo

Este projeto é somente leitura.

O mesmo vetor conceitual pode ser estendido para alteração de valores, inserção de valores e exclusão de chaves do Windows Registry quando uma aplicação autorizada possui permissões para isso. Este repositório não implementa, não ensina e não documenta esse comportamento.

Também ficam fora de escopo: `vl-registry-write`, alteração de configurações, persistência, evasão de controles, envio de dados para rede e exploração remota.

## Como usar

1. Abra o AutoCAD em um ambiente de teste autorizado.
2. Carregue `EnumeracaoAutoLISP.lsp` pelo fluxo normal do AutoCAD, como `APPLOAD`.
3. Ao carregar, o script executa automaticamente.
4. Verifique o relatório gerado no Desktop do usuário.

Também é possível chamar manualmente:

```lisp
(AuditoriaLocal)
(AuditoriaLocalExportaTxt)
(AuditoriaLocalExportaTxtPara "C:\\Temp\\AuditoriaLocal_Relatorio.txt")
```

## Saída no console

O script finaliza com `(princ)` vazio para evitar eco de dados no console do AutoCAD. A exportação principal é feita em arquivo TXT.

## Arquivos

- `EnumeracaoAutoLISP.lsp`: código principal da PoC.
- `EXEMPLO_RELATORIO.txt`: exemplo fictício e sanitizado do relatório exportado.
- `README.md`: documentação do projeto.
- `README-EN.md`: documentação do projeto em inglês.

## Limitações

- Não realiza exploração remota.
- Não envia dados para rede.
- Não altera chaves do Windows Registry.
- Não altera variáveis do AutoCAD.
- Não configura persistência.
- Não tenta evasão de controles de segurança.

## Recomendações defensivas

- Revisar `SECURELOAD` e usar uma configuração restritiva.
- Manter `TRUSTEDPATHS` com caminhos mínimos, específicos e controlados.
- Evitar caminhos confiáveis recursivos ou em rede quando não forem necessários.
- Revisar `LEGACYCODESEARCH` e `ACADLSPASDOC`.
- Controlar quem pode carregar arquivos `.lsp`, `.fas`, `.vlx`, `.arx` e similares.
- Usar AppLocker, WDAC, EDR e permissões de filesystem quando aplicável.
- Tratar bloqueio de `regedit.exe` como controle de ferramenta, não como fronteira completa de acesso ao Windows Registry.

## Referências

- Autodesk: [`vl-registry-read`](https://help.autodesk.com/cloudhelp/2017/DEU/AutoCAD-AutoLISP/files/GUID-0B9E26CF-2410-482E-B568-7FE05B9F013C.htm)
- Autodesk: [`vl-registry-descendents`](https://help.autodesk.com/cloudhelp/2024/FRA/AutoCAD-AutoLISP-Reference/files/GUID-3A2A4AA0-8799-4B0A-AD26-443A8B4DD9BE.htm)
- Autodesk: [Windows Registry functions for AutoLISP](https://help.autodesk.com/view/ACD/2027/ENU/?caas=caas%2Fdocumentation%2FACD%2F2014%2FENU%2Ffiles%2FGUID-E3D3DA29-AF63-41D3-865C-39E50FF31596-htm.html)
- Microsoft Learn: [ADMX DisableRegedit](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-shellcommandpromptregedittools)
- Microsoft / The Old New Thing: [blocking registry editing tools is not a complete Registry access boundary](https://devblogs.microsoft.com/oldnewthing/20241001-22/?p=110330)

## Aviso

Este material é fornecido para estudo de segurança, hardening e auditoria autorizada. Não use em sistemas de terceiros sem permissão.
