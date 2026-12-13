#!/bin/bash
# Title: DRYa-GnuPG
# Description: Menu para operações GnuPG com explicações e confirmacao antes de executar




# Sourcing DRYa Lib 1: Color schemes
   __name__="drya-GnuPG.sh"  # Change to the name of the script. Example: DRYa.sh, ezGIT.sh, Patuscas.sh (Set this variable at the head of the file, next to title)
   v_lib1=$__RC_OS__/DRYa/all/lib/libraries/drya-lib-1-colors-greets.sh
   source $v_lib1 2>/dev/null || (read -s -n 1 -p "DRYa libs: $__name__: drya-lib-1 does not exist (error)" && echo )

   v_greet="DRYa"
   v_talk="DRYa-GnuPG: "



# Declare variables
   # Variables for external script drya-zip-unzip
   v_script_zp=$__RC_OS__/DRYa/all/bin/drya-zip-unzip.sh



function f_some_help {
   f_talk; echo "Info alias:"
           echo " > uDev: tell alias among: dryaSRC, drya.sh, drya-GnuPG.sh, fluNav.sh, variables location"
           echo 
   f_talk; echo "Info"
           echo " > Package 'gnupg' (GnuPG) when installed, provides the command \`gpg\`"
           echo
           echo " > Cuidado com 'Spoofing' significa falsificação de identidade digital."
           echo "   Alguém finge ser outra pessoa ou sistema (as chaves privadas podem sofrer spoofing)"
           echo "   As UID 'Name (comentario) <email>' podem ter por tras outras 'sec' (par de chaves) que nao aquele que parece"
           echo "   Uma vez que UID é so uma descricao, nao é fixo"
           echo
           echo " > fluNav: V"
           echo "   Existe \`V x\` para navegar para \$v_drya_gpg"
           echo "   (variavel exportada para o env) que normalmente aponta"
           echo "   para ~/.dryaGPG"



           # Flags para reduzir verbose do `gpg`
           #   --quiet → reduz a verbosidade (silencia mensagens de status).

           #   --batch → impede prompts interativos.
           #   
           #   --yes → assume “sim” nas confirmações.
           #   
           #   --no-tty → evita que o GPG use o terminal para entrada/saída (evita mensagens no TTY).
}

function f_permitir_variaveis_vazias {
   # Liga/Permite erros silenciosos, por exemplo a falta de iniciacao de variaveis (neste caso $1)
   set +u   
}

function f_deny_empty_vars {
   # Em Bash, `set -u` é uma boa pratica, ativa o modo nounset: faz com que o script termine com erro quando tenta utilizar uma variável que não foi definida (evita bugs silenciosos)

   # Para evitar erros, podemos tambem usar a syntax do bash para definir automaticamente valores de variaveis padrao caso um valor extra na seja definido pelo utilizador
   #     
   #   Definir um valor Standard/Pre-definido caso o utilizador nao introduza nenhum valor valido:
   #   `echo "Olá ${nome:-Visitante}"`
   #

   set -u  
}

function f_header {
   f_permitir_variaveis_vazias
   f_greet  
   f_deny_empty_vars 
}

function f_hline {
   f_permitir_variaveis_vazias
   v_ln=$(f_hzl)
   echo $v_ln
   f_deny_empty_vars 
}

function f_ls {
   # Usa simplesmente o comando `ls` para facilitar o autocomplete nos momentos em que algum menu pede um nome de um ficheiro de entrada

   f_permitir_variaveis_vazias
   f_hline
   f_talk; echo "Comando \`ls\` para facilitar:" 
   echo
   ls -pA
   f_hline
   f_deny_empty_vars 
}

function f_gpg_path {
   # Descobrir o path para o executavel OU acabar com um valor positivo. De ambas as formas o script nao acaba nem com erro nem com um valor inexistente. 

   GPG=$(command -v gpg)  
}

function f_install_now {
   # Confirmar se quer instalar ja o `gnupg`
  

   #bash pk ?? gnupg  # Retorna uma var $v_last_check"
   #echo "Last check: $v_last_check"
   #read -sn1



   # Usa drya-lib-1 para perguntar ao user se realmente quer Instalar
      v_txt="Install GPG" && f_anyK

   # Comando DRYa para detetar o pkg manager e adicionar o pacote
      bash pk + gnupg -y
      echo
}

function f_detetar_se_instalado_gpg {
   # Criar uma var $GPG com info do caminho do executavel

   # Descobrir o caminho do script instalado no OS
      f_gpg_path

   # Se nao existir nenhum, pergunta se quer instalar
      if [[ -z "$GPG" ]]; then

         f_header
         f_talk; echo "gpg não Instalado"
                 echo ' > Se nao quiser instalar, acede ao menu com `D gpg m`'
                 echo

         f_install_now  # uDev: Adicionar qqr outro comando para fazer bypass a esta fx e poder ser o menu a mesma
      fi

   # Descobrir o caminho do script (novamente, o user pode nao ter conseguido instalar no OS)
      f_gpg_path

   # Se continuar a nao existir nenhum, pergunta se quer realmente aceder ao menu
      if [[ -z "$GPG" ]]; then
         f_talk; echo "gpg não Instalado (confirmacao)"

         v_txt="Ver lista de comando à mesma" && f_anyK
      fi
}

function f_detetar_se_instalado_dependencias_zip_unzip {
   # Chamar drya-zip.unzip.sh para informar quais dependencias existem no sistema

   bash $__RC_OS__/DRYa/all/bin/drya-zip-unzip.sh test-dependencies
}
   

function f_confirm {
   # Confirma cada acao a ser tomada. A ultima linha de codigo vai acabar TRUE ou FALSE propositada. Aproveitando uma das palavras "reservadas" do bash 'true'
   
   #
   # Exemplo de utilizacao (fx que vai executar sempre)
   #
   #     if true; then
   #        echo "foo"
   #     fi
   #
   #
   #     > 'true' pode ser substituido por expressoes: $(...) ou [[ ... == ... ]]
   #
   #     > No Bash, o if não avalia valores diretamente, mas o status de saída do comando. Vai desde 'if' até ';'
   #
   #     > 'if' assim suporta argumentos $1, $var, etc...
   #     
   #     > Possibilidade: `if f_confirm $1`
   #
   #     > Possibilidade: `if f_confirm "Texto como argumento 1"`
   #

   # Definir uma var $v_msg e garantir que nao subscreve nenhuma var #v_msg que existisse antes desta fx
      # Nota: O valor das variaveis que sao iniciadas com `local` sao valores temporarios, aplicam-se só dentro dessa fx. Quando a fx acaba, a variavel volta ao valor anterior
      # Nota: Em bash, é possivel dar um valor standard a uma variavel caso o utilizador nao de nenhuma no promprt ou noutra fx do codigo

      local v_msg=${1:-"Confirma?"}

   # Perguntar Sim ou Nao (so vai preencer uma variavel)
      read -rn1 -p "$v_msg (y|N): " ans
      echo

   # Caso as letras y ou Y sejam encontradas, sao literalmente encontradas. Isso significa que no final dessa linha, o "exit status" acaba em "0" o que significa 'true'
      [[ "$ans" =~ ^[Yy]$ ]]
}

