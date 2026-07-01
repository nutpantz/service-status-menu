#!/bin/bash
# os tested debian 12 -13
# title             :server tool script
# description       :
# date              :2026
# version           :0.1
# notes             :
######################################################################

######################################################################

# vncmenu

#############################################################
## Menu Menu Menu loop
# Menu title
vncmenu () {
MENU_TITLE="Use arrow keys to navigate, press Enter to select."
MENU_TITLE_LENGTH=${#MENU_TITLE}
if [[ $MENU_TITLE_LENGTH -gt $MENU_WIDTH ]]; then
    MENU_WIDTH=$MENU_TITLE_LENGTH
fi
MENU_TITLE_LENGTH=$((MENU_TITLE_LENGTH + MENU_TITLE_PADDING * 2))
if [[ $MENU_TITLE_LENGTH -gt $MENU_WIDTH ]]; then
    MENU_WIDTH=$MENU_TITLE_LENGTH
fi

# Menu options
options=("Start vnc" "restart vnc" "stopvnc" "statusvnc" "mainmenu" "Option 6" "Option 7" "Option 8" "Option 9"  "Option 0" "Exit")
selected=0  # Index of the selected menu item

# Function to display the menu
display_menu() {
    clear
    local term_width=$(tput cols)
    local start_col=$(( (term_width - MENU_WIDTH) / 2 ))
    local padding=$((MENU_WIDTH - MENU_TITLE_LENGTH))
    local filler=$(printf '%*s' "$padding" '')
    local title_filler=$(printf '%*s' "$MENU_TITLE_PADDING" '')
    printf "\n\n"  # Add two empty rows above the menu title
    printf "%${start_col}s" ""
    echo -e "${MENU_TITLE_BG_COLOR}${MENU_TITLE_FG_COLOR}${title_filler}${MENU_TITLE}${title_filler}${FG_OFF}${BG_OFF}"
    for i in "${!options[@]}"; do
        local padding=$((MENU_WIDTH - ${#options[$i]} - 4))
        local filler=$(printf '%*s' "$padding" '')
        if [[ $i -eq $selected ]]; then
            printf "%${start_col}s" ""  # Align to center
            echo -e "${MENU_HIGHLIGHT_BG_COLOR}${MENU_HIGHLIGHT_FG_COLOR} > ${options[$i]} $filler ${FG_OFF}${BG_OFF}"
        else
            printf "%${start_col}s" ""  # Align to center
            echo -e "${MENU_BG_COLOR}${MENU_FG_COLOR}   ${options[$i]} $filler ${FG_OFF}${BG_OFF}"
        fi
    done
}

# Capture keypresses
while true; do
    display_menu
    read -rsn1 key  # Read a single key
    if [[ $key == $'\x1b' ]]; then
        read -rsn2 key  # Read the next two characters
        if [[ $key == "[A" ]]; then  # Up arrow
            ((selected--))
            if [[ $selected -lt 0 ]]; then
                selected=$((${#options[@]} - 1))
            fi
        elif [[ $key == "[B" ]]; then  # Down arrow
            ((selected++))
            if [[ $selected -ge ${#options[@]} ]]; then
                selected=0
            fi
        fi
    elif [[ $key == "" ]]; then  # Enter key
        case ${options[$selected]} in
             #
          "Start vnc")
              echo "startvnc"
                            echo -n "Starting VNC Server on display ${DISPLAY} "
              echo "${VNCSERVER} -SecurityTypes VncAuth,TLSVnc -Geometry ${GEOMETRY} -localhost=0 -interface ${INTERFACE} -display ${DISPLAY} -passwordfile ${PASSWDFILE} -rfbport ${VNCPORT}"
              sleep 3
        fn_pid
        if [ $? -eq 0 ]
        then
            echo -e ${FAILED}
            echo -e "VNC Server is running (pid: ${VAR})"
	    echo
        else
            ${VNCSERVER} -SecurityTypes VncAuth,TLSVnc -Geometry ${GEOMETRY} -localhost=0 -interface ${INTERFACE} -display ${DISPLAY} -passwordfile ${PASSWDFILE} -rfbport ${VNCPORT} >> ${LOGFILE} 2>&1 &
	    if [ $? -eq 0 ]
	    then
            	fn_pid
            	echo ${VAR} > ${PIDFILE}
            	VNC1="vnc running"
            	
            	echo -e ${OK}
	    	echo
	else
		echo -e $FAILED
		VNC2="vnc failed start"
		echo
		fi

        fi

              ;;
#              
          "restart vnc")
              echo "restart vnc"
              echo -n "Restarting VNC Server on display ${DISPLAY} "
              echo "${VNCSERVER} -SecurityTypes VncAuth,TLSVnc -Geometry ${GEOMETRY} -localhost=0 -interface ${INTERFACE} -display ${DISPLAY} -passwordfile ${PASSWDFILE} -rfbport ${VNCPORT}"
              sleep 3
        fn_pid
        if [ $? -eq 0 ]
        then
            kill -9 ${VAR}

            if [ $? -eq 0 ]
            then 
                ${VNCSERVER} --SecurityTypes VncAuth,TLSVnc Geometry ${GEOMETRY} -localhost=0 -interface ${INTERFACE} -display ${DISPLAY} -passwordfile ${PASSWDFILE} -rfbport ${VNCPORT} >> ${LOGFILE} 2>&1 &
                echo -e ${OK}
		echo
                fn_pid 
                echo ${VAR} > ${PIDFILE}
                VNC1="vnc restarted"
               # exit 0
            else
                echo -e ${FAILED}
                echo "Couldn't stop VNC Server. Exiting."
                
		echo
		VNC1="vnc failed"
		VNC2="vnc fail start"
               # exit 1
            fi

        else

            ${VNCSERVER} -SecurityTypes VncAuth,TLSVnc -Geometry ${GEOMETRY} -localhost=0 -interface ${INTERFACE} -display ${DISPLAY} -passwordfile ${PASSWDFILE} -rfbport ${VNCPORT} >> ${LOGFILE} 2>&1 &
            if [ $? -eq 0 ]
            then
                echo -e ${OK}
		echo
                fn_pid
                echo ${VAR} > ${PIDFILE}
            else
                echo -e ${FAILED}
                echo "Couldn't start VNC Server. Exiting."
                VNC1="vnc failed"
                VNC2="vnc failed start"
		echo
               # exit 1
            fi
        fi
              ;;
#              
              "stopvnc")
              echo "stopvnc"
              sleep 3
              echo -n "Stopping VNC Server: "
        fn_pid
        if [ $? -eq 0 ]
        then
        x0vncserver -kill :0
            kill -9 ${VAR}
            echo -ne ${OK}
            echo -e " (pid: ${VAR})"
            
	    echo
	    VNC1="vnc stopped"
	    VNC2="vnc killed"
        else
            echo -e ${FAILED}
            echo -e "VNC Server is not running."
            
	    echo
	    VNC1="vnc unkown fail stop"
	    VNC2="vnc fdailed"
            #exit 1
        fi
              ;; 
#              
              "statusvnc")
              echo "status vnc"
              sleep 3
              echo -n "Status of the VNC server: "
        fn_pid
        if [ $? -eq 0 ]
        then
            echo -e "$RUNNING (pid: $VAR)"
            VNC1="some vnc running"
            VNC2="vnc running"
	    echo
            #exit 0
        else
            echo -e $NOTRUNNING
            VNC2="vnc not verifyed"
	    echo
        fi
              ;; 
#
             "mainmenu")
               echo "mainmenu"
              sleep3
              source 00systemmenu.sh
              ;; 
#            "Option 6")
#                echo "You selected Option 6!"
#                ;;
#            "Option 7")
#                echo "You selected Option 7!"
#                ;;
#            "Option 8")
#                echo "You selected Option 8!"
#                ;;
#            "Option 9")
#                echo "You selected Option 9!"
#                ;;
#            "Option 0")
#                echo "You selected Option 0!"
#                ;;
            
            "Exit")
                echo "Exiting..."
                echo -e "\033[?7h"  # Re-enable word wrapping
                echo -e "\033[?25h"  # Show cursor
                exit 0
                ;;
        esac
        read -p "Press any key to continue..." -n1
    fi

done
}
vncmenu
