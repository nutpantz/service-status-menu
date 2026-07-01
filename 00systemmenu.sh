#!/bin/bash
# os tested debian 12 -13
# title             :server tool script
# description       :menu for tigervnc-scraping-server, log in to the actual X session on display :0 , uncompliaced firewall for pia , check radicale, check other server tools
# date              :2026
# version           :0.2
# notes             :
#
SCRIPTNAME="fWVNC"  # What's the script name
HOMEDIR=${HOME}  # Set home directory
FW1="not checked FW status   " #setting var variable
FW2="not checked FW status"
echo "$FW1" #displaying var variable on terminal
echo "$FW2" #displaying var variable on terminal
VNC1="unknown" #setting var variable
VNC2="not verifyed"
echo "$VNC1" #displaying var variable on terminal
echo "$VNC2" #displaying var variable on terminal
#vnc varibile
VNCSERVER="/usr/bin/x0vncserver"   #Where the x0vncserver executable is located, default:
INTERFACE=$"192.168.0.130"   # Set device home ip
VNCDIR="${HOMEDIR}/.vnc"   # Default VNC User directory
LOGFILE="${VNCDIR}/logfile"   # Set log file for debugging
PASSWDFILE="${VNCDIR}/passwd"   # The vnc passwd file. If it doesn't exist, you need to create it
GEOMETRY="1360x768"   # What's the Geometry  -Geometry 1280x720 1920x1080 1360x76
DISPLAY=":0"  # Leave this on ":0", since we want to log in to the actual session
VNCPORT="5900"    #Set the port (default 5900)
# PID of the actual VNC server running
# The PID is actually created this way, so it is compatible with the vncserver command
# if you want to kill the VNC server manually, just type 
# x0vncserver -kill :0
PIDFILE="${VNCDIR}/${HOSTNAME}${DISPLAY}.pid"
#-SecurityTypes VncAuth,TLSVnc
# Add some color to the script
OK="[\033[1;32mok\033[0m]"
FAILED="[\033[1;31mfailed\033[0m]"
RUNNING="[\033[1;32mrunning\033[0m]"
NOTRUNNING="[\033[1;31mnot running\033[0m]"
#end VNC varibile
####  menumenu colors
COLOR_BLACK=0
COLOR_RED=1
COLOR_GREEN=2
COLOR_YELLOW=3
COLOR_BLUE=4
COLOR_MAGENTA=5
COLOR_CYAN=6
COLOR_WHITE=7
COLOR_OFF=9
FG_BLACK=$(echo -e "\033[3${COLOR_BLACK}m")
FG_RED=$(echo -e "\033[3${COLOR_RED}m")
FG_GREEN=$(echo -e "\033[3${COLOR_GREEN}m")
FG_YELLOW=$(echo -e "\033[3${COLOR_YELLOW}m")
FG_BLUE=$(echo -e "\033[3${COLOR_BLUE}m")
FG_MAGENTA=$(echo -e "\033[3${COLOR_MAGENTA}m")
FG_CYAN=$(echo -e "\033[3${COLOR_CYAN}m")
FG_WHITE=$(echo -e "\033[3${COLOR_WHITE}m")
FG_OFF=$(echo -e "\033[3${COLOR_OFF}m")
BG_BLACK=$(echo -e "\033[4${COLOR_BLACK}m")
BG_RED=$(echo -e "\033[4${COLOR_RED}m")
BG_GREEN=$(echo -e "\033[4${COLOR_GREEN}m")
BG_YELLOW=$(echo -e "\033[4${COLOR_YELLOW}m")
BG_BLUE=$(echo -e "\033[4${COLOR_BLUE}m")
BG_MAGENTA=$(echo -e "\033[4${COLOR_MAGENTA}m")
BG_CYAN=$(echo -e "\033[4${COLOR_CYAN}m")
BG_WHITE=$(echo -e "\033[4${COLOR_WHITE}m")
BG_OFF=$(echo -e "\033[4${COLOR_OFF}m")
FG_INFO=$(echo -e "${FG_CYAN}")
FG_DANGER=$(echo -e "${FG_RED}")
FG_WARNING=$(echo -e "${FG_YELLOW}")
FG_SUCCESS=$(echo -e "${FG_GREEN}")
BG_INFO=$(echo -e "${BG_CYAN}")
BG_DANGER=$(echo -e "${BG_RED}")
BG_WARNING=$(echo -e "${BG_YELLOW}")
BG_SUCCESS=$(echo -e "${BG_GREEN}")

# Disable word wrapping
echo -e "\033[?7l"

# Hide cursor
echo -e "\033[?25l"

# Define menu colors
MENU_FG_COLOR=${FG_WHITE}
MENU_BG_COLOR=${BG_CYAN}
MENU_HIGHLIGHT_FG_COLOR=${FG_CYAN}
MENU_HIGHLIGHT_BG_COLOR=${BG_BLACK}

# Define menu title colors
MENU_TITLE_FG_COLOR=${FG_BLACK}
MENU_TITLE_BG_COLOR=${BG_GREEN}

# Define menu width
MENU_WIDTH=50

# Define menu title padding
MENU_TITLE_PADDING=4

## end menu menu colors

# Function to get the process id of the VNC Server
fn_pid() {
    CHECKPID=$(ps -fu ${USER} | grep "[x]0vncserver" | awk '{print $2}')
    if [[ ${CHECKPID} =~ ^[0-9]+$ ]] 
    then
        VAR=${CHECKPID}
        return 0
    else
        return 1
    fi
}

######################################################################


# main menu
####################################################
# Menu title
menuloop1 () {
echo "main menu"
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
options=("VNCmenu" "firewall menu" "Radicle Menu" "webdav menu" "mpd menu" "updateupgrade" "mainmenu" "status" "Exit")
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
        	
        	"VNCmenu")
        	echo "VNCmenu"
        	sleep 3
            	source 01vncmenu.sh
           		;;
        	"firewall menu")
        	echo "firewall menu"
        	sleep 3
            	source 02firewallmenu.sh
            	;;
        	"Radicle Menu")
        	echo "Radicle Menu"
        	sleep 3
            	source 03radicalemenu.sh
            	;;
            "webdav menu")
                echo "webdav menu"
        	sleep 3
                source 04webdavmenu.sh
                ;;	
             "mpd menu")
                echo "mpd menu"
        	sleep 3
                source 05mpdmenu.sh
                ;;
            "updateupgrade")
                echo "update upgrade repos"
        	sleep 3
                source 06upgrademenu.sh
                ;;
                
            #
             "mainmenu")
              echo "mainmenu"
              menuloop1
              ;; 
                       
            
#            "Option 5")
#                echo "You selected Option 5!"
#                ;;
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
            "status")
                echo "You selected status"
                echo "$FW1" #displaying var variable on terminal
				echo "$FW2" #displaying var variable on terminal
				echo "$VNC1" #displaying var variable on terminal
				echo "$VNC2" #displaying var variable on terminal
				sleep 3
                ;;
            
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

menuloop1