function f_run_with_confirm {
   f_permitir_variaveis_vazias
   local func="$1"
   f_deny_empty_vars 
   shift
   local message="$*"

   f_header
   f_talk; echo "Instruções \`$func\` : "
   echo " > $message"
   f_hline

   v_ask=$(f_talk)
   v_ask="${v_ask}Deseja continuar com esta ação?"

   if f_confirm "$v_ask"; then
     #echo
     $func
   else
     echo "Ação cancelada."
   fi

  f_anyC 
}

function f_generate_key {
   v_fx="f_generate_key"
   f_header;
   f_talk; echo "Opcao: $v_ans: $v_fx"
           echo 
   f_talk; echo "Mini Instrucoes:"
           echo

   f_vb_generate_key; f_hline


   # Gerar chaves com o prompt interativo do `gpg`
      f_talk; echo "Chaves > Gerar (interativo)"
              echo

      $GPG --full-generate-key

              echo

   # Print das chaves geradas
      v_generated=$($GPG --list-secret-keys --keyid-format LONG)

      f_talk; echo "Chave gerada:"
      [[ -n $v_generated ]] && echo " > $v_generated" || echo " > (nenhuma)"
      echo

   # Concluir com uma divisao
      f_hline
}

function f_import_key {
   f_vb_import_key 

   f_ls
   f_talk; echo "Importar Ficheiro de chave: "
           echo " > Comando \`gpg --import <file>\` (uDev: enviar para instrucoes)"
           echo

   f_talk; echo "Escolha o Ficheiro de chave a importar: "
   read    -erp " < " file
           echo

   [[ ! -f "$file" ]] && echo " < " && return
   $GPG --import "$file"
}

function f_export_public_key {
   f_vb_export_public_key 

   echo "Cada chave 'KeyID' tem um identificador legivel 'UID'"
   echo
   read -rp  "UID ou KEYID da chave pública a exportar: " key
   read -erp "Ficheiro de saída: " out
   $GPG --export --armor "$key" >"$out" && echo "Exportado para $out"
}

function f_export_private_key {
   f_vb_export_private_key 

   read -rp "UID ou KEYID da chave privada a exportar: " key
   read -rp "Ficheiro de saída (CUIDADO): " out
   if f_confirm "Exportar chave privada para $out? Isto é sensível. Continuar?"; then
      $GPG --export-secret-keys --armor "$key" >"$out" && echo "Exportado para $out"
   else
      echo "Cancelado."
   fi
}

function f_symmetric_encrypt__part_01_ask_input_file_interactively {
   # Asking during execution for an input file

   # uDev: Se em vez de um ficheiro for encontrada uma pasta, neste passo pergunta se quer compactar

  if [[ -n $v_arg_input ]]; then
    # Avoid Interactivelly asking for inputi file because we already previouslly knew what file we want
    # Variable $v_arg_input (given previouslly by other scripts) will assume the name $v_infile for this function to continue
    v_infile=$v_arg_input

  else
    # Prompt interactive file input $v_infile
    f_talk; echo "Ficheiro a encriptar: "
    read -erp " > " v_infile
    [[ ! -f "$v_infile" ]] && echo " > Ficheiro não existe." && return  # uDev: Quando o ficheiro nao existe, sugerir comprimir primeiro
                              echo
  fi
}

function f_symmetric_encrypt__part_02_rename_output_file_if_needed {
   # Asking if the user wants to rename the output file

  if [[ -n $v_arg_output ]]; then
    # Avoid Interactivelly asking for output file because we already previouslly knew what file we want
    # Variable $v_arg_output (given previouslly by other scripts) will assume the name $v_outfile for this function to continue
    v_outfile=$v_arg_output

  else
    # Prompt interactive file output $v_outfile
    f_talk; echo "Novo nome do ficheiro de saída: "
            echo " > Default: $v_infile.gpg" 
    read    -erp " > " v_outfile
            echo

    # Confirm if user wrote the extentions or not ( .tar.gz.gpg )
       # uDev

    v_outfile=${v_outfile:-"${v_infile}.gpg"}
  fi
}

function f_symmetric_encrypt__part_03_takeAction_encrypting {
   # Finally encrypt in the end (all previous data collected)

   f_talk; echo -n "Encrypting... "
           echo 

   $GPG --enable-progress-filter \
         --symmetric             \
         --cipher-algo AES256    \
         --output "$v_outfile"   \
                  "$v_infile"    \
         && echo " > Encription with passphrase to $v_outfile" \
         || echo " > Encryption not successfull"
}

function f_symmetric_encrypt {
   # Criptografia simetrica: encriptar
   # -c ou --symetric 

   # Verbose presentation
      f_header
      f_talk; echo "D gpg 7"
      f_hline

   # Verbose help
      f_vb_symmetric_store

   # List storage
      f_ls

   # Input file interactivelly (for encryption)
      f_symmetric_encrypt__part_01_ask_input_file_interactively 

   # Rename output file (if needed)
      f_symmetric_encrypt__part_02_rename_output_file_if_needed 

   # Take action (encrypting)
      f_symmetric_encrypt__part_03_takeAction_encrypting 
}

function f_symmetric_decrypt__part_01_ask_input_file {
  # Asking during execution for an input file

  # Either input file is previouslly given OR it prompts the user for which file to take in
    if [[ -n $v_arg_input ]]; then
      # Avoid Interactivelly asking for input file because we already previouslly knew what file we want
      # Variable $v_arg_input (given previouslly by other scripts) will assume the name $v_infile for this function to continue
      v_infile=$v_arg_input

    else
      # Prompt interactive file input as $v_infile
      f_talk; read -erp "Ficheiro de entrada (a desencriptar): " v_infile
    fi

  # Test once if file/directory exists or not
    if [[ ! -f "$v_infile" ]]; then
        echo "'Ficheiro' não encontrado" 

        if [[ -d "$v_infile" ]]; then
          echo      "'Pasta' encontrada... Quer comprimir primeiro? "
          bash $v_script_zp compac $v_infile
          read -snp " > uDev"
        fi
    fi

  # Test twice if file/directory exists or not. This time the script may abort
    if [[ ! -f "$v_infile" ]]; then
        echo "'Ficheiro' não encontrado novamente" 
        return    # uDev: Quando o ficheiro nao existe, sugerir comprimir primeiro
    fi 

   f_hline
}

function f_symmetric_decrypt__part_02_rename_output_file_if_needed {
  # Renaming output result of decrypted content

  if [[ -n $v_arg_output ]]; then
    # Avoid Interactivelly asking for output file because we already previouslly knew what file we want
    # Variable $v_arg_output (given previouslly by other scripts) will assume the name $v_outfile for this function to continue
    v_outfile=$v_arg_output

  else
    # Prompt interactive file output $v_outfile
    f_talk; echo "Novo nome do ficheiro de saída: "
            echo " > Default: $v_infile.gpg" 
    read    -erp " > " v_outfile
  fi

   # Confirm if user removed the extentions or not ( .tar.gz.gpg )
      # uDev
}

function f_symmetric_decrypt__part_03_takeAction_encrypting {
  if [ -z "$v_outfile" ]; then
    echo "Nenhum nome introduzido. Vai ser so imprimido no terminal" 
    f_hline
    #$GPG --quiet --batch -d $v_infile  # --batch indica que o programa deve funcionar em modo não interativo (batch mode) 
    $GPG --quiet -d $v_infile  

  else

    f_talk; echo -n "Decrypting... "
            echo 

    $GPG -o $v_outfile  \
         -d $v_infile   \
         && echo " > Decryption Sucessfull"    \
         || echo " > Decryption not successfull"
  fi
}

