#!/bin/bash
# Title: fluNav (fluent navigation)

# Dependencies: drya-lib-1, figlet, file, fzf (may be instaled with `pkg install figlet file fzf`)






# Sourcing DRYa Lib 1: Color schemes
   v_lib1=$__RC_OS__/DRYa/all/lib/libraries/drya-lib-1-colors-greets.sh
   source $v_lib1 2>/dev/null || (read -s -n 1 -p "DRYa libs: $__name__: drya-lib-1 does not exist (error)" && echo )

   v_greet="DRYa"
   v_talk="DRYa: fluNav: "

   # Examples: `db` (an fx to use during debug)
   #           f_greet, f_greet2, f_talk, f_done, f_anyK, f_Hline, f_horizlina, f_verticline, etc... [From the repo at: "https://github.com/SeivaDArve/DRYa.git"]









# uDev: 
#       letra F para ABRIR ficheiros File|Find|Fav
#       letra . para abrir ficheiros sem F
#       criar um argumento para limpar. exemplos: listas temporarias criadas por V e F em `V ...` e `F ...`




# Variables 
   # Note: Some variables were defined previously at dryaSRC
       v_dryaSRC=$__RC_OS__/DRYa/all/src/dryaSRC
        v_dryaRC=$__RC_OS__/DRYa/all/src/dryaRC
   v_REPO_moedaz=$__RC_OS__/moedaz
    v_REPO_ezGIT=$__RC_OS__/ezGIT
     v_REPO_upkd=$__RC_OS__/upk-Dv
      v_REPO_upk=$__RC_OS__/upk

     v_initEL_file="$__RC_OS__/DRYa/all/etc/dot-files/emacs/init.el"
     v_initORG_file="$__RC_OS__/DRYa/all/etc/dot-files/emacs/init.org"





# Leters to be used:
#     function F     (can sync files before/after editing at DRYa@host or DRYa@github)
#     function V     (NaVigate to dirs)
#     function PNpn  (Replaced with `fzf` + `V`    ---->    `V +`  `V -`  `V .`  `V ..`  `V --` (To create a tmp favourite list of dirs  @verbose-lines or @~/.config/h.h/drya/)
#     function PNpn  (Replaced with `fzf` + `S`    ---->    `S +`  `S -`  `S .`  `S ..`  `S --` (To create a tmp favourite list of files @Verbose-lines or @~/.config/h.h/drya/)
#     function .
#     function ..
#     function ...
#     function ....
#     Forbiden function: Function D   ##   Reserved for DRYa

# uDev: Set traitsID_Editor to avoid:
#       > Open X (with vim)
#       > Open X (with emacs)

# uDev: morse-code-style
#       Dot="morse ."
#       Dash="morse ,"
#       word="morse ..., ,.., .,,"






function f__omni_log__push_hist_file_only {
   echo "uDev: Will be used drya-lib-4 here to work with omniLOG"
}

function f__F_hist__refresh_file_name {
   # Criar nomes para: Ficheiro de historico (para listar de ficheiros visualizados recentemente)

   # Variaveis para o nome do ficheiro de historico (o original e o temporario)
      v_dir=~/.config/h.h/drya/flunav/tmp  &&  mkdir -p $v_dir
      v_file="drya-fluNav-S-hist" 

      i=$v_dir/$v_file

      v_fluNav_S_hist_file=$i
      v_original=$i
      v_temporary=${i}.tmp



   # Variaveis para diminuir o texto (do 'absolute path' para 'relative path' e vice-versa)
      v_A=$__RC_OS__               # Original text found in the original fzf history file (absolute path of a file)
      v_B="(DRYa-REPOS-CENTER)"           # Text to be presented to the user temporarily instead of the absolute path

      v_A=$(f_escape_sed_characters "$v_A")  # Ajuda o `sed` com o seu regex interno  
      v_B=$(f_escape_sed_characters "$v_B")  # Ajuda o `sed` com o seu regex interno    



   # uDev: Omni log is not receiving files yet (use drya-lib-4)
   #       f__omni_log__push_hist_file_only

}

function f__V_hist__refresh_file_name {
   # Ficheiro de historico com lista de diretorios

   v_dir=~/.config/h.h/drya/flunav/tmp  &&  mkdir -p $v_dir
   v_file="drya-fluNav-V-hist" 

   i=$v_dir/$v_file

   v_fluNav_V_hist_file=$i
   v_original=$i
   v_temporary=${i}.tmp

   # uDev: Omni log is not receiving files yet (use drya-lib-4)
   #       f__omni_log__push_hist_file_only
}

function f__F_hist__remove_duplicated_lines {
   # Removes duplicated lines from the history files using a temporary file
   # Note: This fx is meant to run only after history file's name was refreshed with f__F_hist__refresh_file_name
   
   # Creates a temporary file
      rm    $v_temporary 2>/dev/null   # Removes file if it exists. If it does not exist, then do not mention the error
      touch $v_temporary               # Create a temporary enpty file to work

   # Read original file line by line, but starting from the bottom with `tac` (instead of `cat`)
      for i in $(tac $v_original)
      do 
         # If original line does not exist already in the tmp file, copy it to tmp once
         grep --fixed-strings "$i" $v_temporary &>/dev/null
         [[ $? == 1 ]] && echo $i >> $v_temporary
      done

   # Overwrite original file with the content of temporary file
      tac $v_temporary > $v_original  # uDev: `tac` vai dar erro se nao existirem linhas com texto escrito no ficheiro
   
   # Removing the tmp file in the end to clean dir
      rm $v_temporary
}



function f_escape_sed_characters {
   # Função para escapar caracteres especiais de regex do `sed`
   # Nota: Provavelmente os caracteres '[' e ']' sao parte do regex do `sed` e por isso da erro ao tentar substituilos diretamente

   printf '%s' "$1" | sed -e 's/[.[\*^$/]/\\&/g'

   # Example: `v_variable=$(escape_sed "$v_variable"`
}


function f__F_hist__change_abs_path__to__relative_path {
   # Taking file $v_fluNav_S_hist_file and replace text:
   #  from: $__RC_OS__   (example: /data/data/com.termux/files/home/Repositories/)
   #  to:   (DRYa-REPOS-CENTER)

   # Note: This fx is meant to run only after history file's name was refreshed with f__F_hist__refresh_file_name

   # Before `fzf` chooses a line from $v_temporary, send all text from $v_original to $v_temporary and change in it's text the values "absolute path" to "relative path" 
      cat $v_original | sed "s|$v_A|$v_B|g" > $v_temporary
}

