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

## Mitigação e detecção

Esta seção mostra como reduzir a superfície demonstrada pela PoC e como um time defensivo pode perceber seu uso indevido. Nenhum controle sozinho basta: as variáveis de segurança do AutoCAD só funcionam se os caminhos confiáveis não puderem ser alterados pelo próprio usuário.

### 1. Hardening do AutoCAD

| Variável / opção | Valor recomendado | Motivo |
|---|---|---|
| `SECURELOAD` | `2` (ou no mínimo `1`) | `2` carrega executáveis (`.lsp`, `.fas`, `.vlx`, `.mnl`, `.arx`, `.dll`...) **somente** de locais confiáveis. `1` (padrão) avisa antes de carregar de outros locais, mas o aviso pode ser aceito pelo usuário. `0` desativa a proteção e nunca deve ser usado. |
| `TRUSTEDPATHS` | Lista mínima de pastas específicas | Cada caminho listado é uma porta de entrada. Evite o sufixo `\...` (inclui subpastas recursivamente), compartilhamentos de rede genéricos e qualquer pasta dentro do perfil do usuário. |
| `LEGACYCODESEARCH` | `0` | Impede que o AutoCAD procure executáveis na pasta de inicialização e na pasta do desenho aberto. Bloqueia o cenário clássico de um `acaddoc.lsp` enviado junto com um `.dwg`. |
| `ACADLSPASDOC` | `0` | Com `0`, o `acad.lsp` é carregado só no primeiro desenho da sessão. Com `1`, ele roda em todo desenho aberto, o que multiplica o efeito de um `acad.lsp` adulterado. |
| Opção de inicialização `/safemode` | Usar em estações que só visualizam ou recebem desenhos externos | Inicia o AutoCAD sem carregar código executável. |

Recomendações de implantação:

- Distribua esses valores por perfil corporativo (arquivo `.arg` ou pacote de implantação da Autodesk) e reaplique por GPO/script de logon, em vez de depender da configuração manual de cada estação.
- Esses valores normalmente ficam no perfil do AutoCAD no Registro do usuário (`HKCU\Software\Autodesk\AutoCAD\<versão>\<produto>\Profiles\<perfil>\Variables`). Como o usuário pode alterar o próprio `HKCU`, trate a reaplicação periódica e o monitoramento (seção 3) como parte do controle.
- Confira os nomes e valores exatos na documentação da Autodesk para a versão em uso.

### 2. Sistema de arquivos e controle de execução

- **Caminhos confiáveis devem ser somente leitura para usuários comuns.** Se o usuário pode gravar em uma pasta listada em `TRUSTEDPATHS`, `SECURELOAD = 2` não protege nada.
- Mantenha as permissões padrão das pastas de instalação em `Program Files`, que o AutoCAD trata implicitamente como confiáveis.
- Mantenha os arquivos corporativos (`acad.lsp`, `acaddoc.lsp`, `.mnl`, `.fas`, `.vlx`) em um único repositório controlado, com escrita restrita ao time de CAD/TI e com hash de referência registrado.
- Use AppLocker/WDAC e permissões de sistema de arquivos para limitar o que o processo `acad.exe` e o usuário podem gravar e executar.
- Controle quem pode carregar `.lsp`, `.fas`, `.vlx`, `.arx`, `.dll` (via `NETLOAD`), `.dvb` e scripts `.scr`.
- Trate o bloqueio de `regedit.exe` como restrição de ferramenta, não como fronteira de acesso ao Registro: a PoC lê o Registro com funções nativas do AutoLISP, sem usar o `regedit`.
- Oriente os usuários a desconfiar de arquivos `acad*.lsp`, `acaddoc*.lsp` ou `.mnl` recebidos junto com desenhos de terceiros.

### 3. Detecção

| Fonte | Evento | O que observar |
|---|---|---|
| Sysmon | ID 11 (FileCreate) | Criação ou alteração de `acad.lsp`, `acaddoc.lsp`, `*.mnl`, `*.fas`, `*.vlx` fora do repositório corporativo, principalmente em perfis de usuário, pastas temporárias, pastas de projeto e compartilhamentos de rede. |
| Sysmon | ID 13 (RegistryEvent – valor definido) | Alteração de `TRUSTEDPATHS`, `SECURELOAD`, `LEGACYCODESEARCH` ou `ACADLSPASDOC` nos perfis do AutoCAD. |
| Sysmon | ID 12/13 | `acad.exe` criando ou alterando chaves fora de `Software\Autodesk`, como `...\CurrentVersion\Run`, `RunOnce`, políticas ou associações de arquivo. É o tipo de escrita que o laboratório `labs/` demonstra. |
| Sysmon | ID 1 (ProcessCreate) | Processos filhos de `acad.exe` como `cmd.exe`, `powershell.exe`, `wscript.exe`, `mshta.exe`, `rundll32.exe`. A PoC não faz isso, mas um script malicioso faria. |
| Sysmon | ID 3 (NetworkConnect) | `acad.exe` conectando a destinos fora dos serviços Autodesk e dos servidores de licença/arquivos esperados. |
| Windows Security | 4657 / 4663 (exige SACL) | Alteração de valores e acesso a chaves sensíveis do Registro e a pastas confiáveis do AutoCAD. |
| Inventário / EDR | Hash e caminho | Diferença entre os arquivos AutoLISP encontrados nas estações e a referência corporativa. |