function f_symmetric_decrypt {
   # Criptografia simetrica: desencriptar
   # -d ou --decrypt

   # Verbose presentation
      f_header
      f_talk; echo "D gpg 17"
      f_hline

   # Verbose help
      f_vb_symmetric_decrypt 
   
   # List storage
      f_ls

    read -p "Debug: $v_arg_input : $v_arg_output"
   # Input file interactivelly (for decryption)
      f_symmetric_decrypt__part_01_ask_input_file 

   # Rename file (if needed)
      f_symmetric_decrypt__part_02_rename_output_file_if_needed 
   
   # Take action
      f_symmetric_decrypt__part_03_takeAction_encrypting 
}

function f_encrypt_for_recipient {
   # Criptografia assimetrica: encriptar
   # -e ou --encrypt

   f_vb_encrypt_for_recipient 

   read -e -rp "Ficheiro a encriptar: " infile
   [[ ! -f "$infile" ]] && echo "Ficheiro não existe." && return
   read -rp "UID/KEYID do destinatário: " recipient
   read -e   -rp "Ficheiro de saída: " outfile
   outfile=${outfile:-"${infile}.gpg"}
   if f_confirm "Deseja assinar o ficheiro com a sua chave privada?"; then
      $GPG --encrypt --sign --recipient "$recipient" --output "$outfile" "$infile"
   else
      $GPG --encrypt --recipient "$recipient" --output "$outfile" "$infile"
   fi
   echo "Ficheiro encriptado para $recipient em $outfile"
}

function f_decrypt_file {
   f_vb_decrypt_file 

   read -rp "Ficheiro a desencriptar: " infile
   [[ ! -f "$infile" ]] && echo "Ficheiro não existe." && return
   read -rp "Ficheiro de saída (ou Enter para default): " outfile
   outfile=${outfile:-"${infile%.gpg}"}
   $GPG --output "$outfile" --decrypt "$infile" && echo "Desencriptado para $outfile"
}

function f_sign_file {
   f_vb_sign_file 

   read -rp "Ficheiro a assinar: " infile
   [[ ! -f "$infile" ]] && echo "Ficheiro não existe." && return
   read -rp "Ficheiro de assinatura (.sig): " sigout
   sigout=${sigout:-"${infile}.sig"}
   $GPG --armor --detach-sign --output "$sigout" "$infile" && echo "Assinatura criada em $sigout"
}

function f_verify_signature {
   f_vb_verify_signature 

   # Note `read -e` permite usar 'readline' do bash interativo, ou seja, permite "autocomplete" com a tecla Tab e assim, encontra ficheiros ou diretorios que existam na pasta atual
   read -erp "Ficheiro original: " infile
   read -erp "Ficheiro .sig: " sig
   [[ ! -f "$infile" || ! -f "$sig" ]] && echo "Ficheiro(s) não encontrado(s)." && return
   $GPG --verify "$sig" "$infile"
}

function f_change_passphrase {
   f_vb_change_passphrase 

   read -rp "UID/KEYID da chave: " key
   echo "No prompt GPG, escreva: passwd"
   $GPG --edit-key "$key"
}

function f_show_key_fingerprints {
   f_vb_show_key_fingerprints 

   # Mostrar lista de Fingerprints publicas
      echo "Fingerprints públicas:"

      v_pub=$($GPG --fingerprint --keyid-format LONG)
      [[ -n $v_pub ]] && echo "$v_pub"
      [[ -z $v_pub ]] && echo " > none"
      echo

   # Mostrar lista de Fingerprints privadas
      echo "Fingerprints privadas:"
      v_priv=$($GPG --fingerprint --list-secret-keys --keyid-format LONG)
      [[ -n $v_priv ]] && echo "$v_priv"
      [[ -z $v_priv ]] && echo " > none"
      echo
}

function f_list_public_keys {
   f_header
   f_hline
   f_vb_list_public_keys
   f_anyC 


   f_hline
   f_talk; echo "Lista de Chaves públicas"
           echo ' > comando: `gpg --list-keys --keyid-format LONG`'
           echo

   v_list=$($GPG --list-keys --keyid-format LONG)

   if [[ -n $v_list ]]; then
      # Se existir alguma chave, apresenta no ecra
      echo "$v_list"
      v_last_search="keys-found"

   else 
      # Se nao existir alguma chave, apresenta no ecra que nao existe
      echo " > Nao existe nenhuma"
      v_last_search="keys-not-found"

   fi

   f_hline
}

function list_private_keys {
   echo "Chaves privadas (gpg --list-secret-keys):"
   $GPG --list-secret-keys --keyid-format LONG
   echo
}

function f_delete_key {
   f_vb_delete_key 

   f_list_public_keys 

   f_talk; echo "UID ou KEYID da chave pública a apagar: "
   
   if [[ $v_last_search == "keys-found" ]]; then
      read -erp " < " key

      if f_confirm "Apagar chave pública $key?"; then
         $GPG --batch --yes --delete-key "$key"
      fi
      if f_confirm "Apagar também a chave privada (se existir)?"; then
         $GPG --batch --yes --delete-secret-and-public-key "$key"
      fi

   else
      echo " > Nao existe nenhuma chave para apagar"
   fi

   f_anyC 
}

function f_backup_all_keys {
   f_vb_backup_all_keys 

   read -rp "Prefixo para ficheiros de backup: " out
   $GPG --export-secret-keys --armor >"${out}.secret.asc"
   $GPG --export --armor >"${out}.pub.asc"
   echo "Backups criados: ${out}.secret.asc e ${out}.pub.asc"
}

function f_restore_keys {
   f_vb_restore_keys 

   read -rp "Ficheiro de chaves a importar: " file
   [[ ! -f "$file" ]] && echo "Ficheiro não encontrado." && return
   $GPG --import "$file"
}


function f_check_gpg_agent {
   f_vb_check_gpg_agent 

   local count
   count=$($GPG --list-secret-keys --with-colons 2>/dev/null | grep -c '^sec' || true)
   if [[ "$count" -eq 0 ]]; then
      echo "Nenhuma chave privada encontrada."
   else
      echo "Encontradas $count chaves privadas:"
      $GPG --list-secret-keys --keyid-format LONG
   fi
}

function f_reset_GnuPG_like_fresh_install {
   v_dir=~/.gnupg

   f_header
   f_talk; echo "Reset ao pacote 'gnupg' (CUIDADO!)"
           echo " > Apagando $v_dir simula um reset TOTAL do ambiente GPG"
           echo " > Apaga todas as chaves publicas + privadas"
           echo " > Aconselha-se fazer um backup primeiro"
           echo " > É possivel mudar o diretorio do GPG pre-definido"
   f_hline

   if [[ -d $v_dir ]]; then
      f_talk; echo "Pasta existe:"
              echo " > $v_dir"
              echo


      v_ask=$(f_talk)
      v_ask="${v_ask}Quer apagar a pasta?"

      if f_confirm "$v_ask"; then
        #echo
        rm -rf $v_dir
      else
        echo "Ação cancelada."
      fi



   else
      f_talk; echo "Pasta nao existe:"
              echo " > $v_dir"
   fi

   f_hline 
   f_anyC 
}

