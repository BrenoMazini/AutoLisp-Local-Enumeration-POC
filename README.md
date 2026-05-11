# PoC de Auditoria Local via AutoLISP

[English version](README-EN.md)

PoC defensiva de auditoria local via AutoLISP no AutoCAD.

O objetivo deste projeto é demonstrar como um arquivo `.lsp`, quando carregado pelo AutoCAD, pode consultar informações locais usando funções documentadas do próprio AutoLISP, dentro do contexto do usuário autenticado.

Este projeto tem finalidade educacional e defensiva. Use apenas em laboratório, ambiente próprio ou auditoria autorizada.

> Observação: apesar de o GitHub poder classificar arquivos `.lsp` como Common Lisp, este projeto utiliza AutoLISP voltado ao AutoCAD.

---

## Visão geral

O AutoCAD não é apenas uma ferramenta de desenho técnico. Ele também funciona como uma plataforma extensível, com suporte a scripts, automações, rotinas AutoLISP e customizações utilizadas em fluxos corporativos.

Essa capacidade é legítima e útil para produtividade, padronização e automação. Porém, em ambientes onde o carregamento de scripts não possui controle adequado, essa mesma superfície pode ser usada para enumeração local e interação com informações acessíveis ao usuário.

Esta PoC demonstra esse cenário de forma controlada.

---

## O que esta PoC demonstra

O arquivo principal `EnumeracaoAutoLISP.lsp` executa automaticamente ao ser carregado no AutoCAD e gera um relatório TXT em:

~~~text
C:\Users\<usuario>\Desktop\AuditoriaLocal_Relatorio.txt
~~~

A execução automática existe para demonstrar o comportamento comum de automações AutoLISP carregadas no AutoCAD. O script principal permanece somente leitura e apenas exporta um relatório local.

O script coleta informações locais como:

- Variáveis do AutoCAD relacionadas ao ambiente e à segurança.
- Chaves e valores do Windows Registry acessíveis ao usuário atual.
- Histórico local de `RunMRU` e `TypedPaths`.
- Configurações de proxy do usuário.
- Unidades mapeadas em `HKEY_CURRENT_USER\Network`.
- Pontos de carregamento AutoLISP, como:
  - `acad.lsp`
  - `acaddoc.lsp`
  - `acadlt.lsp`
  - `acadltdoc.lsp`
  - `acad.rx`
- Arquivos carregáveis pelo AutoCAD em caminhos avaliados, como:
  - `.lsp`
  - `.fas`
  - `.vlx`
  - `.mnl`
  - `.scr`
  - `.arx`
  - `.dbx`
  - `.crx`
  - `.dll`
  - `.dvb`
- Resumo de riscos locais baseado em configurações como:
  - `SECURELOAD`
  - `TRUSTEDPATHS`
  - `LEGACYCODESEARCH`
  - `ACADLSPASDOC`
  - `SECUREREMOTEACCESS`

---

## Isto é uma falha do AutoCAD?

Não necessariamente.

Esta PoC não deve ser tratada, isoladamente, como uma vulnerabilidade confirmada do AutoCAD ou como uma CVE.

O projeto demonstra uma condição de risco: quando um ambiente permite o carregamento de código AutoLISP sem controles adequados, funções legítimas do AutoCAD podem ser usadas para enumerar informações locais dentro das permissões do usuário.

O risco real depende da combinação de fatores como:

- Políticas de carregamento de arquivos LSP.
- Configuração de `SECURELOAD`.
- Conteúdo de `TRUSTEDPATHS`.
- Uso de caminhos confiáveis amplos, recursivos ou em rede.
- Configuração de `LEGACYCODESEARCH`.
- Configuração de `ACADLSPASDOC`.
- Permissões do usuário no Windows.
- ACLs locais.
- Controles como EDR, AppLocker, WDAC e políticas corporativas.

---

## Regedit bloqueado não torna o Windows Registry inacessível

Uma presunção importante desta PoC é que bloquear `regedit.exe` não necessariamente impede que outros processos autorizados consultem o Windows Registry.

Tecnicamente, não se trata de uma "API do Regedit". O AutoCAD/AutoLISP expõe funções como:

