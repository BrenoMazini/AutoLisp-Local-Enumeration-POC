;LABORATORIO CONTROLADO DE REGISTRO
  ;PoC local para demonstrar criação, leitura, alteração e limpeza.
  ;A chave usada é fixa e inerte:
  ;HKEY_CURRENT_USER\Software\AutoLISP_PoC_Lab
  ;Nao usa Run, RunOnce, politicas, proxy, AutoCAD real ou autostart.
  ;Nao executa automaticamente ao carregar.
;

;AJUDANTES GERAIS
  (defun LR:Tenta (Funcao Argumentos / Retorno)
    (setq Retorno (vl-catch-all-apply Funcao Argumentos))
    (if (vl-catch-all-error-p Retorno)
      nil
      Retorno
    )
  )

  (defun LR:ChaveLab ()
    "HKEY_CURRENT_USER\\Software\\AutoLISP_PoC_Lab"
  )

  (defun LR:ChavePermitidaP (Chave)
    (= Chave (LR:ChaveLab))
  )

  (defun LR:Texto (Valor)
    (cond
      ((null Valor) "<nil>")
      ((= (type Valor) 'STR) Valor)
      (T (vl-princ-to-string Valor))
    )
  )

  (defun LR:Resultado (Acao Valor)
    (list
      (list "Acao" Acao)
      (list "Chave" (LR:ChaveLab))
      (list "Resultado" Valor)
    )
  )

  (defun LR:Mostrar (Titulo Dados)
    (princ (strcat "\n" Titulo ": "))
    (prin1 Dados)
    (princ)
  )
;

;LEITURA E ESCRITA SEGURA
  (defun LR:Ler (Nome)
    (LR:Tenta 'vl-registry-read (list (LR:ChaveLab) Nome))
  )

  (defun LR:Escrever (Nome Valor / Chave)
    (setq Chave (LR:ChaveLab))
    (if (LR:ChavePermitidaP Chave)
      (LR:Tenta 'vl-registry-write (list Chave Nome Valor))
      nil
    )
  )

  (defun LR:ExcluirValor (Nome / Chave)
    (setq Chave (LR:ChaveLab))
    (if (LR:ChavePermitidaP Chave)
      (LR:Tenta 'vl-registry-delete (list Chave Nome))
      nil
    )
  )

  (defun LR:ExcluirChave ( / Chave)
    (setq Chave (LR:ChaveLab))
    (if (LR:ChavePermitidaP Chave)
      (LR:Tenta 'vl-registry-delete (list Chave))
      nil
    )
  )

  (defun LR:NomesValores ()
    (LR:Tenta 'vl-registry-descendents (list (LR:ChaveLab) T))
  )
;

;CRIAÇÃO E INSERÇÃO
  (defun LabRegistroCriar ( / Texto Numero Modo Observacao)
    (setq Texto (LR:Escrever "ValorTexto" "valor inicial do laboratorio")
          Numero (LR:Escrever "ValorNumeroTexto" "100")
          Modo (LR:Escrever "Modo" "laboratorio")
          Observacao (LR:Escrever "Observacao" "Chave ficticia criada para demonstracao controlada.")
    )
    (list
      (LR:Resultado "Criar ValorTexto" Texto)
      (LR:Resultado "Criar ValorNumeroTexto" Numero)
      (LR:Resultado "Criar Modo" Modo)
      (LR:Resultado "Criar Observacao" Observacao)
    )
  )
;

;LEITURA
  (defun LabRegistroLer ( / Nomes Texto Numero Modo Observacao)
    (setq Nomes (LR:NomesValores)
          Texto (LR:Ler "ValorTexto")
          Numero (LR:Ler "ValorNumeroTexto")
          Modo (LR:Ler "Modo")
          Observacao (LR:Ler "Observacao")
    )
    (list
      (list "Chave" (LR:ChaveLab))
      (list "ValoresEncontrados" Nomes)
      (list "ValorTexto" Texto)
      (list "ValorNumeroTexto" Numero)
      (list "Modo" Modo)
      (list "Observacao" Observacao)
    )
  )
;

;ALTERAÇÃO
  (defun LabRegistroAlterar ( / Texto Numero Observacao)
    (setq Texto (LR:Escrever "ValorTexto" "valor alterado no laboratorio")
          Numero (LR:Escrever "ValorNumeroTexto" "200")
          Observacao (LR:Escrever "Observacao" "Valor atualizado para demonstrar edicao controlada.")
    )
    (list
      (LR:Resultado "Alterar ValorTexto" Texto)
      (LR:Resultado "Alterar ValorNumeroTexto" Numero)
      (LR:Resultado "Alterar Observacao" Observacao)
    )
  )
;

;EXCLUSÃO DE VALORES
  (defun LabRegistroExcluirValores ( / Texto Numero Modo Observacao)
    (setq Texto (LR:ExcluirValor "ValorTexto")
          Numero (LR:ExcluirValor "ValorNumeroTexto")
          Modo (LR:ExcluirValor "Modo")
          Observacao (LR:ExcluirValor "Observacao")
    )
    (list
      (LR:Resultado "Excluir ValorTexto" Texto)
      (LR:Resultado "Excluir ValorNumeroTexto" Numero)
      (LR:Resultado "Excluir Modo" Modo)
      (LR:Resultado "Excluir Observacao" Observacao)
    )
  )
;

;LIMPEZA DO LABORATORIO
  (defun LabRegistroLimpar ( / Valores Chave)
    (setq Valores (LabRegistroExcluirValores)
          Chave (LR:ExcluirChave)
    )
    (list
      (list "Valores" Valores)
      (LR:Resultado "Excluir chave de laboratorio" Chave)
    )
  )
;

;FLUXO DE DEMONSTRAÇÃO MANUAL
  (defun LabRegistroFluxoCompleto ( / Criado LidoAntes Alterado LidoDepois Limpo)
    (setq Criado (LabRegistroCriar)
          LidoAntes (LabRegistroLer)
          Alterado (LabRegistroAlterar)
          LidoDepois (LabRegistroLer)
          Limpo (LabRegistroLimpar)
    )
    (list
      (list "Criacao" Criado)
      (list "LeituraInicial" LidoAntes)
      (list "Alteracao" Alterado)
      (list "LeituraDepois" LidoDepois)
      (list "Limpeza" Limpo)
    )
  )
;

;COMANDOS DO AUTOCAD
  (defun C:LABREGISTROCRIAR ( / Resultado)
    (setq Resultado (LabRegistroCriar))
    (LR:Mostrar "Criacao concluida" Resultado)
    (princ)
  )

  (defun C:LABREGISTROLER ( / Resultado)
    (setq Resultado (LabRegistroLer))
    (LR:Mostrar "Leitura concluida" Resultado)
    (princ)
  )

  (defun C:LABREGISTROALTERAR ( / Resultado)
    (setq Resultado (LabRegistroAlterar))
    (LR:Mostrar "Alteracao concluida" Resultado)
    (princ)
  )

  (defun C:LABREGISTROEXCLUIRVALORES ( / Resultado)
    (setq Resultado (LabRegistroExcluirValores))
    (LR:Mostrar "Exclusao de valores concluida" Resultado)
    (princ)
  )

  (defun C:LABREGISTROLIMPAR ( / Resultado)
    (setq Resultado (LabRegistroLimpar))
    (LR:Mostrar "Limpeza concluida" Resultado)
    (princ)
  )

  (defun C:LABREGISTROFLUXOCOMPLETO ( / Resultado)
    (setq Resultado (LabRegistroFluxoCompleto))
    (LR:Mostrar "Fluxo completo concluido" Resultado)
    (princ)
  )
;

;USO MANUAL
  ;Comandos digitaveis no AutoCAD:
  ;LABREGISTROCRIAR
  ;LABREGISTROLER
  ;LABREGISTROALTERAR
  ;LABREGISTROEXCLUIRVALORES
  ;LABREGISTROLIMPAR
  ;LABREGISTROFLUXOCOMPLETO
;
  ;Chamadas AutoLISP equivalentes:
  ;(LabRegistroCriar)
  ;(LabRegistroLer)
  ;(LabRegistroAlterar)
  ;(LabRegistroLer)
  ;(LabRegistroLimpar)
  ;(LabRegistroFluxoCompleto)
;

(princ)