function f_explaining_content_of_default_gnupg_directory {
   # Inspeciona todos os ficheiro dentro da pasta ~/.gnupg e explica o que sao

   f_header
   local dir="$HOME/.gnupg"

   if [ ! -d "$dir" ]; then
       echo "❌ A pasta ~/.gnupg não existe."
       echo
       return 1
   fi

   f_talk; echo "📂 Conteúdo da pasta ~/.gnupg:"

   f_hline
   f_talk; echo "📂 Conteúdo da pasta (com \`ls\`):"
   ls -pA ~/.gnupg
   f_hline
   

   f_talk; echo "📂 Conteúdo da pasta (info + instrucoes):"
   for item in "$dir"/*; do
       nome=$(basename "$item")
       case "$nome" in
           pubring.kbx)
               echo " > 🔐 $nome — Armazena as chaves públicas (formato moderno)."
               echo '    > .kbx é um formato de binario "keybox"'
               echo '    > Para print do conteudo: `gpg --list-keys --keyid-format LONG --fingerprint`'
               echo
           ;;
           trustdb.gpg)
               echo " > ✅ $nome — Base de dados de confiança das chaves (nível de confiança)."
               echo
           ;;
           random_seed)
               echo " > 🎲 $nome — Semente para geração de números aleatórios (segurança criptográfica)."
               echo
           ;;
           gpg.conf)
               echo " > ⚙️ $nome — Ficheiro de configuração personalizada do GnuPG (opcional)."
               echo
           ;;
           private-keys-v1.d)
               echo  " > 🔒 $nome/ — Contém as tuas chaves privadas (em ficheiros cifrados)."
               echo
           ;;
           openpgp-revocs.d)
               echo " > 🗑️ $nome/ — Certificados de revogação das tuas chaves (para desativar uma chave perdida)."
               echo
           ;;
           .#lk*)
               echo " > ⏳ $nome — Ficheiro temporário de bloqueio (*lock file*), usado para evitar acessos simultâneos. Pode ser apagado se não houver nenhum processo GPG a correr."
           ;;
           *)
               echo " > 📄 $nome — (ficheiro ou pasta desconhecido/personalizado)"
               echo
           ;;
       esac
   done

   echo " > Usa 'gpg --list-keys' e 'gpg --list-secret-keys' para listar as chaves públicas e privadas."
   f_hline

}

function f_only_convert_content_to_OpenPGP_no_encription {
   echo "uDev: gpg --store ..."
}

function f_only_convert_content_from_OpenPGP_no_encription {
   echo "uDev"
}

function f_decrypt_temporarily_into_file_then_edit_then_encrypt {

   f_greet
   f_talk; echo "Choice from Main Menu:"
           echo ' | 29  | Decrypt [file.txt.gpg to tmp.file.txt] > Edit > Encrypt'
           echo
   f_talk; echo "Temporarily open Encrypted files to edit, then encript"
           echo
           echo 'Steps the script will take:'
           echo '------------------------------------------------------------------'
           echo ' |  1 | File names like "tmp--" must be added to .gitignore'
           echo " |  2 | Copy file to decrypt "
           echo ' |    | (rename to "tmp--<name>")'
           echo ' |  3 | Decrypt a file [file.txt.gpg to tmp--file.txt]"'
           echo " |  4 | While Loop menu starts (to ask about files to change)"
           echo " |  5 | Use fzf to choose one file to edit"
           echo " |  6 | Use fzf to choose one text editor"
           echo " |  7 | Open..."
           echo " |  8 | Edit"
           echo " |  9 | Close..."
           echo " | 10 | While Loop menu either restarts or ends..."
           echo ' | 11 | Encrypt (with "tmp--" still written'
           echo ' | 12 | Ask the user if the proceedure was complete, uncorrupted'
           echo ' |    | If "yes" then:'
           echo ' |    |    1. Original file is deleted'
           echo ' |    |    2. Temporary file is renamed'
           echo ' |    | If "No" then:'
           echo ' |    |    1. Temporary file is deleted'
           echo ' | 13 | Delete ORIGINAl + rename the NEW VERSION'
           echo '------------------------------------------------------------------'
           echo 

   # Questionar [y/N] se o utilizador quer ou nao quer instalar
      f_talk; read -rp "Iniciar um processo? [y/N] " resposta
      case "$resposta" in

         [Yy])
            echo " > Script runs here... (uDev)"
         ;;

         *)
            echo " > Cancelado."
         ;;
      esac


   # Step 1: Decrypt 1 file
      f_hline
      f_talk; echo "Passo 1:"
      f_symmetric_decrypt      

   # Step 2: Choose a file to open and a text editor
      f_hline
      f_talk; echo "Passo 2:"
      f_talk; echo "Info: Choose 1 file to edit. [press ANY KEY to continue]: "
      read -sn1
      L0="DRYa: GnuPG: Choose 1 file to edit: "
      v_file=$(ls -AR | fzf --prompt="$L0")
      bash e $v_file
   
   # Step 3: Encrypt
      f_hline
      f_talk; echo "Passo 3:"
      f_symmetric_encrypt        

   # Step 4: Delete and Rename
      echo "uDev: Delete and Rename"
}

function f_stay_annonymous {
   f_vb_checklist_how_to_stay_annonymous
}

function f_inform_about_dryaSRC {
   f_talk; echo "Info inicial"
           echo ' > O comando `D gpg` tem 2 funcoes'
           echo "   uDev: Informar os atalhos que existem em dryaSRC"
           echo "   uDev: Informar que ENTER entra no proprio script"
           echo '         also put these infos on `D gpg h`'
           echo 
           echo "uDev: Informar os atalhos definidos em dryaSRC"
           echo 
           echo " ... (Any key to continue to GPG sofrware)"
           echo 
   
   read -sn1

   f_greet
}

function f_testing_drya_defaults {

   f_gpg_path


   f_talk; echo "Testing DRYa defaults"
           echo " > software 'gnupg' installed? '$GPG'" 
           echo " > software \"zip\" \"unzip\" installed?"
           echo " > Private key exists?"
           echo " > Apagar duplicados automaticamente?"
           echo "   (Sim)(Nao)(Copiar; Usar copia)"
           echo " > Pasta ~/.dryaGPG existe?"  # variavel exportada para o env: $v_drya_gpg
           echo " > Number of lines the terminal output STDOUT keeps"  #Numbers to small, allow less lines from the main menu. Or else, scroll will be needed when not using fzf
           echo 

   # uDev: Se houver erros: `read -sn1` com pedido ao user para resolver
   # [[ -z $GPG ]] && v_txt="Continuar a buscar comandos"
}

function f_vb_testing_drya_defaults {
   # Apos a fx f_testing_drya_defaults acumular variaveis de status, apenas as relevantes serao mesncionadas aqui, para deixar o user informado do estado atual, permanentemente

   f_talk; echo "Main Menu for \`gpg\`:"
   f_hline
   f_talk; echo "Status:"
           echo " > Tudo ok                (uDev)"
           echo " > Falta X                (uDev)"
           echo " > Permissoes de ~/.gnupg (uDev)"  # Costuma ser exigente com as permissoes. Usa `chmod 700 ~/.gnupg` para corrigir
           echo 
   f_talk; echo "Escolha uma opção (com instrucoes primeiro): "
}


function f_remove-dryaGPG-dir {
   v_base=$(basename $v_dryaGPG)
   v_base="~/$v_base"

   if [[ -d $v_dryaGPG ]]; then
      # So se existir a pasta é que executa o processo todo de apagar

      f_header
      f_talk; echo "Removing $v_base"
      f_hline

      f_talk; echo 'Listing storage `ls` helping decision:'
      echo
      ls -pA $v_dryaGPG
      f_hline
      echo
      v_txt="Delete $v_base" && f_anyK
      echo
      f_talk; echo "Removing $v_base"

      #cd ~   # At dryaSRC then is an fx 'drya' that detects this argument first. It will `cd $HOME` and then run `D gpg rm` allowing always to remove $v_dryaGPG even if the prompt is located there
      rm -rf  $v_dryaGPG
      [[ ! -d $v_dryaGPG ]] && echo " > done" 
      f_hline

   else
      f_talk; echo "Directory does not even exist: $v_base"
   fi
}













function f_vb_list_public_keys {
   # Instrucoes/Verbose curtas, sobre f_list_public_keys
   echo "Esta opção lista todas as chaves públicas disponíveis no seu keyring GPG."
}

function f_vb_check_gpg_agent {
   # Instrucoes/Verbose curtas, sobre f_check_gpg_agent 
   echo "Esta opção verifica se existem chaves privadas (secret keys) no seu sistema e lista as mesmas."
}

function f_vb_generate_key {
   # Instrucoes/Verbose curtas, sobre f_generate_key 
   echo "Será iniciado o assistente interativo para gerar uma nova chave GPG. Poderá ser necessário inserir nome, email e definir uma passphrase. Esta chave será armazenada localmente.";
}

function f_vb_import_key {
   # Instrucoes/Verbose curtas, sobre f_import_key 
   echo "Será importada uma chave a partir de um ficheiro existente (.asc, .gpg, etc.). Certifique-se de confiar na origem do ficheiro."
}

function f_vb_export_public_key {
   # Instrucoes/Verbose curtas, sobre f_export_public_key 
   echo "Irá exportar uma chave pública para um ficheiro. Pode ser partilhado com outros utilizadores para que possam encriptar mensagens para si."
}

function f_vb_export_private_key {
   # Instrucoes/Verbose curtas, sobre f_export_private_key 
   echo  "Exporta a sua chave privada (sensível) para um ficheiro. **Atenção:** quem tiver acesso a este ficheiro poderá agir como si. Guarde com segurança."
}

function f_vb_symmetric_store {
   # Instrucoes/Verbose curtas, sobre f_symmetric_encrypt 

   f_talk; echo "Info sobre esta fx: "
           echo  "  Encripta um ficheiro localmente utilizando apenas uma passphrase (sem chaves públicas). Apenas quem souber a senha vai poder desencriptar."
           echo  "  uDev: Informar se o resultado final (ficheiro final) é uma copia e mantem o original (ou se apaga o original e fica so o ficheiro final"
}

function f_vb_symmetric_decrypt {
   # Instrucoes/Verbose curtas, sobre f_symmetric_decrypt 
   f_talk; echo "Info sobre esta fx: "
           echo "Desencripta um ficheiro localmente utilizando apenas uma passphrase (sem chaves públicas). Apenas quem souber a senha poderá desencriptar."
}

function f_vb_encrypt_for_recipient {
   # Instrucoes/Verbose curtas, sobre f_encrypt_for_recipient 
   echo  "Irá encriptar um ficheiro para um destinatário específico utilizando a chave pública dele. Pode também optar por assinar o ficheiro com a sua chave privada."
}

function f_vb_decrypt_file {
   # Instrucoes/Verbose curtas, sobre f_decrypt_file 
   echo  "Desencripta um ficheiro previamente encriptado (por si ou por outro), utilizando a chave apropriada ou passphrase."
}

function f_vb_sign_file {
   # Instrucoes/Verbose curtas, sobre f_sign_file 
   echo  "Assina um ficheiro usando a sua chave privada (assinatura detached). O ficheiro original não é modificado."
}

function f_vb_verify_signature {
   # Instrucoes/Verbose curtas, sobre f_verify_signature 
   echo  "Verifica a autenticidade de um ficheiro usando a assinatura fornecida (.sig)."
}

function f_vb_change_passphrase {
   # Instrucoes/Verbose curtas, sobre f_change_passphrase 
   echo  "Permite alterar a passphrase de uma chave existente. Será aberta a interface interativa do GPG."
}

function f_vb_delete_key {
   # Instrucoes/Verbose curtas, sobre f_delete_key 
   echo  "Permite apagar uma chave pública e opcionalmente a chave privada associada. Esta ação é irreversível!"
}

function f_vb_backup_all_keys {
   # Instrucoes/Verbose curtas, sobre f_backup_all_keys 
   echo  "Exporta todas as suas chaves públicas e privadas para ficheiros de backup. Guarde estes ficheiros num local seguro e cifrado."
}

function f_vb_restore_keys {
   # Instrucoes/Verbose curtas, sobre f_restore_keys 
   echo  "Importa chaves públicas ou privadas a partir de ficheiros de backup exportados anteriormente."
}

function f_vb_show_key_fingerprints {
   # Instrucoes/Verbose curtas, sobre f_show_key_fingerprints 
   echo  "Mostra os fingerprints (impressões digitais) de todas as suas chaves públicas e privadas.
Serve para Verificação de identidade
1. Quando você recebe a chave pública de alguém, a fingerprint garante que a chave realmente pertence àquela pessoa.
2. Em vez de confiar cegamente na chave enviada, você compara a fingerprint com a que o dono publica em um site confiável ou te informa por outro meio seguro.
"

}


function f_vb_checklist_how_to_stay_annonymous {
   echo "Checklist on how to stay annonymous:"
   echo " > Intel Chips (CPU) has hardware spyware 'Intel ME0' with ability to manipulate THE ENTIRE OS, BIOS included"
   echo " > Chrome Browser: Google is using YOUR PC and RAM to THEIR A.I."
   echo " > Disable all automatic updates on your device. You should decide whats enters your machine, after reading the source code"
   echo " > Use as Less windows and more linux"
}



function f_GnuPG_main_menu {
   # Menu Principal GnuPG

   f_deny_empty_vars 

   # Apresentacao do menu: ASCII, mencionar vars relevantes, corpo/texto do menu
      f_header
      f_talk; echo "Opening Menu GPG"
              echo " (for encryption and decription ops)"
              echo
              echo ' Note: Print menu to std output: `D gpg m`'
              echo '       Open menu with `fzf`:     `D gpg fzf'
              echo
              echo " ... (Any key to open Menu"
              echo "      in 'Less' text editor)"
              echo
      read -sn1 

      #f_vb_testing_drya_defaults
      f_main_menu_text | less

   # Perguntar ao user: qual o numero da opcao que quer? (depois essa opcao, se tiver maiusculas, é convertido para minusculas)
      #f_talk; echo -n "Escolha uma opção: "
      #read -r v_ans
      
      #v_ans=${v_ans,,}   # Nota: Em bash, as virgulas dentro de ${var,,} servem para converter o texto em minusculas
                          #       Exemplo:  `case "${v_ans,,}" in ... esac`

   # Take action on the option choosen and given as answer
      #f_GnuPG_main_menu__take_action 

}

function f_test_on__switch_upkd_step1_from_Encrypted_to_Tar {
  # Testing 'exit state code' to see if previous step was sucessfull or not
    # Part 1: Good decryption? 
        [[ $v_code == "0" ]] && echo "hit: decrypted successfull"   && f_anyC
        [[ $v_code == "1" ]] && echo "hit: decrypted unsuccessfull" && f_anyC

    # Part 2: Test existence of valid Compacted Directory
        # uDev:

    # Part 3: If both previous steps were successfull, remove the original encrypted file
        # uDev:
}
function f_test_on__switch_upkd_step2_from_Tar_to_Decrypted {
# Testing 'exit state code' to see if previous step was sucessfull or not
    # Part 1: Good decompression? 
      [[ $v_code == "0" ]] && echo "Decompression successfull"   && f_anyC
      [[ $v_code == "1" ]] && echo "Decompression unsuccessfull" && f_anyC

    # Part 2: Test existence of valid Compacted Directory
      # uDev:

    # Part 3: If both previous steps were successfull, remove the original encrypted file
      # uDev:
}
function f_test_on__switch_upkd_step3_from_Decrypted_to_Tar {
  # testing 'exit state code' to see if previous step was sucessfull or not
    # part 1: good compression? 
        [[ $v_code == "0" ]] && echo "compression successfull"   && f_anyc
        [[ $v_code == "1" ]] && echo "compression unsuccessfull" && f_anyc

    # part 2: test existence of valid compacted directory
        # udev:

    # part 3: if both previous steps were successfull, remove the original encrypted file
        # udev:
}
function f_test_on__switch_upkd_step4_from_Tar_to_Encrypted {
  # testing 'exit state code' to see if previous step was sucessfull or not
    # part 1: good encryption? 
        [[ $v_code == "0" ]] && echo "Encryption successfull"   && f_anyc
        [[ $v_code == "1" ]] && echo "Encryption unsuccessfull" && f_anyc

    # part 2: test existence of valid compacted directory
        # udev:

    # part 3: if both previous steps were successfull, remove the original encrypted file
        # udev:
}

function f_main_menu_text {
   echo " | opc  | fx (all with info, except if \$1 is 'v')"
   echo ' | Arg  | Descricao da fx (+ info  || `v` for no info)'
   f_hline
   echo " |  0   | Status > DRYa default settings"
   echo " | 18   | Status > Reset package 'gnupg' (MUITO CUIDADO)"
   echo " | 19   | Status > Describing all contents at ~/.gnupg"
   f_hline
   echo " |  1   | Chaves > Listar as públicas / verificar existência"
   echo " |  2   | Chaves > Listar as privadas / verificar existência"
   echo " |  3   | Chaves > Gerar nova (interativo)"
   echo " |  4   | Chaves > Importar"
   echo " |  5   | Chaves > Exportar pública"
   echo " |  6   | Chaves > Exportar privada (cuidado)"
   echo " | 12   | Chaves > Mudar passphrase"
   echo " | 13   | Chaves > Apagar"
   echo " | 14   | Chaves > Backup de todas"
   echo " | 15   | Chaves > Restaurar"
   f_hline
   echo " | 20   | Convert > text/file to OpenPGP   (no encription)"
   echo " | 21   | Convert > OpenPGP   to text/file (no encription)"
   f_hline
   echo " |  7   | Encrypt > simétrica (com passphrase)"
   echo " | 17   | Decrypt > simétrica (com passphrase)"
   echo " | 25   | Encrypt > simétrica (com passphrase, fornecida como arg)"
   echo " | 26   | Decrypt > simétrica (com passphrase, fornecida como arg)"
   f_hline
   echo " |  7-  | Same as '7'  but also deletes original file (uDev)"
   echo " | 17-  | Same as '17' but also deletes original file (uDev)"
   echo " | 25-  | Same as '25' but also deletes original file (uDev)"
   echo " | 26-  | Same as '26' but also deletes original file (uDev)"
   f_hline
   echo " |  8   | Encrypt > assimetrica para destinatário (chave pública)"
   echo " |  9   | Decrypt > ficheiro"
   f_hline
   echo " |  10  | Assinaturas > Assinar ficheiro"
   echo " |  11  | Assinaturas > Verificar assinatura"
   echo " |  16  | Mostrar fingerprints (Testar chaves e seus donos)"
   f_hline
   echo " |  22  | Compress     (zip) "
   echo " |  23  | Decompress   (unzip) "
   echo ' |  24  | Dependencias (uDev: `D iu dp`)'
   f_hline
   echo ' |  27  | hjSplit > divide (uDev)'
   echo ' |  28  | hjSplit > join (uDev)' 
   f_hline
   echo ' |  29  | Swap Encryption|<->|Decryption File [file.txt.gpg to tmp.file.txt]'
   echo ' |  td  | Swap Encryption|<->|Decryption (file-path (repo omnilog (td.org)))'
   echo ' |  sc  | Swap Encryption|<->|Decryption File X from scratch paper'
   echo ' | upk  | Swap Encryption|<->|Decryption of File|Repo'
   echo ' | upkd | Swap Encryption|<->|Decryption of File|Repo'
   f_hline
   echo " | 22+7  | Compress     (zip) + Encrypt   (uDev)"
   echo " | 23+17 | Decompress (unzip) + Decrypt   (uDev)" 
   f_hline
   echo ' | 30  | Checklist: How to become annonymous; Avoid Spyware'
   echo ' | led | Ledger: Software the REGISTO de dividas (moeda alt)'
   f_hline
   echo " |  h  | Instucoes Base"
   echo " |  Q  | Sair"
}










# -------------------------------------------
# -- Functions above --+-- Arguments Below --
# -------------------------------------------









# Standard inicial fx
   f_detetar_se_instalado_gpg 
  #f_detetar_se_instalado_tar  (uDev)
   f_permitir_variaveis_vazias

# Se $1 for "v" isso impede as fx de enviar as info/instrucoes
   v_verbose=on                               # Valor pre-definido
   [[ $1 == "v" ]] && shift && v_verbose=offa # Altera o valor pre-definido 

if [ -z $1 ]; then

   f_greet 
   f_inform_about_dryaSRC 
   f_testing_drya_defaults 
   f_detetar_se_instalado_dependencias_zip_unzip

   # Tempo de espera, para que o utilizador possa ler o ecra
      echo
      read -sn 1 -p " ... (Any key to continue)"
      echo

   f_GnuPG_main_menu 

elif [ $1 == "." ] || [ $1 == "edit-self" ]; then
   bash e $__RC_OS__/DRYa/all/bin/drya-GnuPG.sh 

elif [ $1 == "h" ]; then
   f_header; f_some_help; f_anyC 

elif [ $1 == "m" ] || [ $1 == "menu" ]; then
   # Permite ver o menu à mesma, caso gpg nao esteja instalado
   f_talk; echo "Menu Principal"
   f_main_menu_text

elif [ $1 == "0" ]; then
   f_testing_drya_defaults; f_anyC 

elif [ $1 == "1" ]; then
   f_list_public_keys       

elif [ $1 == "2" ]; then
   f_check_gpg_agent        

elif [ $1 == "3" ]; then
   f_generate_key           

elif [ $1 == "4" ]; then
   f_import_key             

elif [ $1 == "5" ]; then
   f_export_public_key      

elif [ $1 == "6" ]; then
   f_export_private_key     

elif [ $1 == "7" ]; then
   [[ -n $2 ]] && v_arg2=$2 
   f_symmetric_encrypt

elif [ $1 == "8" ]; then
   f_encrypt_for_recipient  

elif [ $1 == "9" ]; then
   f_decrypt_file           

elif [ $1 == "10" ]; then
   f_sign_file              

elif [ $1 == "11" ]; then
   f_verify_signature       

elif [ $1 == "12" ]; then
   f_change_passphrase      

elif [ $1 == "13" ]; then
   f_delete_key             

elif [ $1 == "14" ]; then
   f_backup_all_keys        

elif [ $1 == "15" ]; then
   f_restore_keys           

elif [ $1 == "16" ]; then
   f_show_key_fingerprints  

elif [ $1 == "17" ]; then
   [[ -n $2 ]] && v_arg2=$2 
   f_symmetric_decrypt      

elif [ $1 == "18" ]; then
   f_reset_GnuPG_like_fresh_install 

elif [ $1 == "19" ]; then
   f_explaining_content_of_default_gnupg_directory; f_anyC 

elif [ $1 == "20" ]; then
   f_only_convert_content_to_OpenPGP_no_encription 

elif [ $1 == "21" ]; then
   f_only_convert_content_from_OpenPGP_no_encription 

elif [ $1 == "22" ] || [ $1 == "zip" ]; then
   if [[ -n $2 ]]; then
      shift  # Remove the argument '22'
      for i in $@; do
         bash $v_script_zp compac $i
      done

   else
      bash $v_script_zp compac
   fi

elif [ $1 == "23" ] || [ $1 == "unzip" ]; then
   bash $v_script_zp decompac

elif [ $1 == "24" ] || [ $1 == "List-Metadata" ]; then
   f_header
   f_talk; echo "Mostrar metadados de um pacote"
   f_ls

   f_talk; echo "Ficheiro a mostrar os metadados: "
   read -ep " > " v_ans
   echo

   #[[ -n $v_ans ]] && gpg --list-packets --verbose $v_ans || echo " > Nao selecionou nenhum ficheiro"

   [[ -n $v_ans ]] && gpg --list-packets --quiet $v_ans || echo " > Nao selecionou nenhum ficheiro"

elif [ $1 == "25" ]; then
   #f_symmetric_encrypt__passphrase_given_as_arg

#  Com o gpg podes passar a passphrase diretamente pela linha de comandos, embora isso tenha implicações de segurança (fica visível no histórico do shell e potencialmente em ps).  

   echo "exemplo"
   echo "gpg --batch --yes --passphrase 'minha_password' -c ficheiro.txt"

#  -c → encriptação simétrica
#  --batch → modo não interativo
#  --passphrase → fornece a password inline

elif [ $1 == "26" ]; then
   #f_symmetric_decrypt__passphrase_given_as_arg

   echo uDev

elif [ $1 == "27" ]; then
  echo "uDev: hjSplit"

elif [ $1 == "28" ]; then
  echo "uDev: hjSplit"

elif [ $1 == "29" ]; then
   f_decrypt_temporarily_into_file_then_edit_then_encrypt

elif [ $1 == "30" ]; then
   f_stay_annonymous

elif [ $1 == "i" ] || [ $1 == "install" ] || [ $1 == "install-gpg" ]; then
   f_install_now 

elif [ $1 == "ws" ]; then
   # Opcao dedicada ao DRYa Welcome screen
   # Managing and Informing about existent decrypted files in the system

   # Note: There are 3 situations:
   #       1. Dir is     found empty     > delete > dont bother (mention only to ssms)
   #       2. Dir is     found not empty > give a warning
   #       3. Dir is not found           > dont bother

   # Messages to send to ssms
      v_msg_1="DRYa-GnuPG: Removed empty dir $v_dryaGPG"
      v_msg_2="DRYa-GnuPG: No directory needs to be deleted with Decrypted files"

   function f_message_on_startup_screen {
      f_talk; echo -n       "GPG directory : "
        f_c8; echo          "existent!"
        f_rc; echo
   }

   if [[ -d $v_dryaGPG ]]; then
      # Pasta existe

      # Implementar opcao 1.
         rmdir $v_dryaGPG 2>/dev/null

      # Implementar opcao 2.
         v_status=$?
         [[ $v_status == "0" ]] && echo "$v_msg_1" >> $v_ssms
         [[ $v_status == "1" ]] && f_message_on_startup_screen 

   else
      # Implementar opcao 3.
         echo "$v_msg_2" >> $v_ssms
   fi


elif [ $1 == "op" ]; then
   # Tentar detetar que tipo de pacote é fornecido como arg $3 e tentar abrir

   #
   #  O GPG (GNU Privacy Guard) implementa o padrão OpenPGP (RFC 4880).
   #
   #  Um ficheiro .gpg é basicamente um container binário que pode conter:
   #   > dados cifrados (simétrica ou assimetricamente),
   #   > dados assinados (sem cifragem),
   #   > dados apenas “empacotados” (literal data packet),
   #   > combinações. Ex: cifrado + assinado
   #
   #  O formato interno tem “packets”  (estruturas identificadas por tipo): Public-Key Encrypted Session Key,
   #                                                                        Symmetrically Encrypted Data Packet, 
   #                                                                        Literal Data Packet, 
   #                                                                        etc.
   #

   #
   #  Listar os conteudos de um pacote/ficheiro .gpg
   #   > gpg --list-packets ficheiro.gpg
   #

   f_ls

elif [ $1 == "v" ] || [ $1 == "navigate-to-dryaGPG" ]; then
   # Navigate to $v_dryaGPG (if it does not exist, ask previously if should be created)


   #  # Note: This code is written at dryaSRC to allow `cd` in the main shell (does not `cd` in this sub-shell)
   #     if [ -d $v_dryaGPG ]; then
   #        # Se a pasta existir, navegar para la
   #        cd $v_dryaGPG 2>/dev/null
   #     else 
   #        # Se nao existir, mencionar so o erro
   #        echo -e "DRYa-GnuPG: Directory does not exist: \n > $v_dryaGPG"
   #     fi

   echo "This fx is working from dryaSRC" 1>/dev/null
         
   
elif [ $1 == "V" ] || [ $1 == "create-and-navigate-to-dryaGPG" ]; then
   # Create and Navigate to $v_dryaGPG

   #  # Note: This code is written at dryaSRC to allow `cd` in the main shell (does not `cd` in this sub-shell)
   #     if [ ! -d $v_dryaGPG ]; then
   #        # Se a pasta nao existir, criar a pasta, depois navegar la
   #        mkdir -p $v_dryaGPG
   #        cd       $v_dryaGPG 2>/dev/null
   #     else 
   #        # Se a pasta existir, navegar la
   #        cd $v_dryaGPG 2>/dev/null
   #     fi

   echo "This fx is working from dryaSRC" 1>/dev/null


elif [ $1 == "+" ] || [ $1 == "add-text-file-to-confidential-dir" ]; then
    f_header


   #  {
   #    "name": "GitHub",
   #    "username": "joao",
   #    "password": "abc123",
   #    "url": "https://github.com",
   #    "ultima-alteracao-de-password": "2025-10-25"
   #    "notes": "2FA ativo"
   #    "permissoes-de-leitura-desta-chave": "Naghori" "Dv!" "DvR+IsM" "DArve" "Flowreshe"
   #  }



   # Desencriptar um .tar
   #  gpg -d minha_pasta.tar.gz.gpg | tar -xz



   function f_create_new_nano_name {
      # Criar novo nome de ficheiro usando data com: Ano + Mes + Dia + Nanosegundos

      v_data=$(date +'%Y-%m-%d-%N')
      v_data="$v_data.txt"
   }

   # Garantir que esse nome nao existe ja, para nao dar erro ao criar
      f_create_new_nano_name 
      [[ -f $v_dryaGPG/$v_data ]] && echo "Nome ja existe (incrivel), reenicia este comando"

   mkdir -p $v_dryaGPG

   f_talk; echo "Creating sensitive data:"
   f_hline
   f_talk; echo    "Options:"
           echo    " > Plain text file (empty, with JSON)"
           echo    " > Directory       (empty, with JSON)"
           echo
           echo    " > If prompt is not at .dryGPG dir, New creations will be moved there"

   f_hline  

   f_talk; echo    "New name:"
           echo    " > Default: '$v_data' (current date)"

           read -p " > " v_sens
           echo


   v_sens=${v_sens:-"$v_data"}

   if [[ -n $v_sens ]]; then
      touch $v_dryaGPG/$v_sens
      echo " > Criado: $v_sens"

   else
      echo " > Nao Criado: $v_sens"
   fi

   f_hline  
   f_talk; echo "File content:"
   echo         " > (N)one (J)son (D)irectory (defaulti none)"
   read -p      " > " v_content
   echo

   
   f_hline
   f_talk; echo -n "Ready to edit "
     f_c5; echo -n "$v_sens"
     f_rc; echo    

   echo
   v_txt="Editar Ficheiro"; f_anyK
   echo

   bash e $v_sens

elif [ $1 == "add" ] || [ $1 == "add-dryaGPG-dir" ]; then
   mkdir -p $v_dryaGPG
   touch    $v_dryaGPG/y

elif [ $1 == "rm" ] || [ $1 == "remove-dryaGPG-dir" ]; then
   f_remove-dryaGPG-dir 

elif [ $1 == "compression-help" ] || [ $1 == "zip-info" ]; then
   bash $v_script_zp zip-info

elif [ $1 == "upk" ]; then
    # Act on "switch" and "switch back" for a specific folder
    # Actions for upk (private repository, will sit at a public PC)

    unset v_file  # If file exists it is this one
          v_file=$__RC_OS__/upk.tar.gz.gpg 

    unset v_dir   # If directory exists it is this one
          v_dir=$__RC_OS__/upk

    if [[ -f $v_file ]]; then
      f_talk; read -p "File detected. Going to decrypt next. Proceed? (uDev) "; echo
      v_arg_input="$v_file"
      #f_symmetric_decrypt
      #Confirm escape code 0 && Directory exists
      #Remove original encrypted file
      #Decompress from TAR to Directory
      #Confir Directory exists, remove Tar
      
    fi

    if [[ -d $v_dir ]]; then
      f_talk; read -p "Folder detected. Going to encrypt next. Proceed? (uDev) "; echo
      v_arg_input="$v_dir"
      #Compress to directory
      #f_symmetric_encrypt
    fi

elif [ $1 == "upkd" ]; then
   # Act on "switch" and "switch back" for a specific folder; Switch from Decrypted to Encrypted and vice-versa
   # This one is specific to $__RC_OS__/upk-Dv (private repository, will sit at a public PC)

   # Variables 
      # Name of this action
         v_action="upkd"

      # Preference in compression method
         v_method="tar-gz"

      # If file exists it takes these steps 1,2,3. And if directory exists it tekes thses steps 3,2,1
         unset v_switch_stp_1  v_switch_stp_2  v_switch_stp_3  

      # Taking IN either a file with passwords or a variable with one password
         v_wallet_file="$v_pin"  # Variable exported to `printenv` as a fake but usefull pin

      # Variable names for all the stages of this switch forwards and switch back
         v_switch_stp_1=$__RC_OS__/upk-Dv.tar.gz.gpg 
         v_switch_stp_2=$__RC_OS__/upk-Dv.tar.gz
         v_switch_stp_3=$__RC_OS__/upk-Dv

   if [[ -f $v_switch_stp_1 ]]; then
      # If file does exist, switch from Encrypted to Decrypted

      # Verbose Title
         f_header
         f_greet
         f_talk; echo    "File '$v_action' detected."
                 read -p " > Going to decompress and decrypt next. Proceed? "; echo

      # Step 1: Decryption  (Uses v_switch_stp_1 and renames to v_switch_stp_2)
        f_talk && echo "Step 1: Decrypt"; f_anyC; echo
         v_arg_input="$v_switch_stp_1"
        v_arg_output="$v_switch_stp_2"
        f_symmetric_decrypt # && v_code=$? 
        #f_test_on__switch_upkd_step1_from_Encrypted_to_Tar
              
      # Step 2: Decompression (Uses v_switch_stp_2 and renames to v_switch_stp_3)
        f_talk && echo "Step 2: Decompress"; f_anyC; echo
         v_arg_input="$v_switch_stp_2"
        v_arg_output="$v_switch_stp_3"  # Variable name to feed the function of Decompression and bypass input name manually interactivelly
        bash $v_script_zp upkd decompac $v_method $v_switch_stp_1 $v_switch_stp_2 # && v_code=$? 
        #f_test_on__switch_upkd_step2_from_Tar_to_Decrypted
               
   elif [[ -f $v_switch_stp_2 ]]; then
      # If the file is not found, but .tar.gz exists

      # Verbose Title
         f_talk; echo    "Compression about '$v_action' detected."
                 read -p " > Encrypt or Decrypt next? "; echo


      # uDev: add steps to come out THIS MIDDLE STAGE

   else
      # If file does not exist, it is either a directory or inexistent
      
      if [[ -d $v_switch_stp_3 ]]; then
         # If directory exists, switch from compressed to decompressed

         # Verbose Title
            f_header
            f_talk; echo    "Folder '$v_action' detected."
                    read -p " > Going to compress and encrypt next. Proceed? "; echo

         # Step 3: Compression (Uses v_switch_stp_3 and renames to v_switch_stp_2)
            f_talk && echo "Step 3: Compress"; f_anyC; echo
             v_arg_input="$v_switch_stp_1"
            v_arg_output="$v_switch_stp_2"
            bash $v_script_zp upkd compac $v_method $v_switch_stp_1 $v_switch_stp_2 # && v_code=$? 
            #f_test_on__switch_upkd_step3_from_Decrypted_to_Tar
                  
         # Step 4: Encryption (Uses v_switch_stp_2 and renames to v_switch_stp_1)
            f_talk && echo "Step 4: Encrypt"; f_anyC; echo
             v_arg_input="$v_switch_stp_2"
            v_arg_output="$v_switch_stp_1"
            f_symmetric_encrypt # && v_code=$? 
            #f_test_on__switch_upkd_step4_from_Tar_to_Encrypted
                  
      else
         # If file is non-existent, search $__dryaHOOKS__ to see if we clone repository: upk-Dv
         f_talk; echo "File does not exist"
                 echo " > uDev: search \$__dryaHOOKS__ to see repo:upk-Dv is automatically cloned"
      fi
   fi

elif [ $1 == "crack" ] || [ $1 == "bruteforce-crack" ]; then
   # Developing a tool to test cracking delays (simetric with passphrase)"
   f_talk; echo "uDev: Bruteforce attack on symmetric";

elif [[ $1 == "f" ]] || [ $1 == "fzf" ] || [ $1 == "force-fzf" ]; then
   # Opens main menu in fzf mode

   L0="DRYa: GnuPG: Main menu (fzf): "
   f_main_menu_text | fzf --cycle --tac --no-info --prompt="$L0"
   # uDev: If a valid line is Entered, execute it too

elif [ $1 == "q" ] || [ $1 == "Q" ]; then
   # Opcao de saisa deste script caso esteja a ser usado um menu com loop
   f_talk; echo "Exit"; exit 0 

else
   f_talk; echo "Opcao desconhecida"
fi