- `vl-registry-read`
- `vl-registry-write`
- `vl-registry-delete`
- `vl-registry-descendents`

Essas funções interagem com o Windows Registry dentro do contexto do processo do AutoCAD e das permissões do usuário.

Portanto, uma política que bloqueia o editor `regedit.exe` pode impedir o usuário de abrir a ferramenta gráfica de edição do Registro, mas não necessariamente impede uma aplicação autorizada de consultar o Windows Registry por outros caminhos.

Esta PoC demonstra essa diferença no contexto do AutoCAD/AutoLISP.

Isso não significa bypass universal. O acesso ainda depende de permissões normais do Windows, políticas de aplicação, controles de segurança e do que o AutoCAD consegue executar no ambiente.

---

## Laboratório controlado de escrita no Registro

A pasta `labs/` contém uma demonstração separada de criação, leitura, alteração e limpeza de valores no Windows Registry.

Esse laboratório usa somente a chave fictícia:

~~~text
HKEY_CURRENT_USER\Software\AutoLISP_PoC_Lab
~~~

O laboratório:

- Não executa automaticamente ao carregar.
- Não aceita caminho de Registro como argumento.
- Não usa `Run`.
- Não usa `RunOnce`.
- Não cria persistência.
- Não altera configurações reais do Windows.
- Não altera configurações reais do AutoCAD.
- Não altera proxy.
- Não cria tarefa agendada.
- Não realiza chamadas de rede.
- Não executa exploração remota.

O objetivo do laboratório é demonstrar, em chave inerte e controlada, que a mesma superfície técnica pode ser estendida para operações de escrita quando a aplicação e o usuário possuem permissão para isso.

---

## Fora de escopo

O script principal `EnumeracaoAutoLISP.lsp` é somente leitura.

Ficam fora de escopo no script principal:

- Alteração de chaves reais do Windows.
- Alteração de configurações reais do AutoCAD.
- Alteração de chaves de aplicações de terceiros.
- Uso de `Run` ou `RunOnce`.
- Inicialização automática.
- Persistência.
- Evasão de controles.
- Envio de dados para rede.
- Exploração remota.
- Execução de payloads.

Apenas o laboratório em `labs/` demonstra criação, alteração e limpeza de valores em uma chave fictícia e inerte.

---

## Ambiente de validação

~~~text
Sistema operacional: Windows 10 ou Windows 11
Aplicação: AutoCAD com suporte a AutoLISP
Carregamento: APPLOAD ou fluxo equivalente autorizado
Permissão: usuário local autenticado
Saída: C:\Users\<usuario>\Desktop\AuditoriaLocal_Relatorio.txt
~~~

O comportamento pode variar conforme versão do AutoCAD, políticas corporativas, permissões do usuário, EDR, AppLocker, WDAC e configurações locais de segurança.

---

## Como usar

1. Abra o AutoCAD em um ambiente de teste autorizado.
2. Carregue `EnumeracaoAutoLISP.lsp` pelo fluxo normal do AutoCAD, como `APPLOAD`.
3. Ao carregar, o script executa automaticamente.
4. Verifique o relatório gerado no Desktop do usuário.

Também é possível chamar manualmente:

~~~lisp
(AuditoriaLocal)
(AuditoriaLocalExportaTxt)
(AuditoriaLocalExportaTxtPara "C:\\Temp\\AuditoriaLocal_Relatorio.txt")
~~~

---

## Saída no console

O script finaliza com `(princ)` vazio para evitar eco de dados no console do AutoCAD.

A exportação principal é feita em arquivo TXT.

---

## Exemplo de saída

O repositório inclui o arquivo `EXEMPLO_RELATORIO.txt`, contendo uma saída fictícia e sanitizada.

Exemplo resumido:

~~~text
========================================
Auditoria Local via AutoLISP
========================================

## Ambiente AutoCAD
- LOGINNAME: usuario
- DWGPREFIX: C:\Projetos\
- SECURELOAD: 1
- TRUSTEDPATHS: C:\Program Files\Autodesk\...

