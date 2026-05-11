# Laboratório Controlado de Registro

Este diretório contém uma demonstração isolada de criação, leitura, alteração e limpeza de valores no Windows Registry usando AutoLISP.

O laboratório usa somente a chave fictícia:

```text
HKEY_CURRENT_USER\Software\AutoLISP_PoC_Lab
```

Essa chave não é usada pelo Windows para inicialização, persistência, política, proxy, AutoCAD ou execução automática.

## Arquivo

- `LAB_Registro_Controlado.lsp`: demonstra escrita e exclusão controladas em uma chave inerte de laboratório.

## O que o laboratório demonstra

- criação de uma chave fictícia em `HKCU`;
- inserção de valores de texto;
- leitura dos valores criados;
- alteração dos valores;
- exclusão dos valores;
- remoção da própria chave de laboratório.

## Limites de segurança

O código não aceita caminho de Registro como argumento. A chave é fixa no próprio arquivo.

O código não:

- usa `Run` ou `RunOnce`;
- cria persistência;
- executa programas no login;
- altera configurações reais do Windows;
- altera configurações reais do AutoCAD;
- altera proxy;
- usa tarefas agendadas;
- faz chamadas de rede;
- executa comandos externos;
- roda automaticamente ao carregar.

## Uso manual

Carregue o arquivo no AutoCAD em um ambiente de teste autorizado. Depois, voce pode chamar os comandos diretamente na linha de comando do AutoCAD:

```text
LABREGISTROCRIAR
LABREGISTROLER
LABREGISTROALTERAR
LABREGISTROEXCLUIRVALORES
LABREGISTROLIMPAR
```

Também é possível chamar as funções AutoLISP equivalentes com parênteses:

```lisp
(LabRegistroCriar)
(LabRegistroLer)
(LabRegistroAlterar)
(LabRegistroLer)
(LabRegistroLimpar)
```

Também existe um fluxo único de demonstração. Como comando do AutoCAD:

```text
LABREGISTROFLUXOCOMPLETO
```

Ou como chamada AutoLISP:

```lisp
(LabRegistroFluxoCompleto)
```

Esse fluxo cria a chave, lê os valores, altera os valores, lê novamente e limpa a chave ao final.

## Observação

Este laboratório existe para demonstrar a primitiva de escrita de forma controlada. Ele não deve ser adaptado para chaves reais de sistema, inicialização, política, persistência ou aplicações de terceiros.