function f__F_hist__change_relative_path__to__abs_path {
   # Taking file $v_fluNav_S_hist_file and replace text:
   #  from: (DRYa-REPOS-CENTER)
   #  to:   $__RC_OS__   (example: /data/data/com.termux/files/home/Repositories/)

   # Note: This fx is meant to run only after history file's name was refreshed with f__F_hist__refresh_file_name

   # After `fzf` chooses a line from $v_temporary, replace in it"s text the values "relative path" to "absolute path"
      v_hist=$(sed "s|$v_B|$v_A|g" <(echo $v_hist) )
      v_hist=${v_hist//\\}  # Using vanilla bash to remove text '\' from the variable
}


function f__V_hist__remove_duplicated_lines {
   # Removes duplicated lines from the history files using a temporary file
   # Note: This fx is meant to run only after history file's name was refreshed with f__F_hist__refresh_file_name
   
   # Creates a temporary file
      rm    $v_temporary 2>/dev/null   # Removes file if it exists. If it does not exist, then do not mention the error
      touch $v_temporary               # Create a temporary enpty file to work

   # Read original file line by line, but starting from the bottom with `tac` (instead of `cat`)
      for i in $(tac $v_original)
      do 
         # If original line does not exist already in the tmp file, copy it to tmp once
         grep --fixed-strings "$i" $v_temporary &>/dev/null
         [[ $? == 1 ]] && echo $i >> $v_temporary
      done

   # Overwrite original file with the content of temporary file
      tac $v_temporary > $v_original
   
   # Removing the tmp file in the end to clean dir
      rm $v_temporary
}


function f_edit__dryaRC {
   f_greet
   f_talk; echo "Opening: dryaRC"
   echo 
   bash e $v_dryaRC
   echo 
   f_talk; echo "edited: dryaRC"
}

function f_edit__notes {
   f_greet
   note  # This is an alias set on dryaRC file
}

function f_edit__dryaSRC {
   vim $v_dryaSRC
   f_greet
   echo "edited: dryaSRC"
}

function f_edit__bashrc {
   vim ~/.bashrc
   f_greet
   echo "edited: ~/.bashrc"
   f_uDev
}

function f_edit__source_all_moedaz_files {
   f_greet
   vim $__RC_OS__/DRYa-moedaz/all/source-all-moedaz-files
   echo "edited: source-all-moedaz-files"
}

function f_edit__vimrc {
   vim $__RC_OS__/DRYa/all/etc/dot-files/vim/.vimrc
   f_greet
   echo "edited: .vimrc on DRYa"
   cp $__RC_OS__/DRYa/all/etc/dot-files/vim/.vimrc ~
   echo "copied: from DRYa to ~"
}

function f_edit__1st_emacs {
   f_greet
   echo "Editing the list '1st.org' (guide of apps listed to install)"
   v_1st_file=$__RC_OS__/DRYa/all/src/iu/install.uninstall/populate-machines/level+1/1st.org
   echo "$v_1st_file" >> $v_fluNav_S_hist_file 
   echo
   bash e $v_1st_file
   f_greet
   echo "edited: 1st"
}

function f_edit_dryaGPG {
   vim $__RC_OS__/DRYa/all/bin/drya-GnuPG.sh
}

function f_edit__init_el__file_emacs {
   # Important: fluNav depends on this function
   # This edits the init file ALWAYS on the repo 'drya' first and THEN copies to ~
   # This way we know we can easily upload the file

   # First we edit the original/centralized file with our favourite text editor
      bash e $v_initEL_file 

   # After edition, independently of the text editor (read Note*1), some changes are same. Therefore, to
   # avoid duplication, we create a function to keep it simple and avoid spaghetti code
      f_manage_init_and_libraries_after_mod

      # Note*1: In this fluNav there are 2 options that choose 2 text editors (vim and emacs) 
      #         to call the same function "f_manage_init_and_libraries_after_mod"
}

function f_edit__init_org__file_emacs {
   # Important: fluNav depends on this function
   # This edits the init file ALWAYS on the repo 'drya' first and THEN copies to ~
   # This way we know we can easily upload the file

   # First we edit the original/centralized file with our favourite text editor
      bash e $v_initORG_file 

   # After edition, independently of the text editor (read Note*1), some changes are same. Therefore, to
   # avoid duplication, we create a function to keep it simple and avoid spaghetti code
      f_manage_init_and_libraries_after_mod

      # Note*1: In this fluNav there are 2 options that choose 2 text editors (vim and emacs) 
      #         to call the same function "f_manage_init_and_libraries_after_mod"
}

function f_help {
   # uDev: this fx is overwriten. Must be either renamed or merged with the other existing f_help from V
   f_greet
   echo "fluNav"
   echo " > Edits files inside 'DRYa repository' then copies those files across the system"
   echo " > Inside ~/.config/h.h/ you can install configs that are not meant to go online and they are machine-specific"
   echo "   (Edit those files manually (uDev: in the future there will be an automated otion for that))"
}

function f_refresh_terminal_and_drya {
   source ~/.bashrc
   drya update
   echo "Reload done to: ~/.bashrc by fluNav"
   # uDev: Fazer reset tambem ao init.el
}

function f_applying_changes_init {
   # For emacs init file

   # This is for Linux:
      # Copy recursively all files about emacs to the localized machine-specific directory:
         f_talk; echo "copying recursively: "
         echo -n " > Sending \"centralized emacs files\" to \"~/.emacs.d\"" && \
            cp -r $__RC_OS__/DRYa/all/etc/dot-files/emacs/* ~/.emacs.d/  && f_done
      
      # We want to use "~/.emacs.d" instead of "~/.emacs". Because it can create initialization bugs, we remove the first one.
         echo -n " > Removing: \"~/.emacs\" (avoiding bugs)" && \
            rm ~/.emacs 2>/dev/null; f_done

   # If we are on windows, the init file should also be somewhere at: %appdata%
      # Finding right directories:
         v_correct_win_dir="/mnt/c/Users/Dv-User/AppData/Roaming/.emacs.d"
         v_bugged_win_dir_to_del="/mnt/c/Users/Dv-User/AppData/Roaming/.emacs"

      if [ -d $v_correct_win_dir  ]; then
         # If the v_correct_win_dir exists, set it up too:
            echo -e "\nDRYa: Windows detected, adjusting: "

         # Copy files and directories recursively for the directory that emacs prefers on windows
            echo " > %AppData% exists, copying emacs files there too recursively"
               cp -r $__RC_OS__/DRYa/all/etc/dot-files/emacs/* $v_correct_win_dir
            echo -n "   > copied to: \"$v_correct_win_dir\"" && f_done
         
         # Removing the extra file/directory that can create initialization issues
            echo " > Removing: $v_bugged_win_dir_to_del (avoiding bugs)"
               rm $v_bugged_win_dir_to_del 2>/dev/null && f_done

      fi
}

function f_manage_init_and_libraries_after_mod {
   # This function is used by several select_menus: 
   #    "emacs-init (emacs)" and 
   #    "emacs-init (vim)"

   f_greet
   f_talk; echo "Edited file is now closed:"
           echo " > $v_initEL_file"
           echo
   f_talk; echo "Do you want to apply these changes imediatly?"
   read -p 	" > Please enter (y/N): " v_apply


   if [ -z $v_apply ]; then 
      echo " > No action taken"
      echo

   elif [ $v_apply == "y" ] || [ $v_apply == "Y" ]; then 
      echo " > Applying..." 
      echo

      f_applying_changes_init 

   elif [ $v_apply == "n" ] || [ $v_apply == "N" ]; then 
      echo "Not Applying..." 
      echo " > You may run this command again later"
      echo "   or apply manually"
      echo

   else 
      echo "Invalid answer. Not Applying"
   fi
}

function f_edit_self {

   f_greet

   # Verbose: Before opening file
      f_talk; echo "Editing fluNav original file"
              echo " > .../DRYa/all/boot/fluNav.sh"
              echo
              read -s -n 1 -p "[Press any key to continue] "
              echo 
              echo 

   # Verbose: Actually opening the file
      bash e $__RC_OS__/DRYa/all/boot/fluNav.sh

   # Verbose: After opening the file
      f_talk; echo "Closed: fluNav original file"
              echo
}

function f_sync_ez_b4_after {
   # Sync with ezGIT Before and After the file is opened

   cd $__RC_OS__/$v_parent && \

   echo 
   echo "Will be syncronized only with ezGIT"
   echo " > Before + After edition"
   echo
   echo "Do you want to continue? (Press any key)"
   echo " > Press Ctrl-C to land on its dir only"
   read -s -n 1

   G v && \
   EM $v_file && \
   G ++ b
   echo
   echo Done!
}


function f_down {
   f_talk; echo "uDev: Download updates using drya-lib-4 (before opening file)"
}

function f_up {
   f_talk; echo "uDev: Upload updates using drya-lib-4 (after closing file)"
}

# functions for text editor `e` `ee` `eee` exist at .../DRYa/all/boot/drya-text-editor


alias dcim='cd ~/storage/dcim/Camera || echo " \> You are trying to navige to a dir usually present on Android using Termux"'

function wsl {
   # fx that uses `cd` to navigate to windows directories (when using WSL2)
   # uDev: wsl vai passar a ser um alias que executa `V . wsl` em fluNav

   if [ -z $2 ]; then
      cd /mnt/c/

   elif [ $2 == "." ]; then
      cd /mnt/$3
   fi
}

function . {
   # Navigate through the file system stupidly ez
   
   if [ -z $1 ]; then 
      # If no argument is given, lists storage (ls command)
      ls -p --color=auto

   elif [ $1 == "?" ] || [ $1 == "h" ]; then 
      # Describe all these navigation alias
      # uDev: Se houver uma pasta ou ficheiro com o nome "h", perguntar com `fzf` se quer abrir esse destino ou se quer ir para onde fluNav tem pre-destinado

      f_greet
      f_talk; echo "Instructions:"
      echo
      echo '`. ?` or `. h`  Shows this help menu'
      echo '`. G`           Navigate to: Repos Center'
      echo ".  1x Means: open arguments given (with \`vim\` or \`cd\`)"
      echo
      echo ".  1x Means: ls (if there are no arguments)"
      echo "..  2x Means: cd .."
      echo "...  3x Means: cd -"
      echo "....  4x Means: pwd"
      echo ".....  5x Means: save this dir location in var \$h"
      echo "......  6x Means: save previous dir location in var \$v"
      echo ".......  7x Means: remember last 2 variables set as \$h and \$v"
      echo
      echo "To visit a file called 'h' use: \`vim h\`"

   elif [ $1 == "." ]; then 
      # Edit this script (fluNav)
      f_edit_self

   else
      # If argument is given, do the following:
      #  1. If arg is a directory: `cd`  into it
      #  2. If arg is a file:      `vim` to edit the file. BUT, PLACE HERE the best text editor possible, one that you know that opens the file for sure. 'vim' and 'nano' are usually pre-installed on the system and it is recommended.
      #  3. Also runs a script that fills a file $v_date_now = ~/.config/h.h/drya/drya_date_now that `vim` with '.vimrc' can use to paste into files with the command `Z..`

      # uDev: instead of using `vim` detect which text editor is selected by `E` and `e` and use it instead. If they are not clear only then use vim for sure
      #       And if argument is .jpg on termux, open accordingly 

      # Create a file with the current date on it
         bash $__RC_OS__/DRYa/all/bin/data.sh f

      PWD=$(pwd) \
      && BASENAME=$(basename $PWD) \
      && cd $1 2>/dev/null \
      && f_talk \
      && echo "Listing files at:" \
      && echo " > ./$BASENAME" \
      && echo \
      && ls -p \
      || for i in $@; do vim $i; done  # uDev: no futuro pode ser usado vim ou pode ser usado outro que o user escolhs como pre-definido 

   fi
}

function .. {
   # uDev: if there are an arg $2 with a number like `.. 3` navigate updir as many times as the number given

   cd ..
}

alias ...="cd -"   # On 'omarchy' linux for some reason it did not accept this as a function

function .... {
   f_talk; echo 'Info: Current location `pwd`'
           echo " > $(pwd)"
}

function ..... {
   # Saves current directory location 
   # uDev: If script npNP gets finished, this one function gets useless. Finish that

   # Getting current dir's path
      h=$(pwd)

   # Verbose
      f_talk; echo 'Current location `pwd` saved as var $h'
              echo " > $h"
   #uDev: send to history file too
}

function ...... {
   # This function is usefull when you want to move files to the previous directory
      # 1 - Move to the destination you want to past the files
      # 2 - Move to the origin of the files in one command using absolute path (where they are currently)
      # 3 - press: .....
      # Use command: mv <file1> <file2> <file3> $v
      
   # uDev: If script npNP gets finished, this one function gets useless. Finish that

   # Getting last dir's path
      cd -   1>/dev/null   
      v=$(pwd)
      cd -   1>/dev/null   

   # Verbose
      f_talk; echo 'Last directory `pwd` saved as var: $v'
              echo " > $v"
}

function ....... {
      
   # uDev: Send this option to `V`
   #
   #       Example: `V sv a`  (To save current location as `a` variable)
   #       Example: `V sv b`  (To save current location as `b` variable)
   #       Example: `V sv c`  (To save current location as `c` variable)
   #       ... 
   #       Example: `V sv z`  (To save current location as `z` variable)
   #       
   #       Nota: tem de ser criados `if` e `elif` para todas as 26 letras do alfabeto, para n precisar de usar ficheiros temporarios externos

   f_talk; echo 'Variable $h saved as:'
           echo " > $h"
           echo
   f_talk; echo 'Variable $v saved as:'
           echo " > $v"
}

function , {
   cd
}

function ,, {
   # Also resets the blinking cursor if it was hidden
   tput cnorm
   clear 
}  

function ,,, {
   # Same as both 2 previous commands put together
   , 
   ,,
}

function ,,,, {
   clear
   f_greet
   f_talk; echo "List storage (ls):"
   echo
   ls -1
}

function ., {
   # uDev: This is meant also to SEE if the directory is empty or not, therefore, if the dir is Totally empty, echo "This place is empty"
   ls -Ap
}


function h {
   # Key to navigate home
   # For: wsl, tails, linux, android

   # uDev: passar esta fx para `V .` Exemplo: `V . 1`
   #       ou se junta com `V mb` ambos passavam a `V v`

   
   L1="$HOME (defaulf ~ at current-terminal)"    # Linux Default home dir for current user. (For TAILS it is anmnesic and it is always empty)
   L2='/mnt/c/  '            # On windows, this navigates to disk root 'C:\'

  #L3'/mnt/c/Users/$(cmd.exe /C "echo %USERNAME%" | tr -d "\r")'   # Exemplo, tudo numa so linha: Pesquisa o utilizador e navega para C:\%userprofile%
   L3u=$(cmd.exe /C "echo %USERNAME%" | tr -d "\r")                # Pesquisa o utilizador atual no windows
   L3="/mnt/c/Users/$L3u"                                          # Descreve o caminha da pasta do utilizador 
   L3v="$L3    (default / at current-machine)"                       # Verbose version of the path to the user 

   L4='~/Persistent/HOME/'   # Used on TAIL (Persistence is set on OS instalation; HOME is manually created after OS instalations)
   L5='termux-bridge-android'
   L6='shared-HDD-home-partition'
   L7="$__RC_OS__/"

   if [ -z $1 ]; then
      # 1. Se nao for dado nenhum arg, navega para HOME definido por DRYa (se essa config existir)
      # 2. Se essa config nao existir, pergunta para o user se quer configurar ou deixar padrao
      # 3. O user por fim, tambem pode deixar padrao
      
      echo "flunav: h: Arguments for home possibilities"
      echo " 1 | $L1 "
      echo " 2 | $L2 "
      echo " 3 | $L3v "
      echo " 4 | $L4 "
      echo " 5 | $L5 "
      echo " 6 | $L6 "
      echo " 7 | $L7 "
      echo " 8 | $L8 "

   elif [ $1 == "1" ]; then
      cd $HOME

   elif [ $1 == "2" ]; then
      cd $L2

   elif [ $1 == "3" ]; then
      cd $L3

   elif [ $1 == "4" ]; then
      cd $L4

   elif [ $1 == "5" ]; then
      cd $L5

   elif [ $1 == "6" ]; then
      cd $L6

   elif [ $1 == "7" ]; then
      cd $L7

   elif [ $1 == "8" ]; then
      cd $L8
   fi
}


# uDev: passar esta fx para `V`
   alias hh="mkdir -p ~/.config/h.h && cd ~/.config/h.h"

function f_menu_fzf_F {
   # Menu Quick file edit (para quando S nao recebe argumentos no terminal)

   # Lista de opcoes para o menu `fzf`
      Lz1='Save '; Lz2='F'; Lz3="$Lz1\`$Lz2\`"; Lz4=$v_drya_fzf_menu_hist

       #L2='2. Opt 1   | S ....'
       #L2='2. Opt 1   | S ...'
       #L2='2. Opt 1   | S ...'
       #L2='2. Opt 1   | S ..'
       #L2='2. Opt 1   | S .'

      # udev: traitsID has to solve this. Avoid duplicated line for each file editor and use the '3. Toggle file editor' instead
         v_editor1="vim  "
         v_editor2="emacs "
         v_editor3="less --wordwrap"
         L65="65. Edit | $traits_editor   | Example"

      L15='15. |      | Edit (e)     | dryaRC'
      L14='14. |      | Edit (vim)   | notes'
      L13='13. |      | Edit (vim)   | dryaSRC'
      L12='12. |      | Edit (vim)   | .bashrc'
      L11='11. |      | Edit (vim)   | source-all-moedaz-files'
      L10='10. |      | Edit (vim)   | .vimrc'
       L9='9.  |      | Edit (e)     | 1st.org'
       L6='6.  |  6   | Edit (e)     | emacs-init-el'
       L7='7.  |  7   | Edit (e)     | emacs-init-org'

       L4='4.  | `ee` | Toggle text editor'
       L2='2.  | `rs` | Reload Terminal | `F 0` or `rs`'

       L5='5.  Help'
       L1='1.  Cancel'

       Lh=$(echo -e "\nFicheiros de acesso rapido (Definido com \`F .. a\`):\n - \`F a\`: (uDev)  \n - \`F b\`: (uDev)  \n - \`F i\`: edit init.el (uDev)  \n   ")
       L0="DRYa fluNav: F: Menu + Ficheiros Fav para editar: "
      
      v_list=$(echo -e "$L1 \n$L5 \n\n$L2 \n$L3 \n$L4 \n\n$L6 \n$L7 \n$L9 \n$L10 \n$L11 \n$L12 \n$L13 \n$L14 \n$L15 \n\n$Lz3" | fzf --no-info --cycle -m --pointer=">" --header="$Lh" --prompt="$L0")

   # Perceber qual foi a escolha da lista
      [[ $v_list =~ $Lz3   ]] && echo "$Lz2" && history -s "$Lz2"
      [[ $v_list =~ "15. " ]] && f_edit__dryaRC
      [[ $v_list =~ "14. " ]] && f_edit__notes
      [[ $v_list =~ "13. " ]] && f_edit__dryaSRC 
      [[ $v_list =~ "12. " ]] && f_edit__bashrc
      [[ $v_list =~ "11. " ]] && f_edit__source_all_moedaz_files
      [[ $v_list =~ "10. " ]] && f_edit__vimrc
      [[ $v_list =~ "9.  " ]] && f_edit__1st_emacs
      [[ $v_list =~ "6.  " ]] && f_edit__init_el__file_emacs
      [[ $v_list =~ "7.  " ]] && f_edit__init_org__file_emacs
      [[ $v_list =~ "4.  " ]] && eval ee
      [[ $v_list =~ "2.  " ]] && source ~/.bashrc
      [[ $v_list =~ "5.  " ]] && f_help
      [[ $v_list =~ "1.  " ]] && echo "Canceled: $Lz2" && history -s "$Lz2"
      unset v_list
    
}

function f_fzf_mobile_android {
   # Navigate to places under `V mb`
   #    For `V mb` it is the arg $2 "f" or no arguments

   # Lista de opcoes para o menu `fzf`
      Lz1='Save '; Lz2='V mb'; Lz3="$Lz1\`$Lz2\`"; Lz4=$v_drya_fzf_menu_hist

      L8='8. Go | WSL: C:\ '
      L7='7. Go | .../Internal storage/Termux-bridge-Android'
      L6='6. Go | .../mnt/USB (uDev: mounted USB. May use nanD)'
      L5='5. Go | external USB storage'
      L4='4. Go | SD Card storage'
      L3='3. Go | Internal storage'

      L2='2. Help/ Instructions'
      L1='1. Cancel'

      L0="SELECT 1: Menu X: "
      
      v_list=$(echo -e "$L1 \n\n$L2 \n$L3 \n$L4 \n$L5 \n$L6 \n$L7 \n$L8 \n\n$Lz3" | fzf --cycle --prompt="$L0")

   # Perceber qual foi a escolha da lista
      [[ $v_list =~ $Lz3  ]] && echo "$Lz2" && history -s "$Lz2"
      [[ $v_list =~ "8. " ]] && f_mobile_android_going_wsl
      [[ $v_list =~ "7. " ]] && f_mobile_android_going_termux_bridge_android
      [[ $v_list =~ "6. " ]] && f_mobile_android_going_USB_mnt_dir
      [[ $v_list =~ "5. " ]] && f_mobile_android_going_external_USB
      [[ $v_list =~ "4. " ]] && f_mobile_android_going_SD_card_storage
      [[ $v_list =~ "3. " ]] && f_mobile_android_going_internal_storage
      [[ $v_list =~ "2. " ]] && f_mobile_android_instructions
      [[ $v_list =~ "1. " ]] && echo "Canceled: $Lz2" && history -s "$Lz2"
      unset v_list
}

function f_mobile_android_instructions {
   # Present Help and Instructions for `V mb`
   #    For `V mb` it is the arg $2 "h"

   echo "How to use:"
   echo "$ V mb [0|1|2|3|b|w|f|h]"
   echo '0) # Travel to Internal storage'
   echo '1) # Travel to SD Card storage'
   echo '2) # Travel to USB storage'
   echo '3) # Travel to the dir where many USB storages are mounted'
   echo 'b) # Travel to \"Internal storage/Termux-bridge-Android/\"'
   echo 'w) # Travel to directories related to wsl like C:\'
   echo 'f) # Menu fzz about all this'
   echo 'h) # Help and instructions'
}

function f_mobile_android_going_internal_storage {
   # Navigate to Internal Storage
   #    For `V mb` it is the arg $2 "0"

   # uDev: clear; pwd; echo "you are in X dir"
   echo "Internal storage"
   pwd
   echo

   f_greet
   echo "Internal Storage"
   f_hzl

   cd /sdcard && ls -p
}

function f_mobile_android_going_SD_card_storage {
   # Navigate to phone SD Card directory
   #    For `V mb` it is the arg $2 "1"

   v_place_2=/storage/0123-4567
   v_place_3=/storage/

   f_greet

   echo "SD card storage"
   echo
   echo "Termux cannot WRITE to SD card,"
   echo "but can READ and RUN bash scripts from it"
   echo "If you have a huge database to store into SD external"
   echo "instead of internal, copy it to 'd -m 0' (internal storage) and with your"
   echo "file explorer, MOVE it to the SD card"
   echo
   echo "Listing: $v_place_2"
   echo "Listing: $v_place_3"
   echo
   echo "SD card Storage"
   f_hzl
   cd $v_place_2 && ls -p
   f_hzl
   cd $v_place_3 && ls -p
}

function f_mobile_android_going_external_USB {
   # Navigate to External USB (at a phone)
   #    For `V mb` it is the arg $2 "2"

   echo "USB Storage"
   pwd
   echo

   f_greet
   echo "USB Storage"
   f_hzl

   cd /storage/83DB-10EA && ls -p || cd /storage && ls -p
}

function f_mobile_android_going_USB_mnt_dir {
   # Navigate to 
   #    For `V mb` it is the arg $2 "3"

   echo "List of options for: USB storage"
   pwd
   echo

   f_greet
   echo "Listing possible USB plugged in"
   f_hzl

   cd /storage && ls -p

   read -p "pause..."
   echo "Maybe Termux cannot WRITE to SD card,"
   echo "but can READ and RUN bash scripts from it"
   echo "If you have a huge database to store into SD external"
   echo "instead of internal, copy it to 'd -m 0' (internal storage) and with your"
   echo "file explorer, MOVE it to the SD card"
   echo

   f_greet
   echo "SD card Storage"
   f_hzl

   echo "Do you need directories to be created in order to MOVE"
   echo "internal things to external SD?"
   echo 
   echo "If you want a directory called \"Repositories\" in both"
   echo "External and Internal storage, press ENTER 3x"
   echo "(or cancel with CTRL + C)"
   echo
   echo "#uDev: create an option to ask for custom dir name"
   echo "(default is /storage/Repositories"
   read
   read
   read
}

function f_mobile_android_going_termux_bridge_android {
   # Navigate to termux-bridge-android
   #    For `V mb` it is the arg $2 "b"

   f_greet

   v_dir=/sdcard/Termux-bridge-Android
   echo "Directory: Internal Storage: Termux-bridge-Android"

   f_hzl

   [[ ! -d $v_dir ]] && read -p "Inexistent dir. [ANY KEY] to create... " && mkdir -p $v_dir
   cd      $v_dir    && ls   -p
}

function f_mobile_android_going_wsl {
   # Navigate to WSL (Windows subsistem for linux)
   #   For `V mb` it is the arg $2 "w"

   echo 'uDev: Navigating to C:\\ or Documents'
}

function f_mobile_android {
   #uDev: May be needed termux-setup-storage to access some directories

   if [ -z $v_arg2 ]; then 
      # If `V mb` does not come with one more arg ($2) then, menu fzf:
      f_fzf_mobile_android

   else
      # If `V mb` come with more args, act accordingly:

      case $v_arg2 in
         0) # Travel to Internal storage
            f_mobile_android_going_internal_storage
         ;;
         1) # Travel to SD Card storage
            f_mobile_android_going_SD_card_storage
         ;;
         2) # Travel to USB storage
            f_mobile_android_going_external_USB
         ;;
         3) # Travel to the dir where many USB storages are mounted
            f_mobile_android_going_USB_mnt_dir
         ;;
         b) # Travel to dir at Internal storage called Termux-bridge-Android
            f_mobile_android_going_termux_bridge_android
         ;;
         w) # Travel to wsl, C:\ etc..
            f_mobile_android_going_wsl
         ;;
         f) # Menu fzf about `V mb ...`  ## uDev: Remove everything and replace with fzf
            f_fzf_mobile_android
         ;;
         h) # Help and Instructions
            f_mobile_android_instructions
         ;;
         *) # If argument is invalid, present instructions
            f_mobile_android_instructions
         ;;
      esac
   fi
}

function f_uDev {
   # Function to remind the user about needed changes (uDev)
   echo -e "\n# uDev: all options MUST edit files inside DRYa repo (for easy upload) and then copy those files across the system"
}

function f_hist_2_fzf {
   #echo "Escolheu 2. Ultimos Ficheiros"
   v_text=$(cat $v_file)


   if [[ -z $v_text ]]; then
      echo "Nao tem nenhum Ficheiro recente na lista"

   else 
      v_escolha=$(cat "$v_file" | fzf --prompt="SELECT ficheiro RECENTE para editar: " )
      #echo "Escolhido: $v_escolha"

      # Navega para a pasta que obtem mais ficheiros
         cd

      # Se alguma coisa foi escolhido e essa variavel nao estiver vazia, abre com vim
         [[ ! -z $v_escolha ]] && vim $v_escolha
      
      # Volta para a pasta inicial
         cd - 1>/dev/null
   fi

}

function H {
   # Funcao para 2 coisas: Abrir historico Bash com `fzf` e Abrir historico dos ultimos ficheiros editados que queremos editar de novo

   # udev: criar um arg que imite o comando `fc` para editar em texto o ultimo comando

   #   # Criar um ficheiro que gere o historico de Ultimos ficheiros (se nao existir)
   #      # Nome do ficheiro
   #         v_file=~/.config/h.h/drya/H-fzf 
   #    
   #      # Confirmar se existe
   #         if [ ! -f $v_file ]; then
   #            echo "Ficheiro n existe, vai ser criado" 
   #            touch "$v_file" && echo " > Criado"
   #         fi
   #
   #   if [[ -z $1 ]]; then
   #         f_hist_2_fzf
   #
   #   elif [[ $1 == ".." ]]; then
   #      v_hist=$(echo -e "2. Ultimos Ficheiros \n1. Historico Bash " | fzf)
   #
   #      [[ $v_hist =~ "1" ]] && echo "Escolheu 1" && history | tac | fzf
   #
   #      if [[ $v_hist =~ "2" ]]; then
   #         f_hist_2_fzf
   #      fi
   #
   #   elif [ $1 == "+" ]; then
   #      echo "adding"
   #      cd
   #      v_add=$(fzf)
   #      echo "$v_add" >> $v_file
   #      cd -
   #
   #   elif [ $1 == "--" ]; then
   #      echo "removing entire file"
   #      rm $v_file
   #
   #   elif [ $1 == "." ]; then
   #      cat $v_file | fzf --prompt="VISUALIZAR cada ficheiro guardado: " 1>/dev/null
   #   fi

   # As linhas anteriores nao precisam existir porque
   # podemos usar o comando `history -s "comando"`
   # para enviar texto para o ficheiro de historico do bash

   cat ~/.bash_history | fzf --tac --prompt "fluNav: H: run 1 command from HISTORY: "   # uDev: antes de executar o comando, colocar no prompt para ser editado. 

}








function V {
   # Function: "Directory" ou "Place (V)"
   # This fx finds directories
   
   # uDev: Se for WSL3, detetar endereços: "C:\Users\$USER\Documents"
   # uDev: add: appdata (windows)
   # uDev: alias R: listar repositorios por numero para saltar para eles (ou usar menu fzf)


   function f_help {
      f_talk; echo "V: Instructions manual"
              echo '
   
      #  uDev: To replace NPnp looper: Keys
         `V .`  or `V search`       # Serve para adicionar PWD ao historico de loop
         `V h`  or `V help`         # 
         `V m`  or `V Menu`         # Menu fzf
         `V mb` or `V mobile`       # 
         `V -`  or `V rm`           # Serve para remover   PWD ao historico de loop
         `V RM` or `V erase-hist`   # Prompt the user if he wants to delete the entire list of locations
         `V rm` or `V remove
         `V ..                      # Edit/Visualize history file
         `V --                      # Remove all lines from history file   
         `V n`  or `V next`         # Serve para navegar em loop no historio ascendetemente 
         `V N`  or `V previous`     # Serve para navegar em loop no historio descendentemente 
         `V ls` or `V list-storage` # List all stored locations as other apps list buffers
   
      # Specific directory navigation
         `V d`  or `V drya` # Navigates do root of DRYa repo
         ...
   
      # Help and Usage (internal instructions):
         # Use 0:  `V h        `  # Help and instructions
         # Use 1:  `V          `  # Present a Menu
         # Use 2:  `V drya     `  # Travels to favorites  # uDev: to be absorved by the 'function . { }'
         # Use 3:  `V p <dir>  `  # Create new dir and travel to it
         # Use 4:  `V r        `  # finds all repos with fzf to navigate
         # Use 4:  `V R        `  # Navigates to Repos Center
         # Use 5:  `V rm <dir> `  # Removes dir recommended to confirm which dir will be removed 
         # Use 6:  `V .        `  # From current directory and below, uses `fzf` to search for a file. Then only navigate to its directory 
         # Use 7:  `V ..       `  # Navigate to last dir in the history list
         # Use 8:  `V ...      `  # Read the history file and select one path from there
         # Use 9:  `V ....     `  # ...
         # Use 10: `V pwd      `  # uDev: Fazer a mesma fx que `lll` faz neste momento. Chamar menu fzf para apresentar `ls -a` e listar o caminho absoluto para todos os ficheiros selecionados
         # Use 11: `V gpg      `  # Navigate do $v_drya_gpg: ~/.dryaGPG
         # Use 11: `V gpg .    `  # DRYa, when decrypting files, checks their realite path with directories and places it under ~/.dryaGPG/<path-found-from-original-file>/<original-input-file> Then `V gpg .` will search for the files with fzf
         # Use 11: `V gpg <dir>`  # Navigate to predicted, existent directory

         `V +`  or `V add`          # Serve para adicionar PWD ao historico de loop
   '
   }

   function f_error_cd {
      # If `V` could not navigate to a certain dir beacuse it does not exist, then mention
      f_talk; echo "V: Such Dir does not exist (or repo not cloned)"
   }

   function f_error_cd_gpg {
      # If `V` could not navigate to the directory of decrypted DRYa files, then mention
      f_talk; echo "V: Navigating to GPG Directory"
              echo " > does not exist"
   }
   # Implementation of Use 1:
      if [ -z $1 ]; then 
         # Se nao for dado nenhum comando, abre o menu principal

         # Lista de opcoes para o menu `fzf`
            Lz1='Save '; Lz2='V'; Lz3="$Lz1\`$Lz2\`"; Lz4=$v_drya_fzf_menu_hist

            L5='5. Navegar: "javascript-BTC-bot-v1" directory'
            L4='4. Navegar: "Trade"              directory'

            L3='3. Detetar tamanho da pasta atual com `du -h` em Kilobytes'                                      
            L2='2. Limpar historico de pastas em `V ...` (uDev)'                                      
            L1='1. Cancel'

            Lh_5=$(echo -e "\nNotas: \n - Existe \"javascript binance\" em moedaz.git \n ")
            L0_5="fluNav: V: Buscar e Navegar até 'trade.org': "

            Lh_4=$(echo -e "\nNotas: \n - Existe 'trade.org' em moedaz.git \n ")
            L0_4="fluNav: V: Buscar e Navegar até 'trade.org': "

            L0="fluNav: V: Menu + Pastas Fav para navegar: "
            
         # Ordem de Saida das opcoes durante run-time
            v_list=$(echo -e "$L1 \n$L2 \n$L3 \n\n$L4 \n\n$Lz3" | fzf --pointer=">" --cycle --prompt="$L0")

         # Atuar de acordo com as instrucoes introduzidas pelo utilizador
            [[ $v_list =~ $Lz3  ]] && echo "$Lz2" && history -s "$Lz2"
            [[ $v_list =~ "5. " ]] && v=$(find . -type f | fzf --exact --query "btc" --prompt="$L0_5" --header="$Lh_5") && [[ -n $v ]] && cd $(dirname $v)
            [[ $v_list =~ "4. " ]] && v=$(find . -type f | fzf --exact --query "trade.org" --prompt="$L0_4" --header="$Lh_4") && [[ -n $v ]] && cd $(dirname $v)
            [[ $v_list =~ "3. " ]] && du -h
            [[ $v_list =~ "2. " ]] && echo "uDev: $L2" 
            [[ $v_list =~ "1. " ]] && echo "Canceled: $Lz2" 
            unset v_list

   # Implementation of Use 0:
      elif [ $1 == "h" ] || [ $1 == "help" ] || [ $1 == "?" ]; then
         f_help | less

   # Implementation of Use 2:
      # uDev: If correspondent repo does not exist, ask to clone intead of the error message

      elif [ $1 == "drya" ] || [ $1 == "dry" ] || [ $1 == "d" ] || [ $1 == "dd" ] || [ $1 == "D" ]; then
         cd $__RC_OS__/DRYa 2>/dev/null && ls -p --color=auto || f_error_cd
      

      elif [ $1 == "moedaz" ] || [ $1 == "mo" ] || [ $1 == "m" ]; then
         # uDev: Sempre que `V` detete a inexistencia da repo para onde queremos navegar, teremos estas opcoes:
         #       1. Dizer so que nao existe
         #       2. Perguntar se quer clonar, posteriormente navegar para la
         #       3. Pedir um pin, depois clonar
         #       4. Verificar a existencia de algum dot-file (uDev) que faca o bypass as perguntas e que clone logo (uso direto)

         if   [ -z $2         ]; then cd $v_REPO_moedaz 2>/dev/null && ls -p --color=auto || echo "fluNav: repo moedaz nao clonado"
         elif [    $2 == "cv" ]; then cd $v_REPO_moedaz/all/real-documents/CV 2>/dev/null && ls -p --color=auto
         else f_error_cd
         fi


      elif [ $1 == "bot" ]; then
         [[ -z $2 ]] && cd $__RC_OS__/DRYa-moedaz/all/Negocios/trade/Binance-bots/js-Binance-bot-v1 2>/dev/null && ls -p || f_error_cd
         [[ -n $2 ]] && [[ $2 = "." ]] && [[ -d ~/lnk/js-bot ]] && clear && cd ~/lnk/js-bot && ls -pl1  # This line will overwrte the last of if not disabled like a comment


      elif [ $1 == "tesoro" ] || [ $1 == "T" ] || [ $1 == "t" ]; then
         cd $__RC_OS__/Tesoro 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [ $1 == "jarve" ] || [ $1 == "jv" ] || [ $1 == "j" ] || [ $1 == "J" ]; then
         cd $__RC_OS__/jarve 2>/dev/null && ls -p --color=auto || f_error_cd
      

      elif [ $1 == "trade" ]; then
         [[ -z $2 ]]                   && cd $__RC_OS__/DRYa-moedaz/all/Negocios/trade/ 2>/dev/null && ls -p || f_error_cd
         [[ -n $2 ]] && [[ $2 = "." ]] && [[ -d ~/lnk/trade ]] && clear && cd ~/lnk/trade  # This line will overwrte the last of if not disabled like a comment
      

      elif [ $1 == "ezGIT" ] || [ $1 == "G" ] || [ $1 == "g" ] || [ $1 == "ez" ] || [ $1 == "e" ]; then
         cd $v_REPO_ezGIT 2>/dev/null && ls -p --color=auto || f_error_cd
         

      elif [ $1 == "dwiki" ] || [ $1 = "dw" ]; then
         cd $__RC_OS__/dWiki 2>/dev/null && ls -p --color=auto || f_error_cd
         

      elif [ $1 == "wiki" ] || [ $1 == "wikid" ] || [ $1 == "wikiD" ] || [ $1 = "wd" ] || [ $1 == "w" ]; then
         cd $__RC_OS__/wikiD 2>/dev/null && ls -p --color=auto || f_error_cd
         

      elif [ $1 == "upk" ]; then
         cd $v_REPO_upk 2>/dev/null && ls -p --color=auto || f_error_cd
         

      elif [ $1 == "upk-dv" ] || [ $1 == "upkd" ]; then
         cd $v_REPO_upkd 2>/dev/null && ls -p --color=auto || f_error_cd
         

      elif [[ $1 == "ss" ]] || [ $1 == "112" ]; then
         cd $__RC_OS__/112-Shiva-Sutras 2>/dev/null && ls -p --color=auto || f_error_cd
         

      elif [[ $1 == "omni" ]] || [[ $1 == "log" ]] || [[ $1 == "om" ]]; then
         cd $__RC_OS__/omniLOG 2>/dev/null && ls -p --color=auto || f_error_cd
         

      elif [[ $1 == "gps" ]]; then
         cd $__RC_OS__/mastering-GPS 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [[ $1 == "yoga" ]] || [ $1 == "Y" ] || [ $1 == "yg" ] || [ $1 == "y" ]; then
         cd $__RC_OS__/DRYa--GUPTa-yoga 2>/dev/null && ls -p --color=auto || f_error_cd
         

      elif [[ $1 == "shamb" ]]; then
         cd $__RC_OS__/yogaBashApp/all/all-shambavi/ 2>/dev/null && ls -p --color=auto || f_error_cd
      

      elif [[ $1 == "3sab" ]] || [[ $1 == "3s" ]] || [[ $1 == "3" ]]; then
         cd $__RC_OS__/3-sticks-alpha-bravo 2>/dev/null && ls -p --color=auto || f_error_cd
         

      elif [[ $1 == "one" ]] || [[ $1 == "1" ]]; then
         cd $__RC_OS__/oneFile-bau 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [[ $1 == "scratch" ]] || [ $1 == "paper" ] || [ $1 = "sc" ]; then
         # uDev: `D q 1` to remove the repo
         cd $__RC_OS__/scratch-paper 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [ $1 == "game" ]; then
         cd $__RC_OS__/DRYa-game 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [ $1 == "luxam" ]; then
         cd $__RC_OS__/luxam 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [ $1 == "patuscas" ] || [ $1 == "p" ] || [ $1 == "P" ]; then
         cd $__RC_OS__/patuscas 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [ $1 == "ts" ] || [ $1 == "typescript" ] || [ $1 == "typescript-berg-house" ]; then
         cd $__RC_OS__/typescript-berg-house 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [ $1 == "cv" ] || [ $1 == "curriculum" ] || [ $1 == "curriculum-vitae" ]; then
         cd $__RC_OS__/Curriculum-Vitae 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [ $1 == "subeat" ] || [ $1 == "S" ] || [ $1 == "s" ] || [ $1 == "calendar" ]; then
         cd $__RC_OS__/subeat 2>/dev/null && ls -p --color=auto || f_error_cd

      elif [ $1 == "tmp" ]; then
         mkdir -p ~/.tmp
         cd ~/.tmp/ && ls -p --color=auto


      elif [ $1 == "code" ]; then
         mkdir -p ~/.code
         cd ~/.code/ && ls -p --color=auto


      elif [ $1 == "center" ]; then
         cd $__RC_OS__ && ls -p --color=auto


      elif [ $1 == "l" ] || [ $1 == "L" ] || [ $1 == "luxam" ]; then
         cd $__RC_OS__/luxam 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [ $1 == "wsl" ] || [ $1 == "win" ] || [ $1 == "W" ]; then
         cd /mnt/c/ 2>/dev/null && ls -p --color=auto || f_error_cd


      elif [ $1 == "ln" ]; then
         # Se a pasta ~/ls/ existir, navega para ela e lista os seus conteudos
         [[ -d ~/ln/ ]] && cd ~/ln/ && ls -p --color=auto


      elif [ $1 == "mb" ] || [ $1 == "mobile-android" ]; then
         v_arg2=$2
         f_mobile_android


   # Implementation of Use 3:
      elif [ $1 == "p" ]; then
         mkdir -p $2
         cd $2
         ls

   # Implementation of Use 4:
      elif [ $1 == "r" ]; then
         # Navigates to repos

         v_dir=~/.tmp && mkdir -p $v_dir
         v_file="$v_dir/listing-repos-fluNav.txt"

         echo "(DRYa-REPOS-CENTER)" >  $v_file
         ls $__RC_OS__        >> $v_file

         L0="DRYa: fluNav: V: Navigate to Repos: "
         v_repo=$(cat $v_file | fzf --prompt="$L0")

         if [[ -n $v_repo ]]; then

            if [[ $v_repo == "(DRYa-REPOS-CENTER)" ]]; then
               cd $__RC_OS__
            else
               cd $__RC_OS__/$v_repo
            fi
         fi

   # Implementation of Use 4:
      elif [ $1 == "R" ]; then
         # Navigates to repos center
         cd $__R_


   # Implementation of Use 5:
      elif [ $1 == "rm" ]; then
         rm -rf $2
         ls
      # uDev: provide more safety
      # uDev: include `V rm .`



   # Implementation of Use 6:
      elif [ $1 == "." ]; then
         # From current directory and below, uses `fzf` to search for a file. Then only navigate to its directory 
         
         # Refresh the variable that stores the path
            f__V_hist__refresh_file_name  
            f__V_hist__remove_duplicated_lines

         # Info adicional durante o menu 
            Lh=$(pwd); Lh=$(basename $Lh); Lh="Searching for file's directories at: .../$Lh/"
            Lh=$(echo -e "\n$Lh\n ")

         # Menu fzf que procura subpastas 
            L0="fluNav: V: Nevegue o prompt para a pasta selecionada: "
            v_dir=$(fzf --cycle --header="$Lh" --prompt="$L0")
            #echo " > $_dir"
            #v_dir=$(echo $v_dir | sed 's/ /\ /g')

         # Se tiver havido alguma escolha (que vem na var $v_dir) entaom navegar para la
            if [[ -n $v_dir ]]; then
               v_dirname=$(dirname $v_dir)
               v_pwd=$(pwd)

               v_last="$v_pwd/$v_dir"
               v_last=$(dirname $v_last)

               f_talk; echo "A navegar para: $v_dirname"
               #echo "$v_pwd/$v_dir" >> $v_fluNav_V_hist_file
               echo "$v_last" >> $v_fluNav_V_hist_file
               cd $v_dirname 
            fi


   # Implementation of Use 7:
      elif [ $1 == ".." ]; then
         if [ -z $2 ]; then
            # If no 'number' is given as 2nd arg: Navigate to last dir in the history list

            # Refresh the variable that stores the path
               f__V_hist__refresh_file_name  
               f__V_hist__remove_duplicated_lines

            v_go=$(tail -n 1 $v_fluNav_V_hist_file)
            cd $v_go

         else
            # If 'number' is given as 2nd arg: Filter history file and Navigate to corresponding line (from most recent to oldest)
            # HISTORY FILE will not be updated on purpouse

            # Testar se o arg dado foi um numero
               if [[ "$2" =~ ^-?[0-9]+$ ]]; then
                  echo "É um número inteiro" 1>/dev/null  # Debug
                  f__V_hist__remove_duplicated_lines
                  v_line=$(tail -n $2 $v_fluNav_V_hist_file | head -n 1 )
                  f_talk; echo "V: Navigating to: $v_line"
                  cd $v_line
               else
                  echo "Arg: 2: Tem de ser número inteiro (para navegar para a linha de historico de pastas correspondente"
               fi
         fi

   # Implementation of Use 8:
      elif [ $1 == "..." ]; then
         # Read the history file and select one path from there

         # Used only to centralize the history file into one single variable across the file
            f__V_hist__refresh_file_name  
            f__V_hist__remove_duplicated_lines

         # Criar um menu apartir do historico  
            # uDev: apagar linhas repetidas
            Lh=$(echo -e "\nNote: History file location:\n > $v_fluNav_V_hist_file \n ")
            v_hist=$(cat $v_fluNav_V_hist_file | tac | fzf --header="$Lh" --prompt "fluNav: V: Historico, para NAVEGAR de novo: ")  # Bug: fzf no WSL2 nao suporta --wrap
      
         # Se a variavel nao vier vazia do menu fzf (e o utilizador escolheu um ficheiro para editar), entao abrir com o vim
            [[ -n $v_hist ]] && cd $v_hist && ls -p && unset $v_hist

   # Implementation of Use 9:
      elif [ $1 == "...." ]; then
         # Used only to centralize the history file into one single variable across the file
            f__V_hist__refresh_file_name  
            f__V_hist__remove_duplicated_lines

         # Edit file manually 
            vim $v_fluNav_V_hist_file

   # Implementation of Use 10:
      elif [ $1 == "pwd" ]; then
         eval lll  # Function usually at dryaRC 
      
   # Implementation of Use 11:
      elif [ $1 == "gpg" ]; then
         cd $v_dryaGPG 2>/dev/null && ls -p || f_error_cd_gpg

   # Implementation of Use ... :
      elif [ $1 == "+" ]; then
         # Adicionar `pwd` ao historico

         f__V_hist__refresh_file_name  
         v_pwd=$(pwd)
         echo "$v_pwd" >> $v_fluNav_V_hist_file
         f_talk; echo '`pwd` adicionado ao historico'

   # Implementation of Use about 'lnk' (soft-links, hard-links):
      elif [ $1 == "lnk" ]; then

         L0="fluNav: V: Navigating into soft-links (at ~/lnk/* ): "
         mkdir -p ~/lnk && cd ~/lnk/
         cd ~/lnk && v_lnk=$(fzf --query="$2" --prompt="$L0") && [[ -n $v_lnk ]] && cd $(dirname $v_lnk)

         
   # Else
      else 
         f_talk; echo "arg|file|dir|option|menu|place|history not found."
   fi

}

function f_action {
   # When we use any F at the terminal prompt, the $1 arg is going to be evaluated here
   # Nota: Seria util que antes de abrir um ficheiro, fluNav navegasse primeiro para o seu dir relativo. Assim ao fechar o ficheiro, sabemos a qual repo pertence. isso ajuda aos dev que usam git
 
   if [ $v_nm == "fx_test" ]; then
      # fluNav testing (opening a file after downloading updates from github and sending it back after to github).

      f_greet
      f_down  # uDev: f_tst_repo: test if correspondant repo is already cloned (with drya-lib-4)

      echo "$v_nm: Testing fluNav"

      f_up

   elif [ $v_nm == "car" ]; then
      # uDev: Fix this fx to ask the user to clone respective repo from github.com if inexistent

      f_greet

      # Variables for this task
         v_respective_repo=$__RC_OS__/DRYa-moedaz 
         v_respective_file_dir=$__RC_OS__/DRYa-moedaz/all/viatura/ 
         v_respective_file=viatura-all-info.org


      function f_ask_what_to_do {
         # Inform "error" if correspondant repo does not exist and then quit

         # Lista de opÃ§Ãµes para o menu `fzf`
         v_list=$(echo -e "1. Do not Clone (do nothing) \n2. Clone from github (and edit the file)" | fzf --prompt="fluNav: repo 'DRYa-moedaz' does not exist")

         # Perceber qual foi a escolha da lista
            [[ $v_list =~ "1" ]] && echo "fluNav: did not clone 'DRYa-moedaz' and did not open 'car' file"
            [[ $v_list =~ "2" ]] && echo "Detetado 2 (debug)" && sleep 1
            unset v_list
      }

      # If repo does not exist, ask user what to do
         [[ ! -d $v_respective_repo ]] && f_ask_what_to_do

      # Downloading updates from github
         #f_down

      function f_edit {
         # Editing the file
         
         echo "$v_nm: Editing one or more files from .../DRYa-moedaz/viatura/..."
         cd $v_respective_file_dir && EM $v_respective_file 
      }

      # If repo does exist, proced and edit the file
         [[ -d $v_respective_repo ]] && f_edit


      # Uploading changes to github
         # f_up
   
   elif [ $v_nm == "init" ]; then
      f_greet
      f_talk; echo "Opening init.el @DRYa with text editor \`e\`"
      bash e $v_initEL_file 
      f_manage_init_and_libraries_after_mod 

   elif [ $v_nm == "init_org" ]; then
      f_greet
      f_talk; echo "Opening init.org @DRYa with text editor \`e\`"
      bash e $v_initORG_file
      f_manage_init_and_libraries_after_mod 

   elif [ $v_nm == "tmux" ]; then

      f_greet

      cd  $__RC_OS__/DRYa/all/boot/
      vim $__RC_OS__/DRYa/all/boot/tm-tmux


   elif [ $v_nm == "search_history_files" ]; then
      # Search files with fzf menu and open with vim (but only those who are already listed in the history file)
      # `F ,`

      # Used only to centralize the history file into one single variable across the file
         f__F_hist__refresh_file_name
         f__F_hist__remove_duplicated_lines

      # Menu fzf that lists recent files
         unset v_list
         v_file=$(cat $v_fluNav_S_hist_file | fzf --prompt="fluNav: S: Searching history files: ")

         [[ -n $v_file ]] && vim $v_file 

   elif [ $v_nm == "search_files" ]; then
      # From current directory, search files with fzf menu and open with vim 
      # `F .`

      # uDev: add: `basename $(pwd)` ou absolute path no ficheiro de historico. Depois para pesquisar, remover $PREFIX com `sed`
      # uDev: add $2 (argument 2) to enable Opening the file without recording it at fzf history file. Example: `S . t` (for 'Search Here, but temporary')

      # Used only to centralize the history file into one single variable across the file
         f__F_hist__refresh_file_name
         f__F_hist__remove_duplicated_lines

      # Apartir da pasta atual ate todas as subpastas, Pesquisar todos os ficheiros e guardar na variavel $v_file
         Lh=$(pwd); Lh=$(basename $Lh); Lh="Searching files at: .../$Lh/"
         Lh=$(echo -e "\n$Lh\n ")
         L0="fluNav: F: Procure e edite 1 ficheiro: "

         unset v_list
               v_file=$(fzf --prompt="$L0" --header="$Lh" --preview 'cat {}' --preview-window=right:40%)

      # Se o menu fzf NAO vier vazio, envia o resultado para o ficheiro de historico e edita o ficheiro encontrado
         if [[ -n $v_file ]]; then
            v_pwd=$(pwd)
            echo "$v_pwd/$v_file" >> $v_fluNav_S_hist_file 
            f_talk; echo "a Editar: $v_file" 
            bash e $v_file  
         fi



   elif [ $v_nm == "search_files_with_query" ]; then
      # ?
      unset e; shift; for i in $@; do e="$e$i"; done;  v=$(fzf --query="$e" --select-1 --exit-0);  echo "Result: $v" 

   elif [ $v_nm == "edit_last_h_file" ]; then
      # Editar o ultimo ficheiro de historico
      # `F ..` 

      # Used only to centralize the history file into one single variable across the file
         f__F_hist__refresh_file_name
         f__F_hist__remove_duplicated_lines

      # Verificar qual é a ultima linha do ficheiro de historico
         [[ -f $v_fluNav_S_hist_file ]] && v_last=$(tail -n 1 $v_fluNav_S_hist_file)

      # Se a variavel nao vier vazia (e o utilizador escolheu um ficheiro para editar), entao abrir com o vim
         [[ -n $v_last ]] && bash e $v_last || echo "fluNav: F: Nothing written in history file to edit"



   elif [ $v_nm == "fzf_one_hist_file" ]; then
      # Selecionar de um historico de ficheiro, um ficheiro para voltar a abrir
      # `F ...`

      # Used only to centralize the history file into one single variable across the file
         f__F_hist__refresh_file_name
         f__F_hist__remove_duplicated_lines
      
      # Toggle Abs path vs Relative path
         f__F_hist__change_abs_path__to__relative_path

      # Buscar uma das linhas
         Lh=$(echo -e "\nNote: History file location:\n > $v_fluNav_S_hist_file \n ")
         L0="fluNav: F: edite 1 ficheiro (do historico): "
         v_hist=$(cat $v_temporary | fzf --tac --header="$Lh" --prompt "$L0")
   
      # Toggle Abs path vs Relative path
         f__F_hist__change_relative_path__to__abs_path

      # Se a variavel nao vier vazia do menu fzf (e o utilizador escolheu um ficheiro para editar), entao abrir com o vim
         [[ -n $v_hist ]] && vim $v_hist && unset $v_hist

      # Se a variavel nao vier vazia do menu fzf, tambem envia a ultima selacao para o fim do documento de historico
         [[ -n $v_hist ]] && echo "$v_hist" >> $v_fluNav_S_hist_file

      # Remover ficheiros temporarios
         rm $v_temporary


   elif [ $v_nm == "edit_hist_file" ]; then
      # Editar o ficheiro de historico
      # `F ....`

      f__F_hist__refresh_file_name  # Used only to centralize the history file into one single variable across the script
      f__F_hist__remove_duplicated_lines
      
      vim $v_fluNav_S_hist_file

   elif [ $v_nm == "upk" ]; then

      # Esta fx pode e deve usar o nan-D
      #    Cada smartphone deve ter um ficheiro nD em cada pasta principal (Armazenamento Interno, Cartao SD)
      #    criados com o explorador do proprio Android para facilitar a busca feita pelo Termux  
      #    exemplo: .../Armazenamento\ Interno/nD.Arm-Int.txt
      #    exemplo: .../Cartao\ SD/nD.CartSD.txt
      # 
      #    Ou colocar so um ficheiro "nanD.txt" em todas as pastas que quremos que ele busque

      f_greet

      #f_down
      echo "$v_nm: Menu to support UPK"
      echo 
      echo "What would you like to sync?"
      echo " 1. Horario Novo"
      echo "    2. Mostrar horario atual"
      echo 
      echo " 3. Renomear e buscar uma foto do DCIM"
      echo 
   
   elif [ $v_nm == "self" ]; then
      # Edit this script (fluNav)
      f_edit_self

   elif [ $v_nm == "trade" ]; then

      f_greet

      echo "$v_nm being edited"
      cd $__RC_OS__/DRYa-moedaz/trade && \
      G v && \
      EM all/trade/trade.org && \
      G ++ b

      v_file="all/trade/trade.org"
      v_parent="DRYa-moedaz"

      echo " > Alias: 'F trade'"
      echo " > Syncronization available: ezGIT (pull + Push all with random comment)"
      echo 
      echo "Parent repo: DRYa-moedaz"
      echo "Other alias: 'trade' (no sync)"
      echo 

      f_sync_ez_b4_after

   elif [ $v_nm == "om" ]; then

      # Variables to use on next function (to sync)
         v_file="omniLOG.org"
         v_parent="omniLOG"
         #v_editor= Em || Vim

      f_greet

      echo "$v_nm being edited (file: omniLOG.org)"
      echo " > Alias: 'F om' (sync)"
      echo
      echo "Parent repo: omniLOG"
      echo "Other alias: 'om' (no sync)"
      echo 
      echo " > Syncronization available: "
      echo "   ezGIT (pull + Push all with random comment)"
      echo 

      f_sync_ez_b4_after

   elif [ $v_nm == "foo" ]; then
      echo bar
   fi

   # To download updates:
      #f_down
}

function F {
   # Legacy: `S` from "Search" ... (Now: `File|Find|Fav`)

   # List fav files for edition (fluNav)
   
   v_talk="DRYa: fluNav: "

   # Reload the amount of '-' are needed to create an horizontal line
      v_file=$__RC_OS__/DRYa/all/boot/f_horizontal_line.sh
      [[ -f $v_file ]] && source $v_file 1>/dev/null

   # If there are no arguments, present the fluNav
      if [ -z $1 ]; then

      f_menu_fzf_F  # Menu fzf

   # When function F is presented with arguments:
      # Acts on the file, And syncs with github after
      # Across the system, many files may have many alias. But to sync with fluNav, they must be listed here:
      # The v_nm variable is meant to dump data from the $1 variable, enabling the $1 to be used again for other reson
      elif [ $1 == "."        ]; then 
         if   [ -z $2 ]; then v_nm="search_files";                     f_action; # Search Files with fzf, then open
         elif [ -n $2 ]; then unset e; shift; for i in $@; do e="$e$i"; done; v=$(fzf --prompt="Automatic query: " --query="$e" --select-1 --exit-0); echo "Result: $v";fi  # For each argument given after first argument, filter with grep as if it is a fuzzy finder like fzf
         
         #uDev: 
         # elif [ -n $3 ]; then  `fzf --filter="$3" --exact`

      elif [ $1 == ".."       ]; then v_nm="edit_last_h_file";       f_action;     # Asks i
         # uDev: `S .. a` to save last file in fast-acess key 'a'
         # uDev: `S .. b` to save last file in fast-acess key 'b'
         # uDev: `S .. c` to save last file in fast-acess key 'c'

      elif [ $1 == "..."      ]; then v_nm="fzf_one_hist_file";      f_action; # Asks i
      elif [ $1 == "...."     ]; then v_nm="edit_hist_file";         f_action; # Asks i
      elif [ $1 == ","        ]; then v_nm="search_history_files";   f_action; # Asks i
      elif [ $1 == "-2"       ]; then v_nm="test";                   f_action; echo "Test is working for 19"; f_up
      elif [ $1 == "-1"       ]; then v_nm="fx_test";                f_action; ## Just test if this file is working
      elif [ $1 == "F"        ]; then v_nm="self";                   f_action; ## Edit this file itself 
      elif [ $1 == "0"        ]; then v_nm="unalias";                f_action; v_rdmOS=$__RC_OS__/README-SeivaOS.org ; bash e $v_rdmOS #f_up
      elif [ $1 == "1"        ]; then v_nm="dryaSH";                 f_action; bash e $__RC_OS__/DRYa/DRYa.sh; #f_up
      elif [ $1 == "1."       ]; then v_nm="dryaSH_op_1";            f_action; cd  $__RC_OS__/DRYa && bash e drya.sh; f_up
      elif [ $1 == "2"        ]; then v_nm="dryaGPG";                f_action; f_edit_dryaGPG
      elif [ $1 == "3"        ]; then v_nm="jarve-sentinel";         f_action; cd $__RC_OS__/DRYa/all/bin/ && vim jarve-sentinel.sh; f_up
      elif [ $1 == "4"        ]; then v_nm="traitsID";               f_action; cd $__RC_OS__/DRYa/all/boot && vim traitsID.sh; f_up
      elif [ $1 == "5"        ]; then v_nm="F5";                     f_action; # Refresh the entire terminal 
      elif [ $1 == "6"        ]; then v_nm="init";                   f_action; # Open init.el from emacs configs @DRYa
      elif [ $1 == "7"        ]; then v_nm="init_org";               f_action; # Open init.org for emacs configs @DRYa
      elif [ $1 == "wd"       ]; then v_nm="wikiD";                  f_action; cd $__RC_OS__/wikiD && EM wikiD.org; f_up
      elif [ $1 == "cv"       ]; then v_nm="curriculum";             f_action; echo "Opening curriculum vitae"; emacs /data/data/com.termux/files/home/Repositories/DRYa-moedaz/all/real-documents/CC/currriculo-vitae-Dv.org; f_up
      elif [ $1 == "links"    ]; then v_nm="ss_links";               f_action; echo "uDev: open shiva sutra links"; f_up
      elif [ $1 == "luxam"    ]; then v_nm="luxam";                  f_action; cd $__RC_OS__/luxam/ && EM grelhas-de-avaliacao.org; f_up
      elif [ $1 == "trade"    ]; then v_nm="trade";                  f_action; # Sync the trade.org wikipedia
      elif [ $1 == "om"       ]; then v_nm="om";                     f_action; # Sync the omniLOG.org file 
      elif [ $1 == "note"     ]; then v_nm="note";                   f_action; # Sync one Scratch File. Number of file is to be given as $2 (second argument)
      elif [ $1 == "car"      ]; then v_nm="car";                    f_action; # Sync a file with Everything about the car
      elif [ $1 == "upk"      ]; then v_nm="upk";                    f_action; # Asks in a menu, which file is meant to be sync
      elif [ $1 == "tm"       ]; then v_nm="tmux";                   f_action; # Asks in a menu, which file is meant to be sync


   # Caso tenha sido dado um argumento que nao consta na lista
      else 
         f_talk; echo "Invalid argument. Try again"    # If arguments are given but they are wrong


      fi
}  


# Enable external scripts to use internal functions
if [ -z $1 ]; then
   echo 1>/dev/null

elif [ $1 == "2" ]; then
   f_edit_dryaGPG
fi