## Windows Registry
- RunMRU: valores acessíveis ao usuário atual
- TypedPaths: caminhos digitados no Explorer
- Proxy: configuração do usuário
- Network: unidades mapeadas em HKCU

## Pontos de carregamento AutoLISP
- acad.lsp
- acaddoc.lsp
- acad.rx

## Resumo de riscos locais
- SECURELOAD deve ser revisado.
- TRUSTEDPATHS deve conter apenas caminhos controlados.
- Caminhos de rede ou graváveis por usuários devem ser avaliados.
~~~

---

## Arquivos

### `EnumeracaoAutoLISP.lsp`

Código principal da PoC. Realiza enumeração local e exporta o relatório TXT.

### `EXEMPLO_RELATORIO.txt`

Exemplo fictício e sanitizado do relatório exportado.

### `labs/LAB_Registro_Controlado.lsp`

Laboratório isolado para criação, leitura, alteração e limpeza de valores em chave fictícia do Registro.

### `labs/README.md`

Documentação do laboratório controlado em português.

### `labs/README_EN.md`

Documentação do laboratório controlado em inglês.

### `README.md`

Documentação principal em português.

### `README-EN.md`

Documentação principal em inglês.

---

## Limitações

- Não realiza exploração remota.
- Não envia dados para rede.
- Não altera chaves reais do Windows Registry no script principal.
- Não altera variáveis do AutoCAD.
- Não configura persistência.
- Não tenta evasão de controles de segurança.
- Não executa comandos externos.
- Não coleta credenciais.
- Não realiza movimentação lateral.
- Não tenta elevação de privilégio.

---

## Recomendações defensivas

- Revisar `SECURELOAD` e usar configuração restritiva.
- Manter `TRUSTEDPATHS` com caminhos mínimos, específicos e controlados.
- Evitar caminhos confiáveis recursivos ou em rede quando não forem necessários.
- Revisar `LEGACYCODESEARCH`.
- Revisar `ACADLSPASDOC`.
- Controlar quem pode carregar arquivos `.lsp`, `.fas`, `.vlx`, `.arx` e similares.
- Monitorar execução e carregamento de scripts AutoLISP.
- Usar AppLocker, WDAC, EDR e permissões de filesystem quando aplicável.
- Evitar que usuários comuns tenham permissão de escrita em diretórios confiáveis.
- Tratar bloqueio de `regedit.exe` como controle de ferramenta, não como fronteira completa de acesso ao Windows Registry.

---

## Possíveis pontos de detecção

Alguns pontos que podem ser avaliados por times defensivos:

- Carregamento de arquivos `.lsp` fora de diretórios corporativos esperados.
- Execução de AutoCAD carregando scripts de caminhos temporários, perfil do usuário ou compartilhamentos de rede.
- Alterações frequentes em `TRUSTEDPATHS`.
- Uso de caminhos confiáveis graváveis por usuários comuns.
- Criação ou modificação de arquivos AutoLISP em diretórios de inicialização.
- Interação incomum de processos autorizados com chaves sensíveis do Registro.
- Execução de automações CAD fora do fluxo esperado do usuário.

---

## Uso responsável

Este projeto deve ser usado apenas para:

- Estudo.
- Pesquisa defensiva.
- Hardening.
- Auditoria autorizada.
- Demonstração em laboratório.
- Conscientização de risco.

Não use este material em sistemas de terceiros sem autorização.

---

## Referências

- Autodesk: `vl-registry-read`
- Autodesk: `vl-registry-write`
- Autodesk: `vl-registry-delete`
- Autodesk: `vl-registry-descendents`
- Autodesk: Windows Registry functions for AutoLISP
- Autodesk: `SECURELOAD`
- Autodesk: `TRUSTEDPATHS`
- Microsoft Learn: Disable Registry Editing Tools
- Microsoft / The Old New Thing: blocking registry editing tools is not a complete Registry access boundary

---

## Licença

Este projeto é disponibilizado sob a licença MIT.

Consulte o arquivo `LICENSE` para mais detalhes.

## Aviso

Este material é fornecido para estudo de segurança, hardening e auditoria autorizada.

Não use em sistemas de terceiros sem permissão.
