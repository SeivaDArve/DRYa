#/bin/bash
# Title: drya-zip-unzip
# Description: wrapper for zip commands (with drya syntax)
# Use:

# Usefull variables:
   __name__="drya-zip-unzip.sh"                     # Used to describe the name of current file with extention. Example: .exe .jpg .mp3
   __repo__="$__RC_OS__/DRYa"  # Used to describe the name of current repo, the repository that contains __name__
   v_ftf_talk="drya-zp: "                 # Used to better present text at `fzf` menus in the prompt area


# Sourcing DRYa Lib 1: Color schemes
   __name__="drya-zip-unzip.sh"  # Change to the name of the script. Example: DRYa.sh, ezGIT.sh, Patuscas.sh (Set this variable at the head of the file, next to title)
   v_lib1=$__RC_OS__/DRYa/all/lib/libraries/drya-lib-1-colors-greets.sh
   source $v_lib1 2>/dev/null || (read -s -n 1 -p "DRYa libs: $__name__: drya-lib-1 does not exist (error)" && echo )

   # Examples: f_greet, f_greet2, f_talk, f_done, f_anyK, f_Hline, f_horizlina, f_verticline, etc... [From the repo at: "https://github.com/SeivaDArve/DRYa.git"]
      v_greet="DRYa"
      v_talk="DRYa-zp: "


# uDev: aprender bruteforce para unzip: https://www.instagram.com/reel/DJfFjNpuvwW/?igsh=YTA3eDVuYTc2cmFt
#                                       https://www.instagram.com/reel/DHzW9hboyfH/?igsh=dWgyMnRnZWE4bGJo




# Bash passa a nao dar erro caso haja variaveis nao inicializadas
   set +u

function f_help {
   echo '
Argumentos `tar` (compactar + descompactar)
   -x (eXtract) é para extrair os dados do arquivo .tar.gz (usado apenas para descompactar).
   -c (Create) é para criar um arquivo tar (usado apenas para compactar).
   -z (gZip) é para manipular o arquivo .tar.gz em GZip.
   -v (Verbose) é para mostrar os arquivos conforme o tar os manipula. Quando estiver em uma conexão SSH lenta, você pode retirar este comando para não receber a lista completa de arquivos que foram compactados/descompactados.
   -f (File) é para definir que estamos trabalhando com arquivos, e não com uma fita ou outro dispositivo.

   Compactar:    `tar -czvf <novo-arquivo-de-saida.tar.gz> <pasta-de-entrada>`
   Descompactar: `tar -xzvf <arquivo-a-extrair.tar.gz>`

   `tar` so arquiva; 
   -z `gz`    compactar em .gz
   -j `bzip2` compactar em 
   -J `xz`    compactar em 







Comandos linux para pesquisar texto dentro de ficheiros compactados

   Tipo de ficheiro	| Comando correspondente
   ------------------|------------------------
   .gz	            | zgrep
   .bz2	            | bzgrep
   .xz	            | xzgrep
   .lzma	            | lzgrep
   .zst	            | zstdgrep
   .zip	            | zipgrep




Para descompactar .rar
   Tem de se intalar `unrar`
   `unrar x <arquivo-a-descompactar.rar> `
   `unrar x <arquivo-a-descompactar.rar> /caminho/de/destino/especifico`
   '
}

