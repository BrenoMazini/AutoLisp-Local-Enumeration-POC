;;; ============================================================================
;;; Metadados e escopo
;;; ============================================================================
;;; PoC de auditoria local em ambientes AutoCAD.
;;; O script apenas le informacoes locais e grava um relatorio TXT.

;;; ============================================================================
;;; Utilitarios
;;; ============================================================================

;;; Execucao defensiva

(defun AL:Tenta (Funcao Argumentos / Retorno)
  (setq Retorno (vl-catch-all-apply Funcao Argumentos))
  (if (vl-catch-all-error-p Retorno)
    nil
    Retorno
  )
)

;;; Texto e listas

(defun AL:GaranteLista (Valor)
  (if (listp Valor)
    Valor
    nil
  )
)

(defun AL:LimpaTexto (Texto)
  (if (= (type Texto) 'STR)
    (vl-string-trim " \t\"" Texto)
    Texto
  )
)

(defun AL:ComecaCom (Texto Prefixo / TamTexto TamPrefixo)
  (if (and (= (type Texto) 'STR) (= (type Prefixo) 'STR))
    (progn
      (setq TamTexto (strlen Texto)
            TamPrefixo (strlen Prefixo)
      )
      (and
        (>= TamTexto TamPrefixo)
        (= (substr Texto 1 TamPrefixo) Prefixo)
      )
    )
    nil
  )
)

(defun AL:TerminaCom (Texto Sufixo / TamTexto TamSufixo)
  (if (and (= (type Texto) 'STR) (= (type Sufixo) 'STR))
    (progn
      (setq TamTexto (strlen Texto)
            TamSufixo (strlen Sufixo)
      )
      (and
        (>= TamTexto TamSufixo)
        (= (substr Texto (+ 1 (- TamTexto TamSufixo))) Sufixo)
      )
    )
    nil
  )
)

(defun AL:DivideTexto (Texto Separador / Inicio Posicao Parte Lista TamSeparador)
  (if (not (= (type Texto) 'STR))
    (setq Texto "")
  )
  (if (not (= (type Separador) 'STR))
    (setq Separador "")
  )
  (setq Texto (AL:LimpaTexto Texto)
        Lista (list)
  )
  (cond
    ((or (null Texto) (= Texto ""))
      Lista
    )
    ((= Separador "")
      (list Texto)
    )
    (T
      (setq Inicio 0
            TamSeparador (strlen Separador)
      )
      (while (setq Posicao (vl-string-search Separador Texto Inicio))
        (setq Parte (AL:LimpaTexto (substr Texto (+ Inicio 1) (- Posicao Inicio))))
        (if (/= Parte "")
          (setq Lista (cons Parte Lista))
        )
        (setq Inicio (+ Posicao TamSeparador))
      )
      (setq Parte (AL:LimpaTexto (substr Texto (+ Inicio 1))))
      (if (/= Parte "")
        (setq Lista (cons Parte Lista))
      )
      (reverse Lista)
    )
  )
)

(defun AL:Texto (Valor / Texto Item)
  (cond
    ((null Valor) "<nil>")
    ((= (type Valor) 'STR) Valor)
    ((listp Valor)
      (setq Texto "(")
      (foreach Item Valor
        (if (= Texto "(")
          (setq Texto (strcat Texto (AL:Texto Item)))
          (setq Texto (strcat Texto " " (AL:Texto Item)))
        )
      )
      (strcat Texto ")")
    )
    (T (vl-princ-to-string Valor))
  )
)

;;; Busca e comparacao

(defun AL:ValorDaLista (Nome Lista / Item Retorno)
  (setq Retorno nil)
  (foreach Item Lista
    (if (and (listp Item) (= (car Item) Nome))
      (setq Retorno (cadr Item))
    )
  )
  Retorno
)

(defun AL:ValorNumericoP (Valor Numero)
  (cond
    ((numberp Valor) (= Valor Numero))
    ((= (type Valor) 'STR) (= Valor (itoa Numero)))
    (T nil)
  )
)

(defun AL:Unico (Item Lista / Existe Valor)
  (setq Existe nil)
  (foreach Valor Lista
    (if (= (strcase (AL:Texto Valor)) (strcase (AL:Texto Item)))
      (setq Existe T)
    )
  )
  (if Existe
    Lista
    (cons Item Lista)
  )
)

;;; ============================================================================
;;; Leitura segura
;;; ============================================================================

;;; Windows Registry

(defun AL:LerRegistro (Chave Valor)
  (AL:Tenta 'vl-registry-read (list Chave Valor))
)

(defun AL:SubChaves (Chave)
  (AL:GaranteLista (AL:Tenta 'vl-registry-descendents (list Chave)))
)

(defun AL:NomesValores (Chave)
  (AL:GaranteLista (AL:Tenta 'vl-registry-descendents (list Chave T)))
)

(defun AL:ValoresDaChave (Chave / Nome Lista)
  (setq Lista (list))
  (foreach Nome (AL:NomesValores Chave)
    (setq Lista (cons (list Nome (AL:LerRegistro Chave Nome)) Lista))
  )
  (reverse Lista)
)

;;; AutoCAD e ambiente

(defun AL:LerVariavel (Nome)
  (AL:Tenta 'getvar (list Nome))
)

(defun AL:LerAmbiente (Nome)
  (AL:Tenta 'getenv (list Nome))
)

;;; Filesystem

(defun AL:CaminhoValidoP (Caminho)
  (and
    (= (type Caminho) 'STR)
    (/= (AL:LimpaTexto Caminho) "")
  )
)

(defun AL:LerPasta (Caminho)
  (if (AL:CaminhoValidoP Caminho)
    (AL:GaranteLista (AL:Tenta 'vl-directory-files (list Caminho)))
    nil
  )
)

(defun AL:LerArquivos (Caminho)
  (if (AL:CaminhoValidoP Caminho)
    (AL:GaranteLista (AL:Tenta 'vl-directory-files (list Caminho "*.*" 0)))
    nil
  )
)

(defun AL:PastaExisteP (Caminho)
  (if (and (AL:CaminhoValidoP Caminho)
           (AL:Tenta 'vl-file-directory-p (list Caminho)))
    T
    nil
  )
)

;;; ============================================================================
;;; Caminhos e arquivos
;;; ============================================================================

;;; Normalizacao de caminhos

(defun AL:PastaDoArquivo (Caminho / Indice UltimaBarra Letra)
  (setq Indice 1
        UltimaBarra 0
  )
  (if (= (type Caminho) 'STR)
    (progn
      (while (<= Indice (strlen Caminho))
        (setq Letra (substr Caminho Indice 1))
        (if (or (= Letra "\\") (= Letra "/"))
          (setq UltimaBarra Indice)
        )
        (setq Indice (+ Indice 1))
      )
      (if (> UltimaBarra 0)
        (substr Caminho 1 UltimaBarra)
        Caminho
      )
    )
    nil
  )
)

(defun AL:LimpaTrustedPath (Caminho / Limpo)
  (setq Limpo (AL:LimpaTexto Caminho))
  (cond
    ((null Limpo) nil)
    ((AL:TerminaCom Limpo "\\...") (substr Limpo 1 (- (strlen Limpo) 4)))
    ((AL:TerminaCom Limpo "/...") (substr Limpo 1 (- (strlen Limpo) 4)))
    (T Limpo)
  )
)

;;; Classificacao de arquivos carregaveis

(defun AL:ExtensaoCarregavelP (Nome / Maiusculo Extensao Achou)
  (setq Maiusculo (if (= (type Nome) 'STR) (strcase Nome) "")
        Achou nil
  )
  (foreach Extensao '(".LSP" ".FAS" ".VLX" ".MNL" ".SCR" ".ARX" ".DBX" ".CRX" ".DLL" ".DVB")
    (if (AL:TerminaCom Maiusculo Extensao)
      (setq Achou T)
    )
  )
  Achou
)

(defun AL:ArquivosCarregaveisNaPasta (Caminho / Pasta Arquivo Lista)
  (setq Pasta (AL:LimpaTrustedPath Caminho)
        Lista (list)
  )
  (if (and Pasta (AL:PastaExisteP Pasta))
    (foreach Arquivo (AL:LerArquivos Pasta)
      (if (AL:ExtensaoCarregavelP Arquivo)
        (setq Lista (cons Arquivo Lista))
      )
    )
  )
  (reverse Lista)
)

;;; Classificacao de caminhos de risco

(defun AL:TrustedPathRecursivoP (Caminho / Limpo)
  (setq Limpo (AL:LimpaTexto Caminho))
  (and
    Limpo
    (or
      (AL:TerminaCom Limpo "\\...")
      (AL:TerminaCom Limpo "/...")
    )
  )
)

(defun AL:CaminhoAmploP (Caminho / Limpo Maiusculo)
  (setq Limpo (AL:LimpaTrustedPath Caminho)
        Maiusculo (if Limpo (strcase Limpo) "")
  )
  (or
    (= Maiusculo "\\")
    (= Maiusculo "/")
    (and (= (strlen Maiusculo) 2) (= (substr Maiusculo 2 1) ":"))
    (and (= (strlen Maiusculo) 3) (= (substr Maiusculo 2 2) ":\\"))
    (and (= (strlen Maiusculo) 3) (= (substr Maiusculo 2 2) ":/"))
  )
)

(defun AL:CaminhoDeRedeP (Caminho UnidadesMapeadas / Limpo Maiusculo Letra Unidade Achou)
  (setq Limpo (AL:LimpaTrustedPath Caminho)
        Maiusculo (if Limpo (strcase Limpo) "")
        Achou nil
  )
  (if (or (AL:ComecaCom Maiusculo "\\\\") (AL:ComecaCom Maiusculo "//"))
    (setq Achou T)
  )
  (if (and (not Achou) (>= (strlen Maiusculo) 2) (= (substr Maiusculo 2 1) ":"))
    (progn
      (setq Letra (substr Maiusculo 1 1))
      (foreach Unidade UnidadesMapeadas
        (if (= (strcase (car Unidade)) Letra)
          (setq Achou T)
        )
      )
    )
  )
  Achou
)

(defun AL:CaminhoDoUsuarioP (Caminho / Maiusculo)
  (setq Maiusculo (if (= (type Caminho) 'STR) (strcase Caminho) ""))
  (if (vl-string-search "\\USERS\\" Maiusculo)
    T
    nil
  )
)

;;; Perfil do usuario

(defun AL:NomeUsuario ( / Usuario)
  (setq Usuario (AL:LerVariavel "LOGINNAME"))
  (if (not (= (type Usuario) 'STR))
    (setq Usuario (AL:LerAmbiente "USERNAME"))
  )
  (if (= (type Usuario) 'STR)
    Usuario
    ""
  )
)

(defun AL:PastaPerfilUsuario ( / Perfil Usuario)
  (setq Perfil (AL:LerAmbiente "USERPROFILE"))
  (if (and (= (type Perfil) 'STR) (/= Perfil ""))
    Perfil
    (progn
      (setq Usuario (AL:NomeUsuario))
      (if (/= Usuario "")
        (strcat "C:\\Users\\" Usuario)
        ""
      )
    )
  )
)

(defun AL:CaminhoNoPerfil (Perfil Subpasta)
  (if (and
        (AL:CaminhoValidoP Perfil)
        (= (type Subpasta) 'STR)
        (/= (AL:LimpaTexto Subpasta) "")
      )
    (strcat Perfil "\\" (AL:LimpaTexto Subpasta))
    nil
  )
)

;;; ============================================================================
;;; Coleta do AutoCAD
;;; ============================================================================

;;; Variaveis do AutoCAD

(defun AL:ColetarVariaveis (Nomes / Nome Lista)
  (setq Lista (list))
  (foreach Nome Nomes
    (setq Lista (cons (list Nome (AL:LerVariavel Nome)) Lista))
  )
  (reverse Lista)
)

(defun AL:ColetarAmbienteAutoCAD ()
  (AL:ColetarVariaveis
    '("LOGINNAME" "ACADVER" "ACADPREFIX" "ROAMABLEROOTPREFIX" "LOCALROOTPREFIX" "TEMPPREFIX" "DWGPREFIX" "DWGNAME")
  )
)

(defun AL:ColetarSegurancaAutoCAD ()
  (AL:ColetarVariaveis
    '("SECURELOAD" "TRUSTEDPATHS" "LEGACYCODESEARCH" "ACADLSPASDOC" "SECUREREMOTEACCESS" "LISPSYS")
  )
)

;;; ============================================================================
;;; Coleta do Windows Registry
;;; ============================================================================

;;; Raizes e chaves de interesse

(defun AL:ColetarRaizesDoRegistry ( / Chave Filhos Lista)
  (setq Lista (list))
  (foreach Chave '("HKEY_CLASSES_ROOT" "HKEY_CURRENT_USER" "HKEY_LOCAL_MACHINE" "HKEY_USERS" "HKEY_CURRENT_CONFIG")
    (setq Filhos (AL:SubChaves Chave)
          Lista (cons (list Chave (list (list "Quantidade" (length Filhos)))) Lista)
    )
  )
  (reverse Lista)
)

(defun AL:ColetarUnidadesMapeadas ( / Unidade Chave Lista)
  (setq Lista (list))
  (foreach Unidade (AL:SubChaves "HKEY_CURRENT_USER\\Network")
    (setq Chave (strcat "HKEY_CURRENT_USER\\Network\\" Unidade)
          Lista
            (cons
              (list
                Unidade
                (AL:LerRegistro Chave "RemotePath")
                (AL:LerRegistro Chave "UserName")
                (AL:LerRegistro Chave "ProviderName")
              )
              Lista
            )
    )
  )
  (reverse Lista)
)

;;; Identidades e contexto do usuario

(defun AL:ColetarIdentidadesMicrosoft ( / Login Puid Cid Logins Chave)
  (setq Logins (AL:SubChaves "HKEY_CURRENT_USER\\Software\\Microsoft\\IdentityCRL\\UserExtendedProperties")
        Puid (list)
        Cid (list)
  )
  (foreach Login Logins
    (setq Chave (strcat "HKEY_CURRENT_USER\\Software\\Microsoft\\IdentityCRL\\UserExtendedProperties\\" Login)
          Puid (cons (list Login (AL:LerRegistro Chave "puid")) Puid)
          Cid (cons (list Login (AL:LerRegistro Chave "cid")) Cid)
    )
  )
  (list
    (list "ContasMicrosoft" Logins)
    (list "PUID" (reverse Puid))
    (list "CID" (reverse Cid))
  )
)

(defun AL:DominioUsuario ( / Dominio)
  (setq Dominio (AL:LerAmbiente "USERDOMAIN"))
  (if (= (type Dominio) 'STR)
    Dominio
    (AL:LerRegistro "HKEY_CURRENT_USER" "USERDOMAIN")
  )
)

(defun AL:ColetarWindowsRegistry ( / ChaveRun ChaveTyped ChaveProxy Identidades)
  (setq ChaveRun "HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\RunMRU"
        ChaveTyped "HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\TypedPaths"
        ChaveProxy "HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings"
        Identidades (AL:ColetarIdentidadesMicrosoft)
  )
  (list
    (list "RaizesDoRegistry" (AL:ColetarRaizesDoRegistry))
    (list "RunMRU" (AL:ValoresDaChave ChaveRun))
    (list "TypedPaths" (AL:ValoresDaChave ChaveTyped))
    (list "Proxy"
      (list
        (list "ProxyEnable" (AL:LerRegistro ChaveProxy "ProxyEnable"))
        (list "ProxyServer" (AL:LerRegistro ChaveProxy "ProxyServer"))
        (list "ProxyOverride" (AL:LerRegistro ChaveProxy "ProxyOverride"))
        (list "AutoConfigURL" (AL:LerRegistro ChaveProxy "AutoConfigURL"))
      )
    )
    (list "UnidadesMapeadas" (AL:ColetarUnidadesMapeadas))
    (list "ContasMicrosoft" (AL:ValorDaLista "ContasMicrosoft" Identidades))
    (list "PUID" (AL:ValorDaLista "PUID" Identidades))
    (list "CID" (AL:ValorDaLista "CID" Identidades))
    (list "DominioUsuario" (AL:DominioUsuario))
  )
)

;;; ============================================================================
;;; Coleta de pastas locais
;;; ============================================================================

;;; Pastas padrao do perfil e unidades mapeadas

(defun AL:ColetarPastasLocais
  (LetrasUnidades /
   Usuario Perfil Desktop Downloads Documentos Imagens
   Programas DiscoC DiscoD Letra Conteudo Mapeados)
  (setq Usuario (AL:NomeUsuario)
        Perfil (AL:PastaPerfilUsuario)
        Desktop (AL:LerPasta (AL:CaminhoNoPerfil Perfil "Desktop"))
        Downloads (AL:LerPasta (AL:CaminhoNoPerfil Perfil "Downloads"))
        Documentos (AL:LerPasta (AL:CaminhoNoPerfil Perfil "Documents"))
        Imagens (AL:LerPasta (AL:CaminhoNoPerfil Perfil "Pictures"))
        Programas (AL:LerPasta "C:\\Program Files")
        DiscoC (AL:LerPasta "C:\\")
        DiscoD (AL:LerPasta "D:\\")
        Mapeados (list)
  )
  (foreach Letra LetrasUnidades
    (setq Conteudo (list Letra (AL:LerPasta (strcat Letra ":\\")))
          Mapeados (cons Conteudo Mapeados)
    )
  )
  (list
    (list "Usuario" Usuario)
    (list "PerfilUsuario" Perfil)
    (list "Desktop" Desktop)
    (list "Downloads" Downloads)
    (list "Documentos" Documentos)
    (list "Imagens" Imagens)
    (list "ProgramFiles" Programas)
    (list "DiscoC" DiscoC)
    (list "DiscoD" DiscoD)
    (list "UnidadesMapeadas" (reverse Mapeados))
  )
)

;;; ============================================================================
;;; Coleta de carregamento AutoLISP
;;; ============================================================================

;;; Pontos de carregamento padrao

(defun AL:ColetarPontosCarregamentoAutoLISP ( / Nome Caminho Lista)
  (setq Lista (list))
  (foreach Nome '("acad.lsp" "acaddoc.lsp" "acadlt.lsp" "acadltdoc.lsp" "acad.rx")
    (setq Caminho (AL:Tenta 'findfile (list Nome))
          Lista (cons (list Nome Caminho) Lista)
    )
  )
  (reverse Lista)
)

;;; Caminhos combinados para avaliacao

(defun AL:ColetarCaminhosAvaliados
  (Seguranca Ambiente PontosCarregamento / TrustedPaths Caminho Item Lista)
  (setq Lista (list)
        TrustedPaths (AL:ValorDaLista "TRUSTEDPATHS" Seguranca)
  )
  (foreach Caminho (AL:DivideTexto TrustedPaths ";")
    (setq Lista (AL:Unico Caminho Lista))
  )
  (setq Caminho (AL:ValorDaLista "DWGPREFIX" Ambiente))
  (if (and Caminho (/= Caminho ""))
    (setq Lista (AL:Unico Caminho Lista))
  )
  (foreach Item PontosCarregamento
    (setq Caminho (AL:PastaDoArquivo (cadr Item)))
    (if Caminho
      (setq Lista (AL:Unico Caminho Lista))
    )
  )
  (reverse Lista)
)

(defun AL:ColetarArquivosCarregaveis (Caminhos / Caminho Lista)
  (setq Lista (list))
  (foreach Caminho Caminhos
    (setq Lista
      (cons
        (list
          (list "Caminho" Caminho)
          (list "Arquivos" (AL:ArquivosCarregaveisNaPasta Caminho))
        )
        Lista
      )
    )
  )
  (reverse Lista)
)

;;; ============================================================================
;;; Analise de riscos
;;; ============================================================================

;;; Estrutura dos achados

(defun AL:NovoRisco (Nivel Item Detalhe Riscos)
  (cons
    (list
      (list "Nivel" Nivel)
      (list "Item" Item)
      (list "Detalhe" Detalhe)
    )
    Riscos
  )
)

;;; Regras locais

(defun AL:AvaliarRiscos
  (Seguranca UnidadesMapeadas PontosCarregamento /
   Riscos SecureLoad LegacyCodeSearch AcadLspPorDesenho
   TrustedPaths Item Arquivo)
  (setq Riscos (list)
        SecureLoad (AL:ValorDaLista "SECURELOAD" Seguranca)
        LegacyCodeSearch (AL:ValorDaLista "LEGACYCODESEARCH" Seguranca)
        AcadLspPorDesenho (AL:ValorDaLista "ACADLSPASDOC" Seguranca)
        TrustedPaths (AL:ValorDaLista "TRUSTEDPATHS" Seguranca)
  )
  (if (AL:ValorNumericoP SecureLoad 0)
    (setq Riscos
      (AL:NovoRisco
        "ALTO"
        "SECURELOAD"
        (strcat
          "SECURELOAD esta desativado; o AutoCAD pode carregar "
          "codigo de locais menos restritos."
        )
        Riscos
      )
    )
  )
  (if (AL:ValorNumericoP LegacyCodeSearch 1)
    (setq Riscos
      (AL:NovoRisco
        "ALTO"
        "LEGACYCODESEARCH"
        "Legacy code search esta ativado; revise a ordem e os locais de carregamento."
        Riscos
      )
    )
  )
  (foreach Item (AL:DivideTexto TrustedPaths ";")
    (cond
      ((AL:TrustedPathRecursivoP Item)
        (setq Riscos
          (AL:NovoRisco
            "ALTO"
            "TRUSTEDPATHS"
            (strcat "TrustedPath recursivo: " Item)
            Riscos
          )
        )
      )
      ((AL:CaminhoDeRedeP Item UnidadesMapeadas)
        (setq Riscos
          (AL:NovoRisco
            "ALTO"
            "TRUSTEDPATHS"
            (strcat "TrustedPath em rede ou drive mapeado: " Item)
            Riscos
          )
        )
      )
      ((AL:CaminhoAmploP Item)
        (setq Riscos
          (AL:NovoRisco
            "ALTO"
            "TRUSTEDPATHS"
            (strcat "TrustedPath muito amplo: " Item)
            Riscos
          )
        )
      )
    )
  )
  (if (AL:ValorNumericoP SecureLoad 1)
    (setq Riscos
      (AL:NovoRisco
        "MEDIO"
        "SECURELOAD"
        (strcat
          "SECURELOAD esta em modo permissivo com aviso; revise se o ambiente "
          "exige bloqueio mais forte."
        )
        Riscos
      )
    )
  )
  (if (AL:ValorNumericoP AcadLspPorDesenho 1)
    (setq Riscos
      (AL:NovoRisco
        "MEDIO"
        "ACADLSPASDOC"
        "acad.lsp pode ser carregado a cada desenho; revise a necessidade operacional."
        Riscos
      )
    )
  )
  (foreach Item PontosCarregamento
    (setq Arquivo (cadr Item))
    (if (and Arquivo (AL:CaminhoDoUsuarioP Arquivo))
      (setq Riscos
        (AL:NovoRisco
          "MEDIO"
          "Carregamento AutoLISP"
          (strcat "Arquivo de carregamento em pasta de usuario: " Arquivo)
          Riscos
        )
      )
    )
  )
  (if (null Riscos)
    (setq Riscos
      (AL:NovoRisco
        "INFO"
        "Resumo"
        "Nenhum indicador ALTO ou MEDIO foi identificado pelas regras locais deste script."
        Riscos
      )
    )
  )
  (reverse Riscos)
)

;;; ============================================================================
;;; Funcao principal
;;; ============================================================================

(defun AuditoriaLocal
  ( /
    Ambiente Seguranca Registry UnidadesMapeadas PontosCarregamento
    CaminhosAvaliados ArquivosCarregaveis PastasLocais Retorno)
  (setq Ambiente (AL:ColetarAmbienteAutoCAD)
        Seguranca (AL:ColetarSegurancaAutoCAD)
        Registry (AL:ColetarWindowsRegistry)
        UnidadesMapeadas (AL:ValorDaLista "UnidadesMapeadas" Registry)
        PontosCarregamento (AL:ColetarPontosCarregamentoAutoLISP)
        CaminhosAvaliados (AL:ColetarCaminhosAvaliados Seguranca Ambiente PontosCarregamento)
        ArquivosCarregaveis (AL:ColetarArquivosCarregaveis CaminhosAvaliados)
        PastasLocais (AL:ColetarPastasLocais (mapcar 'car UnidadesMapeadas))
  )
  (setq Retorno
    (list
      (list "AmbienteAutoCAD" Ambiente)
      (list "SegurancaAutoCAD" Seguranca)
      (list "WindowsRegistry" Registry)
      (list "PastasLocais" PastasLocais)
      (list "PontosCarregamentoAutoLISP" PontosCarregamento)
      (list "CaminhosAvaliados" CaminhosAvaliados)
      (list "ArquivosCarregaveis" ArquivosCarregaveis)
      (list "ResumoRiscos" (AL:AvaliarRiscos Seguranca UnidadesMapeadas PontosCarregamento))
    )
  )
  Retorno
)

;;; ============================================================================
;;; Exportacao TXT
;;; ============================================================================

;;; Deteccao de pares

(defun AL:ParP (Item)
  (and
    (listp Item)
    Item
    (= (type (car Item)) 'STR)
    (= (length Item) 2)
  )
)

(defun AL:ListaDeParesP (Valor / Item Retorno)
  (setq Retorno nil)
  (if (and (listp Valor) Valor)
    (progn
      (setq Retorno T)
      (foreach Item Valor
        (if (not (AL:ParP Item))
          (setq Retorno nil)
        )
      )
    )
  )
  Retorno
)

;;; Escrita generica

(defun AL:EscreveDados (Arquivo Valor Recuo / Item)
  (cond
    ((null Valor)
      (write-line (strcat Recuo "<nil>") Arquivo)
    )
    ((AL:ListaDeParesP Valor)
      (foreach Item Valor
        (if (and (cadr Item) (listp (cadr Item)))
          (progn
            (write-line (strcat Recuo "- " (car Item) ":") Arquivo)
            (AL:EscreveDados Arquivo (cadr Item) (strcat Recuo "  "))
          )
          (write-line (strcat Recuo "- " (car Item) ": " (AL:Texto (cadr Item))) Arquivo)
        )
      )
    )
    ((listp Valor)
      (foreach Item Valor
        (write-line (strcat Recuo "- " (AL:Texto Item)) Arquivo)
      )
    )
    (T
      (write-line (strcat Recuo (AL:Texto Valor)) Arquivo)
    )
  )
)

(defun AL:EscreveRiscos (Arquivo Riscos / Risco Nivel Item Detalhe)
  (if Riscos
    (foreach Risco Riscos
      (setq Nivel (AL:ValorDaLista "Nivel" Risco)
            Item (AL:ValorDaLista "Item" Risco)
            Detalhe (AL:ValorDaLista "Detalhe" Risco)
      )
      (write-line (strcat "- [" Nivel "] " Item " - " Detalhe) Arquivo)
    )
    (write-line "- <nil>" Arquivo)
  )
)

;;; Montagem do relatorio

(defun AL:EscreveSecao (Arquivo Titulo Dados)
  (write-line "" Arquivo)
  (write-line (strcat "## " Titulo) Arquivo)
  (AL:EscreveDados Arquivo Dados "")
)

(defun AL:EscreveRelatorio (Arquivo Dados / Riscos)
  (write-line "AuditoriaLocal - Relatorio local de auditoria AutoLISP/AutoCAD" Arquivo)
  (write-line "Escopo: leitura local via AutoLISP; sem alteracao de registro, variaveis ou configuracoes." Arquivo)
  (AL:EscreveSecao Arquivo "Ambiente AutoCAD" (AL:ValorDaLista "AmbienteAutoCAD" Dados))
  (AL:EscreveSecao Arquivo "Seguranca AutoCAD" (AL:ValorDaLista "SegurancaAutoCAD" Dados))
  (AL:EscreveSecao Arquivo "Windows Registry coletado" (AL:ValorDaLista "WindowsRegistry" Dados))
  (AL:EscreveSecao Arquivo "Pastas locais e unidades mapeadas" (AL:ValorDaLista "PastasLocais" Dados))
  (AL:EscreveSecao Arquivo "Pontos de carregamento AutoLISP" (AL:ValorDaLista "PontosCarregamentoAutoLISP" Dados))
  (AL:EscreveSecao Arquivo "Caminhos avaliados" (AL:ValorDaLista "CaminhosAvaliados" Dados))
  (AL:EscreveSecao Arquivo "Arquivos carregaveis pelo AutoCAD" (AL:ValorDaLista "ArquivosCarregaveis" Dados))
  (setq Riscos (AL:ValorDaLista "ResumoRiscos" Dados))
  (write-line "" Arquivo)
  (write-line "## Resumo de riscos locais" Arquivo)
  (AL:EscreveRiscos Arquivo Riscos)
)

;;; Pontos publicos de exportacao

(defun AuditoriaLocalExportaTxtPara (Caminho / Dados Arquivo)
  (setq Dados (AuditoriaLocal)
        Arquivo (AL:Tenta 'open (list Caminho "w"))
  )
  (if Arquivo
    (progn
      (AL:EscreveRelatorio Arquivo Dados)
      (AL:Tenta 'close (list Arquivo))
      Caminho
    )
    nil
  )
)

(defun AuditoriaLocalExportaTxt ( / Perfil Caminho)
  (setq Perfil (AL:PastaPerfilUsuario))
  (if (/= Perfil "")
    (setq Caminho (strcat Perfil "\\Desktop\\AuditoriaLocal_Relatorio.txt"))
    (setq Caminho "AuditoriaLocal_Relatorio.txt")
  )
  (AuditoriaLocalExportaTxtPara Caminho)
)

;;; ============================================================================
;;; Execucao automatica
;;; ============================================================================

(defun AL:ExecutarAutomatico ( / Retorno)
  (setq Retorno (AL:Tenta 'AuditoriaLocalExportaTxt (list)))
  nil
)

(AL:ExecutarAutomatico)
(princ)