Exemplo de trecho de configuração do Sysmon (adapte ao seu `sysmonconfig` e teste antes de implantar):

~~~xml
<RuleGroup name="AutoLISP" groupRelation="or">
  <FileCreate onmatch="include">
    <TargetFilename condition="end with">\acad.lsp</TargetFilename>
    <TargetFilename condition="end with">\acaddoc.lsp</TargetFilename>
    <TargetFilename condition="end with">.mnl</TargetFilename>
    <TargetFilename condition="end with">.fas</TargetFilename>
    <TargetFilename condition="end with">.vlx</TargetFilename>
  </FileCreate>
  <RegistryEvent onmatch="include">
    <TargetObject condition="end with">\TRUSTEDPATHS</TargetObject>
    <TargetObject condition="end with">\SECURELOAD</TargetObject>
    <TargetObject condition="end with">\LEGACYCODESEARCH</TargetObject>
    <TargetObject condition="end with">\ACADLSPASDOC</TargetObject>
    <Image condition="end with">\acad.exe</Image>
  </RegistryEvent>
  <ProcessCreate onmatch="include">
    <ParentImage condition="end with">\acad.exe</ParentImage>
  </ProcessCreate>
</RuleGroup>
~~~

A regra `Image ... \acad.exe` em `RegistryEvent` é ampla e gera bastante volume. Para reduzir o ruído, exclua `Software\Autodesk` e mantenha apenas escritas fora dessa árvore.

### 4. Inventário e caça

Exemplo em PowerShell, somente leitura, para inventariar arquivos de carregamento automático fora das pastas de instalação e gerar hashes para comparação:

~~~powershell
$raizes = @("$env:USERPROFILE", "$env:APPDATA\Autodesk", "\\servidor\projetos")
$nomes  = 'acad.lsp','acaddoc.lsp','acad.fas','acaddoc.fas','acad.vlx','acaddoc.vlx','*.mnl'

Get-ChildItem -Path $raizes -Recurse -File -Include $nomes -ErrorAction SilentlyContinue |
  Select-Object FullName, Length, LastWriteTime,
    @{ n = 'SHA256'; e = { (Get-FileHash $_.FullName -Algorithm SHA256).Hash } } |
  Export-Csv .\inventario_autolisp.csv -NoTypeInformation -Encoding UTF8
~~~

Ajuste `$raizes` para as pastas de projeto e compartilhamentos do ambiente. O relatório gerado pela própria PoC (`AuditoriaLocal_Relatorio.txt`) também serve como checklist da configuração de uma estação.

### 5. Resposta a um arquivo inesperado

1. Preserve o arquivo e registre hash, caminho, dono e data antes de removê-lo.
2. Procure o mesmo hash ou nome em outras estações, pastas de projeto e compartilhamentos. Malwares AutoLISP já se espalharam copiando `acaddoc.lsp` para as pastas dos desenhos, como no caso ACAD/Medre.A (ESET, 2012).
3. Revise `TRUSTEDPATHS`, `SECURELOAD` e as chaves `Run`/`RunOnce` do usuário afetado.
4. Verifique conexões de rede e processos filhos de `acad.exe` no período.
5. Corrija a causa: pasta confiável gravável, `SECURELOAD` permissivo ou `LEGACYCODESEARCH = 1`.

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
- Autodesk: `LEGACYCODESEARCH`
- Autodesk: `ACADLSPASDOC`
- Microsoft Sysinternals: Sysmon
- ESET: ACAD/Medre.A (2012)
- Microsoft Learn: Disable Registry Editing Tools
- Microsoft / The Old New Thing: blocking registry editing tools is not a complete Registry access boundary

---

## Licença

Este projeto é disponibilizado sob a licença MIT.

Consulte o arquivo `LICENSE` para mais detalhes.

## Aviso

Este material é fornecido para estudo de segurança, hardening e auditoria autorizada.

Não use em sistemas de terceiros sem permissão.