function f_about_possible_compression_dependencies {
   f_greet
   echo '
   Lista de pacotes disponiveis para compactar e descompactar ficheiros







   1. TAR, GZIP, BZIP2, XZ (nativos do Linux). Esses geralmente já vêm instalados por padrão.

   Se precisar garantir:
      sudo apt install tar gzip bzip2 xz-utils

   | .tar     | empacotador (não comprime)
   | .tar.gz  | usa gzip
   | .tar.bz2 | usa bzip2
   | .tar.xz  | usa xz






   2. ZIP (Dois pacotes a instalar, Ambos são open-source e amplamente compatíveis com Windows/macOS.)

   Se precisar garantir:
      sudo apt install zip unzip

   | zip   | cria arquivos .zip
   | unzip | extrai .zip







   3. RAR (Dois pacotes, um nao é FOSS. O outro que é FOSS so vai ate a versao 5)
   Se precisar garantir:
      sudo apt install unrar

   ou, se quiser uma alternativa livre:
      sudo apt install unar


   | unrar | extrai .rar (proprietário, leitura apenas)
   | rar   | cria .rar (também proprietário, pode baixar do site da RARLAB)
   | unar  | leitura livre, suporta RAR5+








   4. 7-Zip (.7z) Altamente recomendado no Linux: taxa de compressão excelente e software livre.

   Se precisar garantir:
      sudo apt install p7zip-full

   | 7z | cria e extrai .7z, .zip, .tar, etc.









   5. DAR (.dar) Pouco usado, mas poderoso para backups.

   Se precisar garantir:
      sudo apt install dar

   | dar | cria/extrai .dar









   6. Outros formatos úteis
      | Formato           | Pacote              | Comando
      ---------------------------------------------------------
      | .xz	              | xz-utils            | xz, unxz
      | .bz2              | bzip2               | bzip2, bunzip2
      | .lzma             | lzma                | lzma, unlzma
      | .zst  (Zstandard) | zstd                | zstd, unzstd
      | .iso	           | p7zip-full ou mount | 7z x arquivo.iso ou mount -o loop
   '
}

function f_test_existent_compression_dependencies {
   # Verificador de ferramentas de compactação e criptografia

   # uDev: passar isto para DRYa pre-requisitos

   # Lista de comandos a verificar
      comandos=( tar
                 gzip
                 bzip2
                 xz
                 zip
                 unzip
                 rar
                 unrar
                 7z
                 #dar
                 gpg
                 #unar
                 #atool
                 #zstd 
               )

   f_talk; echo "A verificar existencia de softwares no sistema..."
           echo " > Ferramentas de compactacao (Zip|Unzip):"
           echo 

   # Loop pelos comandos
      n=0  # Variavel que conta o numero de loops

      f_DG &>/dev/null; echo &>/dev/null # Running functions to print colorfull circles (but without output) because the content of those functions also provide the actuall colorfull circle as a variable. In this case $v_DG
      f_DR &>/dev/null; echo &>/dev/null # Running functions to print colorfull circles (but without output) because the content of those functions also provide the actuall colorfull circle as a variable. In this case $v_DR

      for cmd in "${comandos[@]}"; do
         ((n++))             # Adiciona +1 a variavel $n ou entao a opcao alternativa: `((n += 1))`  
         #echo -n "(${n}) "  # Adiciona no Verbose/Output o numero do loop sem quebra de linha. Este numero fica in-line com o `if then else` que se segue

         # Versao com `echo` (legacy)
         #     if command -v "$cmd" &> /dev/null; then
         #        echo "✅ ($n) $cmd    encontrado em: $(command -v "$cmd")"
         #     else
         #        echo "❌ ($n) $cmd    não encontrado — instale com: sudo apt install $cmd"
         #     fi

         # Versao com `printf` para que seja formatado o texto como colunas
            v_col1="9"
            v_col2="5"
            v_col3="8"
            v_col4="8"

            if command -v "$cmd" &> /dev/null; then
               v_var1="$v_DG ($n)"
               v_var2="$cmd"
               v_var3="[   encontrado   ]" 
               v_var4="em: $(command -v "$cmd")"
               printf " %-${v_col1}s %-${v_col2}s %-${v_col3}s %-${v_col4}s\n" "$v_var1" "$v_var2" "$v_var3" "$v_var4"

            else
               v_var1="$v_DR ($n)"
               v_var2="$cmd"
               v_var3="[ não encontrado ]"
               v_var4="instalar: \`sudo apt install $cmd\`"
               printf " %-${v_col1}s %-${v_col2}s %-${v_col3}s %-${v_col4}s\n" "$v_var1" "$v_var2" "$v_var3" "$v_var4"
            fi
      done
}

function f_test_dependency_existence__tar {
   # Testar se o software de comapctacao 'tar' existe

   v_cmd=tar

   f_hzl
   f_talk; echo "Testar se '$v_cmd' existe"

   if [[ -n $(command -v $v_cmd) ]]; then
      echo " > $v_cmd existe no sistema"
   else
      echo " > $v_cmd nao existe no sistema" 
      echo
      v_txt="Instalar '$v_cmd'"
      f_anyK && pk + $v_cmd 
   fi
}

