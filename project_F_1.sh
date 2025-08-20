#!bin/bash

LOGFILE="app.log"

Log_Action() {

	local action="$1"
	echo "[$(date '+%Y-%m-%d %H:%M:%S')] Action : $action" >> "$LOGFILE"
}

Shutdown() {
	########## part 6 control system state ( reboot - shutdown )
	
	Log_Action "Shutdown"	
	echo "
		control system state 

	1. Reboot   ( immediately restarts the system )
	2. shutdown (        schedule a reboot        )

	"
	read -p "Enter Selection  :  "	S

	case $S in
		1) reboot
		   Log_Action "reboot selected"
		;;
		2)	read -p "Enter shutdown time in minutes from now : " time
			echo "System will shutdown in $time minutes "
			shutdown +$time	
			Log_Action "shutdown in $time minutes selected "
		;;
	esac
}



Network_Log() {

		############ Part 4 Networking : IP , DNS , Download/upload rate
	Log_Action "Network Log "
	LOGFILE_N="network_log.txt"
	INTERFACE="enp0s3"

	echo "Starting network logger..."
	echo "Logging to $LOGFILE"
	echo "----------------------------------" >> "$LOGFILE_N"

		TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
		IP=$(hostname -I | awk '{print $1}')
		DNS=$(grep "nameserver" /etc/resolv.conf | awk '{print $2}' )
		RX=$(cat /sys/class/net/$INTERFACE/statistics/rx_bytes)	 	
		TX=$(cat /sys/class/net/$INTERFACE/statistics/tx_bytes)	 	

		echo "[$TIMESTAMP]" >> "$LOGFILE_N"
		echo "IP Adrees          : $IP" >> "$LOGFILE_N"
		echo "DNS Server         : $DNS" >> "$LOGFILE_N"
		echo "Download (bytes)   : $RX" >> "$LOGFILE_N"
		echo "Upload   (bytes)   : $TX" >> "$LOGFILE_N"
		echo "----------------------------------" >> "$LOGFILE_N"
		
}

Control_PC_Leds() {

	############### part 3 control pc leds ( caps lock , num lock , scr lk )

	Log_Action "Control PC Leds "
	echo "
	Control PC Leds :
		1. Caps    Lock
		2. Num     Lock
		3. Scroll  Lock
	"

	read -p "Select a Led to control  : " LED

	case "$LED" in 
		1) echo "	Caps Lock
		1. ON	2. OFF "
		read -p "Select mode : " S	
		if [[ $S == 2 ]];then	echo 0 > /sys/class/leds/input2\:\:capslock/brightness 
					Log_Action "turn off caps lock led "
		else			echo 1 > /sys/class/leds/input2\:\:capslock/brightness  
					Log_Action "turn on  caps lock led "
		fi
		;;

		2) echo "	Num Lock
		1. ON	2. OFF "
		read -p "Select mode : " S
		if [[ $S == 2 ]];then   echo 0 > /sys/class/leds/input2\:\:numlock/brightness
					Log_Action "turn off num lock led "
		else			echo 1 > /sys/class/leds/input2\:\:numlock/brightness
					Log_Action "turn on  num lock led "
		fi 
		;;

		3) echo "	Scroll Lock
		1. ON	2. OFF "
		read -p "Select mode : " S
		if [[ $S == 2 ]];then	echo 0 > /sys/class/leds/input2\:\:scrolllock/brightness 
					Log_Action "turn off scroll lock led "
		else			echo 1 > /sys/class/leds/input2\:\:scrolllock/brightness 
					Log_Action "turn on  scroll lock led "
		fi
		;;

	esac
}




Show_Sys_Info() {

	Log_Action "Show sys info "
	
	echo " 
	1. CPU
	2. RAM
	3. Disk
	"
	read -p "Select : " S
	case $S in 
	1)
		########## project part 2 i : show cpu usage and freq and tempr

		CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')

		CPU_F=$(cat /proc/cpuinfo | grep "MHz" |sort -u | awk '{print $4}')

		echo "CPU usage           : $CPU_USAGE"
		echo "CPU Frequency       : $CPU_F MHz"
		Log_Action "show cpu info "
		;;
	2)
		######### ii : shom RAM usage % and GB 

		RAM_TOTAL=$(free | grep "Mem" | awk '{print $2 }' | sed 's/[A-Za-Z] *//g')
		RAM_USAGE=$(free | grep "Mem" | awk '{print $3 }' | sed 's/[A-Za-Z] *//g')

		RAM_TOTAL_GB=$(echo "scale=2; $RAM_TOTAL /1024 /1024"      | bc )
		RAM_USAGE_GB=$(echo "scale=2; $RAM_USAGE /1024 /1024"      | bc )
		RAM_USAGE_P=$( echo "scale=2; $RAM_USAGE /$RAM_TOTAL *100" | bc )

		echo "Total RAM           : $RAM_TOTAL_GB GB "
		echo "RAM Usage           : $RAM_USAGE_GB GB "
		echo "RAM Usage_P         : $RAM_USAGE_P % "
		Log_Action "show ram info "
		;;
	3)
		############ iii : show Disk usage % and free space

		DISK_USAGE_P=$(df -h | grep "sda3" | awk '{print $5}')
		DISK_FREE=$(   df -h | grep "sda3" | awk '{print $4}')

		echo "Disk Usage          : $DISK_USAGE_P"
		echo "Disk Free Space     : $DISK_FREE"
		Log_Action "show disk info "
		;;
	esac
}


###### project part 1 : app has two modes admin and user mode.

if [[ "$(id -u)" == 0 ]]; then
	Log_Action "user in admin mode "
	while true; do
		clear 
		echo "			Welcome to Admin mode
		1. Show System Information
		2. Conrol PC Leds
		3. Network info Log
		4. Shutdown
		5. Show System Logs
		6. Exit
		"
		read -p "Enter Selection : " SS
		case $SS in 
		1)
			Show_Sys_Info
			;;
		2)
			Control_PC_Leds
			;;
		3)
			Network_Log
			;;
		4)
			Shutdown
			;;
		5)
			echo " 		APP Logs	"
			cat app.log
			;;
		6)	
			echo "EXIT"
			Log_Action "Exit"
			break
			;;
		esac
	sleep 3
	done

else
	Log_Action "user $USER in user mode "
	while true; do
		clear
		echo "			Welcom $USER in user mode
		1. Show System Information
		2. Show System Logs
		3. Exit
		"
		read -p "Enter Selection : " SS
		case $SS in
		1) Show_Sys_Info  
		   ;;
		2) echo "	APP Logs	"
		   cat app.log
		   ;;
		3)
		  Log_Action "EXIT"
		  break
		esac
	sleep 3
	done
fi





