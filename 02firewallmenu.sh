#!/bin/bash
# os tested debian 12 -13
# title             :server tool script
# description       :
# date              :2026
# version           :0.1
# notes             :
######################################################################

######################################################################
####################################
 
# submenu firewall
# Menu title
firewallmenu () {
echo "firewall menu"
echo "$FW"
echo "$FW"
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
options=("firewall up" "firewalldown" "firewall reset" "firewall disable" "firewall status" "mainmenu" "uwflog" "ufwlogclear" "Option 9"  "Option 0" "Exit")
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
        	#1     
          "firewall up")
              echo "firewall up1"
              sleep 3
              sudo ufw --force reset
#sudo ufw allow out on tun0 from any to any  pia is seperate
#
echo "deny all in-out"
sudo ufw default deny incoming
sudo ufw default deny outgoing
#echo "UNREASL in"
#sudo ufw allow from 192.168.0.0/24 to any port 28902  comment 'iunreal '
#sudo ufw allow out to 192.168.0.0/24 port 28902 comment 'unreal o'
#ssh
echo "ssh in"
sudo ufw allow out to 192.168.0.0/24 port 22 comment ' ssh'
sudo ufw allow from 192.168.0.0/24 to any port 22 comment 'ssh '
#sudo ufw allow from 192.168.2.0/24 to any port 22
#sudo ufw allow from 192.168.1.0/24 to any port 22
#vnc
echo "vnc in"
sudo ufw allow from 192.168.0.0/24 to any port 5900 comment ' vnc 0'
#sudo ufw allow from 192.168.2.0/24 to any port 5900
sudo ufw allow from 192.168.0.0/24 to any port 5901 comment 'vnc1 '
sudo ufw allow out to 192.168.0.0/24 port 5900 comment ' vnc 0 out'
sudo ufw allow out to 192.168.0.0/24 port 5901 comment 'vnc1 in'
#sudo ufw allow from 192.168.2.0/24 to any port 5901
#sudo ufw allow from 192.168.1.0/24 to any port 5900
#sudo ufw allow from 192.168.1.0/24 to any port 5901
#mpd
echo "mpd in"
sudo ufw allow from 192.168.0.0/24 to any port 6000  comment 'mpd in '
sudo ufw allow out to 192.168.0.0/24 port 6000 comment 'mpd o'
#radicale 
echo "radicale in"
sudo ufw allow from 192.168.0.0/24 to any port 5232  comment 'radicale '
sudo ufw allow out to 192.168.0.0/24 port 5232  comment 'radicale '
#radicle
#sudo ufw allow from 192.168.0.0/24 to any port 5232
#sudo ufw allow from 192.168.2.0/24 to any port 5232
#webdav
echo "webdav in"
sudo ufw allow from 192.168.0.0/24 to any port 8585 comment 'webdav i'
sudo ufw allow out to 192.168.0.0/24 port 8585 comment 'webdav x'
#sudo ufw allow from 192.168.1.0/24 to any port 8585
#qbit
echo "qbit in"
sudo ufw allow from 192.168.0.0/24 to any port 8080 comment 'qbit i'
sudo ufw allow out to 192.168.0.0/24 port 8080 comment 'qbit x'
#sudo ufw allow from 192.168.1.0/24 to any port 8080
#
echo "web out"
sudo ufw allow out to any port 80 comment ' http'
sudo ufw allow out to any port 443 comment ' https'
#sudo ufw allow out http
#sudo ufw allow out https
echo "allow samba"
#sudo ufw allow from 192.168.0.0/24 to any app Samba  comment 'passing samba from local'
#sudo ufw allow out to 192.168.0.10 port 445
sudo ufw allow out to 192.168.0.10 app samba comment 'samba'
sudo ufw allow from 192.168.0.0/24 to any app samba comment 'sambain'
sudo ufw allow out to 192.168.0.0/24 app samba comment 'sambaout'


echo "multicast out"
sudo ufw allow out proto udp to 224.0.0.0/24 comment 'multicast'

echo "dns in"
#sudo ufw allow dns
sudo ufw allow out to any port 53 comment 'dns '


#echo "kde"
sudo ufw allow proto tcp from 192.168.0.0/24 to any port 1714:1764
sudo ufw allow proto udp from 192.168.0.0/24 to any port 1714:1764
#tun0
#only allows out on pia which is tun0
echo "tun0"
sudo ufw allow out on tun0 from any to any comment ' tun0'

#forgejo
echo "forgejo"
sudo ufw allow from 192.168.0.0/24 to any port 3000 comment 'forgejo'
sudo ufw allow out to 192.168.0.0/24 port 3000 comment 'forgejo'
#

echo "turning it all on"
sudo ufw enable
FW1="firewall on pirate ready"
echo; read -rsn1 -p "Press any key to continue . . ."

                break
              ;;
#2           
          "firewalldown")
              echo "firewalldown"
              FW1="firewall shutdown"
              sleep 3
              ;;
#3         
          "firewall reset")
              echo "firewall reset"
              sleep 3
              sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
FW1="firewall reset to default not great"
FW2="firewall not verifyed"
echo " firewall reset"
echo; read -rsn1 -p "Press any key to continue . . ."
               # break
              ;;

# 4            
          "firewall disable")
              echo "firewall disable"
              sleep 3
              sudo ufw disable
                echo; read -rsn1 -p "Press any key to continue . . ."
                FW1="firewall disabled"
                FW2="firewall not verifyed"
               # break
              ;;
# 5   
          "firewall status")
              echo "firewall status"
              sleep 3
              sudo ufw status
                echo; read -rsn1 -p "Press any key to continue . . ."
                FW2="firewall status checked"
               # break
              ;;                      
            #
             
            "ufwlog")
                echo "You selected ufwlog"
                sudo dmesg | grep '\[UFW'
                ;;
            "ufwlogclear")
                echo "You selected ufwlog clear"
                sudo dmesg -c
                ;;
#            "Option 9")
#                echo "You selected Option 9!"
#                ;;
#            "Option 0")
#                echo "You selected Option 0!"
#                ;;
            "mainmenu")              
              echo "mainmenu"
              sleep3
              source 00systemmenu.sh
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
firewallmenu 