function f_test_dependency_existence__gzip {
   # Testar se o software de comapctacao 'tar' existe

   v_cmd=gzip

   f_hzl
   f_talk; echo "Testar se '$v_cmd' existe"

   if [[ -n $(command -v $v_cmd) ]]; then
      echo " > $v_cmd existe no sistema"
   else
      echo " > $v_cmd nao existe no sistema" 
      echo
      v_txt="Instalar '$v_cmd'"
      f_anyK && pk + $v_cmd 
   fi
}

function f_choose_compression_method_interactively {
   f_hzl
   f_talk; echo "Escolha qual formato para 'Compactar'"
           echo "         (dependencias serao instaladas)"
           echo "         (default: \`1\` \`tar.gz\`)"
   read -p      " > " v_formt

   # Se nada for introduzido no `read`, pre-definir a a variavel com um valor fixo
      v_formt=${v_formt:-"tar"}  

   echo " > Selecionado: $v_formt (outros formatos: uDev)"
}

function f_ls {
   # Usa simplesmente o comando `ls` para facilitar o autocomplete nos momentos em que algum menu pede um nome de um ficheiro de entrada

   f_hzl
   f_talk; echo "Comando List Storage \`ls\` para facilitar:" 
   echo
   ls -pA
   f_hzl
}

function f_help_how_to_manually_compac_with_tar_gz {
   # Info: How to manually compact with 'tar' and 'gzip'
   
   #   tar -czf arquivo.tar.gz nome_da_pasta/
   #       `-c` create  (cria um novo arquivo tar)
   #       `-z` gzip    (comprime usando gzip, gerando .tar.gz)
   #       `-f` file    (indica o nome do arquivo de saída)
   #       `-v` verbose (mostra cada ficheiro manipulado)
   
   f_hzl
   f_talk; echo "Info: como Compactar manualmente:" 
           echo ' > `tar -czvf <novo-arquivo-de-saida.tar.gz> <pasta-de-entrada>`'
}

function f_input_directory_to_compact {
   # Interactivelly choose one directory to compress

   if [[ -n $v_arg_input ]]; then
      # Nao interativo. Se no prompt ja foi dado um argumento a indicar o nome do ficheiro
      f_talk; echo "Argumento dado como input: $v_arg_input" 
      f_anyC
      v_dir=$v_arg_input

   else
      # Interativo. Se no prompt nao foi dado um argumento a indicar o nome do ficheiro
   
      # Listar `ls` os ficheiros e pastas existentes no local do prompt atual
         f_ls 

      # Prompt the user for input
         f_talk; echo "Escolha uma pasta para compactar"   
         read     -ep " > " v_dir
   fi
}

function f_choose_new_name_for_output_directory_to_compact {

   # Nome default de saida do ficheiro zipado
      v_saida=$(basename $v_dir).tar.gz  

   # Info: How to manually compact with 'tar' and 'gzip'
      f_help_how_to_manually_compac_with_tar_gz

   f_hzl
           unset   v_ans
   f_talk; echo    "Novo nome para ficheiro zipado de saida"
           echo    " > Default: $v_saida"
           read -p " > " v_ans
  
   # Testar se foi dado algum nome novo 
      if [[ -z $v_ans ]]; then
         # Se nao foi dado nenhum nome para renomear

                 echo " > (a manter nome original)"
                 echo 
         f_talk; echo "A compactar..."

         tar -czvf $v_saida $v_dir

      else
         # Se foi dado algum nome para renomear
         # uDev: o nome pode ja existir, é necessario criar aqui um 'while' loop para decidir se quer 'overwrite'
         v_saida="${v_ans}.tar.gz"
                 echo " > Renomeado: $v_saida"
                 echo 
         f_talk; echo "A compactar..."
         tar -czvf $v_saida $v_dir
      fi
}

function f_compac {
   # tar é o nome do pacote a instalar (`sudo apt install tar gzip`)

   # Info: How to manually compact with 'tar' and 'gzip'
   #       f_help_how_to_manually_compac_with_tar_gz

   # Verbose Title
      f_greet
      f_talk; echo "Comprimir"
      f_hzl

   # Test existence of all the software that allows the different types of compressions|decompressons
      f_test_existent_compression_dependencies 

   # Escolha do formato

      # If a method of compression was already choosen before this script runs, then only test the existence only of that compression software
      [[ -n $v_method ]] && read -p "choosen compression method is $v_method"
      f_choose_compression_method_interactively

   # Testar se 'tar' existe no sistema. Instalar se nao existir
      f_test_dependency_existence__tar

   # Testar se 'gzip' existe no sistema. Instalar se nao existir
      f_test_dependency_existence__gzip

   # Input de pasta para descompactar. O ficheiro de input sera $v_dir
      f_input_directory_to_compact

   # Testar se foi dada uma pasta valida
      if [[ -d $v_dir ]]; then
         # Se o nome correspondente existir no formato 'pasta'
         echo " > Confirmado, é pasta"; f_anyC; echo
         
         f_choose_new_name_for_output_directory_to_compact

      else 
         echo " > Rejeitado, Nao é pasta"
      fi

   # uDev: Test if the result was successfull or not (to abort the rest of this script)

   # uDev: Ask if User want to clean|remove the uncompressed original directory|folder and keep only the result
   
   # Last verbose message to inform it is finished
      f_talk; echo "Finished: Compression"
              echo
}

function f_decompac {
   # tar é o nome do pacote a instalar

   # Ver conteudo sem extrair
   #     tar -tzf arquivo.tar.gz
   #
   # Extrair
   #     tar -xzf arquivo.tar.gz
   #     -x: extrair.
   #     -v: mostrar os ficheiros extraídos.
   #     -z: descompactar com gzip.
   #     -f: indicar o ficheiro.
   #     -C: indicar uma pasta de destino diferente

   f_greet
   f_talk; echo "Decompress"   
   f_hzl

   # Test existence of all the software that allow the different types of compressions|decompressons
      f_test_existent_compression_dependencies 

   # Escolher o formato para descompactar
      f_hzl
      f_talk; echo    "Escolha qual formato para 'descompactar' (default: \`6\` \`unzip\`)"
              echo    "         (dependencias serao instaladas, uDev)"
              echo    "         (default: \`6\` \`tar.gz\`)"
              read -p " > " v_formt

      v_formt=${v_formt:-"tar"}  # Se nada for introduzido no `read`, pre-definir a a variavel com um valor fixo

      echo " > Escolhido: $v_formt (outros formatos: uDev)"


   # Testar se 'tar' existe no sistema. Instalar se nao existir
      f_hzl
      v_cmd=tar
              echo
      f_talk; echo "Testar se '$v_cmd' existe"

      if [[ -n $(command -v $v_cmd) ]]; then
         echo " > $v_cmd existe no sistema"
      else
         echo " > $v_cmd nao existe no sistema" 
         echo
         v_txt="Instalar '$v_cmd'"
         f_anyK && pk + $v_cmd 
      fi

   # Testar se 'gzip' existe no sistema. Instalar se nao existir
      f_hzl
      v_cmd=gzip
              echo
      f_talk; echo "Testar se '$v_cmd' existe"

      if [[ -n $(command -v $v_cmd) ]]; then
         echo " > $v_cmd existe no sistema"
      else
         echo " > $v_cmd nao existe no sistema" 
         echo
         v_txt="Instalar '$v_cmd'"
         f_anyK && pk + $v_cmd 
      fi

   # Listar `ls` os ficheiros a introduzir para descompactar
      f_ls
      f_talk; echo "Escolha uma um ficheiro para descompactar"   
      read -ep " > " v_file

   # Testar se foi dada uma ficheiro valido
      if [[ -f $v_file ]]; then
         # Se o nome correspondente existir no formato 'ficheiro'
         echo " > Confirmado, é ficheiro" 

         f_hzl
         f_talk; echo "Info: como Descompactar manualmente:" 
                 echo ' > `tar -xzvf <arquivo-a-extrair.tar.gz>`'
         f_hzl

   # Questionar se quer mudar o destino do ficheiro extraido
      unset   v_ans
      echo    "Nova pasta de saida"
      echo    " > (default: ./ )"
      read -p " > " v_ans

      if [[ -z $v_ans ]]; then
         # Se nao foi dado nenhum destino diferente, extrair AQUI
                 echo " > (a manter nome original)"
                 echo 
         f_talk; echo "A descompactar para AQUI..."

         tar -xzvf $v_file

      else
         # Se foi dado algum destino diferente
         # uDev: o nome pode ja existir, é necessario criar aqui um 'while' loop

         f_talk; echo "A descompactar..."
         tar -xzvf $v_file -C $v_ans
      fi

   else 
      echo " > Rejeitado, Nao é ficheiro"
   fi

   # Last Verbose
      echo
      f_talk; echo "Finished: Decompression"
      echo
   
   # uDev: ask to Remove Original
}








# -------------------------------------------
# -- Functions above --+-- Arguments Below --
# -------------------------------------------









if [[ -z $* ]]; then

   # Test existence of all the software that allow the different types of compressions|decompressons
      f_greet
      f_test_existent_compression_dependencies 
      echo

   f_talk; echo "uDev: Menu"
   grep -v "grep" $__repo__/all/bin/$__name__ | grep --color=auto "elif"

elif [ $1 == "." ] || [ $1 == "edit-self" ]; then
   bash e $__RC_OS__/DRYa/all/bin/drya-zip-unzip.sh

elif [ $1 == "h" ] || [ $1 == "help" ]; then
   f_help
      
elif [ $1 == "compression-help" ] || [ $1 == "zip-info" ]; then
   f_about_possible_compression_dependencies

elif [ $1 == "test-dp" ] || [ $1 == "test-dependencies" ]; then
   # Testar se as dependencias para zipara + deszipar existem e estao instaladas

   f_test_existent_compression_dependencies 

elif [ $1 == "test-dp-tar" ] || [ $1 == "test-dependencies-only-tar" ]; then
   f_test_dependency_existence__tar 

elif [ $1 == "test-dp-gz" ] || [ $1 == "test-dependencies-only-gz" ]; then
   f_test_dependency_existence__gzip 

elif [ $1 == "upkd" ]; then
   # Switch to compression|<->|decompression of directory upk-Dv

   # uDev: using [ $1 == "upkd" ] because this script does not have a getopts parser yet to input variable $v_method --method=<method-of-compression> and others
   #
   #     so: the input order of arguments are:
   #     
   #     $1: upkd (where `shift` is used to remove it)
   #     $2: compac|decompac
   #     $3: method of compression interactive|"tar-gz"
   #     $4: Input name
   #     $5: Output name
   #

   v_task=$2
   v_method=$3 ; unset v_method  # Para 'upkd' o metodo vai ser sempre tar-gz
   v_input=$4
   v_output=$5

   f_talk; echo "helping in manipulationg of 'upkd' "
           echo " > Positional args: $v_task $v_method $v_input $v_output"

   if [ $v_task == "compac" ]; then
      echo " > Starting compression"
      read -p " ..."
      v_arg_input=$v_input
      v_arg_output=$v_output
      f_test_dependency_existence__tar 
      f_test_dependency_existence__gzip 
      f_compac $v_arg_input $v_arg_output

   elif [ $v_task == "decompac" ]; then
      echo " > Starting decompression"
      read -p " ..."
      v_arg_input=$v_input
      v_arg_output=$v_output
      f_test_dependency_existence__tar 
      f_test_dependency_existence__gzip 
      f_decompac $v_arg_input $v_arg_output

   fi

elif [ $1 == "compac" ] || [ $1 == "zip" ]; then

   if [[ -n $2 ]]; then
      shift  # Remove the argument 'compac'
      for i in $@; do
         v_arg=$i
         f_compac $v_arg
      done
   else
      f_compac
   fi

elif [ $1 == "decompac" ] || [ $1 == "unzip" ]; then
   f_decompac

else
   echo "Argument not recognized"
fi

# Bash passa a dar erro caso haja variaveis nao inicializadas
   set -u  

