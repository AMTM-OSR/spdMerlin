#!/bin/sh

##############################################################
##                    _  __  __              _  _           ##
##                   | ||  \/  |            | |(_)          ##
##    ___  _ __    __| || \  / |  ___  _ __ | | _  _ __     ##
##   / __|| '_ \  / _` || |\/| | / _ \| '__|| || || '_ \    ##
##   \__ \| |_) || (_| || |  | ||  __/| |   | || || | | |   ##
##   |___/| .__/  \__,_||_|  |_| \___||_|   |_||_||_| |_|   ##
##        | |                                               ##
##        |_|                                               ##
##                                                          ##
##         https://github.com/AMTM-OSR/spdMerlin            ##
##     Forked from https://github.com/jackyaz/spdMerlin     ##
##                                                          ##
##############################################################
# Last Modified: 2026-Aug-09
#-------------------------------------------------------------

##############        Shellcheck directives      #############
# shellcheck disable=SC2009
# shellcheck disable=SC2012
# shellcheck disable=SC2016
# shellcheck disable=SC2018
# shellcheck disable=SC2019
# shellcheck disable=SC2028
# shellcheck disable=SC2039
# shellcheck disable=SC2059
# shellcheck disable=SC2086
# shellcheck disable=SC2155
# shellcheck disable=SC2174
# shellcheck disable=SC3018
# shellcheck disable=SC3037
# shellcheck disable=SC3043
# shellcheck disable=SC3045
##############################################################

### Start of script variables ###
readonly SCRIPT_NAME="spdMerlin"
readonly SCRIPT_NAME_LOWER="$(echo "$SCRIPT_NAME" | tr 'A-Z' 'a-z')"
readonly SCRIPT_VERSION="v4.4.20"
readonly SCRIPT_VERSTAG="26080922"
SCRIPT_BRANCH="develop"
SCRIPT_REPO="https://raw.githubusercontent.com/AMTM-OSR/$SCRIPT_NAME/$SCRIPT_BRANCH"
readonly SCRIPT_DIR="/jffs/addons/$SCRIPT_NAME_LOWER.d"
readonly SCRIPT_WEBPAGE_DIR="$(readlink -f /www/user)"
readonly SCRIPT_WEB_DIR="$SCRIPT_WEBPAGE_DIR/$SCRIPT_NAME_LOWER"
readonly SHARED_DIR="/jffs/addons/shared-jy"
readonly SHARED_REPO="https://raw.githubusercontent.com/AMTM-OSR/shared-jy/master"
readonly SHARED_WEB_DIR="$SCRIPT_WEBPAGE_DIR/shared-jy"
readonly TEMP_MENU_TREE="/tmp/menuTree.js"
readonly HOME_DIR="/home/root"

# For F/W built-in Ookla CLI Speed Test Binaries #
readonly BUILTIN_OOKLA_PROC="ookla"
readonly BUILTIN_OOKLA_BINARY="/usr/sbin/$BUILTIN_OOKLA_PROC"
readonly BUILTIN_OOKLA_CONFIG1="https://www.speedtest.net/api/embed/vz0azjarf5enop8a/config"
readonly BUILTIN_OOKLA_CONFIG2="https://config.speedtest.net/v1/embed/4tiouex6gsnzq55o/config"

# For external Ookla CLI Speed Test Binaries #
readonly OOKLA_DIR="${SCRIPT_DIR}/ookla"
readonly OOKLA_HOME_DIR="${HOME_DIR}/.config/ookla"
readonly OOKLA_LICENSE_DIR="${SCRIPT_DIR}/ooklalicense"
readonly EXTERNL_OOKLA_PROC="speedtest"
readonly EXTERNL_OOKLA_BINARY="${OOKLA_DIR}/$EXTERNL_OOKLA_PROC"

readonly FULL_IFACELIST="WAN VPNC1 VPNC2 VPNC3 VPNC4 VPNC5 WGVPN1 WGVPN2 WGVPN3 WGVPN4 WGVPN5"

[ -z "$(nvram get odmpid)" ] && ROUTER_MODEL="$(nvram get productid)" || ROUTER_MODEL="$(nvram get odmpid)"
[ -f /opt/bin/sqlite3 ] && SQLITE3_PATH=/opt/bin/sqlite3 || SQLITE3_PATH=/usr/sbin/sqlite3

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
readonly theUserName="$(nvram get http_username)"
readonly scriptVersRegExp="v[0-9]{1,2}([.][0-9]{1,2})([.][0-9]{1,2})"
readonly webPageMenuAddons="menuName: \"Addons\","
readonly webPageHelpSupprt="tabName: \"Help & Support\"},"
readonly webPageFileRegExp="user([1-9]|[1-2][0-9])[.]asp"
readonly webPageLineTabExp="\{url: \"$webPageFileRegExp\", tabName: "
readonly webPageLineRegExp="${webPageLineTabExp}\"$SCRIPT_NAME\"\},"
readonly BEGIN_MenuAddOnsTag="/\*\*BEGIN:_AddOns_\*\*/"
readonly ENDIN_MenuAddOnsTag="/\*\*ENDIN:_AddOns_\*\*/"
readonly branchxStr_TAG="[Branch: $SCRIPT_BRANCH]"
readonly versionDev_TAG="${SCRIPT_VERSION}_${SCRIPT_VERSTAG}"
readonly versionMod_TAG="$SCRIPT_VERSION on $ROUTER_MODEL"

##-------------------------------------##
## Added by Martinski W. [2026-Jul-12] ##
##-------------------------------------##
readonly fwInstalledBaseVers="$(nvram get firmver | sed 's/\.//g')"
readonly fwInstalledBuildVers="$(nvram get buildno)"
readonly fwInstalledBuildLong="${fwInstalledBaseVers}.$fwInstalledBuildVers"
readonly fwInstalledBuildShrt="${fwInstalledBaseVers}.$(echo "$fwInstalledBuildVers" | awk -F'.' '{print $1}')"

# To support automatic script updates from AMTM #
doScriptUpdateFromAMTM=true

# For daily CRON job to trim database #
readonly defTrimDB_Hour=3
readonly defTrimDB_Mins=5

readonly _12Hours=43200
readonly _24Hours=86400
readonly _36Hours=129600
readonly oneKByte=1024
readonly oneMByte=1048576
readonly ei8MByte=8388608
readonly ni9MByte=9437184
readonly tenMByte=10485760
readonly oneGByte=1073741824
readonly SHARE_TEMP_DIR="/opt/share/tmp"

##-------------------------------------##
## Added by Martinski W. [2025-Jun-04] ##
##-------------------------------------##
readonly sqlDBLogFileSize=102400
readonly sqlDBLogDateTime="%Y-%m-%d %H:%M:%S"
readonly sqlDBLogFileName="${SCRIPT_NAME}_DBSQL_DEBUG.LOG"

# Workaround for Entware ELF binaries compiled with RUNPATH #
unset LD_LIBRARY_PATH

# Give priority to built-in binaries #
export PATH="/bin:/usr/bin:/sbin:/usr/sbin:$PATH"

if [ "$(uname -m)" = "aarch64" ]
then
	ARCH="aarch64"
else
	/bin/grep -Eq 'Features\s*:.*\s+v?fp\s+' /proc/cpuinfo && ARCH="arm" || ARCH="armel"
fi
### End of script variables ###

### Start of output format variables ###
readonly CRIT="\\e[41m"
readonly ERR="\\e[31m"
readonly WARN="\\e[33m"
readonly PASS="\\e[32m"
readonly BOLD="\\e[1m"
readonly SETTING="${BOLD}\e[36m"
readonly UNDERLINE="\e[4m"
readonly CLEARFORMAT="\e[0m"
readonly BOLDUNDERLN="\e[1;4m"

##-------------------------------------##
## Added by Martinski W. [2025-Feb-15] ##
##-------------------------------------##
readonly CLRct="\e[0m"
readonly REDct="\e[1;31m"
readonly GRNct="\e[1;32m"
readonly MGNTct="\e[1;35m"
readonly CritIREDct="\e[41m"
readonly CritBREDct="\e[30;101m"
readonly PassBGRNct="\e[30;102m"
readonly WarnBYLWct="\e[30;103m"
readonly WarnIMGNct="\e[45m"
readonly WarnBMGNct="\e[30;105m"
readonly menuSepStr="${BOLD}################################################################${CLRct}"

### End of output format variables ###

### Start of Speedtest Server Variables ###
serverNum=""
serverName=""
### End of Speedtest Server Variables ###

##----------------------------------------##
## Modified by Martinski W. [2025-Jan-04] ##
##----------------------------------------##
# $1 = print to syslog, $2 = message to print, $3 = log level
Print_Output()
{
	local prioStr  prioNum
	if [ $# -gt 2 ] && [ -n "$3" ]
	then prioStr="$3"
	else prioStr="NOTICE"
	fi
	if [ "$1" = "true" ]
	then
		case "$prioStr" in
		    "$CRIT") prioNum=2 ;;
		     "$ERR") prioNum=3 ;;
		    "$WARN") prioNum=4 ;;
		    "$PASS") prioNum=6 ;; #INFO#
		          *) prioNum=5 ;; #NOTICE#
		esac
		logger -t "${SCRIPT_NAME}_[$$]" -p $prioNum "$2"
	fi
	printf "${BOLD}${3}%s${CLEARFORMAT}\n\n" "$2"
}

Firmware_Version_Check()
{
	if nvram get rc_support | grep -qF "am_addons"; then
		return 0
	else
		return 1
	fi
}

### Code for these functions inspired by https://github.com/Adamm00 - credit to @Adamm ###
##----------------------------------------##
## Modified by Martinski W. [2025-Nov-03] ##
##----------------------------------------##
Check_Lock()
{
	local doExit=false

	if [ -f "/tmp/$SCRIPT_NAME.lock" ]
	then
		ageoflock="$(($(/bin/date "+%s") - $(/bin/date "+%s" -r "/tmp/$SCRIPT_NAME.lock")))"
		if [ "$ageoflock" -gt 600 ]  #10 minutes#
		then
			Print_Output true "Stale lock file found (>600 seconds old) - purging lock" "$ERR"
			kill "$(sed -n '1p' "/tmp/$SCRIPT_NAME.lock")" >/dev/null 2>&1
			Clear_Lock
			echo "$$" > "/tmp/$SCRIPT_NAME.lock"
			return 0
		else
			if [ $# -eq 0 ] || [ -z "$1" ]
			then
				doExit=true
			else
				if [ "$1" = "webui" ]
				then
					echo 'var spdteststatus = "LOCKED";' > /tmp/detect_spdtest.js
					doExit=true
				fi
			fi
			if "$doExit"
			then
				Print_Output true "Lock file found (age: $ageoflock seconds) - stopping to prevent duplicate runs" "$ERR"
				exit 1
			fi
			Print_Output true "Lock file found (age: $ageoflock seconds)" "$WARN"
			return 1
		fi
	else
		echo "$$" > "/tmp/$SCRIPT_NAME.lock"
		return 0
	fi
}

Clear_Lock()
{
	rm -f "/tmp/$SCRIPT_NAME.lock" 2>/dev/null
	return 0
}

##-------------------------------------##
## Added by Martinski W. [2026-Jul-08] ##
##-------------------------------------##
_HasRouterMoreThan256MBtotalRAM_()
{
	local totalRAM_KB
	totalRAM_KB="$(awk -F ' ' '/^MemTotal:/{print $2}' /proc/meminfo)"
	if [ -n "$totalRAM_KB" ] && [ "$totalRAM_KB" -gt 262144 ]
	then return 0
	else return 1
	fi
}

Check_Swap()
{
	if [ "$(wc -l < /proc/swaps)" -ge 2 ]
	then return 0
	else return 1
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Feb-02] ##
##----------------------------------------##
Set_Version_Custom_Settings()
{
	SETTINGSFILE="/jffs/addons/custom_settings.txt"
	case "$1" in
		local)
			if [ -f "$SETTINGSFILE" ]
			then
				if [ "$(grep -c "^spdmerlin_version_local" "$SETTINGSFILE")" -gt 0 ]
				then
					if [ "$2" != "$(grep "^spdmerlin_version_local" "$SETTINGSFILE" | cut -f2 -d' ')" ]
					then
						sed -i "s/^spdmerlin_version_local.*/spdmerlin_version_local $2/" "$SETTINGSFILE"
					fi
				else
					echo "spdmerlin_version_local $2" >> "$SETTINGSFILE"
				fi
			else
				echo "spdmerlin_version_local $2" >> "$SETTINGSFILE"
			fi
		;;
		server)
			if [ -f "$SETTINGSFILE" ]
			then
				if [ "$(grep -c "^spdmerlin_version_server" "$SETTINGSFILE")" -gt 0 ]
				then
					if [ "$2" != "$(grep "^spdmerlin_version_server" "$SETTINGSFILE" | cut -f2 -d' ')" ]
					then
						sed -i "s/^spdmerlin_version_server.*/spdmerlin_version_server $2/" "$SETTINGSFILE"
					fi
				else
					echo "spdmerlin_version_server $2" >> "$SETTINGSFILE"
				fi
			else
				echo "spdmerlin_version_server $2" >> "$SETTINGSFILE"
			fi
		;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jan-04] ##
##----------------------------------------##
Update_Check()
{
	echo 'var updatestatus = "InProgress";' > "$SCRIPT_WEB_DIR/detect_update.js"
	doupdate="false"
	localver="$(grep "SCRIPT_VERSION=" "/jffs/scripts/$SCRIPT_NAME_LOWER" | grep -m1 -oE "$scriptVersRegExp")"
	[ -n "$localver" ] && Set_Version_Custom_Settings local "$localver"
	curl -fsL --retry 4 --retry-delay 5 "$SCRIPT_REPO/$SCRIPT_NAME_LOWER.sh" | grep -qF "jackyaz" || \
	{ Print_Output true "404 error detected - stopping update" "$ERR"; return 1; }
	serverver="$(curl -fsL --retry 4 --retry-delay 5 "$SCRIPT_REPO/$SCRIPT_NAME_LOWER.sh" | grep "SCRIPT_VERSION=" | grep -m1 -oE "$scriptVersRegExp")"
	if [ "$localver" != "$serverver" ]
	then
		doupdate="version"
		Set_Version_Custom_Settings server "$serverver"
		echo 'var updatestatus = "'"$serverver"'";'  > "$SCRIPT_WEB_DIR/detect_update.js"
	else
		localmd5="$(md5sum "/jffs/scripts/$SCRIPT_NAME_LOWER" | awk '{print $1}')"
		remotemd5="$(curl -fsL --retry 4 --retry-delay 5 "$SCRIPT_REPO/$SCRIPT_NAME_LOWER.sh" | md5sum | awk '{print $1}')"
		if [ "$localmd5" != "$remotemd5" ]
		then
			doupdate="md5"
			Set_Version_Custom_Settings server "$serverver-hotfix"
			echo 'var updatestatus = "'"$serverver-hotfix"'";'  > "$SCRIPT_WEB_DIR/detect_update.js"
		fi
	fi
	if [ "$doupdate" = "false" ]; then
		echo 'var updatestatus = "None";'  > "$SCRIPT_WEB_DIR/detect_update.js"
	fi
	echo "$doupdate,$localver,$serverver"
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jan-04] ##
##----------------------------------------##
Update_Version()
{
	if [ $# -eq 0 ] || [ -z "$1" ]
	then
		updatecheckresult="$(Update_Check)"
		isupdate="$(echo "$updatecheckresult" | cut -f1 -d',')"
		localver="$(echo "$updatecheckresult" | cut -f2 -d',')"
		serverver="$(echo "$updatecheckresult" | cut -f3 -d',')"
		
		if [ "$isupdate" = "version" ]
		then
			Print_Output true "New version of $SCRIPT_NAME available - $serverver" "$PASS"
		elif [ "$isupdate" = "md5" ]
		then
			Print_Output true "MD5 hash of $SCRIPT_NAME does not match - hotfix available - $serverver" "$PASS"
		fi
		
		if [ "$isupdate" != "false" ]
		then
			printf "\n${BOLD}Do you want to continue with the update? (y/n)${CLEARFORMAT}  "
			read -r confirm
			case "$confirm" in
				y|Y)
					printf "\n"
					Update_File README.md
					Update_File LICENSE
					Update_File "$ARCH.tar.gz"
					Update_File spdstats_www.asp
					Update_File shared-jy.tar.gz
					Download_File "$SCRIPT_REPO/$SCRIPT_NAME_LOWER.sh" "/jffs/scripts/$SCRIPT_NAME_LOWER" && \
					Print_Output true "$SCRIPT_NAME successfully updated" "$PASS"
					chmod 0755 "/jffs/scripts/$SCRIPT_NAME_LOWER"
					Set_Version_Custom_Settings local "$serverver"
					Set_Version_Custom_Settings server "$serverver"
					Clear_Lock
					PressEnter
					exec "$0"
					exit 0
				;;
				*)
					printf "\n"
					Clear_Lock
					return 1
				;;
			esac
					
		else
			Print_Output true "No updates available - latest is $localver" "$WARN"
			Clear_Lock
		fi
	fi

	if [ "$1" = "force" ]
	then
		serverver="$(curl -fsL --retry 4 --retry-delay 5 "$SCRIPT_REPO/$SCRIPT_NAME_LOWER.sh" | grep "SCRIPT_VERSION=" | grep -m1 -oE "$scriptVersRegExp")"
		Print_Output true "Downloading latest version ($serverver) of $SCRIPT_NAME" "$PASS"
		Update_File README.md
		Update_File LICENSE
		Update_File "$ARCH.tar.gz"
		Update_File spdstats_www.asp
		Update_File shared-jy.tar.gz
		Download_File "$SCRIPT_REPO/$SCRIPT_NAME_LOWER.sh" "/jffs/scripts/$SCRIPT_NAME_LOWER" && \
		Print_Output true "$SCRIPT_NAME successfully updated" "$PASS"
		chmod 0755 "/jffs/scripts/$SCRIPT_NAME_LOWER"
		Set_Version_Custom_Settings local "$serverver"
		Set_Version_Custom_Settings server "$serverver"
		Clear_Lock
		if [ $# -lt 2 ] || [ -z "$2" ]
		then
			PressEnter
			exec "$0"
		elif [ "$2" = "unattended" ]
		then
			exec "$0" postupdate
		fi
		exit 0
	fi
}

##-------------------------------------##
## Added by Martinski W. [2026-Feb-18] ##
##-------------------------------------##
ScriptUpdateFromAMTM()
{
    if ! "$doScriptUpdateFromAMTM"
    then
        printf "Automatic script updates via AMTM are currently disabled.\n\n"
        return 1
    fi
    if [ $# -gt 0 ] && [ "$1" = "check" ]
    then return 0
    fi
    Update_Version force unattended
    return "$?"
}

##-------------------------------------##
## Added by Martinski W. [2025-Jun-11] ##
##-------------------------------------##
_GetExternalSpeedTestBinVersion_()
{
   if [ ! -x "$EXTERNL_OOKLA_BINARY" ]
   then echo "[N/A]" ; return 1
   fi
   local verLine  verStr="[N/A]"

   verLine="$($EXTERNL_OOKLA_BINARY -V | grep -E '^Speedtest by Ookla [1-9]+[.].*')"
   if [ -n "$verLine" ]
   then verStr="$(echo "$verLine" | awk -F ' ' '{print $4}')"
   fi
   echo "$verStr"
}

##-------------------------------------##
## Added by Martinski W. [2026-Jul-12] ##
##-------------------------------------##
_GetBuiltInSpeedTestBinVersion_()
{
   if [ ! -x "$BUILTIN_OOKLA_BINARY" ]
   then echo "[N/A]" ; return 1
   fi
   local verLine  verStr="[N/A]"

   verLine="$($BUILTIN_OOKLA_BINARY -V | grep -E '^ookla [1-9]+[.].*')"
   if [ -n "$verLine" ]
   then verStr="$(echo "$verLine" | awk -F ' ' '{print $2}')"
   fi
   echo "$verStr"
}

_FWVersionStrToNum_()
{ echo "$1" | awk -F '.' '{ printf ("%d%03d%02d%02d\n", $1,$2,$3,$4); }' ; }

##-------------------------------------##
## Added by Martinski W. [2026-Jul-12] ##
##-------------------------------------##
_GetBuiltInSpeedTestConfigURL_()
{
   local configURL="$BUILTIN_OOKLA_CONFIG1"

   if [ "$fwInstalledBuildShrt" = "3006.102" ] && \
       [ "$(_FWVersionStrToNum_ "$fwInstalledBuildLong")" -ge "$(_FWVersionStrToNum_ "3006.102.8")" ]
   then
       configURL="$BUILTIN_OOKLA_CONFIG2"
   fi
   echo "$configURL"
}

##-------------------------------------##
## Added by Martinski W. [2025-Jun-19] ##
##-------------------------------------##
_EscapeChars_()
{ printf "%s" "$1" | sed 's/[][\/$.*^&-]/\\&/g' ; }

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-11] ##
##----------------------------------------##
Update_File()
{
	if [ "$1" = "$ARCH.tar.gz" ]
	then
		tmpfile="/tmp/$1"
		Download_File "${SCRIPT_REPO}/$1" "$tmpfile"
		tar -xzf "$tmpfile" -C "/tmp"
		rm -f "$tmpfile"
		localmd5="$(md5sum "$EXTERNL_OOKLA_BINARY" | awk '{print $1}')"
		tmpmd5="$(md5sum /tmp/speedtest | awk '{print $1}')"
		if [ "$localmd5" != "$tmpmd5" ]
		then
			rm -f "${OOKLA_DIR}"/*
			Download_File "${SCRIPT_REPO}/$1" "${OOKLA_DIR}/$1"
			tar -xzf "${OOKLA_DIR}/$1" -C "$OOKLA_DIR"
			rm -f "${OOKLA_DIR}/$1"
			chmod 0755 "$EXTERNL_OOKLA_BINARY"
			chown "${theUserName}:root" "${OOKLA_DIR}"/*
			spdTestVer="$(_GetExternalSpeedTestBinVersion_)"
			Print_Output true "Ookla Speedtest CLI $spdTestVer version was downloaded." "$PASS"
		fi
		rm -f /tmp/speedtest*
	elif [ "$1" = "spdstats_www.asp" ]
	then
		tmpfile="/tmp/$1"
		if [ -f "$SCRIPT_DIR/$1" ]
		then
			Download_File "${SCRIPT_REPO}/$1" "$tmpfile"
			if ! diff -q "$tmpfile" "$SCRIPT_DIR/$1" >/dev/null 2>&1
			then
				Get_WebUI_Page "$SCRIPT_DIR/$1"
				sed -i "\\~$MyWebPage~d" "$TEMP_MENU_TREE"
				rm -f "$SCRIPT_WEBPAGE_DIR/$MyWebPage" 2>/dev/null
				Download_File "${SCRIPT_REPO}/$1" "$SCRIPT_DIR/$1"
				Print_Output true "New version of $1 downloaded" "$PASS"
				Mount_WebUI
			fi
			rm -f "$tmpfile"
		else
			Download_File "${SCRIPT_REPO}/$1" "$SCRIPT_DIR/$1"
			Print_Output true "New version of $1 downloaded" "$PASS"
			Mount_WebUI
		fi
	elif [ "$1" = "shared-jy.tar.gz" ]
	then
		if [ ! -f "$SHARED_DIR/${1}.md5" ]
		then
			Download_File "$SHARED_REPO/$1" "$SHARED_DIR/$1"
			Download_File "$SHARED_REPO/${1}.md5" "$SHARED_DIR/${1}.md5"
			tar -xzf "$SHARED_DIR/$1" -C "$SHARED_DIR"
			rm -f "$SHARED_DIR/$1"
			Print_Output true "New version of $1 downloaded" "$PASS"
		else
			localmd5="$(cat "$SHARED_DIR/${1}.md5")"
			remotemd5="$(curl -fsL --retry 4 --retry-delay 5 "$SHARED_REPO/${1}.md5")"
			if [ "$localmd5" != "$remotemd5" ]
			then
				Download_File "$SHARED_REPO/$1" "$SHARED_DIR/$1"
				Download_File "$SHARED_REPO/${1}.md5" "$SHARED_DIR/${1}.md5"
				tar -xzf "$SHARED_DIR/$1" -C "$SHARED_DIR"
				rm -f "$SHARED_DIR/$1"
				Print_Output true "New version of $1 downloaded" "$PASS"
			fi
		fi
	elif [ "$1" = "README.md" ] || [ "$1" = "LICENSE" ]
	then
		tmpfile="/tmp/$1"
		Download_File "$SCRIPT_REPO/$1" "$tmpfile"
		if ! diff -q "$tmpfile" "$SCRIPT_DIR/$1" >/dev/null 2>&1; then
			Download_File "$SCRIPT_REPO/$1" "$SCRIPT_DIR/$1"
		fi
		rm -f "$tmpfile"
	else
		return 1
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Mar-12] ##
##----------------------------------------##
Validate_Bandwidth()
{
	if echo "$1" | grep -oqE "^([0-9]+([.][0-9]*)?|[0-9]*[.][0-9]+)$"
	then return 0
	else return 1
	fi
}

Validate_Number()
{
	if [ "$1" -eq "$1" ] 2>/dev/null
	then return 0
	else return 1
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jan-04] ##
##----------------------------------------##
Create_Dirs()
{
	if [ ! -d "$SCRIPT_DIR" ]; then
		mkdir -p "$SCRIPT_DIR"
	fi
	
	if [ ! -d "$SCRIPT_STORAGE_DIR" ]; then
		mkdir -p "$SCRIPT_STORAGE_DIR"
	fi
	
	if [ ! -d "$CSV_OUTPUT_DIR" ]; then
		mkdir -p "$CSV_OUTPUT_DIR"
	fi
	
	if [ ! -d "$OOKLA_DIR" ]; then
		mkdir -p "$OOKLA_DIR"
	fi
	
	if [ ! -d "$OOKLA_LICENSE_DIR" ]; then
		mkdir -p "$OOKLA_LICENSE_DIR"
	fi
	
	if [ ! -d "$OOKLA_HOME_DIR" ]; then
		mkdir -p "$OOKLA_HOME_DIR"
	fi
	
	if [ ! -d "$SHARED_DIR" ]; then
		mkdir -p "$SHARED_DIR"
	fi
	
	if [ ! -d "$SCRIPT_WEBPAGE_DIR" ]; then
		mkdir -p "$SCRIPT_WEBPAGE_DIR"
	fi
	
	if [ ! -d "$SCRIPT_WEB_DIR" ]; then
		mkdir -p "$SCRIPT_WEB_DIR"
	fi

	if [ ! -d "$SHARE_TEMP_DIR" ]
	then
		mkdir -m 777 -p "$SHARE_TEMP_DIR"
		export SQLITE_TMPDIR TMPDIR
	fi
}

##-------------------------------------##
## Added by Martinski W. [2025-Mar-08] ##
##-------------------------------------##
## For both OpenVPN and WAN interfaces ##
##-------------------------------------##
_CheckNetClientInterfaceUP_()
{
   if [ $# -eq 0 ] || [ -z "$1" ] ; then return 1 ; fi

   local IFACE_NAME="$1"

   if echo "$1" | grep -qE "^[1-5]$"
   then IFACE_NAME="tun1$1" ; fi

   if [ ! -f "/sys/class/net/${IFACE_NAME}/operstate" ] || \
      [ "$(cat "/sys/class/net/${IFACE_NAME}/operstate")" = "down" ]
   then return 1
   else return 0
   fi
}

##############################################################
# Checks if 'wgcX' interface is enabled in NVRAM *AND*
# verifies that it had a handshake within THRESHOLD seconds.
# Returns 0 if "connected" (up), 1 otherwise (down).
#-------------------------------------------------------------
# Modified by Martinski W. [2025-Mar-08]
##############################################################
_Check_WG_ClientInterfaceUP_()
{
	if [ $# -eq 0 ] || [ -z "$1" ] ; then return 1 ; fi
	local IFACE_NAME  threshold  handshakeLine

	if echo "$1" | grep -qE "^wgc[1-5]$"
	then IFACE_NAME="$1"
	else IFACE_NAME="wgc$1"
	fi

	threshold=180  # 180-second cutoff for "connected" #

	# First confirm NVRAM says it is enabled #
	# wgc1_enable = 1 => on, 0 => off #
	if [ "$(nvram get ${IFACE_NAME}_enable)" != "1" ]
	then  # NOT enabled #
	    return 1
	fi

	# Attempt to read the handshake time from 'wg' #
	# If no handshake line, consider it "down" #
	handshakeLine="$(wg show "$IFACE_NAME" latest-handshakes 2>/dev/null | head -n1)"
	[ -z "$handshakeLine" ] && return 1

	# Extract numeric epoch from the second column #
	timestamp="$(echo "$handshakeLine" | awk '{print $2}')"
	# If no timestamp or if it’s explicitly zero, treat as "disconnected" #
	if [ -z "$timestamp" ] || [ "$timestamp" = "0" ]
	then
	    return 1
	fi

	# Compare to current time #
	nowtime="$(date +%s)"
	elapsed="$((nowtime - timestamp))"

	# If handshake was within threshold, call it "up" #
	if [ "$elapsed" -ge 0 ] && [ "$elapsed" -le "$threshold" ]
	then
	    return 0
	fi

  	# Otherwise, treat as "down" #
	return 1
}

##---------------------------------=---##
## Added by Martinski W. [2025-Jun-23] ##
##-------------------------------------##
_Set_All_InterfacesUser_Status_()
{
	local interfaceCount  COUNTER

	interfaceCount="$(wc -l < "$SCRIPT_INTERFACES_USER")"
	COUNTER=1
	until [ "$COUNTER" -gt "$interfaceCount" ]
	do
		Set_InterfacesUser_State "$COUNTER"
		COUNTER="$((COUNTER + 1))"
	done
}

##----------------------------------------##
## Modified by Martinski W. [2025-Sep-06] ##
##----------------------------------------##
_Check_All_Interface_States_()
{
	[ -f "$SCRIPT_INTERFACES" ] && \
	cp -a "$SCRIPT_INTERFACES" "$SCRIPT_INTERFACES_BAK"

	printf "WAN\n" > "$SCRIPT_INTERFACES"

	local ifaceTagStr
	local excludedButUPstr=" #excluded#"
	local excludedNotUPstr=" #excluded - interface not up#"

	for index in 1 2 3 4 5
	do
		ifaceTagStr="$excludedNotUPstr"
		if _CheckNetClientInterfaceUP_ "$index"
		then
			ifaceTagStr="$excludedButUPstr"
		fi
		printf "VPNC%s%s\n" "$index" "$ifaceTagStr" >> "$SCRIPT_INTERFACES"
	done

	for index in 1 2 3 4 5
	do
		ifaceTagStr="$excludedNotUPstr"
		if _Check_WG_ClientInterfaceUP_ "$index"
		then
			ifaceTagStr="$excludedButUPstr"
		fi
		printf "WGVPN%s%s\n" "$index" "$ifaceTagStr" >> "$SCRIPT_INTERFACES"
	done
}

##---------------------------------=---##
## Added by Martinski W. [2025-Oct-12] ##
##-------------------------------------##
_CheckFor_Duplicate_Interfaces_()
{
    if [ $# -eq 0 ] || [ -z "$1" ] || [ ! -s "$1" ]
    then return 0
    fi
    local dupTempFile="${1}.DUPTMP.TXT"

    setIFaceUserStatus=false
    cat "$1" | sort -u > "$dupTempFile"
    grep -E -m1 '^WAN.*' "$dupTempFile" > "$1"

    for ifaceID in VPNC WGVPN
    do
        for ifaceNum in 1 2 3 4 5
        do
            grep -E -m1 "^${ifaceID}${ifaceNum}.*" "$dupTempFile" >> "$1"
        done
    done

    if ! diff -q "$1" "$dupTempFile" >/dev/null 2>&1
    then
        setIFaceUserStatus=true
    fi
    rm -f "$dupTempFile"
}

##---------------------------------=---##
## Added by Martinski W. [2025-Jun-23] ##
##-------------------------------------##
_Startup_All_Interface_States_()
{
	local theIFaceID  ifaceCount
	_Check_All_Interface_States_
	_CheckFor_Duplicate_Interfaces_ "$SCRIPT_INTERFACES_USER"

	while IFS='' read -r theLine || [ -n "$theLine" ]
	do
		theIFaceID="$(echo "$theLine" | cut -d'#' -f1 | sed 's/ *$//')"
		ifaceCount="$(grep -wc "^$theIFaceID" "$SCRIPT_INTERFACES_USER")"
		if [ "$ifaceCount" -eq 0 ]
		then
			printf "%s\n" "$theLine" >> "$SCRIPT_INTERFACES_USER"
		fi
	done < "$SCRIPT_INTERFACES"

	_Set_All_InterfacesUser_Status_
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-30] ##
##----------------------------------------##
Create_Symlinks()
{
	local sleepDelaySecs

	if [ $# -gt 0 ] && [ "$1" = "force" ]
	then rm -f "$SCRIPT_INTERFACES_USER"
	fi

	if [ ! -f "$SCRIPT_INTERFACES_USER" ]
	then touch "$SCRIPT_INTERFACES_USER"
	fi

	if [ $# -gt 1 ] && [ "$1" = "startup" ] && [ "$2" != "force" ]
	then
		if grep -q '/jffs/scripts/vpnmon-r3.sh' /jffs/scripts/post-mount
		then sleepDelaySecs=150  ##Extra delay for VPNMON##
		else sleepDelaySecs=60
		fi
		Print_Output true "Waiting for interfaces to be initialized for ${SCRIPT_NAME}..." "$PASS"
		{
		    sleep "$sleepDelaySecs" ; _Startup_All_Interface_States_
		    Print_Output true "Interfaces have been set for ${SCRIPT_NAME}." "$PASS"
		} &
	else
		_Startup_All_Interface_States_
	fi

	rm -rf "${SCRIPT_WEB_DIR:?}/"* 2>/dev/null

	ln -s /tmp/spd-stats.txt "$SCRIPT_WEB_DIR/spd-stats.htm" 2>/dev/null
	ln -s /tmp/spd-result.txt "$SCRIPT_WEB_DIR/spd-result.htm" 2>/dev/null
	ln -s /tmp/detect_spdtest.js "$SCRIPT_WEB_DIR/detect_spdtest.js" 2>/dev/null
	ln -s /tmp/spdmerlin-binary "$SCRIPT_WEB_DIR/spd-binary.htm" 2>/dev/null
	ln -s "$SCRIPT_STORAGE_DIR/.autobwoutfile" "$SCRIPT_WEB_DIR/autobwoutfile.htm" 2>/dev/null

	ln -s "$SCRIPT_CONF" "$SCRIPT_WEB_DIR/config.htm" 2>/dev/null
	ln -s "$SCRIPT_INTERFACES_USER"  "$SCRIPT_WEB_DIR/interfaces_user.htm" 2>/dev/null
	ln -s "$SCRIPT_STORAGE_DIR/spdtitletext.js" "$SCRIPT_WEB_DIR/spdtitletext.js" 2>/dev/null

	for IFACE_NAME in $FULL_IFACELIST
	do
		ln -s "$SCRIPT_STORAGE_DIR/lastx_${IFACE_NAME}.csv" "$SCRIPT_WEB_DIR/lastx_${IFACE_NAME}.htm"
	done

	ln -s "$CSV_OUTPUT_DIR" "$SCRIPT_WEB_DIR/csv" 2>/dev/null

	if [ ! -d "$SHARED_WEB_DIR" ]; then
		ln -s "$SHARED_DIR" "$SHARED_WEB_DIR" 2>/dev/null
	fi
}

##-------------------------------------##
## Added by Martinski W. [2025-Sep-06] ##
##-------------------------------------##
Save_InterfacesUser_SAVEDBAK()
{
    local doCheck=false

    if [ $# -gt 0 ] && [ "$1" = "check" ]
    then doCheck=true
    fi
    [ ! -s "$SCRIPT_INTERFACES_USER" ] && return 1

    if ! "$doCheck" || [ ! -s "$SCRIPT_INTERFACES_USER_SAVBAK" ]
    then
        cp -a "$SCRIPT_INTERFACES_USER" "$SCRIPT_INTERFACES_USER_SAVBAK"
    fi
}

Delete_InterfacesUser_SAVEDBAK()
{ rm -f "$SCRIPT_INTERFACES_USER_SAVBAK" ;}

##----------------------------------------##
## Modified by Martinski W. [2025-Nov-15] ##
##----------------------------------------##
Conf_FromSettings()
{
	SETTINGSFILE="/jffs/addons/custom_settings.txt"
	TMPFILE="/tmp/spdmerlin_settings.txt"

	if [ -f "$SETTINGSFILE" ]
	then
		if [ "$(grep "^spdmerlin_" $SETTINGSFILE | grep -v "version" -c)" -gt 0 ]
		then
			Print_Output true "Updated settings from WebUI found, merging into $SCRIPT_CONF" "$PASS"
			cp -a "$SCRIPT_CONF" "${SCRIPT_CONF}.bak"
			grep "^spdmerlin_" "$SETTINGSFILE" | grep -v "version" > "$TMPFILE"
			sed -i "s/^spdmerlin_//g;s/ /=/g" "$TMPFILE"

			while IFS='' read -r line || [ -n "$line" ]
			do
				SETTINGNAME="$(echo "$line" | cut -d'=' -f1 | awk '{print toupper($1)}')"
				SETTINGVALUE="$(echo "$line" | cut -d'=' -f2- | sed "s/=/ /g")"
				if [ "$SETTINGNAME" = "SPEEDTESTBINARY" ]
				then
					SpeedtestBinary "$SETTINGVALUE"
					continue
				fi
				if echo "$SETTINGNAME" | grep -Eq "^PREFERREDSERVER_.+"
				then
					PreferredServer setserver "$SETTINGNAME" "$SETTINGVALUE"
					continue
				fi
				sed -i "s~^${SETTINGNAME}=.*~${SETTINGNAME}=${SETTINGVALUE}~" "$SCRIPT_CONF"
			done < "$TMPFILE"

			grep '^spdmerlin_version' "$SETTINGSFILE" > "$TMPFILE"
			sed -i "\\~spdmerlin_~d" "$SETTINGSFILE"
			mv -f "$SETTINGSFILE" "${SETTINGSFILE}.bak"
			cat "${SETTINGSFILE}.bak" "$TMPFILE" > "$SETTINGSFILE"
			rm -f "$TMPFILE"
			rm -f "${SETTINGSFILE}.bak"

			if diff -U0 "$SCRIPT_CONF" "${SCRIPT_CONF}.bak" | grep -qE "[-+]STORAGELOCATION="
			then
				STORAGEtype="$(ScriptStorageLocation check)"
				if [ "$STORAGEtype" = "jffs" ]
				then
				    ## Check if enough free space is available in JFFS ##
				    if _Check_JFFS_SpaceAvailable_ "$SCRIPT_STORAGE_DIR"
				    then ScriptStorageLocation jffs
				    else ScriptStorageLocation usb
				    fi
				elif [ "$STORAGEtype" = "usb" ]
				then
				    ScriptStorageLocation usb
				fi
				Create_Dirs
				Conf_Exists
				Create_Symlinks
			fi
			if diff -U0 "$SCRIPT_CONF" "${SCRIPT_CONF}.bak" | grep -qE "(SCHDAYS|SCHHOUR|SCHMINS|AUTOMATICMODE=)"
			then
				Auto_Cron delete 2>/dev/null
				AutomaticMode check && Auto_Cron create 2>/dev/null
			fi
			if [ "$(AutoBWEnable check)" = "true" ]
			then
				if [ "$(ExcludeFromQoS check)" = "false" ]
				then
					Print_Output true "Enabling \"Exclude from QoS\" since it's required to enable AutoBW." "$WARN"
					ExcludeFromQoS enable
				fi
			fi
			if diff -U0 "$SCRIPT_CONF" "${SCRIPT_CONF}.bak" | grep -qE "(STORERESULTURL=|OUTPUTTIMEMODE=|DAYSTOKEEP=|LASTXRESULTS=)"
			then
				Generate_CSVs
			fi
			Print_Output true "Merge of updated settings from WebUI completed successfully" "$PASS"
		else
			Print_Output true "No updated settings from WebUI found, no merge into $SCRIPT_CONF necessary" "$PASS"
		fi
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Sep-06] ##
##----------------------------------------##
Interfaces_FromSettings()
{
	SETTINGSFILE="/jffs/addons/custom_settings.txt"

	local ifaceTagStr  interface_UP  ifaceLineIndx  interfaceLine
	local excludedButUPstr=" #excluded#"
	local excludedNotUPstr=" #excluded - interface not up#"

	if [ -f "$SETTINGSFILE" ]
	then
		if grep -q "spdmerlin_ifaces_enabled" "$SETTINGSFILE"
		then
			Print_Output true "Updated interfaces from WebUI found, merging into $SCRIPT_INTERFACES_USER" "$PASS"
			cp -a "$SCRIPT_INTERFACES" "$SCRIPT_INTERFACES_BAK"
			cp -a "$SCRIPT_INTERFACES_USER" "$SCRIPT_INTERFACES_USER_BAK"
			SETTINGVALUE="$(grep "spdmerlin_ifaces_enabled" "$SETTINGSFILE" | cut -f2 -d' ')"
			sed -i "\\~spdmerlin_ifaces_enabled~d" "$SETTINGSFILE"

			printf "WAN #excluded#\n" > "$SCRIPT_INTERFACES"

			for index in 1 2 3 4 5
			do
				ifaceTagStr="$excludedNotUPstr"
				if _CheckNetClientInterfaceUP_ "$index"
				then
				    ifaceTagStr="$excludedButUPstr"
				fi
				printf "VPNC%s%s\n" "$index" "$ifaceTagStr" >> "$SCRIPT_INTERFACES"
			done

			for index in 1 2 3 4 5
			do
				ifaceTagStr="$excludedNotUPstr"
				if _Check_WG_ClientInterfaceUP_ "$index"
				then
				    ifaceTagStr="$excludedButUPstr"
				fi
				printf "WGVPN%s%s\n" "$index" "$ifaceTagStr" >> "$SCRIPT_INTERFACES"
			done

			printf '' > "$SCRIPT_INTERFACES_USER"
			while IFS='' read -r line || [ -n "$line" ]
			do
				if [ "$(grep -c "$(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')" "$SCRIPT_INTERFACES_USER")" -eq 0 ]
				then  # Add new interface #
					printf "%s\n" "$line" >> "$SCRIPT_INTERFACES_USER"
				fi
			done < "$SCRIPT_INTERFACES"

			# Apply WebUI selections without restoring the previous selections.

			for IFACEname in $(echo "$SETTINGVALUE" | sed "s/,/ /g")
			do
				ifaceLineIndx="$(grep -n "$IFACEname" "$SCRIPT_INTERFACES_USER" | cut -f1 -d':')"
				interfaceLine="$(sed "${ifaceLineIndx}!d" "$SCRIPT_INTERFACES_USER" | awk '{$1=$1};1')"
				IFACE_NAME="$(echo "$interfaceLine" | cut -f1 -d"#" | sed 's/ *$//')"
				IFACE_LOWER="$(Get_Interface_From_Name "$IFACE_NAME" | tr 'A-Z' 'a-z')"

				interface_UP=false
				if echo "$IFACE_NAME" | grep -q "^WGVPN"
				then
				    if _Check_WG_ClientInterfaceUP_ "$IFACE_LOWER"
				    then interface_UP=true ; fi
				else
				    if _CheckNetClientInterfaceUP_ "$IFACE_LOWER"
				    then interface_UP=true ; fi
				fi

				if echo "$interfaceLine" | grep -q "#excluded"
				then
					if "$interface_UP"
					then
						sed -i "${ifaceLineIndx}s/ #excluded - interface not up#//" "$SCRIPT_INTERFACES_USER"
						sed -i "${ifaceLineIndx}s/ #excluded#//" "$SCRIPT_INTERFACES_USER"
					else
						sed -i "${ifaceLineIndx}s/ #excluded#/ #excluded - interface not up#/" "$SCRIPT_INTERFACES_USER"
					fi
				else
					if ! "$interface_UP"
					then
						sed -i "${ifaceLineIndx}s/$/ #excluded - interface not up#/" "$SCRIPT_INTERFACES_USER"
					fi
				fi
			done

			awk 'NF' "$SCRIPT_INTERFACES_USER" > /tmp/spd-interfaces
			mv -f /tmp/spd-interfaces "$SCRIPT_INTERFACES_USER"
			# Preserve saved inclusion for VPN interfaces that are currently down.
			if [ -s "$SCRIPT_INTERFACES_USER_SAVBAK" ]
			then
				awk 'NR==FNR {if (NF == 1) included[$1]=1; next}
				     /#excluded - interface not up#/ && ($1 in included) {print $1; next}
				     {print}' "$SCRIPT_INTERFACES_USER_SAVBAK" "$SCRIPT_INTERFACES_USER" > /tmp/spd-interfaces &&
					mv -f /tmp/spd-interfaces "$SCRIPT_INTERFACES_USER_SAVBAK"
			else
				Save_InterfacesUser_SAVEDBAK
			fi

			Print_Output true "Merge of updated interfaces from WebUI completed successfully" "$PASS"
		else
			Print_Output true "No updated interfaces from WebUI found, no merge into $SCRIPT_INTERFACES_USER necessary" "$PASS"
		fi
	fi
}

##-------------------------------------##
## Added by Martinski W. [2024-Nov-15] ##
##-------------------------------------##
_GetDefaultSpeedTestBinary_()
{
   if [ -x "$BUILTIN_OOKLA_BINARY" ]
   then echo "builtin"
   else echo "external"
   fi
}

##-------------------------------------##
## Added by Martinski W. [2025-Jun-06] ##
##-------------------------------------##
_GetConfigParam_()
{
   if [ $# -eq 0 ] || [ -z "$1" ]
   then echo '' ; return 1 ; fi

   local keyValue  checkFile
   local defValue="$([ $# -eq 2 ] && echo "$2" || echo '')"

   if [ ! -s "$SCRIPT_CONF" ]
   then echo "$defValue" ; return 0 ; fi

   if [ "$(grep -c "^${1}=" "$SCRIPT_CONF")" -gt 1 ]
   then  ## Remove duplicates. Keep ONLY the 1st key ##
       checkFile="${SCRIPT_CONF}.DUPKEY.txt"
       awk "!(/^${1}=/ && dup[/^${1}=/]++)" "$SCRIPT_CONF" > "$checkFile"
       if diff -q "$checkFile" "$SCRIPT_CONF" >/dev/null 2>&1
       then rm -f "$checkFile"
       else mv -f "$checkFile" "$SCRIPT_CONF"
       fi
   fi

   keyValue="$(grep "^${1}=" "$SCRIPT_CONF" | cut -d'=' -f2-)"
   echo "${keyValue:=$defValue}"
   return 0
}

##----------------------------------------##
## Modified by Martinski W. [2025-Dec-27] ##
##----------------------------------------##
Conf_Exists()
{
	local AUTOMATEDopt  delCRON=false

	if [ -s "$SCRIPT_CONF" ]
	then
		dos2unix "$SCRIPT_CONF"
		chmod 0644 "$SCRIPT_CONF"
		sed -i -e 's/"//g' "$SCRIPT_CONF"
		if grep -q "^AUTOMATED=.*" "$SCRIPT_CONF"
		then
			AUTOMATEDopt="$(grep "^AUTOMATED=" "$SCRIPT_CONF" | cut -f2 -d'=')"
			sed -i 's/^AUTOMATED=.*$/AUTOMATICMODE='"$AUTOMATEDopt"'/' "$SCRIPT_CONF"
		fi
		if ! grep -q "^AUTOMATICMODE=" "$SCRIPT_CONF"; then
			echo "AUTOMATICMODE=true" >> "$SCRIPT_CONF"
		fi
		if grep -q "SCHEDULESTART" "$SCRIPT_CONF"
		then
			{
			   echo "SCHDAYS=*";
			   echo "SCHHOURS=*";
			   echo "SCHMINS=12,42";
			} >> "$SCRIPT_CONF"
			sed -i '/SCHEDULESTART/d;/SCHEDULEEND/d;/MINUTE/d;/TESTFREQUENCY/d' "$SCRIPT_CONF"
			delCRON=true
		fi
		if ! grep -q "^SCHDAYS=" "$SCRIPT_CONF"; then
			echo "SCHDAYS=*" >> "$SCRIPT_CONF"
			delCRON=true
		fi
		if ! grep -q "^SCHHOURS=" "$SCRIPT_CONF"; then
			echo "SCHHOURS=*" >> "$SCRIPT_CONF"
			delCRON=true
		fi
		if ! grep -q "^SCHMINS=" "$SCRIPT_CONF"; then
			echo "SCHMINS=12,42" >> "$SCRIPT_CONF"
			delCRON=true
		fi
		if "$delCRON"
		then Auto_Cron delete 2>/dev/null
		fi
		if grep -q "OUTPUTDATAMODE" "$SCRIPT_CONF"; then
			sed -i '/OUTPUTDATAMODE/d;' "$SCRIPT_CONF"
		fi
		if ! grep -q "^OUTPUTTIMEMODE=" "$SCRIPT_CONF"; then
			echo "OUTPUTTIMEMODE=unix" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^DAYSTOKEEP=" "$SCRIPT_CONF"; then
			echo "DAYSTOKEEP=30" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^LASTXRESULTS=" "$SCRIPT_CONF"; then
			echo "LASTXRESULTS=10" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^STORAGELOCATION=" "$SCRIPT_CONF"; then
			echo "STORAGELOCATION=jffs" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^JFFS_MSGLOGTIME=" "$SCRIPT_CONF"; then
			echo "JFFS_MSGLOGTIME=0" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^VERBOSE_TEST=" "$SCRIPT_CONF"; then
			echo "VERBOSE_TEST=0" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^EXCLUDEFROMQOS=" "$SCRIPT_CONF"; then
			echo "EXCLUDEFROMQOS=true" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^STORERESULTURL=" "$SCRIPT_CONF"; then
			echo "STORERESULTURL=true" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^SPEEDTESTBINARY=" "$SCRIPT_CONF"
		then
			echo "SPEEDTESTBINARY=$(_GetDefaultSpeedTestBinary_)" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^USEPREFERRED_WAN=" "$SCRIPT_CONF"; then
			echo "USEPREFERRED_WAN=false" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^PREFERREDSERVER_WAN=" "$SCRIPT_CONF"; then
			echo "PREFERREDSERVER_WAN=0|None configured" >> "$SCRIPT_CONF"
		fi
		if ! grep -Eq "^USEPREFERRED_VPNC[1-5]=" "$SCRIPT_CONF" || \
		   ! grep -Eq "^PREFERREDSERVER_VPNC[1-5]=" "$SCRIPT_CONF"
		then
			for index in 1 2 3 4 5
			do
			   {
			      echo "USEPREFERRED_VPNC${index}=false"
			      echo "PREFERREDSERVER_VPNC${index}=0|None configured"
			   } >> "$SCRIPT_CONF"
			done
		fi
		if ! grep -Eq "^USEPREFERRED_WGVPN[1-5]=" "$SCRIPT_CONF" || \
		   ! grep -Eq "^PREFERREDSERVER_WGVPN[1-5]=" "$SCRIPT_CONF"
		then
			for index in 1 2 3 4 5
			do
			   {
			      echo "USEPREFERRED_WGVPN${index}=false";
			      echo "PREFERREDSERVER_WGVPN${index}=0|None configured"
			   } >> "$SCRIPT_CONF"
			done
		fi
		if ! grep -q "^AUTOBW_ENABLED=" "$SCRIPT_CONF"; then
			echo "AUTOBW_ENABLED=false" >> "$SCRIPT_CONF"
		fi
		if ! grep -q "^AUTOBW_SF_UP=" "$SCRIPT_CONF" || \
		   ! grep -q "^AUTOBW_SF_DOWN=" "$SCRIPT_CONF"
		then
			{
			   echo "AUTOBW_SF_UP=95"
			   echo "AUTOBW_SF_DOWN=95"
			} >> "$SCRIPT_CONF" 
		fi
		if ! grep -q "^AUTOBW_ULIMIT_UP=" "$SCRIPT_CONF" || \
		   ! grep -q "^AUTOBW_ULIMIT_DOWN=" "$SCRIPT_CONF"
		then
			{
			   echo "AUTOBW_ULIMIT_UP=0"
			   echo "AUTOBW_ULIMIT_DOWN=0"
			} >> "$SCRIPT_CONF" 
		fi
		if ! grep -q "^AUTOBW_LLIMIT_UP=" "$SCRIPT_CONF" || \
		   ! grep -q "^AUTOBW_LLIMIT_DOWN=" "$SCRIPT_CONF"
		then
			{
			   echo "AUTOBW_LLIMIT_UP=0"
			   echo "AUTOBW_LLIMIT_DOWN=0"
			} >> "$SCRIPT_CONF" 
		fi
		if ! grep -q "^AUTOBW_THRESHOLD_UP=" "$SCRIPT_CONF" || \
		   ! grep -q "^AUTOBW_THRESHOLD_DOWN=" "$SCRIPT_CONF"
		then
			{
			   echo "AUTOBW_THRESHOLD_UP=10"
			   echo "AUTOBW_THRESHOLD_DOWN=10"
			} >> "$SCRIPT_CONF" 
		fi
		if ! grep -q "^AUTOBW_AVERAGE_CALC=" "$SCRIPT_CONF"; then
			echo "AUTOBW_AVERAGE_CALC=10" >> "$SCRIPT_CONF"
		fi
		return 0
	else
		{
		   echo "AUTOMATICMODE=true"
		   echo "OUTPUTTIMEMODE=unix"
		   echo "STORAGELOCATION=jffs"
		   echo "SCHDAYS=*" ; echo "SCHHOURS=*" ; echo "SCHMINS=12,42"
		   echo "DAYSTOKEEP=30"
		   echo "LASTXRESULTS=10"
		   echo "EXCLUDEFROMQOS=true"
		   echo "STORERESULTURL=true"
		   echo "JFFS_MSGLOGTIME=0"
		   echo "VERBOSE_TEST=0"
		   echo "USEPREFERRED_WAN=false"
		   echo "PREFERREDSERVER_WAN=0|None configured"
		} > "$SCRIPT_CONF"
		for index in 1 2 3 4 5
		do
			{
			   echo "USEPREFERRED_VPNC${index}=false"
			   echo "PREFERREDSERVER_VPNC${index}=0|None configured"
			} >> "$SCRIPT_CONF"
		done
		for index in 1 2 3 4 5
		do
			{
			   echo "USEPREFERRED_WGVPN${index}=false"
			   echo "PREFERREDSERVER_WGVPN${index}=0|None configured"
			} >> "$SCRIPT_CONF"
		done
		{
		   echo "AUTOBW_ENABLED=false"
		   echo "AUTOBW_SF_UP=95"
		   echo "AUTOBW_SF_DOWN=95"
		   echo "AUTOBW_ULIMIT_UP=0"
		   echo "AUTOBW_LLIMIT_UP=0"
		   echo "AUTOBW_ULIMIT_DOWN=0"
		   echo "AUTOBW_LLIMIT_DOWN=0"
		   echo "AUTOBW_THRESHOLD_UP=10"
		   echo "AUTOBW_THRESHOLD_DOWN=10"
		   echo "AUTOBW_AVERAGE_CALC=10"
		} >> "$SCRIPT_CONF"
		echo "SPEEDTESTBINARY=$(_GetDefaultSpeedTestBinary_)" >> "$SCRIPT_CONF"
		return 1
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Oct-28] ##
##----------------------------------------##
Auto_ServiceEvent()
{
	local theScriptFilePath="/jffs/scripts/$SCRIPT_NAME_LOWER"
	case $1 in
		create)
			if [ -s /jffs/scripts/service-event ]
			then
				STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" /jffs/scripts/service-event)"
				STARTUPLINECOUNTEX="$(grep -cx 'if echo "$2" | /bin/grep -qE "('"$SCRIPT_NAME_LOWER"'|vpnclient)" ; then { '"$theScriptFilePath"' service_event "$@" & }; fi # '"$SCRIPT_NAME" /jffs/scripts/service-event)"

				if [ "$STARTUPLINECOUNT" -gt 1 ] || { [ "$STARTUPLINECOUNTEX" -eq 0 ] && [ "$STARTUPLINECOUNT" -gt 0 ] ; }
				then
					sed -i -e '/# '"$SCRIPT_NAME"'/d' /jffs/scripts/service-event
				fi
				if [ "$STARTUPLINECOUNTEX" -eq 0 ]
				then
					{
					  echo 'if echo "$2" | /bin/grep -qE "('"$SCRIPT_NAME_LOWER"'|vpnclient)" ; then { '"$theScriptFilePath"' service_event "$@" & }; fi # '"$SCRIPT_NAME"
					} >> /jffs/scripts/service-event
				fi
			else
				{
				  echo "#!/bin/sh" ; echo
				  echo 'if echo "$2" | /bin/grep -qE "('"$SCRIPT_NAME_LOWER"'|vpnclient)" ; then { '"$theScriptFilePath"' service_event "$@" & }; fi # '"$SCRIPT_NAME"
				  echo
				} > /jffs/scripts/service-event
			fi
			chmod 0755 /jffs/scripts/service-event
		;;
		delete)
			if [ -s /jffs/scripts/service-event ]
			then
				STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" /jffs/scripts/service-event)"
				if [ "$STARTUPLINECOUNT" -gt 0 ]
				then
					sed -i -e '/# '"$SCRIPT_NAME"'/d' /jffs/scripts/service-event
				fi
			fi
		;;
	esac
}

##-------------------------------------##
## Added by Martinski W. [2025-Jul-13] ##
##-------------------------------------##
_CheckForOpenVPN_ClientsAvailable_()
{
   local retCode=1
   local nvramTempFile="/tmp/${SCRIPT_NAME}_nvramShow_$$.txt"

   nvram show 2>/dev/null | grep -E "^vpn_client[1-5]_.+" > "$nvramTempFile"
   if [ ! -s "$nvramTempFile" ]
   then
       rm -f "$nvramTempFile"
       return 1  #OpenVPN Clients NOT found#
   fi

   if grep -qE "^vpn_client[1-5]_state=[1-3]$" "$nvramTempFile" || \
      grep -qE "^vpn_client[1-5]_(username|password)=.+$" "$nvramTempFile" || \
      grep -qE "^vpn_client[1-5]_addr=([0-9]{1,3}\.){3}[0-9]{1,3}$" "$nvramTempFile"
   then retCode=0
   fi

   rm -f "$nvramTempFile"
   return "$retCode"
}

##-------------------------------------##
## Added by Martinski W. [2025-Jul-11] ##
##-------------------------------------##
Auto_OpenVPN_Event()
{
	local theScriptFilePath="/jffs/scripts/$SCRIPT_NAME_LOWER"
	case $1 in
		create)
			# Check if any OpenVPN Client is set up/available in NVRAM #
			if ! _CheckForOpenVPN_ClientsAvailable_
			then return 1
			fi

			if [ -s /jffs/scripts/openvpn-event ]
			then
				STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" /jffs/scripts/openvpn-event)"
                STARTUPLINECOUNTEX="$(grep -cx '\[ -x '"$theScriptFilePath"' \] && '"$theScriptFilePath"' openvpn_event "$1" "$script_type" & # '"$SCRIPT_NAME" /jffs/scripts/openvpn-event)"

				if [ "$STARTUPLINECOUNT" -gt 1 ] || { [ "$STARTUPLINECOUNTEX" -eq 0 ] && [ "$STARTUPLINECOUNT" -gt 0 ]; }
				then
					sed -i -e '/# '"$SCRIPT_NAME"'/d' /jffs/scripts/openvpn-event
				fi
				if [ "$STARTUPLINECOUNTEX" -eq 0 ]
				then
					{
					  echo '[ -x '"$theScriptFilePath"' ] && '"$theScriptFilePath"' openvpn_event "$1" "$script_type" & # '"$SCRIPT_NAME"
					} >> /jffs/scripts/openvpn-event
				fi
			else
				{
				  echo "#!/bin/sh" ; echo
				  echo '[ -x '"$theScriptFilePath"' ] && '"$theScriptFilePath"' openvpn_event "$1" "$script_type" & # '"$SCRIPT_NAME"
                  echo
				} > /jffs/scripts/openvpn-event
			fi
			chmod 0755 /jffs/scripts/openvpn-event
		;;
		delete)
			if [ -s /jffs/scripts/openvpn-event ]
			then
				STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" /jffs/scripts/openvpn-event)"
				if [ "$STARTUPLINECOUNT" -gt 0 ]
				then
					sed -i -e '/# '"$SCRIPT_NAME"'/d' /jffs/scripts/openvpn-event
				fi
			fi
		;;
	esac
}

##-------------------------------------##
## Added by Martinski W. [2025-Jul-13] ##
##-------------------------------------##
_CheckForWireGuard_ClientsAvailable_()
{
   local retCode=1
   local nvramTempFile="/tmp/${SCRIPT_NAME}_nvramShow_$$.txt"

   if ! nvram get "rc_support" | grep -qwo "wireguard"
   then return 1  #WireGuard NOT supported#
   fi

   nvram show 2>/dev/null | grep -E "^wgc[1-5]_.+" > "$nvramTempFile"
   if [ ! -s "$nvramTempFile" ]
   then
       rm -f "$nvramTempFile"
       return 1  #WireGuard Clients NOT found#
   fi

   if grep -qE "^wgc[1-5]_enable=[1-2]$" "$nvramTempFile"  || \
      grep -qE "^wgc[1-5]_(ppub|priv)=.+$" "$nvramTempFile" || \
      grep -qE "^wgc[1-5]_addr=([0-9]{1,3}\.){3}[0-9]{1,3}" "$nvramTempFile"
   then retCode=0
   fi

   rm -f "$nvramTempFile"
   return "$retCode"
}

##-------------------------------------##
## Added by Martinski W. [2025-Jul-13] ##
##-------------------------------------##
Auto_WG_ClientEvent()
{
	local wgClientFilePath
	local theScriptFilePath="/jffs/scripts/$SCRIPT_NAME_LOWER"

	case $1 in
		create)
			# Check if any WireGuard Client is set up/available in NVRAM #
			if ! _CheckForWireGuard_ClientsAvailable_
			then return 1
			fi

            for wgClientEvent in stop start
            do
				wgClientFilePath="/jffs/scripts/wgclient-$wgClientEvent"
				if [ -s "$wgClientFilePath" ]
				then
					STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" "$wgClientFilePath")"
                	STARTUPLINECOUNTEX="$(grep -cx '\[ -x '"$theScriptFilePath"' \] && '"$theScriptFilePath"' wgclient_event '"$wgClientEvent"' "$@" & # '"$SCRIPT_NAME" "$wgClientFilePath")"

					if [ "$STARTUPLINECOUNT" -gt 1 ] || { [ "$STARTUPLINECOUNTEX" -eq 0 ] && [ "$STARTUPLINECOUNT" -gt 0 ]; }
					then
						sed -i -e '/# '"$SCRIPT_NAME"'/d' "$wgClientFilePath"
					fi
					if [ "$STARTUPLINECOUNTEX" -eq 0 ]
					then
						{
						  echo '[ -x '"$theScriptFilePath"' ] && '"$theScriptFilePath"' wgclient_event '"$wgClientEvent"' "$@" & # '"$SCRIPT_NAME"
						} >> "$wgClientFilePath"
					fi
				else
					{
					  echo "#!/bin/sh" ; echo
					  echo '[ -x '"$theScriptFilePath"' ] && '"$theScriptFilePath"' wgclient_event '"$wgClientEvent"' "$@" & # '"$SCRIPT_NAME"
                	  echo
					} > "$wgClientFilePath"
				fi
				chmod 0755 "$wgClientFilePath"
			done
		;;
		delete)
			for wgClientEvent in stop start
			do
				wgClientFilePath="/jffs/scripts/wgclient-$wgClientEvent"
				if [ -s "$wgClientFilePath" ]
				then
					STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" "$wgClientFilePath")"
					if [ "$STARTUPLINECOUNT" -gt 0 ]
					then
						sed -i -e '/# '"$SCRIPT_NAME"'/d' "$wgClientFilePath"
					fi
				fi
			done
		;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jan-19] ##
##----------------------------------------##
Auto_Startup()
{
	local theScriptFilePath="/jffs/scripts/$SCRIPT_NAME_LOWER"
	case $1 in
		create)
			if [ -s /jffs/scripts/services-start ]
			then
				STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" /jffs/scripts/services-start)"
				if [ "$STARTUPLINECOUNT" -gt 0 ]
				then
					sed -i -e '/# '"$SCRIPT_NAME"'/d' /jffs/scripts/services-start
				fi
			fi
			if [ -s /jffs/scripts/post-mount ]
			then
				STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" /jffs/scripts/post-mount)"
				STARTUPLINECOUNTEX="$(grep -cx '\[ -x "${1}/entware/bin/opkg" \] && \[ -x '"$theScriptFilePath"' \] && '"$theScriptFilePath"' startup "$@" & # '"$SCRIPT_NAME" /jffs/scripts/post-mount)"

				if [ "$STARTUPLINECOUNT" -gt 1 ] || { [ "$STARTUPLINECOUNTEX" -eq 0 ] && [ "$STARTUPLINECOUNT" -gt 0 ] ; }
				then
					sed -i -e '/# '"$SCRIPT_NAME"'/d' /jffs/scripts/post-mount
					STARTUPLINECOUNT=0
				fi
				if [ "$STARTUPLINECOUNTEX" -eq 0 ]
				then
					{
					  echo '[ -x "${1}/entware/bin/opkg" ] && [ -x '"$theScriptFilePath"' ] && '"$theScriptFilePath"' startup "$@" & # '"$SCRIPT_NAME"
					} >> /jffs/scripts/post-mount
				fi
			else
				{
				  echo "#!/bin/sh" ; echo
				  echo '[ -x "${1}/entware/bin/opkg" ] && [ -x '"$theScriptFilePath"' ] && '"$theScriptFilePath"' startup "$@" & # '"$SCRIPT_NAME"
				  echo
				} > /jffs/scripts/post-mount
			fi
			chmod 0755 /jffs/scripts/post-mount
		;;
		delete)
			if [ -s /jffs/scripts/services-start ]
			then
				STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" /jffs/scripts/services-start)"
				if [ "$STARTUPLINECOUNT" -gt 0 ]
				then
					sed -i -e '/# '"$SCRIPT_NAME"'/d' /jffs/scripts/services-start
				fi
			fi
			if [ -s /jffs/scripts/post-mount ]
			then
				STARTUPLINECOUNT="$(grep -c '# '"$SCRIPT_NAME" /jffs/scripts/post-mount)"
				if [ "$STARTUPLINECOUNT" -gt 0 ]
				then
					sed -i -e '/# '"$SCRIPT_NAME"'/d' /jffs/scripts/post-mount
				fi
			fi
		;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
Auto_Cron()
{
	local theScriptFilePath="/jffs/scripts/$SCRIPT_NAME_LOWER"
	case $1 in
		create)
			STARTUPLINECOUNT="$(cru l | grep -c "#${SCRIPT_NAME}#")"
			if [ "$STARTUPLINECOUNT" -gt 0 ]
			then
				cru d "${SCRIPT_NAME}"
			fi

			STARTUPLINECOUNTGEN="$(cru l | grep -c "${SCRIPT_NAME}_generate")"
			CRU_SCHHOUR="$(_GetConfigParam_ SCHHOURS '*')"
			CRU_SCHMINS="$(_GetConfigParam_ SCHMINS '12,42')"
			STARTUPLINECOUNTEXGEN="$(cru l | grep "${SCRIPT_NAME}_generate" | grep -c "^$CRU_SCHMINS $CRU_SCHHOUR [*] [*]")"
			if [ "$STARTUPLINECOUNTGEN" -gt 0 ] && [ "$STARTUPLINECOUNTEXGEN" -eq 0 ]
			then
				cru d "${SCRIPT_NAME}_generate"
				STARTUPLINECOUNTGEN="$(cru l | grep -c "${SCRIPT_NAME}_generate")"
			fi
			if [ "$STARTUPLINECOUNTGEN" -eq 0 ]
			then
				CRU_SCHDAYS="$(_GetConfigParam_ SCHDAYS '*' | sed 's/Sun/0/;s/Mon/1/;s/Tues/2/;s/Wed/3/;s/Thurs/4/;s/Fri/5/;s/Sat/6/;')"
				cru a "${SCRIPT_NAME}_generate" "$CRU_SCHMINS $CRU_SCHHOUR * * $CRU_SCHDAYS $theScriptFilePath generate"
			fi

			STARTUPLINECOUNTTRIM="$(cru l | grep -c "${SCRIPT_NAME}_trimDB")"
			STARTUPLINECOUNTEXTRIM="$(cru l | grep "${SCRIPT_NAME}_trimDB" | grep -c "^$defTrimDB_Mins $defTrimDB_Hour [*] [*]")"
			if [ "$STARTUPLINECOUNTTRIM" -gt 0 ] && [ "$STARTUPLINECOUNTEXTRIM" -eq 0 ]
			then
				cru d "${SCRIPT_NAME}_trimDB"
				STARTUPLINECOUNTTRIM="$(cru l | grep -c "${SCRIPT_NAME}_trimDB")"
			fi
			if [ "$STARTUPLINECOUNTTRIM" -eq 0 ]
			then
				cru a "${SCRIPT_NAME}_trimDB" "$defTrimDB_Mins $defTrimDB_Hour * * * $theScriptFilePath trimdb"
			fi
		;;
		delete)
			STARTUPLINECOUNT="$(cru l | grep -c "#${SCRIPT_NAME}#")"
			if [ "$STARTUPLINECOUNT" -gt 0 ]
			then
				cru d "$SCRIPT_NAME"
			fi
			STARTUPLINECOUNTGEN="$(cru l | grep -c "#${SCRIPT_NAME}_generate#")"
			if [ "$STARTUPLINECOUNTGEN" -gt 0 ]
			then
				cru d "${SCRIPT_NAME}_generate"
			fi
			STARTUPLINECOUNTTRIM="$(cru l | grep -c "#${SCRIPT_NAME}_trimDB#")"
			if [ "$STARTUPLINECOUNTTRIM" -gt 0 ]
			then
				cru d "${SCRIPT_NAME}_trimDB"
			fi
		;;
	esac
}

##-------------------------------------##
## Added by Martinski W. [2026-Jul-15] ##
##-------------------------------------##
_Get_Interface_IPv4address_()
{
   if [ $# -eq 0 ] || [ -z "$1" ] || \
      ! echo "$1" | grep -qE "^(wgc|tun1)[1-5]$"
   then echo ; return 1
   fi
   local addrRegExp="[[:blank:]]+inet[[:blank:]]+.*[[:blank:]]+global[[:blank:]]+${1}$"
   local routRegExp="[[:blank:]]+dev[[:blank:]]+${1}[[:blank:]]+proto[[:blank:]]+.*[[:blank:]]+src[[:blank:]]+"

   if echo "$1" | grep -qE "^tun1[1-5]$"
   then
       ip route show | grep -E "$routRegExp" | awk -F' ' '{print $NF}'
       return 0
   fi
   if echo "$1" | grep -qE "^wgc[1-5]$"
   then
       ip addr show "$1" | grep -E "$addrRegExp" | awk -F' ' '{print $2}' | awk -F'/' '{print $1}'
       return 0
   fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-27] ##
##----------------------------------------##
Get_Interface_From_Name()
{
	local wanPrefix="wan0"  wanProto  IFACEname=""
	wanProto="$(nvram get "${wanPrefix}_proto")"

	case "$1" in
		WAN)
			if [ "$(nvram get sw_mode)" -ne 1 ]
			then
				IFACEname="br0"
			elif [ "$wanProto" = "l2tp" ] || \
			     [ "$wanProto" = "pptp" ] || \
			     [ "$wanProto" = "pppoe" ]
			then  #(e.g. 'ppp0')#
				IFACEname="$(nvram get "${wanPrefix}_pppoe_ifname")"
			else  #(e.g. 'eth0')#
				IFACEname="$(nvram get "${wanPrefix}_ifname")"
			fi
		;;
		VPNC1) IFACEname="tun11" ;;
		VPNC2) IFACEname="tun12" ;;
		VPNC3) IFACEname="tun13" ;;
		VPNC4) IFACEname="tun14" ;;
		VPNC5) IFACEname="tun15" ;;
		WGVPN1) IFACEname="wgc1" ;;
		WGVPN2) IFACEname="wgc2" ;;
		WGVPN3) IFACEname="wgc3" ;;
		WGVPN4) IFACEname="wgc4" ;;
		WGVPN5) IFACEname="wgc5" ;;
	esac
	echo "$IFACEname"
}

##----------------------------------------##
## Modified by Martinski W. [2025-Oct-26] ##
##----------------------------------------##
Set_InterfacesUser_State()
{
    local ifaceLineStr  interface_UP  index="$1"
    local savedIFaceLine  setIncludeStatus=false

    ifaceLineStr="$(sed "${index}!d" "$SCRIPT_INTERFACES_USER" | awk '{$1=$1};1')"

    if echo "$ifaceLineStr" | grep -qE "^(VPNC|WGVPN)"
    then
        IFACE_NAME="$(echo "$ifaceLineStr" | cut -f1 -d"#" | sed 's/ *$//')"
        IFACE_LOWER="$(Get_Interface_From_Name "$IFACE_NAME" | tr 'A-Z' 'a-z')"

        # Check if interface is 'up' vs 'down' #
        interface_UP=false
        if echo "$IFACE_NAME" | grep -q "^WGVPN"
        then
            if _Check_WG_ClientInterfaceUP_ "$IFACE_LOWER"
            then interface_UP=true ; fi
        else
            if _CheckNetClientInterfaceUP_ "$IFACE_LOWER"
            then interface_UP=true ; fi
        fi

        # Decide how to update the '#excluded' marker based on up/down #
        if echo "$ifaceLineStr" | grep -q '#excluded'
        then
            if "$interface_UP"
            then
                if [ -s "$SCRIPT_INTERFACES_USER_SAVBAK" ]
                then
                    savedIFaceLine="$(grep "^$IFACE_NAME" "$SCRIPT_INTERFACES_USER_SAVBAK")"
                    if [ -n "$savedIFaceLine" ] && ! echo "$savedIFaceLine" | grep -q '#excluded'
                    then setIncludeStatus=true
                    fi
                fi
                if "$setIncludeStatus"  # Remove any '#excluded' marker #
                then
                    sed -i "${index}s/ #excluded#//" "$SCRIPT_INTERFACES_USER"
                    sed -i "${index}s/ #excluded - interface not up#//" "$SCRIPT_INTERFACES_USER"
                else
                    # If it had '- interface not up#' remove it but keep it 'excluded' #
                    sed -i "${index}s/#excluded - interface not up#/#excluded#/" "$SCRIPT_INTERFACES_USER"
                fi
            else
                # The interface is 'down' so ensure we have '- interface not up#' #
                sed -i "${index}s/#excluded#/#excluded - interface not up#/" "$SCRIPT_INTERFACES_USER"
            fi
        else
            # No '#excluded' marker => user wanted it included when UP #
            if ! "$interface_UP"
            then
                # If it’s 'down' automatically exclude it with '- interface not up#' #
                sed -i "${index}s/$/ #excluded - interface not up#/" "$SCRIPT_INTERFACES_USER"
            fi
        fi
    fi
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jan-05] ##
##----------------------------------------##
Generate_Interface_List()
{
	local ifaceCount  ifaceEntryNum  ifaceLineStr  interface_UP
	printf "\nRetrieving list of interfaces...\n\n"

	_GenerateIFaceList_()
	{
		ifaceCount="$(wc -l < "$SCRIPT_INTERFACES_USER")"
		COUNTER=1
		until [ "$COUNTER" -gt "$ifaceCount" ]
		do
			Set_InterfacesUser_State "$COUNTER"
			ifaceLine="$(sed "${COUNTER}!d" "$SCRIPT_INTERFACES_USER" | awk '{$1=$1};1')"
			printf " ${GRNct}%2d${CLRct})  %s\n" "$COUNTER" "$ifaceLine"
			COUNTER="$((COUNTER + 1))"
		done
		printf "\n  ${GRNct}e${CLRct})  Go back\n"
	}

	while true
	do
		ScriptHeader
		_GenerateIFaceList_
		printf "\n ${BOLD}Select an interface to toggle inclusion in %s [${GRNct}1-%d${CLRct}]:${CLRct}  " "$SCRIPT_NAME" "$ifaceCount"
		read -r ifaceEntryNum

		if [ "$ifaceEntryNum" = "e" ]
		then
			break
		elif ! Validate_Number "$ifaceEntryNum"
		then
			printf "\n${ERR}Please enter a valid number [1-${ifaceCount}]${CLRct}\n"
			PressEnter
		elif [ "$ifaceEntryNum" -lt 1 ] || [ "$ifaceEntryNum" -gt "$ifaceCount" ]
		then
			printf "\n${ERR}Please enter a number between 1 and ${ifaceCount}${CLRct}\n"
			PressEnter
		else
			ifaceLineStr="$(sed "$ifaceEntryNum!d" "$SCRIPT_INTERFACES_USER" | awk '{$1=$1};1')"
			IFACE_NAME="$(echo "$ifaceLineStr" | cut -f1 -d"#" | sed 's/ *$//')"
			IFACE_LOWER="$(Get_Interface_From_Name "$IFACE_NAME" | tr 'A-Z' 'a-z')"

			interface_UP=false
			if echo "$IFACE_NAME" | grep -q "^WGVPN"
			then
			    if _Check_WG_ClientInterfaceUP_ "$IFACE_LOWER"
			    then interface_UP=true ; fi
			else
			    if _CheckNetClientInterfaceUP_ "$IFACE_LOWER"
			    then interface_UP=true ; fi
			fi

			if echo "$ifaceLineStr" | grep -q "#excluded"
			then
				if "$interface_UP"
				then
					sed -i "${ifaceEntryNum}s/ #excluded - interface not up#//" "$SCRIPT_INTERFACES_USER"
					sed -i "${ifaceEntryNum}s/ #excluded#//" "$SCRIPT_INTERFACES_USER"
				else
					sed -i "${ifaceEntryNum}s/ #excluded#/ #excluded - interface not up#/" "$SCRIPT_INTERFACES_USER"
				fi
			else
				if "$interface_UP"
				then
					sed -i "${ifaceEntryNum}s/$/ #excluded#/" "$SCRIPT_INTERFACES_USER"
				else
					sed -i "${ifaceEntryNum}s/$/ #excluded - interface not up#/" "$SCRIPT_INTERFACES_USER"
				fi
			fi
			sed -i 's/ *$//' "$SCRIPT_INTERFACES_USER"
			# Preserve saved inclusion for VPN interfaces that are currently down.
			if [ -s "$SCRIPT_INTERFACES_USER_SAVBAK" ]
			then
				awk 'NR==FNR {if (NF == 1) included[$1]=1; next}
				     /#excluded - interface not up#/ && ($1 in included) {print $1; next}
				     {print}' "$SCRIPT_INTERFACES_USER_SAVBAK" "$SCRIPT_INTERFACES_USER" > "${SCRIPT_INTERFACES_USER_SAVBAK}.$$.tmp" &&
					mv -f "${SCRIPT_INTERFACES_USER_SAVBAK}.$$.tmp" "$SCRIPT_INTERFACES_USER_SAVBAK"
			else
				Save_InterfacesUser_SAVEDBAK
			fi
			echo
		fi
	done
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jan-04] ##
##----------------------------------------##
Download_File()
{ /usr/sbin/curl -LSs --retry 4 --retry-delay 5 --retry-connrefused "$1" -o "$2" ; }

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_Check_WebGUI_Page_Exists_()
{
   local webPageStr  webPageFile  theWebPage

   if [ ! -f "$TEMP_MENU_TREE" ]
   then echo "NONE" ; return 1 ; fi

   theWebPage="NONE"
   webPageStr="$(grep -E -m1 "^$webPageLineRegExp" "$TEMP_MENU_TREE")"
   if [ -n "$webPageStr" ]
   then
       webPageFile="$(echo "$webPageStr" | grep -owE "$webPageFileRegExp" | head -n1)"
       if [ -n "$webPageFile" ] && [ -s "${SCRIPT_WEBPAGE_DIR}/$webPageFile" ]
       then theWebPage="$webPageFile" ; fi
   fi
   echo "$theWebPage"
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-19] ##
##----------------------------------------##
Get_WebUI_Page()
{
	if [ $# -eq 0 ] || [ -z "$1" ] || [ ! -s "$1" ]
	then MyWebPage="NONE" ; return 1 ; fi

	local webPageFile  webPagePath

	MyWebPage="$(_Check_WebGUI_Page_Exists_)"

	for indx in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20
	do
		webPageFile="user${indx}.asp"
		webPagePath="${SCRIPT_WEBPAGE_DIR}/$webPageFile"

		if [ -s "$webPagePath" ] && \
		   [ "$(md5sum < "$1")" = "$(md5sum < "$webPagePath")" ]
		then
			MyWebPage="$webPageFile"
			break
		elif [ "$MyWebPage" = "NONE" ] && [ ! -s "$webPagePath" ]
		then
			MyWebPage="$webPageFile"
		fi
	done
}

### function based on @dave14305's FlexQoS webconfigpage function ###
##----------------------------------------##
## Modified by Martinski W. [2025-Feb-28] ##
##----------------------------------------##
Get_WebUI_URL()
{
	local urlPage  urlProto  urlDomain  urlPort  lanPort

	if [ ! -f "$TEMP_MENU_TREE" ]
	then
		echo "**ERROR**: WebUI page NOT mounted"
		return 1
	fi

	urlPage="$(sed -nE "/$SCRIPT_NAME/ s/.*url\: \"(user[0-9]+\.asp)\".*/\1/p" "$TEMP_MENU_TREE")"

	if [ "$(nvram get http_enable)" -eq 1 ]; then
		urlProto="https"
	else
		urlProto="http"
	fi
	if [ -n "$(nvram get lan_domain)" ]; then
		urlDomain="$(nvram get lan_hostname).$(nvram get lan_domain)"
	else
		urlDomain="$(nvram get lan_ipaddr)"
	fi

	lanPort="$(nvram get ${urlProto}_lanport)"
	if [ "$lanPort" -eq 80 ] || [ "$lanPort" -eq 443 ]
	then
		urlPort=""
	else
		urlPort=":$lanPort"
	fi

	if echo "$urlPage" | grep -qE "^${webPageFileRegExp}$" && \
	   [ -s "${SCRIPT_WEBPAGE_DIR}/$urlPage" ]
	then
		echo "${urlProto}://${urlDomain}${urlPort}/${urlPage}" | tr "A-Z" "a-z"
	else
		echo "**ERROR**: WebUI page NOT found"
	fi
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_CreateMenuAddOnsSection_()
{
   if grep -qE "^${webPageMenuAddons}$" "$TEMP_MENU_TREE" && \
      grep -qE "${webPageHelpSupprt}$" "$TEMP_MENU_TREE"
   then return 0 ; fi

   lineinsBefore="$(($(grep -n "^exclude:" "$TEMP_MENU_TREE" | cut -f1 -d':') - 1))"

   sed -i "$lineinsBefore""i\
${BEGIN_MenuAddOnsTag}\n\
,\n{\n\
${webPageMenuAddons}\n\
index: \"menu_Addons\",\n\
tab: [\n\
{url: \"javascript:var helpwindow=window.open('\/ext\/shared-jy\/redirect.htm')\", ${webPageHelpSupprt}\n\
{url: \"NULL\", tabName: \"__INHERIT__\"}\n\
]\n}\n\
${ENDIN_MenuAddOnsTag}" "$TEMP_MENU_TREE"
}

### locking mechanism code credit to Martineau (@MartineauUK) ###
##----------------------------------------##
## Modified by Martinski W. [2025-Jun-20] ##
##----------------------------------------##
Mount_WebUI()
{
	Print_Output true "Mounting WebUI tab for $SCRIPT_NAME" "$PASS"

	LOCKFILE=/tmp/addonwebui.lock
	FD=386
	eval exec "$FD>$LOCKFILE"
	flock -x "$FD"
	Get_WebUI_Page "$SCRIPT_DIR/spdstats_www.asp"
	if [ "$MyWebPage" = "NONE" ]
	then
		Print_Output true "**ERROR** Unable to mount $SCRIPT_NAME WebUI page." "$CRIT"
		flock -u "$FD"
		return 1
	fi
	cp -fp "$SCRIPT_DIR/spdstats_www.asp" "$SCRIPT_WEBPAGE_DIR/$MyWebPage"
	echo "$SCRIPT_NAME" > "$SCRIPT_WEBPAGE_DIR/$(echo "$MyWebPage" | cut -f1 -d'.').title"

	if [ "$(/bin/uname -o)" = "ASUSWRT-Merlin" ]
	then
		if [ ! -f /tmp/index_style.css ]; then
			cp -fp /www/index_style.css /tmp/
		fi

		if ! grep -q '.menu_Addons' /tmp/index_style.css
		then
			echo ".menu_Addons { background: url(ext/shared-jy/addons.png); }" >> /tmp/index_style.css
		fi

		umount /www/index_style.css 2>/dev/null
		mount -o bind /tmp/index_style.css /www/index_style.css

		if [ ! -f "$TEMP_MENU_TREE" ]; then
			cp -fp /www/require/modules/menuTree.js "$TEMP_MENU_TREE"
		fi
		sed -i "\\~$MyWebPage~d" "$TEMP_MENU_TREE"

		_CreateMenuAddOnsSection_

		sed -i "/url: \"javascript:var helpwindow=window.open('\/ext\/shared-jy\/redirect.htm'/i {url: \"$MyWebPage\", tabName: \"$SCRIPT_NAME\"}," "$TEMP_MENU_TREE"

		umount /www/require/modules/menuTree.js 2>/dev/null
		mount -o bind "$TEMP_MENU_TREE" /www/require/modules/menuTree.js
	fi
	flock -u "$FD"

	Print_Output true "Mounted $SCRIPT_NAME WebUI page as $MyWebPage" "$PASS"
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_CheckFor_WebGUI_Page_()
{
   if [ "$(_Check_WebGUI_Page_Exists_)" = "NONE" ]
   then Mount_WebUI ; fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
AutomaticMode()
{
	case "$1" in
		enable)
			if AutomaticMode check
			then
			    printf "\nAutomatic speedtests are already ${GRNct}ENABLED${CLRct}.\n\n"
			    return 0
			fi
			sed -i 's/^AUTOMATICMODE=.*$/AUTOMATICMODE=true/' "$SCRIPT_CONF"
			Auto_Cron create 2>/dev/null
			printf "Automatic speedtests are now ${GRNct}ENABLED${CLRct}.\n\n"
		;;
		disable)
			if ! AutomaticMode check
			then
			    printf "\nAutomatic speedtests are already ${REDct}DISABLED${CLRct}.\n\n"
			    return 0
			fi
			sed -i 's/^AUTOMATICMODE=.*$/AUTOMATICMODE=false/' "$SCRIPT_CONF"
			Auto_Cron delete 2>/dev/null
			printf "Automatic speedtests are now ${REDct}DISABLED${CLRct}.\n\n"
		;;
		check)
			AUTOMATICMODE="$(_GetConfigParam_ AUTOMATICMODE 'true')"
			if [ "$AUTOMATICMODE" = "true" ]
			then return 0; else return 1; fi
		;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
CronTestSchedule()
{
	case "$1" in
		update)
			sed -i 's/^SCHDAYS=.*$/SCHDAYS='"$(echo "$2" | sed 's/0/Sun/;s/1/Mon/;s/2/Tues/;s/3/Wed/;s/4/Thurs/;s/5/Fri/;s/6/Sat/;')"'/' "$SCRIPT_CONF"
			sed -i 's~^SCHHOURS=.*$~SCHHOURS='"$3"'~' "$SCRIPT_CONF"
			sed -i 's~^SCHMINS=.*$~SCHMINS='"$4"'~' "$SCRIPT_CONF"
			Auto_Cron delete 2>/dev/null
			AutomaticMode check && Auto_Cron create 2>/dev/null
		;;
		check)
			SCHDAYS="$(_GetConfigParam_ SCHDAYS '*')"
			SCHHOURS="$(_GetConfigParam_ SCHHOURS '*')"
			SCHMINS="$(_GetConfigParam_ SCHMINS '12,42')"
			echo "${SCHDAYS}|${SCHHOURS}|${SCHMINS}"
		;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Sep-06] ##
##----------------------------------------##
ScriptStorageLocation()
{
	case "$1" in
		usb)
			printf "Please wait..."
			sed -i 's/^STORAGELOCATION=.*$/STORAGELOCATION=usb/' "$SCRIPT_CONF"
			mkdir -p "/opt/share/$SCRIPT_NAME_LOWER.d/"
			rm -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/spdstats.db-shm"
			rm -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/spdstats.db-wal"
			if [ -d "/opt/share/$SCRIPT_NAME_LOWER.d/csv" ] && \
			   [ -d "/jffs/addons/$SCRIPT_NAME_LOWER.d/csv" ]
			then rm -fr "/opt/share/$SCRIPT_NAME_LOWER.d/csv"
			fi
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/csv" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/.interfaces" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/.interfaces.bak" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/.interfaces_user" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/.interfaces_user.bak" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/.interfaces_user.save.bak" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/.databaseupgraded" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/config" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/config.bak" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d/spdtitletext.js" "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d"/spdstats.db* "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/jffs/addons/$SCRIPT_NAME_LOWER.d"/lastx_*.csv "/opt/share/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			SCRIPT_CONF="/opt/share/${SCRIPT_NAME_LOWER}.d/config"
			SPEEDSTATS_DB="/opt/share/${SCRIPT_NAME_LOWER}.d/spdstats.db"
			CSV_OUTPUT_DIR="/opt/share/${SCRIPT_NAME_LOWER}.d/csv"
			ScriptStorageLocation load true
			sleep 2
		    ;;
		jffs)
			printf "Please wait..."
			sed -i 's/^STORAGELOCATION=.*$/STORAGELOCATION=jffs/' "$SCRIPT_CONF"
			mkdir -p "/jffs/addons/$SCRIPT_NAME_LOWER.d/"
			if [ -d "/opt/share/$SCRIPT_NAME_LOWER.d/csv" ] && \
			   [ -d "/jffs/addons/$SCRIPT_NAME_LOWER.d/csv" ]
			then rm -fr "/jffs/addons/$SCRIPT_NAME_LOWER.d/csv"
			fi
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/csv" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/.interfaces" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/.interfaces.bak" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/.interfaces_user" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/.interfaces_user.bak" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/.interfaces_user.save.bak" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/.databaseupgraded" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/config" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/config.bak" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d/spdtitletext.js" "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d"/spdstats.db* "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			mv -f "/opt/share/$SCRIPT_NAME_LOWER.d"/lastx_*.csv "/jffs/addons/$SCRIPT_NAME_LOWER.d/" 2>/dev/null
			SCRIPT_CONF="/jffs/addons/${SCRIPT_NAME_LOWER}.d/config"
			SPEEDSTATS_DB="/jffs/addons/${SCRIPT_NAME_LOWER}.d/spdstats.db"
			CSV_OUTPUT_DIR="/jffs/addons/${SCRIPT_NAME_LOWER}.d/csv"
			ScriptStorageLocation load true
			sleep 2
		    ;;
		check)
			STORAGELOCATION="$(_GetConfigParam_ STORAGELOCATION jffs)"
			echo "$STORAGELOCATION"
		    ;;
		load)
			STORAGELOCATION="$(ScriptStorageLocation check)"
			if [ "$STORAGELOCATION" = "usb" ]
			then
				SCRIPT_STORAGE_DIR="/opt/share/${SCRIPT_NAME_LOWER}.d"
			elif [ "$STORAGELOCATION" = "jffs" ]
			then
				SCRIPT_STORAGE_DIR="/jffs/addons/${SCRIPT_NAME_LOWER}.d"
			fi
			chmod 777 "$SCRIPT_STORAGE_DIR"
			SPEEDSTATS_DB="$SCRIPT_STORAGE_DIR/spdstats.db"
			CSV_OUTPUT_DIR="$SCRIPT_STORAGE_DIR/csv"
			SCRIPT_INTERFACES="$SCRIPT_STORAGE_DIR/.interfaces"
			SCRIPT_INTERFACES_BAK="${SCRIPT_INTERFACES}.bak"
			SCRIPT_INTERFACES_USER="$SCRIPT_STORAGE_DIR/.interfaces_user"
			SCRIPT_INTERFACES_USER_BAK="${SCRIPT_INTERFACES_USER}.bak"
			SCRIPT_INTERFACES_USER_SAVBAK="${SCRIPT_INTERFACES_USER}.save.bak"
			if [ $# -gt 1 ] && [ "$2" = "true" ]
			then _UpdateJFFS_FreeSpaceInfo_ ; fi
		    ;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
OutputTimeMode()
{
	case "$1" in
		unix)
			sed -i 's/^OUTPUTTIMEMODE=.*$/OUTPUTTIMEMODE=unix/' "$SCRIPT_CONF"
			printf "Please wait..."
			Generate_CSVs
		;;
		non-unix)
			sed -i 's/^OUTPUTTIMEMODE=.*$/OUTPUTTIMEMODE=non-unix/' "$SCRIPT_CONF"
			printf "Please wait..."
			Generate_CSVs
		;;
		check)
			OUTPUTTIMEMODE="$(_GetConfigParam_ OUTPUTTIMEMODE unix)"
			echo "$OUTPUTTIMEMODE"
		;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-11] ##
##----------------------------------------##
SpeedtestBinary()
{
	local retCode=0

	case "$1" in
		builtin)
			if [ -x "$BUILTIN_OOKLA_BINARY" ]
			then
			    sed -i 's/^SPEEDTESTBINARY=.*$/SPEEDTESTBINARY=builtin/' "$SCRIPT_CONF"
			else
			    retCode=1
			    Print_Output true "The F/W built-in Ookla speedtest binary is NOT found." "$ERR"
			fi
		;;
		external)
			if [ -x "$EXTERNL_OOKLA_BINARY" ]
			then
			    sed -i 's/^SPEEDTESTBINARY=.*$/SPEEDTESTBINARY=external/' "$SCRIPT_CONF"
			else
			    retCode=1
			    Print_Output true "The external Ookla Speedtest binary is NOT found." "$ERR"
			fi
		;;
		check)
			SPEEDTESTBINARY="$(_GetConfigParam_ SPEEDTESTBINARY)"
			[ -z "$SPEEDTESTBINARY" ] && SPEEDTESTBINARY="$(_GetDefaultSpeedTestBinary_)"
			echo "$SPEEDTESTBINARY"
		;;
	esac
    return "$retCode"
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
DaysToKeep()
{
	local MINvalue=15  MAXvalue=365  #Days#
	case "$1" in
		update)
			daysToKeep="$(DaysToKeep check)"
			exitLoop=false
			while true
			do
				ScriptHeader
				printf " ${BOLD}Current number of days to keep data: ${GRNct}${daysToKeep}${CLRct}\n\n"
				printf " ${BOLD}Please enter the maximum number of days\n"
				printf " to keep the data for [${GRNct}${MINvalue}-${MAXvalue}${CLRct}] (e=Exit):${CLRct}  "
				read -r daystokeep_choice
				if [ -z "$daystokeep_choice" ] && \
				   echo "$daysToKeep" | grep -qE "^([1-9][0-9]{1,2})$" && \
				   [ "$daysToKeep" -ge "$MINvalue" ] && [ "$daysToKeep" -le "$MAXvalue" ]
				then
					exitLoop=true
					break
				elif [ "$daystokeep_choice" = "e" ]
				then
					exitLoop=true
					break
				elif ! Validate_Number "$daystokeep_choice"
				then
					printf "\n${ERR}Please enter a valid number [${MINvalue}-${MAXvalue}].${CLRct}\n"
					PressEnter
				elif [ "$daystokeep_choice" -lt "$MINvalue" ] || [ "$daystokeep_choice" -gt "$MAXvalue" ]
				then
					printf "\n${ERR}Please enter a number between ${MINvalue} and ${MAXvalue}.${CLRct}\n"
					PressEnter
				else
					daysToKeep="$daystokeep_choice"
					break
				fi
			done

			if "$exitLoop"
			then
				echo ; return 1
			else
				DAYSTOKEEP="$daysToKeep"
				sed -i 's/^DAYSTOKEEP=.*$/DAYSTOKEEP='"$DAYSTOKEEP"'/' "$SCRIPT_CONF"
				echo ; return 0
			fi
		;;
		check)
			DAYSTOKEEP="$(_GetConfigParam_ DAYSTOKEEP 30)"
			echo "$DAYSTOKEEP"
		;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
LastXResults()
{
	local MINvalue=5  MAXvalue=100  #Results#
	case "$1" in
		update)
			lastXResults="$(LastXResults check)"
			exitLoop=false
			while true
			do
				ScriptHeader
				printf " ${BOLD}Current number of results to display: ${GRNct}${lastXResults}${CLRct}\n\n"
				printf " ${BOLD}Please enter the maximum number of results\n"
				printf " to display in the WebUI [${GRNct}${MINvalue}-${MAXvalue}${CLRct}] (e=Exit):${CLRct}  "
				read -r lastx_choice
				if [ -z "$lastx_choice" ] && \
				   echo "$lastXResults" | grep -qE "^([1-9][0-9]{0,2})$" && \
				   [ "$lastXResults" -ge "$MINvalue" ] && [ "$lastXResults" -le "$MAXvalue" ]
				then
					exitLoop=true
					break
				elif [ "$lastx_choice" = "e" ]
				then
					exitLoop=true
					break
				elif ! Validate_Number "$lastx_choice"
				then
					printf "\n${ERR}Please enter a valid number [${MINvalue}-${MAXvalue}].${CLRct}\n"
					PressEnter
				elif [ "$lastx_choice" -lt "$MINvalue" ] || [ "$lastx_choice" -gt "$MAXvalue" ]
				then
					printf "\n${ERR}Please enter a number between ${MINvalue} and ${MAXvalue}.${CLRct}\n"
					PressEnter
				else
					lastXResults="$lastx_choice"
					break
				fi
			done

			if "$exitLoop"
			then
				echo ; return 1
			else
				LASTXRESULTS="$lastXResults"
				sed -i 's/^LASTXRESULTS=.*$/LASTXRESULTS='"$LASTXRESULTS"'/' "$SCRIPT_CONF"

				IFACELIST=""
				while IFS='' read -r line || [ -n "$line" ]
				do
					IFACELIST="$IFACELIST $(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')"
				done < "$SCRIPT_INTERFACES_USER"

				IFACELIST="$(echo "$IFACELIST" | cut -c2-)"
				if [ -n "$IFACELIST" ]
				then
					local glxIndx=0
					for IFACE_NAME in $IFACELIST
					do
						glxIndx="$((glxIndx + 1))"
						Generate_LastXResults "$IFACE_NAME" "$glxIndx"
					done
				fi
				echo ; return 0
			fi
		;;
		check)
			LASTXRESULTS="$(_GetConfigParam_ LASTXRESULTS 10)"
			echo "$LASTXRESULTS"
		;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
StoreResultURL()
{
	case "$1" in
	enable)
		sed -i 's/^STORERESULTURL=.*$/STORERESULTURL=true/' "$SCRIPT_CONF"
	;;
	disable)
		sed -i 's/^STORERESULTURL=.*$/STORERESULTURL=false/' "$SCRIPT_CONF"
	;;
	check)
		STORERESULTURL="$(_GetConfigParam_ STORERESULTURL 'true')"
		echo "$STORERESULTURL"
	;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
ExcludeFromQoS()
{
	case "$1" in
	enable)
		sed -i 's/^EXCLUDEFROMQOS=.*$/EXCLUDEFROMQOS=true/' "$SCRIPT_CONF"
	;;
	disable)
		sed -i 's/^EXCLUDEFROMQOS=.*$/EXCLUDEFROMQOS=false/' "$SCRIPT_CONF"
	;;
	check)
		EXCLUDEFROMQOS="$(_GetConfigParam_ EXCLUDEFROMQOS 'true')"
		echo "$EXCLUDEFROMQOS"
	;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
AutoBWEnable()
{
	case "$1" in
	enable)
		sed -i 's/^AUTOBW_ENABLED=.*$/AUTOBW_ENABLED=true/' "$SCRIPT_CONF"
	;;
	disable)
		sed -i 's/^AUTOBW_ENABLED=.*$/AUTOBW_ENABLED=false/' "$SCRIPT_CONF"
	;;
	check)
		AUTOBW_ENABLED="$(_GetConfigParam_ AUTOBW_ENABLED 'false')"
		echo "$AUTOBW_ENABLED"
	;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
AutoBWConf()
{
	case "$1" in
		update)
			sed -i 's/^AUTOBW_'"$2"'_'"$3"'=.*$/AUTOBW_'"$2"'_'"$3"'='"$4"'/' "$SCRIPT_CONF"
		;;
		check)
			AUTOBW_PARAM="$(_GetConfigParam_ "AUTOBW_${2}_${3}")"
			echo "$AUTOBW_PARAM"
		;;
	esac
}

#----------------------------------------------------------------------------
# $1 fieldname $2 tablename $3 frequency (hours) $4 length (days)
# $5 outputfile $6 outputfrequency $7 interfacename $8 sqlfile $9 timestamp
#----------------------------------------------------------------------------
##----------------------------------------##
## Modified by Martinski W. [2025-Jan-19] ##
##----------------------------------------##
WriteSql_ToFile()
{
	timenow="$9"
	maxcount="$(echo "$3" "$4" | awk '{printf ((24*$2)/$1)}')"

	if ! echo "$5" | grep -q "day"
	then
		{
		   echo ".mode csv"
		   echo ".headers off"
		   echo ".output ${5}_${6}_${7}.tmp"
		   echo "PRAGMA temp_store=1;"
		   echo "SELECT '$1' Metric,Min(strftime('%s',datetime(strftime('%Y-%m-%d %H:00:00',datetime([Timestamp],'unixepoch'))))) Time,IFNULL(printf('%f',Avg($1)),'NaN') Value FROM $2 WHERE ([Timestamp] >= strftime('%s',datetime($timenow,'unixepoch','-$maxcount hour'))) GROUP BY strftime('%m',datetime([Timestamp],'unixepoch')),strftime('%d',datetime([Timestamp],'unixepoch')),strftime('%H',datetime([Timestamp],'unixepoch')) ORDER BY [Timestamp] DESC;"
		} > "$8"
	else
		{
		   echo ".mode csv"
		   echo ".headers off"
		   echo ".output ${5}_${6}_${7}.tmp"
		   echo "PRAGMA temp_store=1;"
		   echo "SELECT '$1' Metric,Max(strftime('%s',datetime([Timestamp],'unixepoch','localtime','start of day','utc'))) Time,IFNULL(printf('%f',Avg($1)),'NaN') Value FROM $2 WHERE ([Timestamp] > strftime('%s',datetime($timenow,'unixepoch','localtime','start of day','utc','+1 day','-$maxcount day'))) GROUP BY strftime('%m',datetime([Timestamp],'unixepoch','localtime')),strftime('%d',datetime([Timestamp],'unixepoch','localtime')) ORDER BY [Timestamp] DESC;"
		} > "$8"
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2024-Nov-15] ##
##----------------------------------------##
WriteStats_ToJS()
{
	if [ $# -lt 4 ] ; then return 1 ; fi

	if [ -f "$2" ]
	then
	    sed -i -e '/^}/d;/^function/d;/^document.getElementById/d;/^databaseResetDone/d;' "$2"
	    awk 'NF' "$2" > "${2}.tmp"
	    mv -f "${2}.tmp" "$2"
	fi
	printf "\nfunction %s(){\n" "$3" >> "$2"
	html='document.getElementById("'"$4"'").innerHTML="'

	while IFS='' read -r line || [ -n "$line" ]
	do html="${html}${line}"
	done < "$1"
	html="$html"'"'

	if [ $# -lt 5 ] || [ -z "$5" ]
	then printf "%s\n}\n" "$html" >> "$2"
	else printf "%s;\n%s\n}\n" "$html" "$5" >> "$2"
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jul-15] ##
##----------------------------------------##
GenerateServerList()
{
	local serverMsgStr  maxServerCount  serverCount  serverIndx
	local IFACE_NAME  IFACE_LOWER  IFACE_IPv4A  COUNTER  serverList
	local errorLogFile="/tmp/${SCRIPT_NAME}.DEBUG.Servers.LOG"

	if [ ! -f /opt/bin/jq ] && [ -x /opt/bin/opkg ]
	then
		opkg update
		opkg install jq
	fi
	if [ $# -lt 2 ] || [ -z "$2" ]
	then promptforservername=""
	else promptforservername="$2"
	fi

	rm -f "$errorLogFile"
	IFACE_NAME="$1"
	IFACE_LOWER="$(Get_Interface_From_Name "$IFACE_NAME" | tr 'A-Z' 'a-z')"
	IFACE_IPv4A=""  ##DO NOT SET##
	##OFF## IFACE_IPv4A="$(_Get_Interface_IPv4address_ "$IFACE_LOWER")"

	printf " Generating list of closest servers for ${GRNct}${IFACE_NAME} [$IFACE_LOWER]${CLRct} interface.\n"
	printf " Please wait...\n\n"

	serverList=""
	CONFIG_STRING=""
	LICENSE_STRING=""
	SPEEDTEST_BINARY=""
	if [ "$(SpeedtestBinary check)" = "builtin" ]
	then
		SPEEDTEST_BINARY="$BUILTIN_OOKLA_BINARY"
		CONFIG_STRING="-c $(_GetBuiltInSpeedTestConfigURL_)"
	elif [ "$(SpeedtestBinary check)" = "external" ]
	then
		SPEEDTEST_BINARY="$EXTERNL_OOKLA_BINARY"
		LICENSE_STRING="--accept-license --accept-gdpr"
	fi

	serverList="$("$SPEEDTEST_BINARY" $CONFIG_STRING --interface="$IFACE_LOWER" --servers --format="json" $LICENSE_STRING)" 2>"$errorLogFile"
	if [ -z "$serverList" ] && [ -n "$IFACE_IPv4A" ]
	then
		serverList="$("$SPEEDTEST_BINARY" $CONFIG_STRING --ip="$IFACE_IPv4A" --servers --format="json" $LICENSE_STRING)" 2>"$errorLogFile"
	fi
	if [ -z "$serverList" ]
	then
		Print_Output true "ERROR retrieving server list for $IFACE_NAME [$IFACE_LOWER] interface" "$CRIT"
		serverNum="ERROR"
		if [ -s "$errorLogFile" ]
		then cat "$errorLogFile" ; echo
		fi
		rm -f "$errorLogFile"
		return 1
	fi

	serverCount="$(echo "$serverList" | jq '.servers | length')"
	COUNTER=1
	until [ "$COUNTER" -gt "${serverCount:=0}" ]
	do
		serverIDnum="$(echo "$serverList" | jq -r --argjson index "$((COUNTER-1))" '.servers[$index] | .id')"
		serverIDstr="$(echo "$serverList" | jq -r --argjson index "$((COUNTER-1))" '.servers[$index] | .name + " (" + .location + ", " + .country + ")"')"

		printf " ${GRNct}%2d${CLRct}) %6d|%s\n" "$COUNTER" "$serverIDnum" "$serverIDstr"
		COUNTER="$((COUNTER + 1))"
	done
	maxServerCount="$serverCount"

	if [ "$promptforservername" = "onetime" ]
	then
		serverMsgStr="server"
	else
		serverMsgStr="preferred server"
		printf "\n ${GRNct}rs${CLRct})  Reset to ${MGNTct}None configured${CLRct}"
	fi
	printf "\n  ${GRNct}e${CLRct})  Go back\n"

	while true
	do
		printf "\n ${BOLD}Select a %s from the list above [${GRNct}1-%d${CLRct}].${CLRct}" "$serverMsgStr" "$maxServerCount"
		printf "\n ${BOLD}Or press ${GRNct}C${CLRct} key to enter a known speed test server ID.${CLRct}"
		printf "\n ${BOLD}Enter answer:${CLRct}  "
		read -r serverIndx

		if echo "$serverIndx" | grep -qE "^(e|E)$"
		then
			serverNum="exit"
			break
		elif [ "$serverIndx" = "rs" ] && [ "$promptforservername" = "update" ]
		then
			serverNum=0
			serverName="None configured"
			echo ; break
		elif [ "$serverIndx" = "c" ] || [ "$serverIndx" = "C" ]
		then
				while true
				do
					printf "\n ${BOLD}Please enter server ID (${MGNTct}WARNING: ID is NOT validated${CLRct}) or ${GRNct}e${CLRct} to go back.${CLRct}  "
					read -r customserver
					if [ "$customserver" = "e" ]
					then
						serverNum="exit"
						break
					elif ! Validate_Number "$customserver"
					then
						printf "\n${ERR}Please enter a valid number.${CLRct}\n"
					else
						serverNum="$customserver"
						if [ "$promptforservername" != "onetime" ]
						then
							while true
							do
								printf "\n ${BOLD}Would you like to enter a name for this server? (default: Custom) (y/n)?${CLRct}  "
								read -r servername_select
								
								if echo "$servername_select" | grep -qE '^(n|N)$'
								then
									serverName="Custom"
									break
								elif echo "$servername_select" | grep -qE '^(y|Y)$'
								then
									printf "\n ${BOLD}Please enter the name for this server:${CLRct}  "
									read -r serverName
									printf "\n ${BOLD}${GRNct}%s${CLRct}\n" "$serverName"
									printf "\n ${BOLD}Is that correct (y/n)?${CLRct}  "
									read -r servername_confirm
									if [ "$servername_confirm" = "y" ] || \
									   [ "$servername_confirm" = "Y" ]
									then
										break
									else
										printf "\n${ERR}Please enter y or n${CLRct}\n"
									fi
								else
									printf "\n${ERR}Please enter y or n${CLRct}\n"
								fi
							done
						else
							serverName="Custom"
						fi
						echo ; return 0
					fi
				done
		elif ! Validate_Number "$serverIndx"
		then
			printf "\n${ERR}Please enter a valid number [1-%d]${CLRct}\n" "$maxServerCount"
		else
			if [ "$serverIndx" -lt 1 ] || [ "$serverIndx" -gt "$maxServerCount" ]
			then
				printf "\n${ERR}Please enter a number between 1 and %d.${CLRct}\n" "$maxServerCount"
			else
				serverNum="$(echo "$serverList" | jq -r --argjson index "$((serverIndx-1))" '.servers[$index] | .id')"
				serverName="$(echo "$serverList" | jq -r --argjson index "$((serverIndx-1))" '.servers[$index] | .name + " (" + .location + ", " + .country + ")"')"
				echo ; break
			fi
		fi
	done
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jul-15] ##
##----------------------------------------##
GenerateServerList_WebUI()
{
	local setIFaceUserStatus=false  serverList
	local IFACE_NAME  IFACE_LOWER  IFACE_IPv4A  COUNTER

	spdifacename="$1"
	serverlistfile="$2"
	rm -f "/tmp/${serverlistfile}.txt"
	rm -f "/tmp/${serverlistfile}.tmp"
	rm -f "${SCRIPT_WEB_DIR}/${serverlistfile}.htm"

	serverList=""
	CONFIG_STRING=""
	LICENSE_STRING=""
	SPEEDTEST_BINARY=""
	if [ "$(SpeedtestBinary check)" = "builtin" ]
	then
		SPEEDTEST_BINARY="$BUILTIN_OOKLA_BINARY"
		CONFIG_STRING="-c $(_GetBuiltInSpeedTestConfigURL_)"
	elif [ "$(SpeedtestBinary check)" = "external" ]
	then
		SPEEDTEST_BINARY="$EXTERNL_OOKLA_BINARY"
		LICENSE_STRING="--accept-license --accept-gdpr"
	fi

	if [ ! -f /opt/bin/jq ] && [ -x /opt/bin/opkg ]
	then
		opkg update
		opkg install jq
	fi

	if [ "$spdifacename" = "ALL" ]
	then
		IFACELIST=""
		while IFS='' read -r line || [ -n "$line" ]
		do
			if [ "$(echo "$line" | grep -c "interface not up")" -eq 0 ]
			then
				IFACELIST="$IFACELIST $(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')"
			fi
		done < "$SCRIPT_INTERFACES_USER"
		IFACELIST="$(echo "$IFACELIST" | cut -c2-)"

		_CheckFor_Duplicate_Interfaces_ "$SCRIPT_INTERFACES_USER"
		if "$setIFaceUserStatus"
		then
			_Set_All_InterfacesUser_Status_
			Save_InterfacesUser_SAVEDBAK
		fi

		for IFACE_NAME in $IFACELIST
		do
			IFACE_LOWER="$(Get_Interface_From_Name "$IFACE_NAME" | tr 'A-Z' 'a-z')"
			IFACE_IPv4A=""  ##DO NOT SET##
			##OFF## IFACE_IPv4A="$(_Get_Interface_IPv4address_ "$IFACE_LOWER")"
			serverList="$("$SPEEDTEST_BINARY" $CONFIG_STRING --interface="$IFACE_LOWER" --servers --format="json" $LICENSE_STRING)" 2>/dev/null
			if [ -z "$serverList" ] && [ -n "$IFACE_IPv4A" ]
			then
				serverList="$("$SPEEDTEST_BINARY" $CONFIG_STRING --ip="$IFACE_IPv4A" --servers --format="json" $LICENSE_STRING)" 2>/dev/null
			fi
			if [ -z "$serverList" ]
			then
				Print_Output true "ERROR retrieving server list for $IFACE_NAME [$IFACE_LOWER] interface" "$CRIT"
				{
				   echo "0|**ERROR**: Unable to retrieve server list." ; echo "-----"
				} >> "/tmp/${serverlistfile}.tmp"
				continue
			fi
			serverCount="$(echo "$serverList" | jq '.servers | length')"
			COUNTER=1
			until [ "$COUNTER" -gt "${serverCount:=0}" ]
			do
				serverIDnum="$(echo "$serverList" | jq -r --argjson index "$((COUNTER-1))" '.servers[$index] | .id')"
				serverIDstr="$(echo "$serverList" | jq -r --argjson index "$((COUNTER-1))" '.servers[$index] | .name + " (" + .location + ", " + .country + ")"')"
				printf "%s|%s\n" "$serverIDnum" "$serverIDstr" >> "/tmp/${serverlistfile}.tmp"
				COUNTER="$((COUNTER + 1))"
			done
			[ -s "/tmp/${serverlistfile}.tmp" ] && \
			echo "-----" >> "/tmp/${serverlistfile}.tmp"
		done
	else
		IFACE_LOWER="$(Get_Interface_From_Name "$spdifacename" | tr 'A-Z' 'a-z')"
		IFACE_IPv4A=""  ##DO NOT SET##
		##OFF## IFACE_IPv4A="$(_Get_Interface_IPv4address_ "$IFACE_LOWER")"
		serverList="$("$SPEEDTEST_BINARY" $CONFIG_STRING --interface="$IFACE_LOWER" --servers --format="json" $LICENSE_STRING)" 2>/dev/null
		if [ -z "$serverList" ] && [ -n "$IFACE_IPv4A" ]
		then
			serverList="$("$SPEEDTEST_BINARY" $CONFIG_STRING --ip="$IFACE_IPv4A" --servers --format="json" $LICENSE_STRING)" 2>/dev/null
		fi
		if [ -z "$serverList" ]
		then
			Print_Output true "ERROR retrieving server list for $spdifacename [$IFACE_LOWER] interface" "$CRIT"
			serverCount=0
		else
			serverCount="$(echo "$serverList" | jq '.servers | length')"
		fi
		COUNTER=1
		until [ "$COUNTER" -gt "${serverCount:=0}" ]
		do
			serverIDnum="$(echo "$serverList" | jq -r --argjson index "$((COUNTER-1))" '.servers[$index] | .id')"
			serverIDstr="$(echo "$serverList" | jq -r --argjson index "$((COUNTER-1))" '.servers[$index] | .name + " (" + .location + ", " + .country + ")"')"
			printf "%s|%s\n" "$serverIDnum" "$serverIDstr" >> "/tmp/${serverlistfile}.tmp"
			COUNTER="$((COUNTER + 1))"
		done
	fi

	sleep 1
	if [ -s "/tmp/${serverlistfile}.tmp" ]
	then
		mv -f "/tmp/${serverlistfile}.tmp" "/tmp/${serverlistfile}.txt"
	else
		echo "0|**ERROR**: Unable to retrieve server list." > "/tmp/${serverlistfile}.txt"
		if [ "$spdifacename" = "ALL" ]
		then echo "-----" >> "/tmp/${serverlistfile}.txt" ; fi
	fi
	ln -s "/tmp/${serverlistfile}.txt" "$SCRIPT_WEB_DIR/${serverlistfile}.htm" 2>/dev/null
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jul-11] ##
##----------------------------------------##
PreferredServer()
{
	local sedServerStr
	case "$1" in
		update)
			GenerateServerList "$2" update
			if ! echo "$serverNum" | grep -qE "^(exit|ERROR)$"
			then
				sedServerStr="$(_EscapeChars_ "$serverName")"
				sed -i 's/^PREFERREDSERVER_'"$2"'=.*$/PREFERREDSERVER_'"$2"'='"$serverNum|$sedServerStr"'/' "$SCRIPT_CONF"
				return 0
			else
				return 1
			fi
		;;
		setserver)
			if echo "$3" | grep -q "^0|\*\*ERROR\*\*:.*"
			then sedServerStr="0|None configured"
			else sedServerStr="$(_EscapeChars_ "$3")"
			fi
			sed -i "s/^${2}=.*$/${2}=${sedServerStr}/" "$SCRIPT_CONF"
		;;
		enable)
			sed -i 's/^USEPREFERRED_'"$2"'=.*$/USEPREFERRED_'"$2"'=true/' "$SCRIPT_CONF"
		;;
		disable)
			sed -i 's/^USEPREFERRED_'"$2"'=.*$/USEPREFERRED_'"$2"'=false/' "$SCRIPT_CONF"
		;;
		check)
			USEPREFERRED="$(_GetConfigParam_ "USEPREFERRED_${2}" 'false')"
			if [ "$USEPREFERRED" = "true" ]
			then return 0; else return 1
			fi
		;;
		list)
			PREFERREDSERVER="$(grep "^PREFERREDSERVER_${2}=" "$SCRIPT_CONF" | cut -d'=' -f2-)"
			echo "$PREFERREDSERVER"
		;;
	esac
}

##-------------------------------------##
## Added by Martinski W. [2024-Nov-15] ##
##-------------------------------------##
_GetFileSize_()
{
   local sizeUnits  sizeInfo  fileSize
   if [ $# -eq 0 ] || [ -z "$1" ] || [ ! -s "$1" ]
   then echo 0; return 1 ; fi

   if [ $# -lt 2 ] || [ -z "$2" ] || \
      ! echo "$2" | grep -qE "^(B|KB|MB|GB|HR|HRx)$"
   then sizeUnits="B" ; else sizeUnits="$2" ; fi

   _GetNum_() { printf "%.1f" "$(echo "$1" | awk "{print $1}")" ; }

   case "$sizeUnits" in
       B|KB|MB|GB)
           fileSize="$(ls -1l "$1" | awk -F ' ' '{print $3}')"
           case "$sizeUnits" in
               KB) fileSize="$(_GetNum_ "($fileSize / $oneKByte)")" ;;
               MB) fileSize="$(_GetNum_ "($fileSize / $oneMByte)")" ;;
               GB) fileSize="$(_GetNum_ "($fileSize / $oneGByte)")" ;;
           esac
           echo "$fileSize"
           ;;
       HR|HRx)
           fileSize="$(ls -1lh "$1" | awk -F ' ' '{print $3}')"
           sizeInfo="${fileSize}B"
           if [ "$sizeUnits" = "HR" ]
           then echo "$sizeInfo" ; return 0 ; fi
           sizeUnits="$(echo "$sizeInfo" | tr -d '.0-9')"
           case "$sizeUnits" in
               MB) fileSize="$(_GetFileSize_ "$1" KB)"
                   sizeInfo="$sizeInfo [${fileSize}KB]"
                   ;;
               GB) fileSize="$(_GetFileSize_ "$1" MB)"
                   sizeInfo="$sizeInfo [${fileSize}MB]"
                   ;;
           esac
           echo "$sizeInfo"
           ;;
       *) echo 0 ;;
   esac
   return 0
}

##-------------------------------------##
## Added by Martinski W. [2025-Jan-19] ##
##-------------------------------------##
_Get_JFFS_Space_()
{
   local typex  total  usedx  freex  totalx
   local sizeUnits  sizeType  sizeInfo  sizeNum
   local jffsMountStr  jffsUsageStr  percentNum  percentStr

   if [ $# -lt 1 ] || [ -z "$1" ] || \
      ! echo "$1" | grep -qE "^(ALL|USED|FREE)$"
   then sizeType="ALL" ; else sizeType="$1" ; fi

   if [ $# -lt 2 ] || [ -z "$2" ] || \
      ! echo "$2" | grep -qE "^(KB|KBP|MBP|GBP|HR|HRx)$"
   then sizeUnits="KB" ; else sizeUnits="$2" ; fi

   _GetNum_() { printf "%.2f" "$(echo "$1" | awk "{print $1}")" ; }

   jffsMountStr="$(mount | grep '/jffs')"
   jffsUsageStr="$(df -kT /jffs | grep -E '.*[[:blank:]]+/jffs$')"

   if [ -z "$jffsMountStr" ] || [ -z "$jffsUsageStr" ]
   then echo "**ERROR**: JFFS is *NOT* mounted." ; return 1
   fi
   if echo "$jffsMountStr" | grep -qE "[[:blank:]]+[(]?ro[[:blank:],]"
   then echo "**ERROR**: JFFS is mounted READ-ONLY." ; return 2
   fi

   typex="$(echo "$jffsUsageStr" | awk -F ' ' '{print $2}')"
   total="$(echo "$jffsUsageStr" | awk -F ' ' '{print $3}')"
   usedx="$(echo "$jffsUsageStr" | awk -F ' ' '{print $4}')"
   freex="$(echo "$jffsUsageStr" | awk -F ' ' '{print $5}')"
   totalx="$total"
   if [ "$typex" = "ubifs" ] && [ "$((usedx + freex))" -ne "$total" ]
   then totalx="$((usedx + freex))" ; fi

   if [ "$sizeType" = "ALL" ] ; then echo "$totalx" ; return 0 ; fi

   case "$sizeUnits" in
       KB|KBP|MBP|GBP)
           case "$sizeType" in
               USED) sizeNum="$usedx"
                     percentNum="$(printf "%.1f" "$(_GetNum_ "($usedx * 100 / $totalx)")")"
                     percentStr="[${percentNum}%]"
                     ;;
               FREE) sizeNum="$freex"
                     percentNum="$(printf "%.1f" "$(_GetNum_ "($freex * 100 / $totalx)")")"
                     percentStr="[${percentNum}%]"
                     ;;
           esac
           case "$sizeUnits" in
                KB) sizeInfo="$sizeNum"
                    ;;
               KBP) sizeInfo="${sizeNum}.0KB $percentStr"
                    ;;
               MBP) sizeNum="$(_GetNum_ "($sizeNum / $oneKByte)")"
                    sizeInfo="${sizeNum}MB $percentStr"
                    ;;
               GBP) sizeNum="$(_GetNum_ "($sizeNum / $oneMByte)")"
                    sizeInfo="${sizeNum}GB $percentStr"
                    ;;
           esac
           echo "$sizeInfo"
           ;;
       HR|HRx)
           jffsUsageStr="$(df -hT /jffs | grep -E '.*[[:blank:]]+/jffs$')"
           case "$sizeType" in
               USED) usedx="$(echo "$jffsUsageStr" | awk -F ' ' '{print $4}')"
                     sizeInfo="${usedx}B"
                     ;;
               FREE) freex="$(echo "$jffsUsageStr" | awk -F ' ' '{print $5}')"
                     sizeInfo="${freex}B"
                     ;;
           esac
           if [ "$sizeUnits" = "HR" ]
           then echo "$sizeInfo" ; return 0 ; fi
           sizeUnits="$(echo "$sizeInfo" | tr -d '.0-9')"
           case "$sizeUnits" in
               KB) sizeInfo="$(_Get_JFFS_Space_ "$sizeType" KBP)" ;;
               MB) sizeInfo="$(_Get_JFFS_Space_ "$sizeType" MBP)" ;;
               GB) sizeInfo="$(_Get_JFFS_Space_ "$sizeType" GBP)" ;;
           esac
           echo "$sizeInfo"
           ;;
       *) echo 0 ;;
   esac
   return 0
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
##--------------------------------------------------------##
## Minimum Reserved JFFS Available Free Space is roughly
## about 20% of total space or about 9MB to 10MB.
##--------------------------------------------------------##
_JFFS_MinReservedFreeSpace_()
{
   local jffsAllxSpace  jffsMinxSpace

   if ! jffsAllxSpace="$(_Get_JFFS_Space_ ALL KB)"
   then echo "$jffsAllxSpace" ; return 1 ; fi
   jffsAllxSpace="$(echo "$jffsAllxSpace" | awk '{printf("%s", $1 * 1024);}')"

   jffsMinxSpace="$(echo "$jffsAllxSpace" | awk '{printf("%d", $1 * 20 / 100);}')"
   if [ "$(echo "$jffsMinxSpace $ni9MByte" | awk -F ' ' '{print ($1 < $2)}')" -eq 1 ]
   then jffsMinxSpace="$ni9MByte"
   elif [ "$(echo "$jffsMinxSpace $tenMByte" | awk -F ' ' '{print ($1 > $2)}')" -eq 1 ]
   then jffsMinxSpace="$tenMByte"
   fi
   echo "$jffsMinxSpace" ; return 0
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
##--------------------------------------------------------##
## Check JFFS free space *BEFORE* moving files from USB.
##--------------------------------------------------------##
_Check_JFFS_SpaceAvailable_()
{
   local requiredSpace  jffsFreeSpace  jffsMinxSpace
   if [ $# -eq 0 ] || [ -z "$1" ] || [ ! -d "$1" ] ; then return 0 ; fi

   [ "$1" = "/jffs/addons/${SCRIPT_NAME_LOWER}.d" ] && return 0

   if ! jffsFreeSpace="$(_Get_JFFS_Space_ FREE KB)" ; then return 1 ; fi
   if ! jffsMinxSpace="$(_JFFS_MinReservedFreeSpace_)" ; then return 1 ; fi
   jffsFreeSpace="$(echo "$jffsFreeSpace" | awk '{printf("%s", $1 * 1024);}')"

   requiredSpace="$(du -kc "$1" | grep -w 'total$' | awk -F ' ' '{print $1}')"
   requiredSpace="$(echo "$requiredSpace" | awk '{printf("%s", $1 * 1024);}')"
   requiredSpace="$(echo "$requiredSpace $jffsMinxSpace" | awk -F ' ' '{printf("%s", $1 + $2);}')"
   if [ "$(echo "$requiredSpace $jffsFreeSpace" | awk -F ' ' '{print ($1 < $2)}')" -eq 1 ]
   then return 0 ; fi

   ## Current JFFS Available Free Space is NOT sufficient ##
   requiredSpace="$(du -hc "$1" | grep -w 'total$' | awk -F ' ' '{print $1}')"
   errorMsg1="Not enough free space [$(_Get_JFFS_Space_ FREE HR)] available in JFFS."
   errorMsg2="Minimum storage space required: $requiredSpace"
   Print_Output true "${errorMsg1} ${errorMsg2}" "$CRIT"
   return 1
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_WriteVarDefToJSFile_()
{
   if [ $# -lt 2 ] || [ -z "$1" ] || [ -z "$2" ]
   then return 1; fi

   local varValue  sedValue
   if [ $# -eq 3 ] && [ "$3" = "true" ]
   then
       varValue="$2"
   else
       varValue="'${2}'"
       sedValue="$(_EscapeChars_ "$varValue")"
   fi

   local targetJSfile="$SCRIPT_STORAGE_DIR/spdtitletext.js"
   if [ ! -s "$targetJSfile" ]
   then
       echo "var $1 = ${varValue};" > "$targetJSfile"
   elif
      ! grep -q "^var $1 =.*" "$targetJSfile"
   then
       sed -i "1 i var $1 = ${varValue};" "$targetJSfile"
   elif
      ! grep -q "^var $1 = ${sedValue};" "$targetJSfile"
   then
       sed -i "s/^var $1 =.*/var $1 = ${sedValue};/" "$targetJSfile"
   fi
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_DelVarDefFromJSFile_()
{
   if [ $# -eq 0 ] || [ -z "$1" ] ; then return 1; fi

   local targetJSfile="$SCRIPT_STORAGE_DIR/spdtitletext.js"
   if [ -s "$targetJSfile" ] && \
      grep -q "^var $1 =.*" "$targetJSfile"
   then
       sed -i "/^var $1 =.*/d" "$targetJSfile"
   fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-06] ##
##----------------------------------------##
JFFS_WarningLogTime()
{
   case "$1" in
       update)
           sed -i 's/^JFFS_MSGLOGTIME=.*$/JFFS_MSGLOGTIME='"$2"'/' "$SCRIPT_CONF"
           ;;
       check)
           JFFS_MSGLOGTIME="$(_GetConfigParam_ JFFS_MSGLOGTIME 0)"
           if ! echo "$JFFS_MSGLOGTIME" | grep -qE "^[0-9]+$"
           then JFFS_MSGLOGTIME=0
           fi
           echo "$JFFS_MSGLOGTIME"
           ;;
   esac
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_JFFS_WarnLowFreeSpace_()
{
   if [ $# -eq 0 ] || [ -z "$1" ] ; then return 0 ; fi
   local jffsWarningLogFreq  jffsWarningLogTime  storageLocStr
   local logPriNum  logTagStr  logMsgStr  currTimeSecs  currTimeDiff

   storageLocStr="$(ScriptStorageLocation check | tr 'a-z' 'A-Z')"
   if [ "$storageLocStr" = "JFFS" ]
   then
       if [ "$JFFS_LowFreeSpaceStatus" = "WARNING2" ]
       then
           logPriNum=2
           logTagStr="**ALERT**"
           jffsWarningLogFreq="$_12Hours"
       else
           logPriNum=3
           logTagStr="**WARNING**"
           jffsWarningLogFreq="$_24Hours"
       fi
   else
       if [ "$JFFS_LowFreeSpaceStatus" = "WARNING2" ]
       then
           logPriNum=3
           logTagStr="**WARNING**"
           jffsWarningLogFreq="$_24Hours"
       else
           logPriNum=4
           logTagStr="**NOTICE**"
           jffsWarningLogFreq="$_36Hours"
       fi
   fi
   jffsWarningLogTime="$(JFFS_WarningLogTime check)"

   currTimeSecs="$(date +'%s')"
   currTimeDiff="$(echo "$currTimeSecs $jffsWarningLogTime" | awk -F ' ' '{printf("%s", $1 - $2);}')"
   if [ "$currTimeDiff" -ge "$jffsWarningLogFreq" ]
   then
       JFFS_WarningLogTime update "$currTimeSecs"
       logMsgStr="${logTagStr} JFFS Available Free Space ($1) is getting LOW."
       logger -t "${SCRIPT_NAME}_[$$]" -p $logPriNum "$logMsgStr"
   fi
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_UpdateJFFS_FreeSpaceInfo_()
{
   local jffsFreeSpaceHR  jffsFreeSpace  jffsMinxSpace
   [ ! -d "$SCRIPT_STORAGE_DIR" ] && return 1

   jffsFreeSpaceHR="$(_Get_JFFS_Space_ FREE HRx)"
   _DelVarDefFromJSFile_ "jffsAvailableSpace"
   _WriteVarDefToJSFile_ "jffsAvailableSpaceStr" "$jffsFreeSpaceHR"

   if ! jffsFreeSpace="$(_Get_JFFS_Space_ FREE KB)" ; then return 1 ; fi
   if ! jffsMinxSpace="$(_JFFS_MinReservedFreeSpace_)" ; then return 1 ; fi
   jffsFreeSpace="$(echo "$jffsFreeSpace" | awk '{printf("%s", $1 * 1024);}')"

   JFFS_LowFreeSpaceStatus="OK"
   ## Warning Level 1 if JFFS Available Free Space is LESS than Minimum Reserved ##
   if [ "$(echo "$jffsFreeSpace $jffsMinxSpace" | awk -F ' ' '{print ($1 < $2)}')" -eq 1 ]
   then
       JFFS_LowFreeSpaceStatus="WARNING1"
       ## Warning Level 2 if JFFS Available Free Space is LESS than 8.0MB ##
       if [ "$(echo "$jffsFreeSpace $ei8MByte" | awk -F ' ' '{print ($1 < $2)}')" -eq 1 ]
       then
           JFFS_LowFreeSpaceStatus="WARNING2"
       fi
       _JFFS_WarnLowFreeSpace_ "$jffsFreeSpaceHR"
   fi
   _WriteVarDefToJSFile_ "jffsAvailableSpaceLow" "$JFFS_LowFreeSpaceStatus"
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_UpdateDatabaseFileSizeInfo_()
{
   local databaseFileSize
   [ ! -d "$SCRIPT_STORAGE_DIR" ] && return 1

   _UpdateJFFS_FreeSpaceInfo_
   databaseFileSize="$(_GetFileSize_ "$SPEEDSTATS_DB" HRx)"
   _WriteVarDefToJSFile_ "sqlDatabaseFileSize" "$databaseFileSize"
}

##-------------------------------------##
## Added by Martinski W. [2025-Jun-04] ##
##-------------------------------------##
_SQLCheckDBLogFileSize_()
{
   if [ "$(_GetFileSize_ "$sqlDBLogFilePath")" -gt "$sqlDBLogFileSize" ]
   then
       cp -fp "$sqlDBLogFilePath" "${sqlDBLogFilePath}.BAK"
       echo -n > "$sqlDBLogFilePath"
   fi
}

_SQLGetDBLogTimeStamp_()
{ printf "[$(date +"$sqlDBLogDateTime")]" ; }

##----------------------------------------##
## Modified by Martinski W. [2025-Jul-20] ##
##----------------------------------------##
readonly errorMsgsRegExp="Parse error|Runtime error|Error:"
readonly corruptedBinExp="Illegal instruction|SQLite header and source version mismatch"
readonly sqlErrorsRegExp="($errorMsgsRegExp|$corruptedBinExp)"
readonly sqlLockedRegExp="(Parse|Runtime) error .*: database is locked"
readonly sqlCorruptedMsg="SQLite3 binary is likely corrupted. Remove and reinstall the Entware package."
##-----------------------------------------------------------------------
_ApplyDatabaseSQLCmds_()
{
    local errorCount=0  maxErrorCount=3  callFlag
    local triesCount=0  maxTriesCount=10  sqlErrorMsg
    local tempLogFilePath="/tmp/${SCRIPT_NAME}Stats_TMP_$$.LOG"
    local debgLogFilePath="/tmp/${SCRIPT_NAME}Stats_DEBUG_$$.LOG"
    local debgLogSQLcmds=false

    if [ $# -gt 1 ] && [ -n "$2" ]
    then callFlag="$2"
    else callFlag="err"
    fi

    resultStr=""
    foundError=false ; foundLocked=false
    rm -f "$tempLogFilePath" "$debgLogFilePath"

    while [ "$errorCount" -lt "$maxErrorCount" ] && \
          [ "$((triesCount++))" -lt "$maxTriesCount" ]
    do
        if "$SQLITE3_PATH" "$SPEEDSTATS_DB" < "$1" >> "$tempLogFilePath" 2>&1
        then foundError=false ; foundLocked=false ; break
        fi
        sqlErrorMsg="$(cat "$tempLogFilePath")"

        if echo "$sqlErrorMsg" | grep -qE "^$sqlErrorsRegExp"
        then
            if echo "$sqlErrorMsg" | grep -qE "^$sqlLockedRegExp"
            then
                foundLocked=true ; maxTriesCount=25
                echo -n > "$tempLogFilePath"  ##Clear for next error found##
                sleep 2 ; continue
            fi
            if echo "$sqlErrorMsg" | grep -qE "^($corruptedBinExp)"
            then  ## Corrupted SQLite3 Binary?? ##
                errorCount="$maxErrorCount"
                echo "$sqlCorruptedMsg" >> "$tempLogFilePath"
                Print_Output true "SQLite3 Fatal Error[$callFlag]: $sqlCorruptedMsg" "$CRIT"
            fi
            errorCount="$((errorCount + 1))"
            foundError=true ; foundLocked=false
            Print_Output true "SQLite3 Failure[$callFlag]: $sqlErrorMsg" "$ERR"
        fi

        if ! "$debgLogSQLcmds"
        then
           debgLogSQLcmds=true
           {
              echo "==========================================="
              echo "$(_SQLGetDBLogTimeStamp_) BEGIN [$callFlag]"
              echo "Database: $SPEEDSTATS_DB"
           } > "$debgLogFilePath"
        fi
        cat "$tempLogFilePath" >> "$debgLogFilePath"
        echo -n > "$tempLogFilePath"  ##Clear for next error found##
        [ "$triesCount" -ge "$maxTriesCount" ] && break
        [ "$errorCount" -ge "$maxErrorCount" ] && break
        sleep 1
    done

    if "$debgLogSQLcmds"
    then
       {
          echo "--------------------------------"
          cat "$1"
          echo "--------------------------------"
          echo "$(_SQLGetDBLogTimeStamp_) END [$callFlag]"
       } >> "$debgLogFilePath"
       cat "$debgLogFilePath" >> "$sqlDBLogFilePath"
    fi

    rm -f "$tempLogFilePath" "$debgLogFilePath"
    if "$foundError"
    then resultStr="reported error(s)."
    elif "$foundLocked"
    then resultStr="found database locked."
    else resultStr="completed successfully."
    fi
    if "$foundError" || "$foundLocked"
    then
        Print_Output true "SQLite process[$callFlag] ${resultStr}" "$ERR"
    fi
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_Optimize_Database_()
{
   renice 15 $$
   local foundError  foundLocked  resultStr  SQLTable  sqlProcSuccess

   Print_Output true "Running database analysis and optimization..." "$PASS"

   sqlProcSuccess=true
   local optIndx=0
   for dbtable in $FULL_IFACELIST
   do
       optIndx="$((optIndx + 1))"
       SQLTable="spdstats_$dbtable"
       {
          echo "PRAGMA temp_store=1;"
          echo "PRAGMA journal_mode=TRUNCATE;"
          echo "PRAGMA analysis_limit=0;"
          echo "PRAGMA cache_size=-20000;"
          echo "ANALYZE $SQLTable;"
          echo "VACUUM;"
       } > /tmp/spdMerlin-trim.sql
       _ApplyDatabaseSQLCmds_ /tmp/spdMerlin-trim.sql "opt$optIndx"
       rm -f /tmp/spdMerlin-trim.sql

       if "$foundError" || "$foundLocked"
       then
           sqlProcSuccess=false
           Print_Output true "Database [$SQLTable] analysis and optimization ${resultStr}" "$ERR"
       fi
   done

   "$sqlProcSuccess" && \
   Print_Output true "Database analysis and optimization completed successfully." "$PASS"

   renice 0 $$
}

##-------------------------------------##
## Added by Martinski W. [2025-Feb-28] ##
##-------------------------------------##
_Trim_Database_()
{
   renice 15 $$
   TZ="$(cat /etc/TZ)"
   export TZ
   timeNow="$(date +'%s')"

   local foundError  foundLocked  resultStr  SQLTable  sqlProcSuccess

   Print_Output true "Trimming records from database..." "$PASS"

   sqlProcSuccess=true
   local trmIndx=0
   for dbtable in $FULL_IFACELIST
   do
       trmIndx="$((trmIndx + 1))"
       SQLTable="spdstats_$dbtable"
       {
          echo "PRAGMA temp_store=1;"
          echo "PRAGMA journal_mode=TRUNCATE;"
          echo "PRAGMA cache_size=-20000;"
          echo "DELETE FROM [$SQLTable] WHERE [Timestamp] < strftime('%s',datetime($timeNow,'unixepoch','-$(DaysToKeep check) day'));"
       } > /tmp/spdMerlin-trim.sql
       _ApplyDatabaseSQLCmds_ /tmp/spdMerlin-trim.sql "trm$trmIndx"
       rm -f /tmp/spdMerlin-trim.sql

       if "$foundError" || "$foundLocked"
       then
           sqlProcSuccess=false
           Print_Output true "Database [$SQLTable] record trimming ${resultStr}" "$ERR"
       fi
   done

   "$sqlProcSuccess" && \
   Print_Output true "Database record trimming completed successfully." "$PASS"

   renice 0 $$
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jul-15] ##
##----------------------------------------##
Run_Speedtest()
{
	if [ ! -f /opt/bin/xargs ] && [ -x /opt/bin/opkg ]
	then
		Print_Output true "Installing findutils from Entware" "$PASS"
		opkg update
		opkg install findutils
	fi
	if [ -n "$PPID" ]
	then
		ps | grep -v grep | grep -v $$ | grep -v "$PPID" | grep -i "$SCRIPT_NAME_LOWER" | grep generate | awk '{print $1}' | xargs kill -9 >/dev/null 2>&1
	else
		ps | grep -v grep | grep -v $$ | grep -i "$SCRIPT_NAME_LOWER" | grep generate | awk '{print $1}' | xargs kill -9 >/dev/null 2>&1
	fi
	Create_Dirs
	Conf_Exists
	if [ "$(SpeedtestBinary check)" = "builtin" ]
	then
		echo "$BUILTIN_OOKLA_BINARY" > /tmp/spdmerlin-binary
	elif [ "$(SpeedtestBinary check)" = "external" ]
	then
		echo "$EXTERNL_OOKLA_BINARY" > /tmp/spdmerlin-binary
	fi
	Auto_Startup create 2>/dev/null
	if AutomaticMode check
	then Auto_Cron create 2>/dev/null
	else Auto_Cron delete 2>/dev/null
	fi
	Auto_ServiceEvent create 2>/dev/null
	Auto_OpenVPN_Event create 2>/dev/null
	Auto_WG_ClientEvent create 2>/dev/null
	Shortcut_Script create
	ScriptStorageLocation load
	Create_Symlinks

	mode="$1"
	if [ $# -lt 2 ] || [ -z "$2" ]
	then specificiface=""
	else specificiface="$2"
	fi
	speedtestServerIDx=""
	speedtestServerName=""
	MAXwaitTestSecs=120  #2 minutes#

	local stoppedQoS  nvramQoSenable  nvramQoStype
	local spdIndx  spdTestOK  verboseNUM  verboseARG
	local serverLine  serverIDno
	local IFACE_NAME  IFACE_LOWER  IFACE_IPv4A
	verboseNUM="$(_GetConfigParam_ VERBOSE_TEST 0)"
	if ! echo "$verboseNUM" | grep -qE "^[0-3]$"
	then verboseNUM=0
	fi

	PROC_NAME=""
	CONFIG_STRING=""
	LICENSE_STRING=""
	SPEEDTEST_BINARY=""
	if [ "$(SpeedtestBinary check)" = "builtin" ]
	then
		PROC_NAME="$BUILTIN_OOKLA_PROC"
		SPEEDTEST_BINARY="$BUILTIN_OOKLA_BINARY"
		CONFIG_STRING="-c $(_GetBuiltInSpeedTestConfigURL_)"
	elif [ "$(SpeedtestBinary check)" = "external" ]
	then
		PROC_NAME="$EXTERNL_OOKLA_PROC"
		SPEEDTEST_BINARY="$EXTERNL_OOKLA_BINARY"
		LICENSE_STRING="--accept-license --accept-gdpr"
	fi
	echo 'var spdteststatus = "InProgress";' > /tmp/detect_spdtest.js

	tmpfile=/tmp/spd-stats.txt
	resultfile=/tmp/spd-result.txt
	errorLogFile="/tmp/${SCRIPT_NAME}.DEBUG.LOG"
	spdTestDBGFile="/tmp/${SCRIPT_NAME}.DEBUG.txt"
	rm -f "$tmpfile" "$resultfile" "$errorLogFile"

	if [ -n "$(pidof "$PROC_NAME")" ]
	then killall -q "$PROC_NAME"
	fi

	if ! _HasRouterMoreThan256MBtotalRAM_ && ! Check_Swap
	then
		echo 'var spdteststatus = "NoSwap";' > /tmp/detect_spdtest.js
		Print_Output true "Total RAM is less than 512MB and SWAP file NOT detected. Exiting" "$CRIT"
		Clear_Lock
		return 1
	fi

	_WaitForSpeedTestProcess_()
	{
		sleep 2 ; speedTestSecs=0
		while [ -n "$(pidof "$PROC_NAME")" ] && \
		      [ "$speedTestSecs" -lt "$MAXwaitTestSecs" ]
		do speedTestSecs="$((speedTestSecs + 1))" ; sleep 1
		done
	}

	IFACELIST=""
	if [ -z "$specificiface" ]
	then
			while IFS='' read -r line || [ -n "$line" ]
			do
				if [ "$(echo "$line" | grep -c "#")" -eq 0 ]
				then
					IFACELIST="$IFACELIST $(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')"
				fi
			done < "$SCRIPT_INTERFACES_USER"
			IFACELIST="$(echo "$IFACELIST" | cut -c2-)"
	elif [ "$specificiface" = "All" ]
	then
			while IFS='' read -r line || [ -n "$line" ]
			do
				if [ "$(echo "$line" | grep -c "interface not up")" -eq 0 ]
				then
					IFACELIST="$IFACELIST $(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')"
				fi
			done < "$SCRIPT_INTERFACES_USER"
			IFACELIST="$(echo "$IFACELIST" | cut -c2-)"
	else
			IFACELIST="$specificiface"
	fi

	if [ -n "$IFACELIST" ]
	then
			stoppedQoS=false
			if [ "$(ExcludeFromQoS check)" = "true" ]
			then
				nvramQoStype="$(nvram get qos_type)"
				nvramQoSenable="$(nvram get qos_enable)"
				if [ "$nvramQoSenable" -eq 1 ] && [ "$nvramQoStype" -eq 1 ]
				then
					Print_Output true "Stopping QoS [Type: $nvramQoStype] for Speedtests..." "$WARN"
					for ACTION in -D -A
					do
						for proto in tcp udp
						do
							iptables "$ACTION" OUTPUT -p "$proto" -o "$(Get_Interface_From_Name WAN)" -j MARK --set-xmark 0x80000000/0xC0000000 2>/dev/null
							iptables "$ACTION" OUTPUT -p "$proto" -o tun1+ -j MARK --set-xmark 0x80000000/0xC0000000 2>/dev/null
							iptables -t mangle "$ACTION" OUTPUT -p "$proto" -o "$(Get_Interface_From_Name WAN)" -j MARK --set-xmark 0x80000000/0xC0000000 2>/dev/null
							iptables -t mangle "$ACTION" OUTPUT -p "$proto" -o tun1+ -j MARK --set-xmark 0x80000000/0xC0000000 2>/dev/null
						done
					done
					sleep 3 ; stoppedQoS=true
					Print_Output true "QoS [Type: $nvramQoStype] was stopped." "$WARN"
				##
				elif [ "$nvramQoSenable" -eq 1 ] && [ "$nvramQoStype" -ne 1 ] && [ -f /tmp/qos ]
				then
					Print_Output true "Stopping QoS [Type: $nvramQoStype] for Speedtests..." "$WARN"
					/tmp/qos stop >/dev/null 2>&1
					sleep 4 ; stoppedQoS=true
					Print_Output true "QoS [Type: $nvramQoStype] was stopped." "$WARN"
				##
				elif [ "$nvramQoSenable" -eq 0 ] && [ -f /jffs/addons/cake-qos/cake-qos ]
				then
					Print_Output true "Stopping CAKE QoS for Speedtests..." "$WARN"
					/jffs/addons/cake-qos/cake-qos stop >/dev/null 2>&1
					sleep 4 ; stoppedQoS=true
					Print_Output true "CAKE QoS was stopped." "$WARN"
				fi
			fi

			applyAutoBandWidth=false
			if [ "$mode" = "schedule" ] && [ "$(AutoBWEnable check)" = "true" ]
			then
				applyAutoBandWidth=true
			fi

			if [ "$verboseNUM" -eq 0 ]
			then verboseARG=""
			else verboseARG="$(printf "-%*s" "$((verboseNUM + 1))" ' ' | tr ' ' 'v')"
			fi
			spdIndx=0  spdTestOK=0

			for IFACE_NAME in $IFACELIST
			do
				IFACE_LOWER="$(Get_Interface_From_Name "$IFACE_NAME" | tr 'A-Z' 'a-z')"
				interface_UP=false
				if echo "$IFACE_NAME" | grep -q "^WGVPN"
				then 
				    if _Check_WG_ClientInterfaceUP_ "$IFACE_LOWER"
				    then interface_UP=true ; fi
				else
				    if _CheckNetClientInterfaceUP_ "$IFACE_LOWER"
				    then interface_UP=true ; fi
				fi

				if ! "$interface_UP"
				then
					Print_Output true "$IFACE_LOWER is not up, please check. Skipping speedtest for $IFACE_NAME" "$WARN"
					continue
				else
					IFACE_IPv4A=""  ##DO NOT SET##
					##OFF## IFACE_IPv4A="$(_Get_Interface_IPv4address_ "$IFACE_LOWER")"
					if [ "$mode" = "webui_user" ]; then
						mode="user"
					elif [ "$mode" = "webui_auto" ]; then
						mode="auto"
					elif [ "$mode" = "webui_onetime" ]; then
						mode="user"
					fi

					if [ "$mode" = "schedule" ]
					then
						if PreferredServer check "$IFACE_NAME"
						then
							speedtestServerIDx="$(PreferredServer list "$IFACE_NAME" | cut -f1 -d"|")"
							speedtestServerName="$(PreferredServer list "$IFACE_NAME" | cut -f2 -d"|")"
						else
							mode="auto"
						fi
					elif [ "$mode" = "onetime" ]
					then
						GenerateServerList "$IFACE_NAME" onetime
						if ! echo "$serverNum" | grep -qE "^(exit|ERROR)$"
						then
							speedtestServerIDx="$serverNum"
							speedtestServerName="$serverName"
						else
							Clear_Lock
							return 1
						fi
					elif [ "$mode" = "user" ]
					then
						speedtestServerIDx="$(PreferredServer list "$IFACE_NAME" | cut -f1 -d"|")"
						speedtestServerName="$(PreferredServer list "$IFACE_NAME" | cut -f2 -d"|")"
					fi

					echo 'var spdteststatus = "InProgress_'"$IFACE_NAME"'";' > /tmp/detect_spdtest.js
					printf '' > "$tmpfile" ; printf '' > "$errorLogFile"

					if [ "$mode" = "auto" ]
					then
						Print_Output true "Starting speedtest using auto-selected server for $IFACE_NAME [$IFACE_LOWER] interface. Please wait..." "$PASS"
						("$SPEEDTEST_BINARY" $verboseARG $CONFIG_STRING --interface="$IFACE_LOWER" --format="human-readable" --unit="Mbps" -p $LICENSE_STRING | tee "$tmpfile") 2>"$errorLogFile" &
						_WaitForSpeedTestProcess_

						if [ "$speedTestSecs" -lt "$MAXwaitTestSecs" ] && \
						   [ ! -s "$tmpfile" ] && [ -s "$errorLogFile" ] && [ -n "$IFACE_IPv4A" ]
						then
							printf '' > "$errorLogFile"
							("$SPEEDTEST_BINARY" $verboseARG $CONFIG_STRING --ip="$IFACE_IPv4A" --format="human-readable" --unit="Mbps" -p $LICENSE_STRING | tee "$tmpfile") 2>"$errorLogFile" &
							_WaitForSpeedTestProcess_
						fi
						if [ "$speedTestSecs" -ge "$MAXwaitTestSecs" ]
						then
							Print_Output true "Speedtest for $IFACE_NAME [$IFACE_LOWER] hung (> 2 mins), killing process" "$CRIT"
							killall -q "$PROC_NAME"
							if [ -s "$errorLogFile" ]
							then cat "$errorLogFile" ; echo
							fi
							continue
						fi
					else
						if [ "$speedtestServerIDx" -ne 0 ]
						then
							Print_Output true "Starting speedtest using $speedtestServerName for $IFACE_NAME [$IFACE_LOWER] interface. Please wait..." "$PASS"
							("$SPEEDTEST_BINARY" $verboseARG $CONFIG_STRING --interface="$IFACE_LOWER" --server-id="$speedtestServerIDx" --format="human-readable" --unit="Mbps" -p $LICENSE_STRING | tee "$tmpfile") 2>"$errorLogFile" &
							_WaitForSpeedTestProcess_

							if [ "$speedTestSecs" -lt "$MAXwaitTestSecs" ] && \
							   [ ! -s "$tmpfile" ] && [ -s "$errorLogFile" ] && [ -n "$IFACE_IPv4A" ]
							then
								printf '' > "$errorLogFile"
								("$SPEEDTEST_BINARY" $verboseARG $CONFIG_STRING --ip="$IFACE_IPv4A" --server-id="$speedtestServerIDx" --format="human-readable" --unit="Mbps" -p $LICENSE_STRING | tee "$tmpfile") 2>"$errorLogFile" &
								_WaitForSpeedTestProcess_
							fi
							if [ "$speedTestSecs" -ge "$MAXwaitTestSecs" ]
							then
								Print_Output true "Speedtest for $IFACE_NAME [$IFACE_LOWER] hung (> 2 mins), killing process" "$CRIT"
								killall -q "$PROC_NAME"
								if [ -s "$errorLogFile" ]
								then cat "$errorLogFile" ; echo
								fi
								continue
							fi
						else
							Print_Output true "Starting speedtest using auto-selected server for $IFACE_NAME [$IFACE_LOWER] interface. Please wait..." "$PASS"
							("$SPEEDTEST_BINARY" $verboseARG $CONFIG_STRING --interface="$IFACE_LOWER" --format="human-readable" --unit="Mbps" -p $LICENSE_STRING | tee "$tmpfile") 2>"$errorLogFile" &
							_WaitForSpeedTestProcess_

							if [ "$speedTestSecs" -lt "$MAXwaitTestSecs" ] && \
							   [ ! -s "$tmpfile" ] && [ -s "$errorLogFile" ] && [ -n "$IFACE_IPv4A" ]
							then
								printf '' > "$errorLogFile"
								("$SPEEDTEST_BINARY" $verboseARG $CONFIG_STRING --ip="$IFACE_IPv4A" --format="human-readable" --unit="Mbps" -p $LICENSE_STRING | tee "$tmpfile") 2>"$errorLogFile" &
								_WaitForSpeedTestProcess_
							fi
							if [ "$speedTestSecs" -ge "$MAXwaitTestSecs" ]
							then
								Print_Output true "Speedtest for $IFACE_NAME [$IFACE_LOWER] hung (> 2 mins), killing process" "$CRIT"
								killall -q "$PROC_NAME"
								if [ -s "$errorLogFile" ]
								then cat "$errorLogFile" ; echo
								fi
								continue
							fi
						fi
					fi

					if [ ! -s "$tmpfile" ] || [ -z "$(cat "$tmpfile")" ] || [ "$(grep -c 'FAILED' "$tmpfile")" -gt 0 ]
					then
						Print_Output true "ERROR running speedtest for $IFACE_NAME [$IFACE_LOWER] [No Results]" "$CRIT"
						if [ -s "$errorLogFile" ]
						then cat "$errorLogFile" ; echo
						fi
						continue
					fi

					ScriptStorageLocation load

					TZ="$(cat /etc/TZ)"
					export TZ

					timenow="$(date +'%s')"
					timenowfriendly="$(date +'%c')"

					serverLine="$(grep -E '[[:blank:]]+Server:[[:blank:]]+.*[[:blank:]]+[(]id(:| =)[[:blank:]]+[0-9]+[)]' "$tmpfile")"
					serverLine="$(echo "$serverLine" | sed 's/ *$//' | sed 's/^ *//' | tr -d '\r')"
					serverName="$(echo "$serverLine" | sed 's/^Server: *//' | sed 's/ *(id[: =]\+ [0-9]\+)$//')"
					serverIDno="$(echo "$serverLine" | grep -Eo '[(]id(:| =)[[:blank:]]+[0-9]+[)]' | awk -F' ' '{print $NF}' | tr -d ')')"

					## if-then-else block added to with Ookla output when buffer bloat has been added to the human readable output ##
					BUFFBLOAT="$(grep "Idle Latency:" "$tmpfile")"
					if [ -n "$BUFFBLOAT" ]
					then
						# Parse human readable output when buffer bloat data is included.#
						download="$(grep "Download:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $2}')"
						upload="$(grep "Upload:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $2}')"

						latency="$(grep "Idle Latency:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $3}')"
						jitter="$(grep "Idle Latency:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $6}' | tr -d 'ms,')"
						pktloss="$(grep "Packet Loss:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $3}' | tr -d '%')"
						resulturl="$(grep "Result URL:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $3}')"
						datadownload="$(grep "Download:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $6}')"
						dataupload="$(grep "Upload:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $6}')"

						datadownloadunit="$(grep "Download:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print substr($7,1,2)}')"
						datauploadunit="$(grep "Upload:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print substr($7,1,2)}')"
					else
						download="$(grep "Download:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $2}')"
						upload="$(grep "Upload:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $2}')"

						latency="$(grep "Latency:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $2}')"
						jitter="$(grep "Latency:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $4}' | tr -d '(')"
						pktloss="$(grep "Packet Loss:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $3}' | tr -d '%')"
						resulturl="$(grep "Result URL:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $3}')"
						datadownload="$(grep "Download:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $6}')"
						dataupload="$(grep "Upload:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print $6}')"

						datadownloadunit="$(grep "Download:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print substr($7,1,2)}')"
						datauploadunit="$(grep "Upload:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{print substr($7,1,2)}')"
					fi

					if [ -z "$download" ] || [ -z "$upload" ]      || \
					   [ -z "$serverName" ] || [ -z "$serverIDno" ] || \
					   [ -z "$datadownload" ] || [ -z "$dataupload" ]
					then
						cp -fp "$tmpfile" "$spdTestDBGFile"
						Print_Output true "ERROR running speedtest for $IFACE_NAME [$IFACE_LOWER] [Empty or Bad Values]" "$CRIT"
						if [ -s "$errorLogFile" ]
						then cat "$errorLogFile" ; echo
						fi
						continue
					fi

					! Validate_Bandwidth "$download" && download=0;
					! Validate_Bandwidth "$upload" && upload=0;
					! Validate_Bandwidth "$latency" && latency="null";
					! Validate_Bandwidth "$jitter" && jitter="null";
					! Validate_Bandwidth "$pktloss" && pktloss="null";
					! Validate_Bandwidth "$datadownload" && datadownload=0;
					! Validate_Bandwidth "$dataupload" && dataupload=0;

					if [ "$datadownloadunit" = "GB" ]
					then
						datadownload="$(echo "$datadownload" | awk '{printf ($1*1024)}')"
					elif [ "$datadownloadunit" = "kB" ] || [ "$datadownloadunit" = "KB" ]
					then
						datadownload="$(printf "%.4f" "$(echo "$datadownload" | awk '{printf ($1/1024)}')")"
					fi

					if [ "$datauploadunit" = "GB" ]
					then
						dataupload="$(echo "$dataupload" | awk '{printf ($1*1024)}')"
					elif [ "$datauploadunit" = "kB" ] || [ "$datauploadunit" = "KB" ]
					then
						dataupload="$(printf "%.4f" "$(echo "$dataupload" | awk '{printf ($1/1024)}')")"
					fi

					if [ "$(SpeedtestBinary check)" = "builtin" ]
					then
						curllatency="$latency"
						if [ "$curllatency" = "null" ]; then
							curllatency=0
						fi

						curlresult=$(curl -fsL  --retry 4 --retry-delay 5 -d "recommendedserverid=$serverIDno" \
-d "ping=$(echo "$curllatency" | awk '{printf("%.0f\n", $1);}')" \
-d "screenresolution=" \
-d "promo=" \
-d "download=$(echo "$download" | awk '{printf("%.0f\n", $1*1000);}')" \
-d "screendpi=" \
-d "upload=$(echo "$upload" | awk '{printf("%.0f\n", $1*1000);}')" \
-d "testmethod=http" \
-d "hash=$(printf "$(echo "$curllatency" | awk '{printf("%.0f\n", $1);}')-$(echo "$upload" | awk '{printf("%.0f\n", $1*1000);}')-$(echo "$download" | awk '{printf("%.0f\n", $1*1000);}')-297aae72" | md5sum | cut -f1 -d' ')" \
-d "touchscreen=none" \
-d "startmode=pingselect" \
-d "accuracy=1" \
-d "bytesreceived=$(echo "$datadownload" | awk '{printf("%.0f\n", $1*1024);}')" \
-d "bytessent=$(echo "$dataupload" | awk '{printf("%.0f\n", $1*1024);}')" \
-d "serverid=$serverIDno" \
-H "Referer: http://c.speedtest.net/flash/speedtest.swf" https://www.speedtest.net/api/api.php)

						resulturl="https://www.speedtest.net/result/$(echo "$curlresult" | cut -f2 -d'&' | cut -f2 -d'=')"
						printf " Result URL: %s\n" "$resulturl" | tee -a "$tmpfile"
					fi

					spdIndx="$((spdIndx + 1))"
					{
					   echo "PRAGMA temp_store=1;"
					   echo "PRAGMA journal_mode=TRUNCATE;"
					   echo "CREATE TABLE IF NOT EXISTS [spdstats_$IFACE_NAME] ([StatID] INTEGER PRIMARY KEY NOT NULL,[Timestamp] NUMERIC NOT NULL,[Download] REAL NOT NULL,[Upload] REAL NOT NULL,[Latency] REAL,[Jitter] REAL,[PktLoss] REAL,[ResultURL] TEXT,[DataDownload] REAL NOT NULL,[DataUpload] REAL NOT NULL,[ServerID] TEXT,[ServerName] TEXT);"
					} > /tmp/spdTest-stats.sql
					_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "spd1$spdIndx"

					STORERESULTURL="$(StoreResultURL check)"

					if [ "$STORERESULTURL" = "true" ]
					then
						{
						   echo "PRAGMA temp_store=1;"
						   echo "INSERT INTO spdstats_$IFACE_NAME ([Timestamp],[Download],[Upload],[Latency],[Jitter],[PktLoss],[ResultURL],[DataDownload],[DataUpload],[ServerID],[ServerName]) values($timenow,$download,$upload,$latency,$jitter,$pktloss,'$resulturl',$datadownload,$dataupload,$serverIDno,'$serverName');"
						} > /tmp/spdTest-stats.sql
					elif [ "$STORERESULTURL" = "false" ]
					then
						{
						   echo "PRAGMA temp_store=1;"
						   echo "INSERT INTO spdstats_$IFACE_NAME ([Timestamp],[Download],[Upload],[Latency],[Jitter],[PktLoss],[ResultURL],[DataDownload],[DataUpload],[ServerID],[ServerName]) values($timenow,$download,$upload,$latency,$jitter,$pktloss,'',$datadownload,$dataupload,$serverIDno,'$serverName');"
						} > /tmp/spdTest-stats.sql
					fi
					_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "spd2$spdIndx"

					spdtestresult1="$(grep "Download:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};'| awk '{$1=$1};1') - $(grep "Upload:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};'| awk '{$1=$1};1')"
					spdtestresult2="$(grep "Latency:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{$1=$1};1') - $(grep "Packet Loss:" "$tmpfile" | awk 'BEGIN { FS = "\r" } ;{print $NF};' | awk '{$1=$1};1')"

					printf "\n$(date +'%c')\n"
					Print_Output true "Speedtest results - $spdtestresult1" "$PASS"
					Print_Output true "Connection quality - $spdtestresult2" "$PASS"

					{
						printf "Speedtest result for %s [%s]\n\n" "$IFACE_NAME" "$(date +'%c')"
						printf "BANDWIDTH\n%s\n" "$spdtestresult1"
						printf "QUALITY\n%s\n\n" "$spdtestresult2"
						grep "Result URL" "$tmpfile" | awk '{$1=$1};1'
						printf "\n\n\n"
					} >> "$resultfile"

					spdTestOK="$((spdTestOK + 1))"
					extStats="/jffs/addons/extstats.d/mod_spdstats.sh"
					if [ -f "$extStats" ]; then
						sh "$extStats" ext "$download" "$upload"
					fi
				fi
			done

			if [ "$stoppedQoS" = "true" ]
			then
				nvramQoStype="$(nvram get qos_type)"
				nvramQoSenable="$(nvram get qos_enable)"
				if [ "$nvramQoSenable" -eq 1 ] && [ "$nvramQoStype" -eq 1 ]
				then
					Print_Output true "Restarting QoS [Type: $nvramQoStype]..." "$WARN"
					for proto in tcp udp
					do
						iptables -D OUTPUT -p "$proto" -o "$(Get_Interface_From_Name WAN)" -j MARK --set-xmark 0x80000000/0xC0000000 2>/dev/null
						iptables -D OUTPUT -p "$proto" -o tun1+ -j MARK --set-xmark 0x80000000/0xC0000000 2>/dev/null
						iptables -t mangle -D OUTPUT -p "$proto" -o "$(Get_Interface_From_Name WAN)" -j MARK --set-xmark 0x80000000/0xC0000000 2>/dev/null
						iptables -t mangle -D OUTPUT -p "$proto" -o tun1+ -j MARK --set-xmark 0x80000000/0xC0000000 2>/dev/null
					done
					sleep 2 ; stoppedQoS=false
					Print_Output true "QoS [Type: $nvramQoStype] was restarted." "$WARN"
				##
				elif [ "$nvramQoSenable" -eq 1 ] && [ "$nvramQoStype" -ne 1 ] && [ -f /tmp/qos ]
				then
					Print_Output true "Restarting QoS [Type: $nvramQoStype]..." "$WARN"
					/tmp/qos start >/dev/null 2>&1
					sleep 3 ; stoppedQoS=false
					Print_Output true "QoS [Type: $nvramQoStype] was restarted." "$WARN"
				##
				elif [ "$nvramQoSenable" -eq 0 ] && [ -f /jffs/addons/cake-qos/cake-qos ]
				then
					Print_Output true "Restarting CAKE QoS..." "$WARN"
					/jffs/addons/cake-qos/cake-qos start >/dev/null 2>&1
					sleep 3 ; stoppedQoS=false
					Print_Output true "CAKE QoS was restarted." "$WARN"
				fi
			fi

			if [ "$spdTestOK" -gt 0 ]
			then
				echo 'var spdteststatus = "GenerateCSV";' > /tmp/detect_spdtest.js
				Print_Output true "Retrieving data for WebUI charts..." "$PASS"
				Generate_CSVs

				echo "Stats last updated: $timenowfriendly" > /tmp/spdstatstitle.txt
				WriteStats_ToJS /tmp/spdstatstitle.txt "$SCRIPT_STORAGE_DIR/spdtitletext.js" SetSPDStatsTitle statstitle

				if [ "$applyAutoBandWidth" = "true" ]
				then Menu_AutoBandWidth_Update
				fi
				echo 'var spdteststatus = "Done";' > /tmp/detect_spdtest.js
			else
				echo 'var spdteststatus = "Error";' > /tmp/detect_spdtest.js
				Print_Output true "Speedtest failed." "$CRIT"
			fi

			_UpdateDatabaseFileSizeInfo_

			rm -f "$tmpfile" /tmp/spdstatstitle.txt
			Clear_Lock
	else
			echo 'var spdteststatus = "Error";' > /tmp/detect_spdtest.js
			Print_Output true "No interfaces enabled. Exiting" "$CRIT"
			Clear_Lock
			return 1
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jul-11] ##
##----------------------------------------##
Run_Speedtest_WebUI()
{
	local spdTestStr  spdTestMode  spdTestServer  spdTestServerList

	spdTestStr="$(echo "$1" | sed "s/${SCRIPT_NAME_LOWER}spdtest_//;s/%/ /g")";
	spdTestMode="webui_$(echo "$spdTestStr" | cut -f1 -d'_')";
	spdifacename="$(echo "$spdTestStr" | cut -f2 -d'_')";

	cp -a "$SCRIPT_CONF" "${SCRIPT_CONF}.bak"

	if [ "$spdTestMode" = "webui_onetime" ]
	then
		spdTestServerList="$(echo "$spdTestStr" | cut -f3 -d'_')";
		if [ "$spdifacename" = "All" ]
		then
			IFACELIST=""
			while IFS='' read -r line || [ -n "$line" ]
			do
				if [ "$(echo "$line" | grep -c "interface not up")" -eq 0 ]
				then
					IFACELIST="$IFACELIST $(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')"
				fi
			done < "$SCRIPT_INTERFACES_USER"
			IFACELIST="$(echo "$IFACELIST" | cut -c2-)"

			COUNT=1
			for IFACE_NAME in $IFACELIST
			do
				spdTestServer="$(grep -m1 "^$(echo "$spdTestServerList" | cut -f"$COUNT" -d'-')|" /tmp/spdmerlin_manual_serverlist.txt)"
				PreferredServer setserver "PREFERREDSERVER_$IFACE_NAME" "$spdTestServer"
				COUNT="$((COUNT + 1))"
			done
		else
			spdTestServer="$(grep -m1 "^${spdTestServerList}|" /tmp/spdmerlin_manual_serverlist.txt)"
			PreferredServer setserver "PREFERREDSERVER_$spdifacename" "$spdTestServer"
		fi
	fi

	sleep 1
	Run_Speedtest "$spdTestMode" "$spdifacename"
	cp -a "${SCRIPT_CONF}.bak" "$SCRIPT_CONF"
}

##-------------------------------------##
## Added by Martinski W. [2025-Jun-02] ##
##-------------------------------------##
_FindTableColumnTextInDatabase_()
{
   if [ $# -lt 3 ] || [ -z "$1" ] || [ -z "$2" ] || [ -z "$3" ]
   then return 1 ; fi

   local retCode
   local IFACE_ID="$1"
   local tableInfoFileSQL="/tmp/spdstats-tableinfo.sql"
   local tableInfoFileLST="/tmp/spdstats-tableinfo.lst"
   local foundError  foundLocked  resultStr  sqlProcSuccess

   rm -f "$tableInfoFileLST"
   sqlProcSuccess=true
   {
      echo ".mode list"
      echo ".headers off"
      echo ".separator '|'"
      echo ".output $tableInfoFileLST"
      echo "PRAGMA temp_store=1;"
      echo "PRAGMA cache_size=-20000;"
      echo "PRAGMA table_info(spdstats_${IFACE_ID});"
   } > "$tableInfoFileSQL"
   _ApplyDatabaseSQLCmds_ "$tableInfoFileSQL" "ftc$3"

   if "$foundError" || "$foundLocked" || [ ! -s "$tableInfoFileLST" ]
   then sqlProcSuccess=false ; fi

   if "$sqlProcSuccess" && grep -q "|${2}|TEXT|" "$tableInfoFileLST"
   then
       retCode=0
   else
       retCode=1
   fi

   rm -f "$tableInfoFileSQL" "$tableInfoFileLST"
   return "$retCode"
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-11] ##
##----------------------------------------##
Process_Upgrade()
{
	local foundError  foundLocked  resultStr  doUpdateDB=false

	if [ ! -x "$EXTERNL_OOKLA_BINARY" ]
	then
		rm -f "${OOKLA_DIR}"/*
		Download_File "${SCRIPT_REPO}/$ARCH.tar.gz" "${OOKLA_DIR}/$ARCH.tar.gz"
		tar -xzf "${OOKLA_DIR}/$ARCH.tar.gz" -C "$OOKLA_DIR"
		rm -f "${OOKLA_DIR}/$ARCH.tar.gz"
		chmod 0755 "$EXTERNL_OOKLA_BINARY"
        chown "${theUserName}:root" "${OOKLA_DIR}"/*
		spdTestVer="$(_GetExternalSpeedTestBinVersion_)"
		Print_Output true "Ookla Speedtest CLI $spdTestVer version was downloaded." "$PASS"
	fi
	rm -f "$SCRIPT_STORAGE_DIR/spdjs.js"
	rm -f "$SCRIPT_STORAGE_DIR/.tableupgraded"*

	if [ ! -f "$SCRIPT_DIR/README.md" ]; then
		Update_File README.md
	fi
	if [ ! -f "$SCRIPT_DIR/LICENSE" ]; then
		Update_File LICENSE
	fi
	if [ "$(AutoBWEnable check)" = "true" ]
	then
		if [ "$(ExcludeFromQoS check)" = "false" ]
		then
			Print_Output false "Enabling \"Exclude from QoS\" since it's required to enable AutoBW." "$WARN"
			ExcludeFromQoS enable
		fi
	fi

	local prcIndx=0
	for IFACE_NAME in $FULL_IFACELIST
	do
		prcIndx="$((prcIndx + 1))"
		{
		   echo "PRAGMA temp_store=1;"
		   echo "PRAGMA journal_mode=TRUNCATE;"
		   echo "CREATE TABLE IF NOT EXISTS [spdstats_$IFACE_NAME] ([StatID] INTEGER PRIMARY KEY NOT NULL,[Timestamp] NUMERIC NOT NULL,[Download] REAL NOT NULL,[Upload] REAL NOT NULL,[Latency] REAL,[Jitter] REAL,[PktLoss] REAL,[ResultURL] TEXT,[DataDownload] REAL NOT NULL,[DataUpload] REAL NOT NULL,[ServerID] TEXT,[ServerName] TEXT);"
		} > /tmp/spdstats-upgrade.sql
		_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc01$prcIndx"
		if ! "$foundError" && ! "$foundLocked" ; then doUpdateDB=true ; fi
	done

	if [ ! -f "$SCRIPT_STORAGE_DIR/.databaseupgraded" ]
	then
		renice 15 $$
		Print_Output true "Upgrading database - Please wait..." "$PASS"

		prcIndx=0
		for IFACE_NAME in $FULL_IFACELIST
		do
			prcIndx="$((prcIndx + 1))"
			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_download ON spdstats_${IFACE_NAME} (Timestamp,Download);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc02$prcIndx"

			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_upload ON spdstats_${IFACE_NAME} (Timestamp,Upload);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc03$prcIndx"

			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_latency ON spdstats_${IFACE_NAME} (Timestamp,Latency);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc04$prcIndx"

			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_jitter ON spdstats_${IFACE_NAME} (Timestamp,Jitter);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc05$prcIndx"

			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_pktloss ON spdstats_${IFACE_NAME} (Timestamp,PktLoss);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc06$prcIndx"

			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_resulturl ON spdstats_${IFACE_NAME} (Timestamp,ResultURL collate nocase);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc07$prcIndx"

			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_datadownload ON spdstats_${IFACE_NAME} (Timestamp,DataDownload);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc08$prcIndx"

			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_datadownload ON spdstats_${IFACE_NAME} (Timestamp,DataUpload);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc09$prcIndx"

			if ! _FindTableColumnTextInDatabase_ "$IFACE_NAME" "ServerID" "10$prcIndx"
			then
				{
				   echo "PRAGMA temp_store=1;"
				   echo "PRAGMA cache_size=-20000;"
				   echo "ALTER TABLE spdstats_${IFACE_NAME} ADD COLUMN [ServerID] TEXT"
				} > /tmp/spdstats-upgrade.sql
				_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc10$prcIndx"
			fi

			if ! _FindTableColumnTextInDatabase_ "$IFACE_NAME" "ServerName" "11$prcIndx"
			then
				{
				   echo "PRAGMA temp_store=1;"
				   echo "PRAGMA cache_size=-20000;"
				   echo "ALTER TABLE spdstats_${IFACE_NAME} ADD COLUMN [ServerName] TEXT"
				} > /tmp/spdstats-upgrade.sql
				_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc11$prcIndx"
			fi

			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_serverid ON spdstats_${IFACE_NAME} (Timestamp,ServerID);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc12$prcIndx"

			{
			   echo "PRAGMA temp_store=1;"
			   echo "PRAGMA cache_size=-20000;"
			   echo "CREATE INDEX IF NOT EXISTS idx_${IFACE_NAME}_servername ON spdstats_${IFACE_NAME} (Timestamp,ServerName collate nocase);"
			} > /tmp/spdstats-upgrade.sql
			_ApplyDatabaseSQLCmds_ /tmp/spdstats-upgrade.sql "prc13$prcIndx"

			Generate_LastXResults "$IFACE_NAME" "$prcIndx"
		done

		touch "$SCRIPT_STORAGE_DIR/.databaseupgraded"
		Generate_CSVs
		Print_Output true "Database ready, continuing..." "$PASS"
		renice 0 $$
		doUpdateDB=true
	fi

	if [ ! -f "$SCRIPT_STORAGE_DIR/spdtitletext.js" ]
	then
		doUpdateDB=true
		echo "Stats last updated: Not yet updated" > /tmp/spdstatstitle.txt
		WriteStats_ToJS /tmp/spdstatstitle.txt "$SCRIPT_STORAGE_DIR/spdtitletext.js" SetSPDStatsTitle statstitle
	fi

	rm -f /tmp/spdstats-upgrade.sql
	"$doUpdateDB" && _UpdateDatabaseFileSizeInfo_
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-20] ##
##----------------------------------------##
Generate_LastXResults()
{
	local foundError  foundLocked  resultStr  sqlProcSuccess

	for IFACE_NAME in $FULL_IFACELIST;
    do
		rm -f "$SCRIPT_STORAGE_DIR/lastx_${IFACE_NAME}.htm"
	done

	rm -f /tmp/spdMerlin-lastx.csv
	sqlProcSuccess=true
	local glxIndx=0
	if [ $# -gt 1 ] && [ -n "$2" ] ; then glxIndx="$2" ; fi

	{
	    echo ".mode csv"
	    echo ".output /tmp/spdMerlin-lastx.csv"
	    echo "PRAGMA temp_store=1;"
	    echo "SELECT [Timestamp],"
	    echo "printf('%.2f', Download) AS DownloadValue,"
	    echo "printf('%.2f', Upload) AS UploadValue,"
	    echo "printf('%.2f', Latency) AS LatencyValue,"
	    echo "printf('%.2f', Jitter) AS JitterValue,"
	    echo "[PktLoss],[DataDownload],[DataUpload],[ResultURL],[ServerID],[ServerName]"
	    echo "FROM spdstats_$1 ORDER BY [Timestamp] DESC LIMIT $(LastXResults check);"
	} > /tmp/spdMerlin-lastx.sql
	_ApplyDatabaseSQLCmds_ /tmp/spdMerlin-lastx.sql "glx$glxIndx"
	rm -f /tmp/spdMerlin-lastx.sql

	if "$foundError" || "$foundLocked" || [ ! -f /tmp/spdMerlin-lastx.csv ]
	then
		sqlProcSuccess=false
		Print_Output true "**ERROR**: Generate Last X Results Failed" "$ERR"
	fi

	if "$sqlProcSuccess"
	then
		sed -i 's/,,/,null,/g;s/"//g;' /tmp/spdMerlin-lastx.csv
		mv -f /tmp/spdMerlin-lastx.csv "$SCRIPT_STORAGE_DIR/lastx_${1}.csv"
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Feb-28] ##
##----------------------------------------##
Generate_CSVs()
{
    local gnrIndx1=0  gnrIndx2=0

	Process_Upgrade
	renice 15 $$

	OUTPUTTIMEMODE="$(OutputTimeMode check)"
	STORERESULTURL="$(StoreResultURL check)"
	IFACELIST=""

	while IFS='' read -r line || [ -n "$line" ]
	do
		IFACELIST="$IFACELIST $(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')"
	done < "$SCRIPT_INTERFACES_USER"
	IFACELIST="$(echo "$IFACELIST" | cut -c2-)"

	if [ "$IFACELIST" != "" ]
	then
        gnrIndx1=0
		for IFACE_NAME in $IFACELIST
		do
			gnrIndx1="$((gnrIndx1 + 1))"
			IFACE="$(Get_Interface_From_Name "$IFACE_NAME")"

			TZ="$(cat /etc/TZ)"
			export TZ

			timenow="$(date +'%s')"
			timenowfriendly="$(date +'%c')"

			metricList="Download Upload Latency Jitter PktLoss" # DataDownload DataUpload"
			gnrIndx2=0

			for metric in $metricList
			do
				gnrIndx2="$((gnrIndx2 + 1))"
				{
				   echo ".mode csv"
				   echo ".headers off"
				   echo ".output $CSV_OUTPUT_DIR/${metric}_raw_daily_$IFACE_NAME.tmp"
				   echo "PRAGMA temp_store=1;"
				   echo "SELECT '$metric' Metric,[Timestamp] Time,[$metric] Value FROM spdstats_$IFACE_NAME WHERE ([Timestamp] >= strftime('%s',datetime($timenow,'unixepoch','-1 day'))) ORDER BY [Timestamp] DESC;"
				} > /tmp/spdTest-stats.sql
				_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "gnr1${gnrIndx1}${gnrIndx2}"

				{
				   echo ".mode csv"
				   echo ".headers off"
				   echo ".output $CSV_OUTPUT_DIR/${metric}_raw_weekly_$IFACE_NAME.tmp"
				   echo "PRAGMA temp_store=1;"
				   echo "SELECT '$metric' Metric,[Timestamp] Time,[$metric] Value FROM spdstats_$IFACE_NAME WHERE ([Timestamp] >= strftime('%s',datetime($timenow,'unixepoch','-7 day'))) ORDER BY [Timestamp] DESC;"
				} > /tmp/spdTest-stats.sql
				_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "gnr2${gnrIndx1}${gnrIndx2}"

				{
				   echo ".mode csv"
				   echo ".headers off"
				   echo ".output $CSV_OUTPUT_DIR/${metric}_raw_monthly_$IFACE_NAME.tmp"
				   echo "PRAGMA temp_store=1;"
				   echo "SELECT '$metric' Metric,[Timestamp] Time,[$metric] Value FROM spdstats_$IFACE_NAME WHERE ([Timestamp] >= strftime('%s',datetime($timenow,'unixepoch','-30 day'))) ORDER BY [Timestamp] DESC;"
				} > /tmp/spdTest-stats.sql
				_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "gnr3${gnrIndx1}${gnrIndx2}"

				WriteSql_ToFile "$metric" "spdstats_$IFACE_NAME" 1 1 "$CSV_OUTPUT_DIR/${metric}_hour" daily "$IFACE_NAME" /tmp/spdTest-stats.sql "$timenow"
				_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "gnr4${gnrIndx1}${gnrIndx2}"

				WriteSql_ToFile "$metric" "spdstats_$IFACE_NAME" 1 7 "$CSV_OUTPUT_DIR/${metric}_hour" weekly "$IFACE_NAME" /tmp/spdTest-stats.sql "$timenow"
				_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "gnr5${gnrIndx1}${gnrIndx2}"

				WriteSql_ToFile "$metric" "spdstats_$IFACE_NAME" 1 30 "$CSV_OUTPUT_DIR/${metric}_hour" monthly "$IFACE_NAME" /tmp/spdTest-stats.sql "$timenow"
				_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "gnr6${gnrIndx1}${gnrIndx2}"

				WriteSql_ToFile "$metric" "spdstats_$IFACE_NAME" 24 1 "$CSV_OUTPUT_DIR/${metric}_day" daily "$IFACE_NAME" /tmp/spdTest-stats.sql "$timenow"
				_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "gnr7${gnrIndx1}${gnrIndx2}"

				WriteSql_ToFile "$metric" "spdstats_$IFACE_NAME" 24 7 "$CSV_OUTPUT_DIR/${metric}_day" weekly "$IFACE_NAME" /tmp/spdTest-stats.sql "$timenow"
				_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "gnr8${gnrIndx1}${gnrIndx2}"

				WriteSql_ToFile "$metric" "spdstats_$IFACE_NAME" 24 30 "$CSV_OUTPUT_DIR/${metric}_day" monthly "$IFACE_NAME" /tmp/spdTest-stats.sql "$timenow"
				_ApplyDatabaseSQLCmds_ /tmp/spdTest-stats.sql "gnr9${gnrIndx1}${gnrIndx2}"
			done

			periodfilelist="raw hour day"

			for periodfile in $periodfilelist
			do
				cat "$CSV_OUTPUT_DIR/Download_${periodfile}_daily_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/Upload_${periodfile}_daily_${IFACE_NAME}.tmp" > "$CSV_OUTPUT_DIR/Combined_${periodfile}_daily_${IFACE_NAME}.htm" 2> /dev/null
				cat "$CSV_OUTPUT_DIR/Download_${periodfile}_weekly_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/Upload_${periodfile}_weekly_${IFACE_NAME}.tmp" > "$CSV_OUTPUT_DIR/Combined_${periodfile}_weekly_${IFACE_NAME}.htm" 2> /dev/null
				cat "$CSV_OUTPUT_DIR/Download_${periodfile}_monthly_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/Upload_${periodfile}_monthly_${IFACE_NAME}.tmp" > "$CSV_OUTPUT_DIR/Combined_${periodfile}_monthly_${IFACE_NAME}.htm" 2> /dev/null
				
				cat "$CSV_OUTPUT_DIR/Latency_${periodfile}_daily_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/Jitter_${periodfile}_daily_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/PktLoss_${periodfile}_daily_${IFACE_NAME}.tmp" > "$CSV_OUTPUT_DIR/Quality_${periodfile}_daily_${IFACE_NAME}.htm" 2> /dev/null
				cat "$CSV_OUTPUT_DIR/Latency_${periodfile}_weekly_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/Jitter_${periodfile}_weekly_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/PktLoss_${periodfile}_weekly_${IFACE_NAME}.tmp" > "$CSV_OUTPUT_DIR/Quality_${periodfile}_weekly_${IFACE_NAME}.htm" 2> /dev/null
				cat "$CSV_OUTPUT_DIR/Latency_${periodfile}_monthly_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/Jitter_${periodfile}_monthly_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/PktLoss_${periodfile}_monthly_${IFACE_NAME}.tmp" > "$CSV_OUTPUT_DIR/Quality_${periodfile}_monthly_${IFACE_NAME}.htm" 2> /dev/null
				
				#cat "$CSV_OUTPUT_DIR/DataDownload_${periodfile}_daily_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/DataUpload_${periodfile}_daily_${IFACE_NAME}.tmp" > "$CSV_OUTPUT_DIR/DataUsage_${periodfile}_daily_${IFACE_NAME}.htm" 2> /dev/null
				#cat "$CSV_OUTPUT_DIR/DataDownload_${periodfile}_weekly_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/DataUpload_${periodfile}_weekly_${IFACE_NAME}.tmp" > "$CSV_OUTPUT_DIR/DataUsage_${periodfile}_weekly_${IFACE_NAME}.htm" 2> /dev/null
				#cat "$CSV_OUTPUT_DIR/DataDownload_${periodfile}_monthly_${IFACE_NAME}.tmp" "$CSV_OUTPUT_DIR/DataUpload_${periodfile}_monthly_${IFACE_NAME}.tmp" > "$CSV_OUTPUT_DIR/DataUsage_${periodfile}_monthly_${IFACE_NAME}.htm" 2> /dev/null
			done

			csvlist="Combined Quality" # DataUsage"
			for csvfile in $csvlist
			do
				rm -f "$CSV_OUTPUT_DIR/${csvfile}daily_${IFACE_NAME}.htm"
				rm -f "$CSV_OUTPUT_DIR/${csvfile}weekly_${IFACE_NAME}.htm"
				rm -f "$CSV_OUTPUT_DIR/${csvfile}monthly_${IFACE_NAME}.htm"
				for periodfile in $periodfilelist
				do
					sed -i '1i Metric,Time,Value' "$CSV_OUTPUT_DIR/${csvfile}_${periodfile}_daily_${IFACE_NAME}.htm"
					sed -i '1i Metric,Time,Value' "$CSV_OUTPUT_DIR/${csvfile}_${periodfile}_weekly_${IFACE_NAME}.htm"
					sed -i '1i Metric,Time,Value' "$CSV_OUTPUT_DIR/${csvfile}_${periodfile}_monthly_${IFACE_NAME}.htm"
				done
			done

			INCLUDEURL=""
			if [ "$STORERESULTURL" = "true" ]; then
				INCLUDEURL=",[ResultURL]"
			fi

			{
			   echo ".mode csv"
			   echo ".headers on"
			   echo ".output $CSV_OUTPUT_DIR/CompleteResults_${IFACE_NAME}.htm"
			   echo "PRAGMA temp_store=1;"
			   echo "SELECT [Timestamp],[Download],[Upload],[Latency],[Jitter],[PktLoss]$INCLUDEURL,[DataDownload],[DataUpload],[ServerID],[ServerName] FROM spdstats_$IFACE_NAME WHERE ([Timestamp] >= strftime('%s',datetime($timenow,'unixepoch','-$(DaysToKeep check) day'))) ORDER BY [Timestamp] DESC;"
			} > /tmp/spd-complete.sql
			_ApplyDatabaseSQLCmds_ /tmp/spd-complete.sql "gnr10$gnrIndx1"

			rm -f /tmp/spd-complete.sql
			rm -f "$CSV_OUTPUT_DIR/Download"*
			rm -f "$CSV_OUTPUT_DIR/Upload"*
			rm -f "$CSV_OUTPUT_DIR/Latency"*
			rm -f "$CSV_OUTPUT_DIR/Jitter"*
			rm -f "$CSV_OUTPUT_DIR/PktLoss"*
			rm -f "$CSV_OUTPUT_DIR/DataDownload"*
			rm -f "$CSV_OUTPUT_DIR/DataUpload"*

			Generate_LastXResults "$IFACE_NAME" "$gnrIndx1"
			rm -f /tmp/spdTest-stats.sql
		done

		dos2unix "$CSV_OUTPUT_DIR/"*.htm

		tmpOutputDir="/tmp/${SCRIPT_NAME_LOWER}results"
		mkdir -p "$tmpOutputDir"
		mv -f "$CSV_OUTPUT_DIR/CompleteResults"*.htm "$tmpOutputDir/."

		if [ "$OUTPUTTIMEMODE" = "unix" ]
		then
			find "$tmpOutputDir/" -name '*.htm' -exec sh -c 'i="$1"; mv -- "$i" "${i%.htm}.csv"' _ {} \;
		elif [ "$OUTPUTTIMEMODE" = "non-unix" ]
		then
			for i in "$tmpOutputDir/"*".htm"; do
				awk -F"," 'NR==1 {OFS=","; print} NR>1 {OFS=","; $1=strftime("%Y-%m-%d %H:%M:%S", $1); print }' "$i" > "$i.out"
			done

			find "$tmpOutputDir/" -name '*.htm.out' -exec sh -c 'i="$1"; mv -- "$i" "${i%.htm.out}.csv"' _ {} \;
			rm -f "$tmpOutputDir/"*.htm
		fi

		if [ ! -f /opt/bin/7za ] && [ -x /opt/bin/opkg ]
		then
			opkg update
			opkg install p7zip
		fi
		/opt/bin/7za a -y -bsp0 -bso0 -tzip "/tmp/${SCRIPT_NAME_LOWER}data.zip" "$tmpOutputDir/*"
		mv -f "/tmp/${SCRIPT_NAME_LOWER}data.zip" "$CSV_OUTPUT_DIR"
		rm -rf "$tmpOutputDir"
	fi
	renice 0 $$
}

##----------------------------------------##
## Modified by Martinski W. [2025-Feb-28] ##
##----------------------------------------##
Reset_DB()
{
	SIZEAVAIL="$(df -kP "$SCRIPT_STORAGE_DIR" | awk -F ' ' '{print $4}' | tail -n 1)"
	SIZEDB="$(ls -l "$SPEEDSTATS_DB" | awk -F ' ' '{print $5}')"
	SIZEAVAIL="$(echo "$SIZEAVAIL" | awk '{printf("%s", $1 * 1024);}')"

	if [ "$(echo "$SIZEAVAIL $SIZEDB" | awk -F ' ' '{print ($1 < $2)}')" -eq 1 ]
	then
		Print_Output true "Database size exceeds available space. $(ls -lh "$SPEEDSTATS_DB" | awk '{print $5}')B is required to create backup." "$ERR"
		return 1
	else
		Print_Output true "Sufficient free space to back up database, proceeding..." "$PASS"
		if ! cp -a "$SPEEDSTATS_DB" "${SPEEDSTATS_DB}.bak"
		then
			Print_Output true "Database backup failed, please check storage device" "$WARN"
		fi
		Print_Output false "Please wait..." "$PASS"

		local rstIndx=0
		for dbtable in $FULL_IFACELIST
		do
			{
			   echo "PRAGMA temp_store=1;"
			   echo "DELETE FROM [spdstats_$dbtable];"
			} > /tmp/spdTest-reset.sql
			rstIndx="$((rstIndx + 1))"
			_ApplyDatabaseSQLCmds_ /tmp/spdTest-reset.sql "rst${rstIndx}"
			rm -f /tmp/spdTest-reset.sql
		done

		## Clear/Reset all CSV files ##
		Generate_CSVs

		## Show "reset" messages on webGUI ##
		timeDateNow="$(/bin/date +"%c")"
		extraJScode='databaseResetDone += 1;'
		echo "Resetting stats: $timeDateNow" > /tmp/spdstatstitle.txt
		WriteStats_ToJS /tmp/spdstatstitle.txt "$SCRIPT_STORAGE_DIR/spdtitletext.js" SetSPDStatsTitle statstitle "$extraJScode"
		rm -f /tmp/spdstatstitle.txt
		sleep 2
		Print_Output true "Database reset complete" "$WARN"
		{
		   sleep 4
		   _UpdateDatabaseFileSizeInfo_
		   timeDateNow="$(/bin/date +"%c")"
		   extraJScode='databaseResetDone = 0;'
		   echo "Stats were reset: $timeDateNow" > /tmp/spdstatstitle.txt
		   WriteStats_ToJS /tmp/spdstatstitle.txt "$SCRIPT_STORAGE_DIR/spdtitletext.js" SetSPDStatsTitle statstitle "$extraJScode"
		   rm -f /tmp/spdstatstitle.txt
		} &
	fi
}

Shortcut_Script()
{
	case $1 in
		create)
			if [ -d /opt/bin ] && [ ! -f "/opt/bin/$SCRIPT_NAME_LOWER" ] && \
			   [ -f "/jffs/scripts/$SCRIPT_NAME_LOWER" ]
			then
				ln -s "/jffs/scripts/$SCRIPT_NAME_LOWER" /opt/bin
				chmod 0755 "/opt/bin/$SCRIPT_NAME_LOWER"
			fi
		;;
		delete)
			if [ -f "/opt/bin/$SCRIPT_NAME_LOWER" ]; then
				rm -f "/opt/bin/$SCRIPT_NAME_LOWER"
			fi
		;;
	esac
}

PressEnter()
{
	while true
	do
		printf "Press <Enter> key to continue..."
		read -rs key
		case "$key" in
			*) break ;;
		esac
	done
	return 0
}

##-------------------------------------##
## Added by Martinski W. [2025-Sep-06] ##
##-------------------------------------##
_CenterTextStr_()
{
    if [ $# -lt 2 ] || [ -z "$1" ] || [ -z "$2" ] || \
       ! echo "$2" | grep -qE "^[1-9][0-9]+$"
    then echo ; return 1
    fi
    local stringLen="${#1}"
    local space1Len="$((($2 - stringLen)/2))"
    local space2Len="$space1Len"
    local totalLen="$((space1Len + stringLen + space2Len))"

    if [ "$totalLen" -lt "$2" ]
    then space2Len="$((space2Len + 1))"
    elif [ "$totalLen" -gt "$2" ]
    then space1Len="$((space1Len - 1))"
    fi
    if [ "$space1Len" -gt 0 ] && [ "$space2Len" -gt 0 ]
    then printf "%*s%s%*s" "$space1Len" '' "$1" "$space2Len" ''
    else printf "%s" "$1"
    fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Sep-06] ##
##----------------------------------------##
ScriptHeader()
{
	clear
	local spaceLen=58  colorCT
	[ "$SCRIPT_BRANCH" = "master" ] && colorCT="$GRNct" || colorCT="$MGNTct"
	echo
	printf "${BOLD}################################################################${CLRct}\n"
	printf "${BOLD}##                     _  __  __              _  _            ##${CLRct}\n"
	printf "${BOLD}##                    | ||  \/  |            | |(_)           ##${CLRct}\n"
	printf "${BOLD}##     ___  _ __    __| || \  / |  ___  _ __ | | _  _ __      ##${CLRct}\n"
	printf "${BOLD}##    / __|| '_ \  / _  || |\/| | / _ \| '__|| || || '_ \     ##${CLRct}\n"
	printf "${BOLD}##    \__ \| |_) || (_| || |  | ||  __/| |   | || || | | |    ##${CLRct}\n"
	printf "${BOLD}##    |___/| .__/  \__,_||_|  |_| \___||_|   |_||_||_| |_|    ##${CLRct}\n"
	printf "${BOLD}##         | |                                                ##${CLRct}\n"
	printf "${BOLD}##         |_|                                                ##${CLRct}\n"
	printf "${BOLD}## ${GRNct}%s${CLRct}${BOLD} ##${CLRct}\n" "$(_CenterTextStr_ "$versionMod_TAG" "$spaceLen")"
	printf "${BOLD}## ${colorCT}%s${CLRct}${BOLD} ##${CLRct}\n" "$(_CenterTextStr_ "$branchxStr_TAG" "$spaceLen")"
	printf "${BOLD}##                                                            ##${CLRct}\n"
	printf "${BOLD}##            https://github.com/AMTM-OSR/spdMerlin           ##${CLRct}\n"
	printf "${BOLD}##      Forked from https://github.com/jackyaz/spdMerlin      ##${CLRct}\n"
	printf "${BOLD}##                                                            ##${CLRct}\n"
	printf "${BOLD}################################################################${CLRct}\n\n"
}

##-------------------------------------##
## Added by Martinski W. [2025-Jan-19] ##
##-------------------------------------##
_CronScheduleHourMinsInfo_()
{
   if [ $# -lt 2 ] || [ -z "$1" ] || [ -z "$2" ]
   then echo ; return 1 ; fi
   local schedHour="$1"  schedMins="$2"  schedInfoStr
   local freqHourNum  freqMinsNum  hasFreqHour  hasFreqMins

   _IsValidNumber_()
   {
      if echo "$1" | grep -qE "^[0-9]+$"
      then return 0 ; else return 1 ; fi
   }

   _Get12HourAmPm_()
   {
      if [ $# -eq 0 ] || [ -z "$1" ]
      then echo ; return 1 ; fi
      local theHour  theMins=""  ampmTag="AM"
      theHour="$1"
      if [ $# -eq 2 ] && [ -n "$2" ]
      then theMins="$2"
      fi
      if [ "$theHour" -eq 0 ]
      then theHour=12
      elif [ "$theHour" -eq 12 ]
      then ampmTag="PM"
      elif [ "$theHour" -gt 12 ]
      then
          ampmTag="PM" ; theHour="$((theHour - 12))"
      fi
      if [ -z "$theMins" ]
      then printf "%d $ampmTag" "$theHour"
      else printf "%d:%02d $ampmTag" "$theHour" "$theMins"
      fi
   }

   if echo "$schedHour" | grep -qE "^[*]/.*"
   then
       hasFreqHour=true
       freqHourNum="$(echo "$schedHour" | cut -f2 -d'/')"
   else
       hasFreqHour=false ; freqHourNum=""
   fi
   if echo "$schedMins" | grep -qE "^[*]/.*"
   then
       hasFreqMins=true
       freqMinsNum="$(echo "$schedMins" | cut -f2 -d'/')"
   else
       hasFreqMins=false ; freqMinsNum=""
   fi
   if [ "$schedHour" = "*" ] && [ "$schedMins" = "0" ]
   then
       schedInfoStr="Every hour"
   elif [ "$schedHour" = "*" ] && [ "$schedMins" = "*" ]
   then
       schedInfoStr="Every minute"
   elif [ "$schedHour" = "*" ] && _IsValidNumber_ "$schedMins"
   then
       schedInfoStr="Every hour at minute $schedMins"
   elif "$hasFreqHour" && [ "$schedMins" = "0" ]
   then
       schedInfoStr="Every $freqHourNum hours"
   elif "$hasFreqHour" && [ "$schedMins" = "*" ]
   then
       schedInfoStr="Every minute, every $freqHourNum hours"
   elif "$hasFreqHour" && _IsValidNumber_ "$schedMins"
   then
       schedInfoStr="Every $freqHourNum hours at minute $schedMins"
   elif "$hasFreqMins" && [ "$schedHour" = "*" ]
   then
       schedInfoStr="Every $freqMinsNum minutes"
   elif "$hasFreqHour" && "$hasFreqMins"
   then
       schedInfoStr="Every $freqMinsNum minutes, every $freqHourNum hours"
   elif "$hasFreqMins" && _IsValidNumber_ "$schedHour"
   then
       schedInfoStr="Hour: $(_Get12HourAmPm_ "$schedHour"), every $freqMinsNum minutes"
   elif _IsValidNumber_ "$schedHour" && _IsValidNumber_ "$schedMins"
   then
       schedInfoStr="Hour: $(_Get12HourAmPm_ "$schedHour" "$schedMins")"
   elif "$hasFreqHour"
   then
       schedInfoStr="Every $freqHourNum hours, Minutes: $schedMins"
   elif "$hasFreqMins"
   then
       schedInfoStr="Hours: ${schedHour}; every $freqMinsNum minutes"
   elif [ "$schedHour" = "*" ]
   then
       schedInfoStr="Every hour, Minutes: $schedMins"
   elif [ "$schedMins" = "*" ]
   then
       schedInfoStr="Hours: ${schedHour}; every minute"
   else
       schedInfoStr="Hours: ${schedHour}; Minutes: $schedMins"
   fi
   echo "$schedInfoStr"
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jan-05] ##
##----------------------------------------##
_HandleInvalidMenuOption_()
{
	[ -n "$menuOption" ] && \
	printf "\n${REDct}INVALID input [$menuOption]${CLRct}"
	printf "\nPlease choose a valid option.\n\n"
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jul-12] ##
##----------------------------------------##
_Menu_SpeedTestOptions_()
{
	local menuOption  exitMenu=false  speedTestBinaryType="[N/A]"
	local OPTION_FOR_QOS  TEST_SCHED_LINE  TEST_SCHED_DAYS
	local TEST_SCHED_MENU  CRON_SCHED_DAYS  CRON_SCHED_HOUR  CRON_SCHED_MINS

	if [ "$(ExcludeFromQoS check)" = "true" ]
	then OPTION_FOR_QOS="excluded from"
	else OPTION_FOR_QOS="included in"
	fi

	if [ "$(SpeedtestBinary check)" = "builtin" ]
	then speedTestBinaryType="F/W ${SETTING}built-in${CLRct} Ookla speedtest binary"
	elif [ "$(SpeedtestBinary check)" = "external" ]
	then speedTestBinaryType="${SETTING}external${CLRct} Ookla binary installed by $SCRIPT_NAME"
	fi

	TEST_SCHED_LINE="$(CronTestSchedule check)"
	CRON_SCHED_DAYS="$(echo "$TEST_SCHED_LINE" | cut -f1 -d'|')"
	CRON_SCHED_HOUR="$(echo "$TEST_SCHED_LINE" | cut -f2 -d'|')"
	CRON_SCHED_MINS="$(echo "$TEST_SCHED_LINE" | cut -f3 -d'|')"
	if [ "$CRON_SCHED_DAYS" = "*" ]
	then TEST_SCHED_DAYS="Every day"
	else TEST_SCHED_DAYS="Days of Week: $CRON_SCHED_DAYS"
	fi
	TEST_SCHED_MENU="$(_CronScheduleHourMinsInfo_ "$CRON_SCHED_HOUR" "$CRON_SCHED_MINS")"

	ScriptHeader
	printf " ${BOLDUNDERLN}${GRNct}Speed Test Options${CLRct}\n\n"

	printf "   ${GRNct}1${CLRct}. Choose a preferred speed test server for an interface\n\n"
	printf "   ${GRNct}2${CLRct}. Set schedule for automatic speed tests\n"
	printf "      Currently: ${SETTING}%s - %s${CLRct}\n\n" "$TEST_SCHED_MENU" "$TEST_SCHED_DAYS"
	printf "   ${GRNct}3${CLRct}. Toggle between built-in Ookla speedtest and speedtest-cli\n"
	printf "      [The ${speedTestBinaryType} will be used${CLRct}]\n\n"
	printf "   ${GRNct}q${CLRct}. Toggle exclusion of %s speed tests from QoS\n" "$SCRIPT_NAME"
	printf "      Currently: %s speed tests are ${SETTING}%s${CLRct} QoS\n\n" "$SCRIPT_NAME" "$OPTION_FOR_QOS"
	printf "   ${GRNct}c${CLRct}. Customise list of interfaces for automatic speed tests\n"
	printf "  ${GRNct}rs${CLRct}. Reset list of interfaces for automatic speed tests to default\n\n"
	printf "   ${GRNct}a${CLRct}. Configure Auto Bandwidth\n\n"
	printf "   ${GRNct}e${CLRct}. Return to Main Menu\n"
	printf "\n${menuSepStr}\n\n"

	while true
	do
		printf "Choose an option:  "
		read -r menuOption
		case "$menuOption" in
			1)
				printf "\n"
				Menu_ConfigurePreferred && PressEnter
				break
			;;
			2)
				printf "\n"
				Menu_EditCronSchedule
				PressEnter
				break
			;;
			3)
				printf "\n"
				if [ "$(SpeedtestBinary check)" = "builtin" ]
				then
					! SpeedtestBinary external && PressEnter
				elif [ "$(SpeedtestBinary check)" = "external" ]
				then
					! SpeedtestBinary builtin && PressEnter
				fi
				break
			;;
			q)
				printf "\n"
				if [ "$(ExcludeFromQoS check)" = "true" ]
				then
					if [ "$(AutoBWEnable check)" = "true" ]
					then
						Print_Output false "Cannot disable \"Exclude from QoS\" when AutoBW is enabled." "$WARN"
						PressEnter
					elif [ "$(AutoBWEnable check)" = "false" ]
					then
						ExcludeFromQoS disable
					fi
				elif [ "$(ExcludeFromQoS check)" = "false" ]
				then
					ExcludeFromQoS enable
				fi
				break
			;;
			c)
				Generate_Interface_List
				printf "\n"
				Create_Symlinks
				printf "\n"
				break
			;;
			rs)
				Create_Symlinks force
				printf "\n"
				PressEnter
				break
			;;
			a)
				printf "\n"
				Menu_AutoBandWidth
				break
			;;
			e) exitMenu=true
			   break
			;;
			*)
				_HandleInvalidMenuOption_
				PressEnter
				break
			;;
		esac
	done

	"$exitMenu" && return 0
	_Menu_SpeedTestOptions_
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jan-05] ##
##----------------------------------------##
_Menu_DatabaseOptions_()
{
	local menuOption  exitMenu=false  storageLocStr  storeResultURLstr
	local jffsFreeSpace  jffsFreeSpaceStr  jffsSpaceMsgTag

	if [ "$(StoreResultURL check)" = "true" ]
	then storeResultURLstr="ENABLED"
	else storeResultURLstr="DISABLED"
	fi

	storageLocStr="$(ScriptStorageLocation check | tr 'a-z' 'A-Z')"

	_UpdateJFFS_FreeSpaceInfo_
	jffsFreeSpace="$(_Get_JFFS_Space_ FREE HRx | sed 's/%/%%/')"
	if ! echo "$JFFS_LowFreeSpaceStatus" | grep -E "^WARNING[0-9]$"
	then
		jffsFreeSpaceStr="${SETTING}$jffsFreeSpace"
	else
		if [ "$storageLocStr" = "JFFS" ]
		then jffsSpaceMsgTag="${CritBREDct} <<< WARNING! "
		else jffsSpaceMsgTag="${WarnBMGNct} <<< NOTICE! "
		fi
		jffsFreeSpaceStr="${WarnBYLWct} $jffsFreeSpace ${CLRct}  ${jffsSpaceMsgTag}${CLRct}"
	fi

	ScriptHeader
	printf " ${BOLDUNDERLN}${GRNct}Database Options${CLRct}\n\n"

	printf "   ${GRNct}1${CLRct}. Toggle time output mode\n"
	printf "      Currently: ${SETTING}%s${CLRct} time values will be used for CSV exports\n\n" "$(OutputTimeMode check)"
	printf "   ${GRNct}2${CLRct}. Toggle storage of speed test result URLs\n"
	printf "      Currently: ${SETTING}%s${CLRct}\n\n" "$storeResultURLstr"
	printf "   ${GRNct}3${CLRct}. Set number of speed test database results to show in WebUI\n"
	printf "      Currently: ${SETTING}%s results will be shown${CLRct}\n\n" "$(LastXResults check)"
	printf "   ${GRNct}4${CLRct}. Set maximum number of days data to keep in database\n"
	printf "      Currently: ${SETTING}%s days data will be kept${CLRct}\n\n" "$(DaysToKeep check)"
	printf "   ${GRNct}s${CLRct}. Toggle storage location for database stats and config\n"
	printf "      Current location: ${SETTING}%s${CLRct}\n" "$storageLocStr"
	printf "      JFFS Available: ${jffsFreeSpaceStr}${CLRct}\n\n"
	printf "  ${GRNct}rs${CLRct}. Reset %s database / delete all data\n\n" "$SCRIPT_NAME"
	printf "   ${GRNct}e${CLRct}. Return to Main Menu\n"
	printf "\n${menuSepStr}\n\n"

	while true
	do
		printf "Choose an option:  "
		read -r menuOption
		case "$menuOption" in
			1)
				printf "\n"
				if [ "$(OutputTimeMode check)" = "unix" ]
				then
					OutputTimeMode non-unix
				elif [ "$(OutputTimeMode check)" = "non-unix" ]
				then
					OutputTimeMode unix
				fi
				break
			;;
			2)
				printf "\n"
				if [ "$(StoreResultURL check)" = "true" ]
				then
					StoreResultURL disable
				elif [ "$(StoreResultURL check)" = "false" ]
				then
					StoreResultURL enable
				fi
				break
			;;
			3)
				printf "\n"
				LastXResults update && PressEnter
				break
			;;
			4)
				printf "\n"
				DaysToKeep update && PressEnter
				break
			;;
			s)
				printf "\n"
				if Check_Lock menu
				then
					if [ "$(ScriptStorageLocation check)" = "jffs" ]
					then
					    ScriptStorageLocation usb
					elif [ "$(ScriptStorageLocation check)" = "usb" ]
					then
					    if ! _Check_JFFS_SpaceAvailable_ "$SCRIPT_STORAGE_DIR"
					    then
					        Clear_Lock
					        PressEnter
					        break
					    fi
					    ScriptStorageLocation jffs
					fi
					Create_Symlinks
					Clear_Lock
				fi
				break
			;;
			rs)
				printf "\n"
				if Check_Lock menu
				then
					Menu_ResetDB
					Clear_Lock
				fi
				PressEnter
				break
			;;
			e) exitMenu=true
			   break
			;;
			*)
				_HandleInvalidMenuOption_
				PressEnter
				break
			;;
		esac
	done

	"$exitMenu" && return 0
	_Menu_DatabaseOptions_
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jan-05] ##
##----------------------------------------##
MainMenu()
{
	local menuOption  automaticModeStatus

	if AutomaticMode check
	then automaticModeStatus="${PassBGRNct} ENABLED ${CLRct}"
	else automaticModeStatus="${CritIREDct} DISABLED ${CLRct}"
	fi
	_UpdateJFFS_FreeSpaceInfo_

	printf " WebUI for %s is available at:\n ${SETTING}%s${CLRct}\n\n" "$SCRIPT_NAME" "$(Get_WebUI_URL)"

	printf "   ${GRNct}1${CLRct}. Run a speed test now\n"
	printf "      Database size: ${SETTING}%s${CLRct}\n\n" "$(_GetFileSize_ "$SPEEDSTATS_DB" HRx)"
	printf "   ${GRNct}2${CLRct}. Toggle automatic speed tests\n"
	printf "      Currently: ${automaticModeStatus}${CLRct}\n\n"
	printf "   ${GRNct}3${CLRct}. Configure speed test options\n\n"
	printf "   ${GRNct}4${CLRct}. Configure database options\n\n"
	printf "   ${GRNct}u${CLRct}. Check for updates\n"
	printf "  ${GRNct}uf${CLRct}. Update %s with latest version (force update)\n\n" "$SCRIPT_NAME"
	printf "   ${GRNct}e${CLRct}. Exit %s\n\n" "$SCRIPT_NAME"
	printf "   ${GRNct}z${CLRct}. Uninstall %s\n" "$SCRIPT_NAME"
	printf "\n${menuSepStr}\n\n"

	while true
	do
		printf "Choose an option:  "
		read -r menuOption
		case "$menuOption" in
			1)
				printf "\n"
				Menu_RunSpeedtest && PressEnter
				break
			;;
			2)
				printf "\n"
				if AutomaticMode check
				then AutomaticMode disable
				else AutomaticMode enable
				fi
				PressEnter
				break
			;;
			3)
				_Menu_SpeedTestOptions_
				break
			;;
			4)
				_Menu_DatabaseOptions_
				break
			;;
			u)
				printf "\n"
				if Check_Lock menu
				then
					Update_Version
					Clear_Lock
				fi
				PressEnter
				break
			;;
			uf)
				printf "\n"
				if Check_Lock menu
				then
					Update_Version force
					Clear_Lock
				fi
				PressEnter
				break
			;;
			e)
				ScriptHeader
				printf "\n${BOLD}Thanks for using %s!${CLRct}\n\n\n" "$SCRIPT_NAME"
				exit 0
			;;
			z)
				while true
				do
					printf "\n${BOLD}Are you sure you want to uninstall %s? (y/n)${CLRct}  " "$SCRIPT_NAME"
					read -r confirm
					case "$confirm" in
						y|Y)
							Menu_Uninstall
							exit 0
						;;
						*)
							break
						;;
					esac
				done
			;;
			*)
				_HandleInvalidMenuOption_
				PressEnter
				break
			;;
		esac
	done

	ScriptHeader
	MainMenu
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jul-08] ##
##----------------------------------------##
Check_Requirements()
{
	local CHECKSFAILED=false

	if [ "$(nvram get jffs2_scripts)" -ne 1 ]
	then
		nvram set jffs2_scripts=1
		nvram commit
		Print_Output true "Custom JFFS Scripts enabled" "$WARN"
	fi

	if ! _HasRouterMoreThan256MBtotalRAM_ && ! Check_Swap
	then
		Print_Output false "Total RAM is less than 512MB and SWAP file NOT detected!" "$ERR"
		CHECKSFAILED=true
	fi

	if [ ! -f /opt/bin/opkg ]
	then
		Print_Output false "Entware NOT detected!" "$CRIT"
		CHECKSFAILED=true
	fi

	if ! Firmware_Version_Check
	then
		Print_Output false "Unsupported firmware version detected" "$CRIT"
		Print_Output false "$SCRIPT_NAME requires Merlin 384.15/384.13_4 or Fork 43E5 (or later)" "$ERR"
		CHECKSFAILED=true
	fi

	"$CHECKSFAILED" && return 1

	Print_Output false "Installing required packages from Entware" "$PASS"
	opkg update
	opkg install sqlite3-cli
	opkg install jq
	opkg install p7zip
	opkg install findutils
	return 0
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-11] ##
##----------------------------------------##
Menu_Install()
{
	ScriptHeader
	Print_Output true "Welcome to $SCRIPT_NAME $SCRIPT_VERSION, a script by JackYaz" "$PASS"
	sleep 1

	Print_Output true "By installing $SCRIPT_NAME you are agreeing to Ookla's license: $SCRIPT_REPO/speedtest-cli-license" "$WARN"

	printf "\n${BOLD}Do you wish to continue? (y/n)${CLEARFORMAT}  " "$SCRIPT_NAME"
	read -r confirm
	case "$confirm" in
		y|Y)
			:
		;;
		*)
			Print_Output true "You did not agree to Ookla's license, removing $SCRIPT_NAME" "$CRIT"
			Clear_Lock
			rm -f "/jffs/scripts/$SCRIPT_NAME_LOWER" 2>/dev/null
			exit 1
		;;
	esac

	Print_Output true "Checking if your router meets the requirements for $SCRIPT_NAME" "$PASS"

	if ! Check_Requirements
	then
		Print_Output true "Requirements for $SCRIPT_NAME not met, please see above for the reason(s)" "$CRIT"
		PressEnter
		Clear_Lock
		rm -f "/jffs/scripts/$SCRIPT_NAME_LOWER" 2>/dev/null
		exit 1
	fi

	Create_Dirs
	Conf_Exists
	if [ "$(SpeedtestBinary check)" = "builtin" ]
	then
		echo "$BUILTIN_OOKLA_BINARY" > /tmp/spdmerlin-binary
	elif [ "$(SpeedtestBinary check)" = "external" ]
	then
		echo "$EXTERNL_OOKLA_BINARY" > /tmp/spdmerlin-binary
	fi
	Set_Version_Custom_Settings local "$SCRIPT_VERSION"
	Set_Version_Custom_Settings server "$SCRIPT_VERSION"
	ScriptStorageLocation load
	Create_Symlinks

	rm -f "${OOKLA_DIR}"/*
	Download_File "${SCRIPT_REPO}/$ARCH.tar.gz" "${OOKLA_DIR}/$ARCH.tar.gz"
	tar -xzf "${OOKLA_DIR}/$ARCH.tar.gz" -C "$OOKLA_DIR"
	rm -f "${OOKLA_DIR}/$ARCH.tar.gz"
	chmod 0755 "$EXTERNL_OOKLA_BINARY"
	chown "${theUserName}:root" "${OOKLA_DIR}"/*
	spdTestVer="$(_GetExternalSpeedTestBinVersion_)"
	Print_Output true "Ookla Speedtest CLI $spdTestVer version was downloaded." "$PASS"

	Update_File README.md
	Update_File spdstats_www.asp
	Update_File shared-jy.tar.gz

	Auto_Startup create 2>/dev/null
	Auto_Cron delete 2>/dev/null
	AutomaticMode check && Auto_Cron create 2>/dev/null
	Auto_ServiceEvent create 2>/dev/null
	Auto_OpenVPN_Event create 2>/dev/null
	Auto_WG_ClientEvent create 2>/dev/null
	Shortcut_Script create

	Process_Upgrade

	Run_Speedtest auto WAN

	Clear_Lock

	Download_File "$SCRIPT_REPO/LICENSE" "$SCRIPT_DIR/LICENSE"

	ScriptHeader
	MainMenu
}

##-------------------------------------##
## Added by Martinski W. [2025-Oct-26] ##
##-------------------------------------##
_SetParameters_()
{
    if [ -f "/opt/share/${SCRIPT_NAME_LOWER}.d/config" ]
    then SCRIPT_STORAGE_DIR="/opt/share/${SCRIPT_NAME_LOWER}.d"
    else SCRIPT_STORAGE_DIR="/jffs/addons/${SCRIPT_NAME_LOWER}.d"
    fi
    SCRIPT_CONF="$SCRIPT_STORAGE_DIR/config"
    SPEEDSTATS_DB="$SCRIPT_STORAGE_DIR/spdstats.db"
    CSV_OUTPUT_DIR="$SCRIPT_STORAGE_DIR/csv"
    SCRIPT_INTERFACES="$SCRIPT_STORAGE_DIR/.interfaces"
    SCRIPT_INTERFACES_BAK="${SCRIPT_INTERFACES}.bak"
    SCRIPT_INTERFACES_USER="$SCRIPT_STORAGE_DIR/.interfaces_user"
    SCRIPT_INTERFACES_USER_BAK="${SCRIPT_INTERFACES_USER}.bak"
    SCRIPT_INTERFACES_USER_SAVBAK="${SCRIPT_INTERFACES_USER}.save.bak"
}

##----------------------------------------##
## Modified by Martinski W. [2025-Oct-26] ##
##----------------------------------------##
Menu_Startup()
{
	if [ $# -eq 0 ] || [ -z "$1" ]
	then
		Print_Output true "Missing argument for startup, not starting $SCRIPT_NAME" "$ERR"
		exit 1
	elif [ "$1" != "force" ]
	then
		if [ ! -x "${1}/entware/bin/opkg" ]
		then
			Print_Output true "$1 does NOT contain Entware, not starting $SCRIPT_NAME" "$CRIT"
			exit 1
		else
			Print_Output true "$1 contains Entware, $SCRIPT_NAME $SCRIPT_VERSION starting up" "$PASS"
		fi
	fi

	NTP_Ready
	Entware_Ready
	_SetParameters_
	Check_Lock

	if [ "$1" != "force" ]; then
		sleep 8
	fi

	Create_Dirs
	Conf_Exists
	if [ "$(SpeedtestBinary check)" = "builtin" ]
	then
		echo "$BUILTIN_OOKLA_BINARY" > /tmp/spdmerlin-binary
	elif [ "$(SpeedtestBinary check)" = "external" ]
	then
		echo "$EXTERNL_OOKLA_BINARY" > /tmp/spdmerlin-binary
	fi
	ScriptStorageLocation load true
	Auto_Startup create 2>/dev/null
	Create_Symlinks startup "$1"
	if AutomaticMode check
	then Auto_Cron create 2>/dev/null
	else Auto_Cron delete 2>/dev/null
	fi
	Set_Version_Custom_Settings local "$SCRIPT_VERSION"
	Auto_ServiceEvent create 2>/dev/null
	Auto_OpenVPN_Event create 2>/dev/null
	Auto_WG_ClientEvent create 2>/dev/null
	Shortcut_Script create
	Mount_WebUI
	Clear_Lock
}

##---------------------------------=---##
## Added by Martinski W. [2025-Jun-24] ##
##-------------------------------------##
_Reset_Interface_States_()
{
    if [ $# -gt 0 ] && [ "$1" != "force" ]
    then
        Print_Output false "UNKNOWN argument for resetting interfaces. Exiting" "$CRIT"
        return 1
    fi
    Print_Output true "Resetting interfaces for ${SCRIPT_NAME}..." "$PASS"
    NTP_Ready noLockCheck
    Entware_Ready noLockCheck
    _SetParameters_
    Create_Dirs
    Conf_Exists
    ScriptStorageLocation load true
    Create_Symlinks "$@"
    Print_Output true "Interfaces have been reset for ${SCRIPT_NAME}." "$PASS"
}

##----------------------------------------##
## Modified by Martinski W. [2025-Mar-03] ##
##----------------------------------------##
Menu_RunSpeedtest()
{
	local exitmenu=""  validSelection=false  ifaceCountMAX=0
	local useiface=""  usepreferred=""  iface_choice  ifaceID

	while true
	do
		ScriptHeader
		printf " Choose an interface to run a speed test:\n\n"
		printf "  ${GRNct}1${CLRct})  All\n"
		COUNTER=2
		while IFS='' read -r theLINE || [ -n "$theLINE" ]
		do
			if [ "$(echo "$theLINE" | grep -c "interface not up")" -eq 0 ]
			then
				ifaceID="$(echo "$theLINE" | cut -d'#' -f1 | sed 's/ *$//')"
				printf " ${GRNct}%2d${CLRct})  %s\n" "$COUNTER" "$ifaceID"
				COUNTER="$((COUNTER + 1))"
			fi
		done < "$SCRIPT_INTERFACES_USER"
		printf "\n  ${GRNct}e${CLRct})  Return to Main Menu\n"
		ifaceCountMAX="$((COUNTER - 1))"

		printf "\n Choose an option:  "
		read -r iface_choice

		if [ "$iface_choice" = "e" ]
		then
			exitmenu="exit"
			break
		elif ! Validate_Number "$iface_choice"
		then
			validSelection=false
			printf "\n${ERR}Please enter a valid number [1-%s].${CLRct}\n" "$ifaceCountMAX"
			PressEnter ; continue
		else
			if [ "$iface_choice" -lt 1 ] || [ "$iface_choice" -gt "$ifaceCountMAX" ]
			then
				validSelection=false
				printf "\n${ERR}Please enter a number between 1 and %s.${CLRct}\n" "$ifaceCountMAX"
				PressEnter ; continue
			else
				if [ "$iface_choice" -gt 1 ]
				then
					useiface="$(grep -v "interface not up" "$SCRIPT_INTERFACES_USER" | sed -n $((iface_choice-1))p | cut -f1 -d"#" | sed 's/ *$//')"
				else
					useiface="All"
				fi
				validSelection=true
			fi
		fi
		echo

		if [ "$exitmenu" != "exit" ] && "$validSelection"
		then
			while true
			do
				printf "\n What mode would you like to use?\n\n"
				printf "  ${GRNct}1${CLRct}.  Auto-select\n"
				printf "  ${GRNct}2${CLRct}.  Preferred server\n"
				printf "  ${GRNct}3${CLRct}.  Choose a server\n\n"
				printf "  ${GRNct}e${CLRct}.  Return to Main Menu\n"
				printf "\n Choose an option:  "
				read -r usepref_choice

				if [ "$usepref_choice" = "e" ]
				then
					exitmenu="exit"
					break
				elif ! Validate_Number "$usepref_choice"
				then
					validSelection=false
					printf "\n${ERR}Please enter a valid number [1-3].${CLRct}\n"
					PressEnter ; echo
				else
					if [ "$usepref_choice" -lt 1 ] || [ "$usepref_choice" -gt 3 ]
					then
						validSelection=false
						printf "\n${ERR}Please enter a number between 1 and 3.${CLRct}\n"
						PressEnter ; echo
					else
						case "$usepref_choice" in
							1) usepreferred="auto" ;;
							2) usepreferred="user" ;;
							3) usepreferred="onetime" ;;
						esac
						validSelection=true ; echo
						break
					fi
				fi
			done
		fi

		if [ "$exitmenu" = "exit" ]
		then break ; fi

		if "$validSelection"
		then
			if Check_Lock menu
			then
				Run_Speedtest "$usepreferred" "$useiface"
				Clear_Lock
			fi
		fi
		echo ; PressEnter
	done

	if [ "$exitmenu" != "exit" ]
    then
		return 0
	else
		echo ; return 1
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jan-05] ##
##----------------------------------------##
Menu_ConfigurePreferred()
{
	local exitmenu=""  pref_IFACE=""  pref_enabled  pref_server

	while true
	do
		ScriptHeader
		printf " Choose an interface to configure a speed test server preference for:\n\n"
		printf "  ${GRNct}1${CLRct}. ALL (${GRNct}ON${CLRct}/${GRNct}OFF${CLRct} only)\n\n"
		COUNTER="2"
		while IFS='' read -r line || [ -n "$line" ]
		do
			if [ "$(echo "$line" | grep -c "interface not up")" -eq 0 ]
			then
				if PreferredServer check "$(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')"
				then pref_enabled="ON"
				else pref_enabled="OFF"
				fi
				pref_server="$(PreferredServer list "$(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')" | cut -f2 -d'|')"

				printf " ${GRNct}%2d${CLRct}. %s\n" "$COUNTER" "$(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')"
				printf "     Preferred: ${GRNct}%s${CLRct}\n" "$pref_enabled"
				printf "     Server: ${MGNTct}%s${CLRct}\n\n" "$pref_server"
				COUNTER="$((COUNTER+1))"
			fi
		done < "$SCRIPT_INTERFACES_USER"
		printf "  ${GRNct}e${CLRct}. Go back\n\n"

		while true
		do
			printf "\nChoose an option:  "
			read -r iface_choice

			if [ "$iface_choice" = "e" ]
			then
				exitmenu="exit"
				break
			elif ! Validate_Number "$iface_choice"
			then
				printf "\n${ERR}Please enter a valid number [1-%d].${CLEARFORMAT}\n" "$((COUNTER-1))"
				PressEnter
			else
				if [ "$iface_choice" -lt 1 ] || [ "$iface_choice" -gt "$((COUNTER-1))" ]
				then
					printf "\n${ERR}Please enter a number between 1 and %d.${CLEARFORMAT}\n" "$((COUNTER-1))"
					PressEnter
				else
					if [ "$iface_choice" -gt "1" ]
					then
						pref_IFACE="$(grep -v "interface not up" "$SCRIPT_INTERFACES_USER" | sed -n $((iface_choice-1))p | cut -f1 -d"#" | sed 's/ *$//')"
						break
					else
						pref_IFACE="ALL"
						break
					fi
				fi
			fi
		done

		printf "\n"
		if [ "$exitmenu" = "exit" ]
		then break ; fi

		if [ "$exitmenu" != "exit" ]
		then
			if [ "$pref_IFACE" = "ALL" ]
			then
				while true
				do
					ScriptHeader
					printf " What would you like to do for ${GRNct}ALL${CLRct} interfaces?\n\n"
					printf "  ${GRNct}1${CLRct}. Turn ${GRNct}ON${CLRct} preferred servers\n"
					printf "  ${GRNct}2${CLRct}. Turn ${GRNct}OFF${CLRct} preferred servers\n"
					printf "  ${GRNct}e${CLRct}. Go back\n\n"
					printf "\nChoose an option:  "
					read -r usepref_choice

					if [ "$usepref_choice" = "e" ]
					then
						break
					elif ! Validate_Number "$usepref_choice"
					then
						printf "\n${ERR}Please enter a valid number [1-2].${CLRct}\n"
						PressEnter
					else
						if [ "$usepref_choice" -lt 1 ] || [ "$usepref_choice" -gt 2 ]
						then
							printf "\n${ERR}Please enter a number between 1 and 2.${CLRct}\n\n"
							PressEnter
						else
							prefenabledisable=""
							if [ "$usepref_choice" -eq 1 ]
							then
								prefenabledisable="enable"
							else
								prefenabledisable="disable"
							fi
							while IFS='' read -r line || [ -n "$line" ]
							do
								if [ "$(echo "$line" | grep -c "interface not up")" -eq 0 ]
								then
									PreferredServer "$prefenabledisable" "$(echo "$line" | cut -f1 -d"#" | sed 's/ *$//')"
								fi
							done < "$SCRIPT_INTERFACES_USER"
							printf "\n"
							break
						fi
					fi
				done
			else
				while true
				do
					ScriptHeader
					if PreferredServer check "$pref_IFACE"
					then pref_enabled="ON"
					else pref_enabled="OFF"
					fi
					pref_server="$(PreferredServer list "$pref_IFACE" | cut -d'|' -f2-)"

					printf "What would you like to do for the ${GRNct}${pref_IFACE}${CLRct} interface?\n\n"
					printf "  ${GRNct}1${CLRct}. Toggle preferred speed test server ${GRNct}ON${CLRct}/${GRNct}OFF${CLRct}\n"
					printf "     Currently: ${GRNct}%s${CLRct}\n\n" "$pref_enabled"
					printf "  ${GRNct}2${CLRct}. Set a preferred speed test server\n"
					printf "     Currently: ${MGNTct}%s${CLRct}\n\n" "$pref_server"
					printf "  ${GRNct}e${CLRct}. Go back\n\n"
					printf "\nChoose an option:  "
					read -r ifpref_choice

					if [ "$ifpref_choice" = "e" ]
					then
						break
					elif ! Validate_Number "$ifpref_choice"
					then
						printf "\n${ERR}Please enter a valid number [1-2].${CLRct}\n"
						PressEnter
					else
						if [ "$ifpref_choice" -lt 1 ] || [ "$ifpref_choice" -gt 2 ]
						then
							printf "\n${ERR}Please enter a number between 1 and 2.${CLRct}\n"
							PressEnter
						else
							if [ "$ifpref_choice" -eq 1 ]
							then
								printf "\n"
								if PreferredServer check "$pref_IFACE"
								then
									PreferredServer disable "$pref_IFACE"
								else
									PreferredServer enable "$pref_IFACE"
								fi
								break
							elif [ "$ifpref_choice" -eq 2 ]
							then
								printf "\n"
								PreferredServer update "$pref_IFACE"
								[ "$serverNum" = "ERROR" ] && PressEnter
								break
							fi
						fi
					fi
				done
			fi
		fi
		if [ "$exitmenu" = "exit" ]
		then break ; fi
	done

	if [ "$exitmenu" != "exit" ]
	then
		return 0
	else
		echo ; return 1
	fi
}

##-------------------------------------##
## Added by Martinski W. [2026-Jan-05] ##
##-------------------------------------##
_ValidateCronDAYSofWEEK_()
{
    if [ $# -eq 0 ] || [ -z "$1" ] ; then return 1 ; fi

    local cruDaysOK  cruDaysTmp1  cruDaysTmp2  tmpDay1  tmpDay2

    [ "$1" = "*" ] && return 0

    _DayOfWeekNameToDayNum_()
    { echo "$1" | sed 's/Sun/0/;s/Mon/1/;s/Tues/2/;s/Wed/3/;s/Thurs/4/;s/Fri/5/;s/Sat/6/;s/Tue/2/;s/Thu/4/;' ; }

    cruDaysOK=true
    cruDaysTmp1="$(_DayOfWeekNameToDayNum_ "$1")"
    cruDaysTmp1="$(echo "$cruDaysTmp1" | sed 's/,/ /g')"

    for tmpDay1 in $cruDaysTmp1
    do
        if echo "$tmpDay1" | grep -q '-'
        then
            if [ "$tmpDay1" = "-" ]
            then
                cruDaysOK=false
                printf "\n${ERR}Please enter a valid number between 0 and 6${CLRct}\n"
                break
            fi
            cruDaysTmp2="$(echo "$tmpDay1" | sed 's/-/ /')"
            for tmpDay2 in $cruDaysTmp2
            do
                if ! echo "$tmpDay2" | grep -qE "^[0-6]$" || \
                   [ "$tmpDay2" -lt 0 ] || [ "$tmpDay2" -gt 6 ]
                then
                    cruDaysOK=false
                    printf "\n${ERR}Please enter valid numbers between 0 and 6${CLRct}\n"
                    break
                fi
            done
            "$cruDaysOK" && continue || break
        elif ! echo "$tmpDay1" | grep -qE "^[0-6]$" || \
             [ "$tmpDay1" -lt 0 ] || [ "$tmpDay1" -gt 6 ]
        then
            cruDaysOK=false
            printf "\n${ERR}Please enter a valid number between 0 and 6, or comma-separated numbers${CLRct}\n"
            break
        fi
   done

   "$cruDaysOK" && return 0 || return 1
}

##-------------------------------------##
## Added by Martinski W. [2026-Jan-05] ##
##-------------------------------------##
_ValidateCronFreqHOURS_()
{
    local cruHoursOK=true  isVerbose=true

    if [ $# -eq 0 ] || [ -z "$1" ]
    then return 1
    fi
    if [ $# -gt 1 ] && [ "$2" = "-quiet" ]
    then isVerbose=false
    fi
    if ! echo "$1" | grep -qE "^[1-9][0-9]?$" || \
       [ "$1" -lt 1 ] || [ "$1" -gt 24 ]
    then
        cruHoursOK=false
        "$isVerbose" && \
        printf "\n${ERR}Please enter a valid number between 1 and 24${CLRct}\n"
    fi
    "$cruHoursOK" && return 0 || return 1
}

##-------------------------------------##
## Added by Martinski W. [2026-Jan-05] ##
##-------------------------------------##
_ValidateCronFreqMINS_()
{
    local cruMinsOK=true  isVerbose=true

    if [ $# -eq 0 ] || [ -z "$1" ]
    then return 1
    fi
    if [ $# -gt 1 ] && [ "$2" = "-quiet" ]
    then isVerbose=false
    fi
    if ! echo "$1" | grep -qE "^[1-9][0-9]?$" || \
       [ "$1" -lt 1 ] || [ "$1" -gt 30 ]
    then
        cruMinsOK=false
        "$isVerbose" && \
        printf "\n${ERR}Please enter a valid number between 1 and 30${CLRct}\n"
    fi
    "$cruMinsOK" && return 0 || return 1
}

##-------------------------------------##
## Added by Martinski W. [2026-Jan-05] ##
##-------------------------------------##
_ValidateCronHOURS_()
{
    local cruHoursOK  cruHoursTmp1  cruHoursTmp2  cruHoursTmp3
    local tmpHour1  tmpHour2  isVerbose=true

    if [ $# -eq 0 ] || [ -z "$1" ]
    then return 1
    fi
    if [ $# -gt 1 ] && [ "$2" = "-quiet" ]
    then isVerbose=false
    fi
    [ "$1" = "*" ] && return 0

    cruHoursOK=true
    cruHoursTmp1="$(echo "$1" | sed 's/,/ /g')"

    for tmpHour1 in $cruHoursTmp1
    do
        if echo "$tmpHour1" | grep -q "-"
        then
            if [ "$tmpHour1" = "-" ]
            then
                cruHoursOK=false
                "$isVerbose" && \
                printf "\n${ERR}Please enter a valid number between 0 and 23${CLRct}\n"
                break
            fi
            cruHoursTmp2="$(echo "$tmpHour1" | sed 's/-/ /')"
            for tmpHour2 in $cruHoursTmp2
            do
                if ! echo "$tmpHour2" | grep -qE "^(0|[1-9][0-9]?)$" || \
                   [ "$tmpHour2" -lt 0 ] || [ "$tmpHour2" -gt 23 ]
                then
                    cruHoursOK=false
                    "$isVerbose" && \
                    printf "\n${ERR}Please enter valid numbers between 0 and 23${CLRct}\n"
                    break
                fi
            done
            "$cruHoursOK" && continue || break
        elif echo "$tmpHour1" | grep -q "[*]/.*"
        then
            cruHoursTmp3="$(echo "$tmpHour1" | sed 's/\*\///')"
            if ! echo "$cruHoursTmp3" | grep -qE "^[1-9][0-9]?$" || \
               [ "$cruHoursTmp3" -lt 2 ] || [ "$cruHoursTmp3" -gt 23 ]
            then
                cruHoursOK=false
                "$isVerbose" && \
                printf "\n${ERR}Please enter a valid frequency number between 2 and 23${CLRct}\n"
                break
            fi
        elif ! echo "$tmpHour1" | grep -qE "^(0|[1-9][0-9]?)$" || \
             [ "$tmpHour1" -lt 0 ] || [ "$tmpHour1" -gt 23 ]
        then
            cruHoursOK=false
            "$isVerbose" && \
            printf "\n${ERR}Please enter a valid number between 0 and 23, or comma-separated numbers${CLRct}\n"
            break
        fi
    done

    "$cruHoursOK" && return 0 || return 1
}

##-------------------------------------##
## Added by Martinski W. [2026-Jan-05] ##
##-------------------------------------##
_ValidateCronMINS_()
{
    local cruMinsOK  cruMinsTmp1  cruMinsTmp2  cruMinsTmp3
    local tmpMins1  tmpMins2  isVerbose=true

    if [ $# -eq 0 ] || [ -z "$1" ]
    then return 1
    fi
    if [ $# -gt 1 ] && [ "$2" = "-quiet" ]
    then isVerbose=false
    fi
    [ "$1" = "*" ] && return 0

    cruMinsOK=true
    cruMinsTmp1="$(echo "$1" | sed 's/,/ /g')"

    for tmpMins1 in $cruMinsTmp1
    do
        if echo "$tmpMins1" | grep -q "-"
        then
            if [ "$tmpMins1" = "-" ]
            then
                cruMinsOK=false
                "$isVerbose" && \
                printf "\n${ERR}Please enter a valid number between 0 and 59${CLRct}\n"
                break
            fi
            cruMinsTmp2="$(echo "$tmpMins1" | sed 's/-/ /')"
            for tmpMins2 in $cruMinsTmp2
            do
                if ! echo "$tmpMins2" | grep -qE "^(0|[1-9][0-9]?)$" || \
                   [ "$tmpMins2" -lt 0 ] || [ "$tmpMins2" -gt 59 ]
                then
                    cruMinsOK=false
                    "$isVerbose" && \
                    printf "\n${ERR}Please enter valid numbers between 0 and 59${CLRct}\n"
                    break
                fi
            done
            "$cruMinsOK" && continue || break
        elif echo "$tmpMins1" | grep -q "[*]/.*"
        then
            cruMinsTmp3="$(echo "$tmpMins1" | sed 's/\*\///')"
            if ! echo "$cruMinsTmp3" | grep -qE "^[1-9][0-9]?$" || \
               [ "$cruMinsTmp3" -lt 2 ] || [ "$cruMinsTmp3" -gt 30 ]
            then
                cruMinsOK=false
                "$isVerbose" && \
                printf "\n${ERR}Please enter a valid frequency number between 2 and 30${CLRct}\n"
                break
            fi
        elif ! echo "$tmpMins1" | grep -qE "^(0|[1-9][0-9]?)$" || \
             [ "$tmpMins1" -lt 0 ] || [ "$tmpMins1" -gt 59 ]
        then
            cruMinsOK=false
            "$isVerbose" && \
            printf "\n${ERR}Please enter a valid number between 0 and 59, or comma-separated numbers${CLRct}\n"
            break
        fi
    done

    "$cruMinsOK" && return 0 || return 1
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jan-05] ##
##----------------------------------------##
Menu_EditCronSchedule()
{
	local exitMenu  testScheduleStr
	local cruDays  cruHour  cruMins  formatType
	local cruHoursStr  cruHoursTmp  cruMinsStr  cruMinsTmp

	_DayOfWeekNumToDayName_()
	{ echo "$1" | sed 's/0/Sun/;s/1/Mon/;s/2/Tue/;s/3/Wed/;s/4/Thu/;s/5/Fri/;s/6/Sat/;' ; }

	_GetSchedDaysHR_()
	{
	    local cruSchedDays="$1"
	    if [ "$1" = "*" ]
	    then cruSchedDays="Every day"
	    elif ! echo "$1" | grep -qE "^[*]/.*"
	    then cruSchedDays="$(_DayOfWeekNumToDayName_ "$1")" 
	    fi
	    echo "$cruSchedDays"
	}

	_GetScheduleHR_()
	{ echo "$(_CronScheduleHourMinsInfo_ "$1" "$2") - $(_GetSchedDaysHR_ "$3")" ; }

	_ValidateHoursRange_()
	{
		local cruHour1st  cruHour2nd  cruHourTmp
		cruHour1st="$(echo "$1" | cut -f1 -d'-')"
		cruHour2nd="$(echo "$1" | cut -f2 -d'-')"
		if [ "$cruHour1st" -eq "$cruHour2nd" ]
		then cruHourTmp="$cruHour1st"
		elif [ "$cruHour1st" -lt "$cruHour2nd" ]
		then cruHourTmp="$1"
		elif [ "$cruHour1st" -gt "$cruHour2nd" ]
		then cruHourTmp="0-${cruHour2nd},${cruHour1st}-23"
		fi
		echo "$cruHourTmp"
	}

	_ValidateMinsRange_()
	{
		local cruMins1st  cruMins2nd  cruMinsTmp
		cruMins1st="$(echo "$1" | cut -f1 -d'-')"
		cruMins2nd="$(echo "$1" | cut -f2 -d'-')"
		if [ "$cruMins1st" -eq "$cruMins2nd" ]
		then cruMinsTmp="$cruMins1st"
		elif [ "$cruMins1st" -lt "$cruMins2nd" ]
		then cruMinsTmp="$1"
		elif [ "$cruMins1st" -gt "$cruMins2nd" ]
		then cruMinsTmp="0-${cruMins2nd},${cruMins1st}-59"
		fi
		echo "$cruMinsTmp"
	}

	testScheduleStr="$(CronTestSchedule check)"
	cruDays="$(echo "$testScheduleStr" | cut -f1 -d'|')"
	cruHour="$(echo "$testScheduleStr" | cut -f2 -d'|')"
	cruMins="$(echo "$testScheduleStr" | cut -f3 -d'|')"
	exitMenu=false ; formatType=""

	## DAYS of the WEEK ##
	while true
	do
		ScriptHeader
		printf " ${BOLD}Current schedule: ${GRNct}$(_GetScheduleHR_ "$cruHour" "$cruMins" "$cruDays")${CLRct}\n\n"
		printf " ${BOLD}Please enter the DAYS of the week when to run the speed tests.\n"
		printf " [${GRNct}0-6${CLRct}], ${GRNct}0${CLRct}=Sunday, ${GRNct}6${CLRct}=Saturday,"
		printf " ${GRNct}*${CLRct}=Every day, or comma-separated days.${CLRct}"
		printf "\n\n ${BOLD}Enter DAYS of the week (${GRNct}e${CLRct}=Exit)${CLRct}:  "
		read -r day_choice

		if [ "$day_choice" = "e" ]
		then
			exitMenu=true ; break
		elif [ -z "$day_choice" ]
		then
			if _ValidateCronDAYSofWEEK_ "$cruDays"
			then echo ; break ; fi
			PressEnter
		else
			if _ValidateCronDAYSofWEEK_ "$day_choice"
			then cruDays="$day_choice" ; echo ; break ; fi
			PressEnter
		fi
	done

	## FORMAT: "Custom" or "EveryX" ##
	if [ "$exitMenu" = "false" ]
	then
		while true
		do
			ScriptHeader
			printf " ${BOLD}Please choose the method to specify the hour/minute(s)\n"
			printf " to run the speed tests:${CLRct}\n\n"
			printf "  ${GRNct}1${CLRct}. Every X hours/minutes\n"
			printf "  ${GRNct}2${CLRct}. Custom\n"
			printf "  ${GRNct}e${CLRct}. Go back\n\n"
			printf "Choose an option:  "
			read -r formatChoice

			case "$formatChoice" in
				1) formatType="everyx" ; echo ; break ;;
				2) formatType="custom" ; echo ; break ;;
				e) exitMenu=true ; break ;;
				*) printf "\n${ERR}Please enter a valid choice [1-2]${CLRct}\n"
				   PressEnter ;;
			esac
		done
	fi

	if [ "$exitMenu" = "false" ]
	then
		if [ "$formatType" = "everyx" ]
		then
			while true
			do
				ScriptHeader
				printf " ${BOLD}Please choose whether to specify every X hours or every X minutes\n"
				printf " to run the speed tests:${CLRct}\n\n"
				printf "  ${GRNct}1${CLRct}. Hours\n"
				printf "  ${GRNct}2${CLRct}. Minutes\n"
				printf "  ${GRNct}e${CLRct}. Go back\n\n"
				printf "Choose an option:  "
				read -r formatChoice

				case "$formatChoice" in
					1) formatType="hours" ; echo ; break ;;
					2) formatType="mins" ; echo ; break ;;
					e) exitMenu=true ; break ;;
					*) printf "\n${ERR}Please enter a valid choice [1-2]${CLRct}\n"
					   PressEnter ;;
				esac
			done
		fi
	fi

	if [ "$exitMenu" = "false" ]
	then
		## EVERY X HOURS ##
		if [ "$formatType" = "hours" ]
		then
			while true
			do
				ScriptHeader
				printf " ${BOLD}Current schedule: ${GRNct}$(_GetScheduleHR_ "$cruHour" "$cruMins" "$cruDays")${CLRct}\n\n"
				printf " ${BOLD}Please enter how often in HOURS to run the speed tests.\n"
				printf " Every X hours, where X is [${GRNct}1-24${CLRct}], (${GRNct}e${CLRct}=Exit)${CLRct}:  "
				read -r hour_choice

				if [ "$hour_choice" = "e" ]
				then
					exitMenu=true ; break
				elif [ -z "$hour_choice" ]
				then
					if _ValidateCronHOURS_ "$cruHour" -quiet || \
					   _ValidateCronFreqHOURS_ "$cruHour" -quiet
					then echo ; break ; fi
					printf "\n${ERR}Please enter a number between 1 and 24${CLRct}\n"
					PressEnter
				elif ! _ValidateCronFreqHOURS_ "$hour_choice"
				then
				    PressEnter
				elif [ "$hour_choice" -eq 24 ]
				then
					cruHour=0
					cruMins=0
					echo ; break
				elif [ "$hour_choice" -eq 1 ]
				then
					cruHour="*"
					cruMins=0
					echo ; break
				else
					cruHour="*/$hour_choice"
					cruMins=0
					echo ; break
				fi
			done

		## EVERY X MINUTES ##
		elif [ "$formatType" = "mins" ]
		then
			while true
			do
				ScriptHeader
				printf " ${BOLD}Current schedule: ${GRNct}$(_GetScheduleHR_ "$cruHour" "$cruMins" "$cruDays")${CLRct}\n\n"
				printf " ${BOLD}Please enter how often in MINUTES to run the speed tests.\n"
				printf " Every X minutes, where X is [${GRNct}1-30${CLRct}], (${GRNct}e${CLRct}=Exit)${CLRct}:  "
				read -r mins_choice

				if [ "$mins_choice" = "e" ]
				then
					exitMenu=true ; break
				elif [ -z "$mins_choice" ]
				then
					if _ValidateCronMINS_ "$cruMins" -quiet || \
					   _ValidateCronFreqMINS_ "$cruMins" -quiet
					then echo ; break ; fi
					printf "\n${ERR}Please enter a number between 1 and 30${CLRct}\n"
					PressEnter
				elif ! _ValidateCronFreqMINS_ "$mins_choice"
				then
					PressEnter
				elif [ "$mins_choice" -eq 1 ]
				then
					cruMins="*"
					cruHour="*"
					echo ; break
				else
					cruMins="*/$mins_choice"
					cruHour="*"
					echo ; break
				fi
			done
		fi
	fi

	if [ "$exitMenu" = "false" ]
	then
		if [ "$formatType" = "custom" ]
		then
			## CUSTOM HOURS ##
			while true
			do
				ScriptHeader
				printf " ${BOLD}Current schedule: ${GRNct}$(_GetScheduleHR_ "$cruHour" "$cruMins" "$cruDays")${CLRct}\n\n"
				printf " ${BOLD}Please enter the HOURS when to run the speed tests.\n"
				printf " [${GRNct}0-23${CLRct}], ${GRNct}*${CLRct}=Every hour, or comma-separated hours, (${GRNct}e${CLRct}=Exit)${CLRct}:  "
				read -r hour_choice

				if [ "$hour_choice" = "e" ]
				then
					exitMenu=true ; break
				elif [ -z "$hour_choice" ]
				then
					if _ValidateCronHOURS_ "$cruHour" -quiet || \
					   _ValidateCronFreqHOURS_ "$cruHour" -quiet
					then echo ; break ; fi
					printf "\n${ERR}Please enter a number between 0 and 23${CLRct}\n"
					PressEnter
				else
					if _ValidateCronHOURS_ "$hour_choice"
					then
						if echo "$hour_choice" | grep -q "-"
						then
							if echo "$hour_choice" | grep -q ","
							then
								cruHour=""
								cruHoursStr="$(echo "$hour_choice" | sed 's/,/ /g')"
								for tmpHours in $cruHoursStr 
								do
								    if echo "$tmpHours" | grep -q "-"
								    then
								        cruHoursTmp="$(_ValidateHoursRange_ "$tmpHours")"
								        if [ -z "$cruHour" ]
								        then cruHour="$cruHoursTmp"
								        else cruHour="${cruHour},${cruHoursTmp}"
								        fi
								    else
								        if [ -z "$cruHour" ]
								        then cruHour="$tmpHours"
								        else cruHour="${cruHour},${tmpHours}"
								        fi
								    fi
								done
							else
								cruHour="$(_ValidateHoursRange_ "$hour_choice")"
							fi
						elif [ "$hour_choice" = "*/1" ]
						then
							cruHour="*"
						else
							cruHour="$hour_choice"
						fi
						echo ; break
					fi
					PressEnter
				fi
			done
		fi
	fi

	if [ "$exitMenu" = "false" ]
	then
		if [ "$formatType" = "custom" ]
		then
			## CUSTOM MINUTES ##
			while true
			do
				ScriptHeader
				printf " ${BOLD}Current schedule: ${GRNct}$(_GetScheduleHR_ "$cruHour" "$cruMins" "$cruDays")${CLRct}\n\n"
				printf " ${BOLD}Please enter the MINUTES when to run the speed tests.\n"
				printf " [${GRNct}0-59${CLRct}], ${GRNct}*${CLRct}=Every minute, or comma-separated minutes, (${GRNct}e${CLRct}=Exit)${CLRct}:  "
				read -r mins_choice

				if [ "$mins_choice" = "e" ]
				then
					exitMenu=true ; break
				elif [ -z "$mins_choice" ]
				then
					if _ValidateCronMINS_ "$cruMins" -quiet || \
					   _ValidateCronFreqMINS_ "$cruMins" -quiet
					then echo ; break ; fi
					printf "\n${ERR}Please enter a number between 0 and 59${CLRct}\n"
					PressEnter
				else
					if _ValidateCronMINS_ "$mins_choice"
					then
						if echo "$mins_choice" | grep -q "-"
						then
							if echo "$mins_choice" | grep -q ","
							then
								cruMins=""
								cruMinsStr="$(echo "$mins_choice" | sed 's/,/ /g')"
								for tmpMins in $cruMinsStr 
								do
								    if echo "$tmpMins" | grep -q "-"
								    then
								        cruMinsTmp="$(_ValidateMinsRange_ "$tmpMins")"
								        if [ -z "$cruMins" ]
								        then cruMins="$cruMinsTmp"
								        else cruMins="${cruMins},${cruMinsTmp}"
								        fi
								    else
								        if [ -z "$cruMins" ]
								        then cruMins="$tmpMins"
								        else cruMins="${cruMins},${tmpMins}"
								        fi
								    fi
								done
							else
								cruMins="$(_ValidateMinsRange_ "$mins_choice")"
							fi
						elif [ "$mins_choice" = "*/1" ]
						then
							cruMins="*"
						else
							cruMins="$mins_choice"
						fi
						echo ; break
					fi
					PressEnter
				fi
			done
		fi
	fi

	if [ "$exitMenu" = "false" ]
	then
		CronTestSchedule update "$cruDays" "$cruHour" "$cruMins"
		return 0
	else
		echo ; return 1
	fi
}

Menu_ResetDB()
{
	printf "${BOLD}${WARN}WARNING: This will reset the %s database by deleting all database records.\n" "$SCRIPT_NAME"
	printf "A backup of the database will be created if you change your mind.${CLRct}\n"
	printf "\n${BOLD}Do you want to continue? (y/n)${CLRct}  "
	read -r confirm
	case "$confirm" in
		y|Y)
			printf "\n"
			Reset_DB
		;;
		*)
			printf "\n${BOLD}${WARN}Database reset cancelled${CLRct}\n\n"
		;;
	esac
}

##----------------------------------------##
## Modified by Martinski W. [2026-Jan-05] ##
##----------------------------------------##
Menu_AutoBandWidth()
{
	local AUTOBW_MenuStatus  menuOption  exitLoop  updownCFG  updownSTR

	while true
	do
		ScriptHeader
		AUTOBW_MenuStatus="${MGNTct}UNKNOWN${CLRct}"

		if [ "$(AutoBWEnable check)" = "true" ]
		then
			AUTOBW_MenuStatus="${PassBGRNct} ENABLED ${CLRct}"
		elif [ "$(AutoBWEnable check)" = "false" ]
		then
			AUTOBW_MenuStatus="${CritIREDct} DISABLED ${CLRct}"
		fi

		printf "  ${GRNct}1${CLRct}. Update QoS bandwidth values now\n\n"
		printf "  ${GRNct}2${CLRct}. Configure number of speed tests used to calculate average bandwidth\n"
		printf "     Currently: ${SETTING}%s${CLRct} speed tests are used to calculate average bandwidth\n\n" "$(AutoBWConf check AVERAGE CALC)"
		printf "  ${GRNct}3${CLRct}. Configure scale factor\n"
		printf "     Download: ${SETTING}%s%%${CLRct}  -  Upload: ${SETTING}%s%%${CLRct}\n\n" "$(AutoBWConf check SF DOWN)" "$(AutoBWConf check SF UP)"
		printf "  ${GRNct}4${CLRct}. Configure bandwidth limits\n"
		printf "     Upper Limit   Download: ${SETTING}%s Mbps${CLRct}  -  Upload: ${SETTING}%s Mbps${CLRct}\n" "$(AutoBWConf check ULIMIT DOWN)" "$(AutoBWConf check ULIMIT UP)"
		printf "     Lower Limit   Download: ${SETTING}%s Mbps${CLRct}  -  Upload: ${SETTING}%s Mbps${CLRct}\n\n" "$(AutoBWConf check LLIMIT DOWN)" "$(AutoBWConf check LLIMIT UP)"
		printf "  ${GRNct}5${CLRct}. Configure threshold for updating QoS bandwidth values\n"
		printf "     Download: ${SETTING}%s%%${CLRct} - Upload: ${SETTING}%s%%${CLRct}\n\n" "$(AutoBWConf check THRESHOLD DOWN)" "$(AutoBWConf check THRESHOLD UP)"
		printf "  ${GRNct}6${CLRct}. Toggle Auto Bandwidth\n"
		printf "     Currently: ${AUTOBW_MenuStatus}${CLRct}\n\n"
		printf "  ${GRNct}e${CLRct}. Go back\n"
		printf "\n${menuSepStr}\n\n"

		printf "Choose an option:  "
		read -r menuOption
		case "$menuOption" in
			1)
				printf "\n"
				Menu_AutoBandWidth_Update
				PressEnter
			;;
			2)
				while true
				do
					avrgeNum="$(AutoBWConf check AVERAGE CALC)"
					exitLoop=false
					while true
					do
						ScriptHeader
						printf " ${BOLD}Current number of speed tests to calculate average bandwidth: ${GRNct}${avrgeNum}${CLRct}\n\n"
						printf " ${BOLD}Enter the number of speed tests to be used when calculating\n"
						printf " the average bandwidth [${GRNct}2-30${CLRct}] (e=Exit)${CLRct}:  "
						read -r avrgNumInput
						if [ -z "$avrgNumInput" ] && \
						   echo "$avrgeNum" | grep -qE "^([1-9][0-9]?)$" && \
						   [ "$avrgeNum" -ge 2 ] && [ "$avrgeNum" -le 30 ]
						then
							exitLoop=true
							break
						elif [ "$avrgNumInput" = "e" ]
						then
							exitLoop=true
							break
						elif ! Validate_Number "$avrgNumInput"
						then
							printf "\n${ERR}Please enter a valid number [2-30].${CLRct}\n\n"
							PressEnter
						elif [ "$avrgNumInput" -lt 2 ] || [ "$avrgNumInput" -gt 30 ]
						then
							printf "\n${ERR}Please enter a number between 2 and 30.${CLRct}\n\n"
							PressEnter
						else
							avrgeNum="$avrgNumInput"
							break
						fi
					done

					if [ "$exitLoop" = "false" ]
					then
						AutoBWConf update AVERAGE CALC "$avrgeNum"
					fi
					break
				done

				if [ "$exitLoop" = "false" ]
				then
					echo ; PressEnter
				fi
			;;
			3)
				while true
				do
					updownCFG=""
					updownSTR=""
					exitLoop=false
					percntVal=""
					percntUPL="$(AutoBWConf check SF UP)"
					percntDWN="$(AutoBWConf check SF DOWN)"

					while true
					do
						ScriptHeader
						printf " ${BOLD}Configure the scale factor for${CLRct}:\n\n"
						printf "  ${GRNct}1${CLRct}. Download [${SETTING}%s%%${CLRct}]\n" "$percntDWN"
						printf "  ${GRNct}2${CLRct}. Upload [${SETTING}%s%%${CLRct}]\n\n" "$percntUPL"
						printf "  ${GRNct}e${CLRct}. Go back\n\n"
						printf "Choose an option:  "
						read -r autobwChoiceSF

						if [ -z "$autobwChoiceSF" ] && \
						   echo "$percntUPL" | grep -qE "^([1-9][0-9]*)$" && \
						   echo "$percntDWN" | grep -qE "^([1-9][0-9]*)$" && \
						   [ "$percntUPL" -ge 1 ] && [ "$percntUPL" -le 100 ] && \
						   [ "$percntDWN" -ge 1 ] && [ "$percntDWN" -le 100 ]
						then
							exitLoop=true
							break
						elif [ "$autobwChoiceSF" = "e" ]
						then
							exitLoop=true
							break
						elif ! Validate_Number "$autobwChoiceSF"
						then
							printf "\n${ERR}Please enter a valid number [1-2].${CLRct}\n\n"
							PressEnter
						elif [ "$autobwChoiceSF" -lt 1 ] || [ "$autobwChoiceSF" -gt 2 ]
						then
							printf "\n${ERR}Please enter a number between 1 and 2.${CLRct}\n\n"
							PressEnter
						elif [ "$autobwChoiceSF" -eq 1 ]
						then
							updownCFG="DOWN"
							updownSTR="Download"
							break
						elif [ "$autobwChoiceSF" -eq 2 ]
						then
							updownCFG="UP"
							updownSTR="Upload"
							break
						fi
					done

					if "$exitLoop"
					then break
					fi

					printf "\n Enter percentage scale factor for ${GRNct}%s${CLRct} [${GRNct}1-100${CLRct}]:  " "$updownSTR"
					read -r autobwValueSF
					if [ -z "$autobwValueSF" ] && \
					   { { [ "$updownCFG" = "UP" ] && \
					       echo "$percntUPL" | grep -qE "^([1-9][0-9]*)$" && \
					       [ "$percntUPL" -ge 1 ] && [ "$percntUPL" -le 100 ]
					     } || \
					     { [ "$updownCFG" = "DOWN" ] && \
					       echo "$percntDWN" | grep -qE "^([1-9][0-9]*)$" && \
					       [ "$percntDWN" -ge 1 ] && [ "$percntDWN" -le 100 ]
					     } ; }
					then
						exitLoop=false
					elif [ "$autobwValueSF" = "e" ]
					then
						exitLoop=true
					elif ! Validate_Number "$autobwValueSF"
					then
						printf "\n${ERR}Please enter a valid number [1-100].${CLRct}\n\n"
						PressEnter
					elif [ "$autobwValueSF" -lt 1 ] || [ "$autobwValueSF" -gt 100 ]
					then
						printf "\n${ERR}Please enter a number between 1 and 100.${CLRct}\n\n"
						PressEnter
					else
						percntVal="$autobwValueSF"
					fi

					if "$exitLoop"
					then break
					fi
					if [ -n "$percntVal" ]
					then
						AutoBWConf update SF "$updownCFG" "$percntVal"
					fi
				done

				if [ "$exitLoop" = "false" ]
				then
					echo ; PressEnter
				fi
			;;
			4)
				while true
				do
					updownCFG=""
					updownSTR=""
					exitLoopA=false
					exitLoopB=false
					limitHiLoVal=""
					limitHiLoCFG=""
					limitHiLoSTR=""
					upperLimitSTR=""
					lowerLimitSTR=""

					while true
					do
						ScriptHeader
						printf " ${BOLD}Select a bandwidth to set limits for${CLRct}:\n\n"
						printf "  ${GRNct}1${CLRct}. Download\n"
						printf "  ${GRNct}2${CLRct}. Upload\n\n"
						printf "  ${GRNct}e${CLRct}. Go back\n\n"
						printf "Choose an option:  "
						read -r autobwChoice

						if [ -z "$autobwChoice" ] || [ "$autobwChoice" = "e" ]
						then
							exitLoopA=true
							break
						elif ! Validate_Number "$autobwChoice"
						then
							printf "\n${ERR}Please enter a valid number [1-2].${CLRct}\n\n"
							PressEnter
						elif [ "$autobwChoice" -lt 1 ] || [ "$autobwChoice" -gt 2 ]
						then
							printf "\n${ERR}Please enter a number between 1 and 2.${CLRct}\n\n"
							PressEnter
						elif [ "$autobwChoice" -eq 1 ]
						then
							updownCFG="DOWN"
							updownSTR="Download"
							break
						elif [ "$autobwChoice" -eq 2 ]
						then
							updownCFG="UP"
							updownSTR="Upload"
							break
						fi
					done

					if "$exitLoopA"
					then break
					fi

					while true
					do
						exitLoopB=false
						limitHiLoCFG=""
						limitHiLoSTR=""

						while true
						do
							if [ "$updownCFG" = "UP" ]
							then
								upperLimitSTR="$(AutoBWConf check ULIMIT UP) Mbps"
								lowerLimitSTR="$(AutoBWConf check LLIMIT UP) Mbps"
							else
								upperLimitSTR="$(AutoBWConf check ULIMIT DOWN) Mbps"
								lowerLimitSTR="$(AutoBWConf check LLIMIT DOWN) Mbps"
							fi
							printf "\n ${BOLD}Select a limit to set for ${GRNct}%s${CLRct}${CLRct}:\n\n" "$updownSTR"
							printf "  ${GRNct}1${CLRct}. Upper [${SETTING}%s${CLRct}]\n" "$upperLimitSTR"
							printf "  ${GRNct}2${CLRct}. Lower [${SETTING}%s${CLRct}]\n" "$lowerLimitSTR"
							printf "\n  ${GRNct}e${CLRct}. Go back\n\n"
							printf "Choose an option:  "
							read -r autobwLimit

							if [ -z "$autobwLimit" ] || [ "$autobwLimit" = "e" ]
							then
								exitLoopB=true
								break
							elif ! Validate_Number "$autobwLimit"
							then
								printf "\n${ERR}Please enter a valid number [1-2].${CLRct}\n\n"
								PressEnter ; echo
							elif [ "$autobwLimit" -lt 1 ] || [ "$autobwLimit" -gt 2 ]
							then
								printf "\n${ERR}Please enter a number between 1 and 2.${CLRct}\n\n"
								PressEnter ; echo
							elif [ "$autobwLimit" -eq 1 ]
							then
								limitHiLoCFG="ULIMIT"
								limitHiLoSTR="Upper"
								break
							elif [ "$autobwLimit" -eq 2 ]
							then
								limitHiLoCFG="LLIMIT"
								limitHiLoSTR="Lower"
								break
							fi
						done

						if "$exitLoopB"
						then break
						fi

						while true
						do
							printf "\n Enter value to set ${GRNct}%s${CLRct} limit for ${GRNct}%s${CLRct}" "$limitHiLoSTR" "$updownSTR"
							if [ "$limitHiLoSTR" = "Lower" ]
							then printf ":  "
							else printf "\n [0 = Unlimited Upper Limit]:  "
							fi
							read -r autobwLimitVal

							if [ -z "$autobwLimitVal" ] || [ "$autobwLimitVal" = "e" ]
							then
								exitLoopB=false
								limitHiLoVal=""
								break
							elif ! Validate_Number "$autobwLimitVal"
							then
								printf "\n${ERR}Please enter a valid number.${CLRct}\n\n"
								PressEnter ; echo
							else
								limitHiLoVal="$autobwLimitVal"
								break
							fi
						done

						if "$exitLoopB"
						then break
						fi
						if [ -n "$limitHiLoVal" ]
						then
							AutoBWConf update "$limitHiLoCFG" "$updownCFG" "$limitHiLoVal"
						fi
					done

					if "$exitLoopA"
					then break
					fi
				done

				if [ "$exitLoopA" = "false" ]
				then
					echo ; PressEnter
				fi
			;;
			5)
				while true
				do
					updownCFG=""
					updownSTR=""
					exitLoop=false
					percntVal=""
					percntUPL="$(AutoBWConf check THRESHOLD UP)"
					percntDWN="$(AutoBWConf check THRESHOLD DOWN)"

					while true
					do
						ScriptHeader
						printf " ${BOLD}Configure the threshold for:${CLRct}\n\n"
						printf "  ${GRNct}1${CLRct}. Download [${SETTING}%s%%${CLRct}]\n" "$percntDWN"
						printf "  ${GRNct}2${CLRct}. Upload [${SETTING}%s%%${CLRct}]\n\n" "$percntUPL"
						printf "  ${GRNct}e${CLRct}. Go back\n\n"
						printf "Choose an option:  "
						read -r autobwChoiceTH

						if [ -z "$autobwChoiceTH" ] && \
						   echo "$percntUPL" | grep -qE "^(0|[1-9][0-9]*)$" && \
						   echo "$percntDWN" | grep -qE "^(0|[1-9][0-9]*)$" && \
						   [ "$percntUPL" -ge 0 ] && [ "$percntUPL" -le 100 ] && \
						   [ "$percntDWN" -ge 0 ] && [ "$percntDWN" -le 100 ]
						then
							exitLoop=true
							break
						elif [ "$autobwChoiceTH" = "e" ]
						then
							exitLoop=true
							break
						elif ! Validate_Number "$autobwChoiceTH"
						then
							printf "\n${ERR}Please enter a valid number [1-2].${CLRct}\n\n"
							PressEnter
						elif [ "$autobwChoiceTH" -lt 1 ] || [ "$autobwChoiceTH" -gt 2 ]
						then
							printf "\n${ERR}Please enter a number between 1 and 2.${CLRct}\n\n"
							PressEnter
						elif [ "$autobwChoiceTH" -eq 1 ]
						then
							updownCFG="DOWN"
							updownSTR="Download"
							break
						elif [ "$autobwChoiceTH" -eq 2 ]
						then
							updownCFG="UP"
							updownSTR="Upload"
							break
						fi
					done

					if "$exitLoop"
					then break
					fi

					printf "\n Enter percentage to use for ${GRNct}%s${CLRct} threshold [${GRNct}0-100${CLRct}]:  " "$updownSTR"
					read -r autobwValueTH
					if [ -z "$autobwValueTH" ] && \
					   { { [ "$updownCFG" = "UP" ] && \
					       echo "$percntUPL" | grep -qE "^(0|[1-9][0-9]*)$" && \
					       [ "$percntUPL" -ge 0 ] && [ "$percntUPL" -le 100 ]
					     } || \
					     { [ "$updownCFG" = "DOWN" ] && \
					       echo "$percntDWN" | grep -qE "^(0|[1-9][0-9]*)$" && \
					       [ "$percntDWN" -ge 0 ] && [ "$percntDWN" -le 100 ]
					     } ; }
					then
						exitLoop=false
					elif [ "$autobwValueTH" = "e" ]
					then
						exitLoop=true
					elif ! Validate_Number "$autobwValueTH"
					then
						printf "\n${ERR}Please enter a valid number [0-100].${CLRct}\n\n"
						PressEnter
					elif [ "$autobwValueTH" -lt 0 ] || [ "$autobwValueTH" -gt 100 ]
					then
						printf "\n${ERR}Please enter a number between 0 and 100.${CLRct}\n\n"
						PressEnter
					else
						percntVal="$autobwValueTH"
					fi

					if "$exitLoop"
					then break
					fi
					if [ -n "$percntVal" ]
					then
						AutoBWConf update THRESHOLD "$updownCFG" "$percntVal"
					fi
				done

				if [ "$exitLoop" = "false" ]
				then
					echo ; PressEnter
				fi
			;;
			6)
				printf "\n"
				if [ "$(AutoBWEnable check)" = "true" ]
				then
					AutoBWEnable disable
				elif [ "$(AutoBWEnable check)" = "false" ]
				then
					AutoBWEnable enable
					if [ "$(ExcludeFromQoS check)" = "false" ]
					then
						Print_Output false "Enabling \"Exclude from QoS\" since it's required to enable AutoBW." "$WARN"
						ExcludeFromQoS enable
						PressEnter
					fi
				fi
			;;
			e)
				break
			;;
			*)
				_HandleInvalidMenuOption_
				PressEnter
			;;
		esac
	done
}

##----------------------------------------##
## Modified by Martinski W. [2025-Jun-20] ##
##----------------------------------------##
Menu_AutoBandWidth_Update()
{
	if [ "$(nvram get qos_enable)" -eq 0 ]
	then
		Print_Output true "QoS is NOT enabled, please enable this in the Asus WebUI." "$ERR"
		return 1
	fi

	local foundError  foundLocked  resultStr
	local dwnSpdKbps  uplSpdKbps  sqlProcSuccess

	TZ="$(cat /etc/TZ)"
	export TZ

	dwnSF="$(AutoBWConf check SF DOWN | awk '{printf ($1/100)}')"
	uplSF="$(AutoBWConf check SF UP | awk '{printf ($1/100)}')"

	dwnSpdKbps=0
	dlimitlow="$(($(AutoBWConf check LLIMIT DOWN)*1024))"
	dlimithigh="$(($(AutoBWConf check ULIMIT DOWN)*1024))"

	uplSpdKbps=0
	ulimitlow="$(($(AutoBWConf check LLIMIT UP)*1024))"
	ulimithigh="$(($(AutoBWConf check ULIMIT UP)*1024))"
	avrgCalc="$(AutoBWConf check AVERAGE CALC)"

	local abwIndx=0
	sqlProcSuccess=true
	rm -f /tmp/spdbwDownload /tmp/spdbwUpload

	metricList="Download Upload"
	for metric in $metricList
	do
		abwIndx="$((abwIndx + 1))"
		{
		   echo ".mode list"
		   echo ".headers off"
		   echo ".output /tmp/spdbw$metric"
		   echo "PRAGMA temp_store=1;"
		   echo "SELECT avg($metric) FROM (SELECT $metric FROM spdstats_WAN ORDER BY [Timestamp] DESC LIMIT $avrgCalc);"
		} > /tmp/spdTest-autobw.sql
		_ApplyDatabaseSQLCmds_ /tmp/spdTest-autobw.sql "abw${abwIndx}"
		rm -f /tmp/spdTest-autobw.sql

		if "$foundError" || "$foundLocked"
		then
		    sqlProcSuccess=false
		    Print_Output true "AutoBW $metric Update ${resultStr}" "$ERR"
		fi
	done

	autobwOutFile="$SCRIPT_STORAGE_DIR/.autobwoutfile"
	printf "AutoBW report - %s\n\n" "$(date +'%c')" > "$autobwOutFile"

	[ -s /tmp/spdbwDownload ] && \
	dwnSpdKbps="$(echo "$(awk '{printf (1024*$1)}' /tmp/spdbwDownload)" "$dwnSF" | awk '{printf int($1*$2)}')"

	[ -s /tmp/spdbwUpload ] && \
	uplSpdKbps="$(echo "$(awk '{printf (1024*$1)}' /tmp/spdbwUpload)" "$uplSF" | awk '{printf int($1*$2)}')"

	rm -f /tmp/spdbwDownload /tmp/spdbwUpload

	if [ "$dwnSpdKbps" -lt "$dlimitlow" ]
	then
		Print_Output true "Download speed ($dwnSpdKbps Kbps) < lower limit ($dlimitlow Kbps)" "$WARN" | tee -a "$autobwOutFile"
		dwnSpdKbps="$dlimitlow"
	elif [ "$dwnSpdKbps" -gt "$dlimithigh" ] && [ "$dlimithigh" -gt 0 ]
	then
		Print_Output true "Download speed ($dwnSpdKbps Kbps) > upper limit ($dlimithigh Kbps)" "$WARN" | tee -a "$autobwOutFile"
		dwnSpdKbps="$dlimithigh"
	fi

	if [ "$uplSpdKbps" -lt "$ulimitlow" ]
	then
		Print_Output true "Upload speed ($uplSpdKbps Kbps) < lower limit ($ulimitlow Kbps)" "$WARN" | tee -a "$autobwOutFile"
		uplSpdKbps="$ulimitlow"
	elif [ "$uplSpdKbps" -gt "$ulimithigh" ] && [ "$ulimithigh" -gt 0 ]
	then
		Print_Output true "Upload speed ($uplSpdKbps Kbps) > upper limit ($ulimithigh Kbps)" "$WARN" | tee -a "$autobwOutFile"
		uplSpdKbps="$ulimithigh"
	fi

	old_uspdkbps="$(nvram get qos_obw)"
	old_dspdkbps="$(nvram get qos_ibw)"

	bw_changed="false"

	dbw_threshold="$(AutoBWConf check THRESHOLD DOWN | awk '{printf ($1/100)}')"

	if [ "$dwnSpdKbps" -gt "$(echo "$old_dspdkbps" "$dbw_threshold" | awk '{printf int($1+$1*$2)}')" ] || \
	   [ "$dwnSpdKbps" -lt "$(echo "$old_dspdkbps" "$dbw_threshold" | awk '{printf int($1-$1*$2)}')" ]
	then
		bw_changed="true"
		nvram set qos_ibw="$(echo "$dwnSpdKbps" | cut -d'.' -f1)"
		Print_Output true "Setting QoS Download Speed to $dwnSpdKbps Kbps (was $old_dspdkbps Kbps)" "$PASS" | tee -a "$autobwOutFile"
	else
		Print_Output true "Calculated Download speed ($dwnSpdKbps Kbps) does not exceed $(AutoBWConf check THRESHOLD DOWN)% threshold of existing value ($old_dspdkbps Kbps)" "$WARN" | tee -a "$autobwOutFile"
	fi

	ubw_threshold="$(AutoBWConf check THRESHOLD UP | awk '{printf ($1/100)}')"

	if [ "$uplSpdKbps" -gt "$(echo "$old_uspdkbps" "$ubw_threshold" | awk '{printf int($1+$1*$2)}')" ] || \
	   [ "$uplSpdKbps" -lt "$(echo "$old_uspdkbps" "$ubw_threshold" | awk '{printf int($1-$1*$2)}')" ]
	then
		bw_changed="true"
		nvram set qos_obw="$(echo "$uplSpdKbps" | cut -d'.' -f1)"
		Print_Output true "Setting QoS Upload Speed to $uplSpdKbps Kbps (was $old_uspdkbps Kbps)" "$PASS" | tee -a "$autobwOutFile"
	else
		Print_Output true "Calculated Upload speed ($uplSpdKbps Kbps) does not exceed $(AutoBWConf check THRESHOLD UP)% threshold of existing value ($old_uspdkbps Kbps)" "$WARN" | tee -a "$autobwOutFile"
	fi

	if [ "$bw_changed" = "true" ]
	then
		nvram commit
		service "restart_qos;restart_firewall" >/dev/null 2>&1
		printf "AutoBW made changes to QoS bandwidth, QoS will be restarted" >> "$autobwOutFile"
	else
		printf "No changes made to QoS by AutoBW" >> "$autobwOutFile"
	fi

	sed -i 's/[^a-zA-Z0-9():%<>-]/ /g;s/  [0-1]m//g;s/  3[0-9]m//g' "$autobwOutFile"

	Clear_Lock
}

##-------------------------------------##
## Added by Martinski W. [2025-Mar-01] ##
##-------------------------------------##
_RemoveMenuAddOnsSection_()
{
   if [ $# -lt 2 ] || [ -z "$1" ] || [ -z "$2" ] || \
      ! echo "$1" | grep -qE "^[1-9][0-9]*$" || \
      ! echo "$2" | grep -qE "^[1-9][0-9]*$" || \
      [ "$1" -ge "$2" ]
   then return 1 ; fi
   local BEGINnum="$1"  ENDINnum="$2"

   if [ -n "$(sed -E "${BEGINnum},${ENDINnum}!d;/${webPageLineTabExp}/!d" "$TEMP_MENU_TREE")" ]
   then return 1
   fi
   sed -i "${BEGINnum},${ENDINnum}d" "$TEMP_MENU_TREE"
   return 0
}

##-------------------------------------##
## Added by Martinski W. [2025-Mar-01] ##
##-------------------------------------##
_FindandRemoveMenuAddOnsSection_()
{
   local BEGINnum  ENDINnum  retCode=1

   if grep -qE "^${BEGIN_MenuAddOnsTag}$" "$TEMP_MENU_TREE" && \
      grep -qE "^${ENDIN_MenuAddOnsTag}$" "$TEMP_MENU_TREE"
   then
       BEGINnum="$(grep -nE "^${BEGIN_MenuAddOnsTag}$" "$TEMP_MENU_TREE" | awk -F ':' '{print $1}')"
       ENDINnum="$(grep -nE "^${ENDIN_MenuAddOnsTag}$" "$TEMP_MENU_TREE" | awk -F ':' '{print $1}')"
       _RemoveMenuAddOnsSection_ "$BEGINnum" "$ENDINnum" && retCode=0
   fi

   if grep -qE "^${webPageMenuAddons}$" "$TEMP_MENU_TREE" && \
      grep -qE "${webPageHelpSupprt}$" "$TEMP_MENU_TREE"
   then
       BEGINnum="$(grep -nE "^${webPageMenuAddons}$" "$TEMP_MENU_TREE" | awk -F ':' '{print $1}')"
       ENDINnum="$(grep -nE "${webPageHelpSupprt}$" "$TEMP_MENU_TREE" | awk -F ':' '{print $1}')"
       if [ -n "$BEGINnum" ] && [ -n "$ENDINnum" ] && [ "$BEGINnum" -lt "$ENDINnum" ]
       then
           BEGINnum="$((BEGINnum - 2))" ; ENDINnum="$((ENDINnum + 3))"
           if [ "$(sed -n "${BEGINnum}p" "$TEMP_MENU_TREE")" = "," ] && \
              [ "$(sed -n "${ENDINnum}p" "$TEMP_MENU_TREE")" = "}" ]
           then
               _RemoveMenuAddOnsSection_ "$BEGINnum" "$ENDINnum" && retCode=0
           fi
       fi
   fi
   return "$retCode"
}

##----------------------------------------##
## Modified by Martinski W. [2025-Apr-30] ##
##----------------------------------------##
Menu_Uninstall()
{
	if [ -n "$PPID" ]; then
		ps | grep -v grep | grep -v $$ | grep -v "$PPID" | grep -i "$SCRIPT_NAME_LOWER" | grep generate | awk '{print $1}' | xargs kill -9 >/dev/null 2>&1
	else
		ps | grep -v grep | grep -v $$ | grep -i "$SCRIPT_NAME_LOWER" | grep generate | awk '{print $1}' | xargs kill -9 >/dev/null 2>&1
	fi

	PROC_NAME=""
	SPEEDTEST_BINARY=""
	if [ "$(SpeedtestBinary check)" = "builtin" ]
	then
		PROC_NAME="$BUILTIN_OOKLA_PROC"
		SPEEDTEST_BINARY="$BUILTIN_OOKLA_BINARY"
	elif [ "$(SpeedtestBinary check)" = "external" ]
	then
		PROC_NAME="$EXTERNL_OOKLA_PROC"
		SPEEDTEST_BINARY="$EXTERNL_OOKLA_BINARY"
	fi

	if [ -n "$(pidof "$PROC_NAME")" ]
	then killall -q "$PROC_NAME"
	fi
	Print_Output true "Removing $SCRIPT_NAME..." "$PASS"
	Auto_Startup delete 2>/dev/null
	Auto_Cron delete 2>/dev/null
	Auto_ServiceEvent delete 2>/dev/null
	Auto_OpenVPN_Event delete 2>/dev/null
	Auto_WG_ClientEvent delete 2>/dev/null
	Shortcut_Script delete

	LOCKFILE=/tmp/addonwebui.lock
	FD=386
	eval exec "$FD>$LOCKFILE"
	flock -x "$FD"

	Get_WebUI_Page "$SCRIPT_DIR/spdstats_www.asp"
	if [ -n "$MyWebPage" ] && \
	   [ "$MyWebPage" != "NONE" ] && \
	   [ -f "$TEMP_MENU_TREE" ]
	then
		sed -i "\\~$MyWebPage~d" "$TEMP_MENU_TREE"
		rm -f "$SCRIPT_WEBPAGE_DIR/$MyWebPage"
		rm -f "$SCRIPT_WEBPAGE_DIR/$(echo "$MyWebPage" | cut -f1 -d'.').title"
		_FindandRemoveMenuAddOnsSection_
		umount /www/require/modules/menuTree.js
		mount -o bind "$TEMP_MENU_TREE" /www/require/modules/menuTree.js
	fi

	flock -u "$FD"
	rm -f "$SCRIPT_DIR/spdstats_www.asp" 2>/dev/null

	printf "\n${BOLD}Do you want to delete %s stats and config? (y/n)${CLEARFORMAT}  " "$SCRIPT_NAME"
	read -r confirm
	case "$confirm" in
		y|Y)
			rm -rf "$SCRIPT_DIR" 2>/dev/null
			rm -rf "$SCRIPT_STORAGE_DIR" 2>/dev/null
		;;
		*)
			:
		;;
	esac

	SETTINGSFILE="/jffs/addons/custom_settings.txt"
	sed -i '/spdmerlin_version_local/d' "$SETTINGSFILE"
	sed -i '/spdmerlin_version_server/d' "$SETTINGSFILE"

	rm -rf "$SCRIPT_WEB_DIR" 2>/dev/null
	rm -rf "$OOKLA_DIR" 2>/dev/null
	rm -rf "$OOKLA_LICENSE_DIR" 2>/dev/null
	rm -f "/jffs/scripts/$SCRIPT_NAME_LOWER" 2>/dev/null
	Clear_Lock
	Print_Output true "Uninstall completed" "$PASS"
}

##----------------------------------------##
## Modified by Martinski W. [2025-Oct-26] ##
##----------------------------------------##
NTP_Ready()
{
	local theSleepDelay=15  ntpMaxWaitSecs=600  ntpWaitSecs  doLockCheck=true

	if [ $# -gt 0 ] && [ "$1" = "noLockCheck" ]
	then doLockCheck=false
	fi

	if [ "$(nvram get ntp_ready)" -eq 0 ]
	then
		if "$doLockCheck"
		then Check_Lock
		else theSleepDelay=5
		fi
		Print_Output true "Waiting for NTP to sync..." "$WARN"

		ntpWaitSecs=0
		while [ "$(nvram get ntp_ready)" -eq 0 ] && [ "$ntpWaitSecs" -lt "$ntpMaxWaitSecs" ]
		do
			if [ "$ntpWaitSecs" -gt 0 ] && [ "$((ntpWaitSecs % 30))" -eq 0 ]
			then
			    Print_Output true "Waiting for NTP to sync [$ntpWaitSecs secs]..." "$WARN"
			fi
			sleep "$theSleepDelay"
			ntpWaitSecs="$((ntpWaitSecs + theSleepDelay))"
		done

		if [ "$ntpWaitSecs" -ge "$ntpMaxWaitSecs" ]
		then
			Print_Output true "NTP failed to sync after 10 minutes. Please resolve!" "$CRIT"
			"$doLockCheck" && Clear_Lock
			exit 1
		else
			Print_Output true "NTP has synced [$ntpWaitSecs secs]. $SCRIPT_NAME will now continue." "$PASS"
			"$doLockCheck" && Clear_Lock
		fi
	fi
}

##----------------------------------------##
## Modified by Martinski W. [2025-Oct-26] ##
##----------------------------------------##
Entware_Ready()
{
	local theSleepDelay=10  maxSleepTimer=150  sleepTimerSecs  doLockCheck=true

	if [ $# -gt 0 ] && [ "$1" = "noLockCheck" ]
	then doLockCheck=false
	fi

	if [ ! -f /opt/bin/opkg ]
	then
		if "$doLockCheck"
		then Check_Lock
		else theSleepDelay=5
		fi

		sleepTimerSecs=0
		while [ ! -f /opt/bin/opkg ] && [ "$sleepTimerSecs" -lt "$maxSleepTimer" ]
		do
			if [ "$((sleepTimerSecs % 10))" -eq 0 ]
			then
			    Print_Output true "Entware NOT found. Wait for Entware to be ready [$sleepTimerSecs secs]..." "$WARN"
			fi
			sleep "$theSleepDelay"
			sleepTimerSecs="$((sleepTimerSecs + theSleepDelay))"
		done

		if [ ! -f /opt/bin/opkg ]
		then
			Print_Output true "Entware NOT found and is required for $SCRIPT_NAME to run, please resolve!" "$CRIT"
			"$doLockCheck" && Clear_Lock
			exit 1
		else
			Print_Output true "Entware found [$sleepTimerSecs secs]. $SCRIPT_NAME will now continue." "$PASS"
			"$doLockCheck" && Clear_Lock
		fi
	fi
}

### function based on @dave14305's FlexQoS about function ###
##----------------------------------------##
## Modified by Martinski W. [2025-Jul-11] ##
##----------------------------------------##
Show_About()
{
	printf "About ${MGNTct}${SCRIPT_VERS_INFO}${CLRct}\n"
	cat <<EOF
  $SCRIPT_NAME is an internet speedtest and monitoring tool for
  AsusWRT Merlin with charts for daily, weekly and monthly summaries.
  It tracks download/upload bandwidth as well as latency, jitter and
  packet loss.

License
  $SCRIPT_NAME is free to use under the GNU General Public License
  version 3 (GPL-3.0) https://opensource.org/licenses/GPL-3.0

Help & Support
  https://www.snbforums.com/forums/asuswrt-merlin-addons.60/?prefix_id=19

Source code
  https://github.com/AMTM-OSR/$SCRIPT_NAME
EOF
	printf "\n"
}

### function based on @dave14305's FlexQoS show_help function ###
##----------------------------------------##
## Modified by Martinski W. [2025-Oct-27] ##
##----------------------------------------##
Show_Help()
{
	printf " WebUI for %s is available at:\n ${SETTING}%s${CLRct}\n\n" "$SCRIPT_NAME" "$(Get_WebUI_URL)"
	printf "HELP ${MGNTct}${SCRIPT_VERS_INFO}${CLRct}\n"
	cat <<EOF
Available commands:
  $SCRIPT_NAME_LOWER about            explains functionality
  $SCRIPT_NAME_LOWER update           checks for updates
  $SCRIPT_NAME_LOWER forceupdate      updates to latest version (force update)
  $SCRIPT_NAME_LOWER startup force    runs startup actions such as mount WebUI tab
  $SCRIPT_NAME_LOWER install          installs script
  $SCRIPT_NAME_LOWER uninstall        uninstalls script
  $SCRIPT_NAME_LOWER generate         run speedtest and save to database. also runs outputcsv
  $SCRIPT_NAME_LOWER outputcsv        create CSVs from database, used by WebUI and export
  $SCRIPT_NAME_LOWER enable           enable automatic speedtests
  $SCRIPT_NAME_LOWER disable          disable automatic speedtests
  $SCRIPT_NAME_LOWER develop          switch to development branch version
  $SCRIPT_NAME_LOWER stable           switch to stable/production branch version
EOF
	printf "\n"
}

##-------------------------------------##
## Added by Martinski W. [2025-Jan-04] ##
##-------------------------------------##
TMPDIR="$SHARE_TEMP_DIR"
SQLITE_TMPDIR="$TMPDIR"
export SQLITE_TMPDIR TMPDIR

if [ -d "$TMPDIR" ]
then sqlDBLogFilePath="${TMPDIR}/$sqlDBLogFileName"
else sqlDBLogFilePath="/tmp/var/tmp/$sqlDBLogFileName"
fi
_SQLCheckDBLogFileSize_

_SetParameters_
JFFS_LowFreeSpaceStatus="OK"
updateJFFS_SpaceInfo=false
vpnClientUpIDstr=""
vpnClientUpEvent=false
vpnClientDownEvent=false

if [ "$SCRIPT_BRANCH" = "master" ]
then SCRIPT_VERS_INFO=""
else SCRIPT_VERS_INFO="[$versionDev_TAG]"
fi

##----------------------------------------##
## Modified by Martinski W. [2025-Oct-12] ##
##----------------------------------------##
if [ $# -eq 0 ] || [ -z "$1" ]
then
	NTP_Ready
	Entware_Ready
	if [ ! -f /opt/bin/sqlite3 ] && [ -x /opt/bin/opkg ]
	then
		Print_Output true "Installing required version of sqlite3 from Entware" "$PASS"
		opkg update
		opkg install sqlite3-cli
	fi

	Create_Dirs
	Conf_Exists
	if [ "$(SpeedtestBinary check)" = "builtin" ]
	then
		echo "$BUILTIN_OOKLA_BINARY" > /tmp/spdmerlin-binary
	elif [ "$(SpeedtestBinary check)" = "external" ]
	then
		echo "$EXTERNL_OOKLA_BINARY" > /tmp/spdmerlin-binary
	fi
	ScriptStorageLocation load
	Create_Symlinks
	Process_Upgrade

	Auto_Startup create 2>/dev/null
	if AutomaticMode check
	then Auto_Cron create 2>/dev/null
	else Auto_Cron delete 2>/dev/null
	fi
	Set_Version_Custom_Settings local "$SCRIPT_VERSION"
	Auto_ServiceEvent create 2>/dev/null
	Auto_OpenVPN_Event create 2>/dev/null
	Auto_WG_ClientEvent create 2>/dev/null
	Shortcut_Script create
	_CheckFor_WebGUI_Page_
	ScriptHeader
	MainMenu
	exit 0
fi

##----------------------------------------##
## Modified by Martinski W. [2026-Feb-18] ##
##----------------------------------------##
case "$1" in
	install)
		Check_Lock
		Menu_Install
		exit 0
	;;
	startup)
		shift
		Menu_Startup "$@"
		exit 0
	;;
	reset_interfaces)
		shift
		_Reset_Interface_States_ "$@"
		Clear_Lock
		exit 0
	;;
	generate)
		NTP_Ready
		Entware_Ready
		Check_Lock
		Run_Speedtest schedule
		Clear_Lock
		exit 0
	;;
	trimdb)
		NTP_Ready
		Entware_Ready
		Check_Lock
		_Trim_Database_
		_Optimize_Database_
		_UpdateDatabaseFileSizeInfo_
		Clear_Lock
		exit 0
	;;
	service_event)
		[ "$2" != "start" ] && exit 0
		updateJFFS_SpaceInfo=true
		if echo "$3" | grep -q "${SCRIPT_NAME_LOWER}spdtest"
		then
			rm -f /tmp/detect_spdtest.js
			rm -f /tmp/spd-result.txt
			rm -f /tmp/spd-stats.txt
			Check_Lock webui
			sleep 3
			Run_Speedtest_WebUI "$3"
			updateJFFS_SpaceInfo=false
			Clear_Lock
		elif echo "$3" | grep -q "${SCRIPT_NAME_LOWER}serverlistmanual"
		then
			Check_Lock webui
			spdifacename="$(echo "$3" | sed "s/${SCRIPT_NAME_LOWER}serverlistmanual_//" | cut -f1 -d'_' | tr 'a-z' 'A-Z')";
			GenerateServerList_WebUI "$spdifacename" "spdmerlin_manual_serverlist"
			Clear_Lock
		elif echo "$3" | grep -q "${SCRIPT_NAME_LOWER}serverlist"
		then
			Check_Lock webui
			spdifacename="$(echo "$3" | sed "s/${SCRIPT_NAME_LOWER}serverlist_//" | cut -f1 -d'_' | tr 'a-z' 'A-Z')";
			GenerateServerList_WebUI "$spdifacename" "spdmerlin_serverlist_$spdifacename"
			Clear_Lock
		elif [ "$3" = "${SCRIPT_NAME_LOWER}config" ]
		then
			Interfaces_FromSettings
			Conf_FromSettings
		elif [ "$3" = "${SCRIPT_NAME_LOWER}checkupdate" ]
		then
			Update_Check
		elif [ "$3" = "${SCRIPT_NAME_LOWER}doupdate" ]
		then
			Update_Version force unattended
		elif echo "$3" | grep -qE '^vpnclient[1-5]'
		then
			vpnClientUpIDstr="$(echo "$3" | sed 's/^vpnclient//')"
			Print_Output true "VPN Client tunnel is coming up." "$PASS"
			vpnClientUpEvent=true ; vpnClientDownEvent=false
			sleep 2
			_Reset_Interface_States_ force
			Clear_Lock
		fi
		"$updateJFFS_SpaceInfo" && _UpdateJFFS_FreeSpaceInfo_
		exit 0
	;;
	openvpn_event)
		if echo "$2" | grep -qE "^tun1[1-5]" && \
		   echo "$3" | grep -qE "^route-.*"
		then
			if [ "$3" = "route-pre-down" ]
			then
				Print_Output true "VPN Client tunnel is going down." "$PASS"
				vpnClientDownEvent=true ; vpnClientUpEvent=false
				Save_InterfacesUser_SAVEDBAK check
			elif [ "$3" = "route-up" ]
			then
				Print_Output true "VPN Client tunnel is coming up." "$PASS"
				vpnClientUpEvent=true ; vpnClientDownEvent=false
				vpnClientUpIDstr="$2"
				sleep 3
			fi
			_Reset_Interface_States_ force
			Clear_Lock
		fi
		exit 0
	;;
	wgclient_event)
		if [ "$2" = "stop" ]
		then
			Print_Output true "WireGuard Client tunnel is going down." "$PASS"
			vpnClientDownEvent=true ; vpnClientUpEvent=false
			Save_InterfacesUser_SAVEDBAK check
		elif [ "$2" = "start" ]
		then
			Print_Output true "WireGuard Client tunnel is coming up." "$PASS"
			vpnClientUpEvent=true ; vpnClientDownEvent=false
			vpnClientUpIDstr="wg$3"
			sleep 3
		fi
		_Reset_Interface_States_ force
		Clear_Lock
		exit 0
	;;
	outputcsv)
		NTP_Ready
		Entware_Ready
		Check_Lock
		Generate_CSVs
		Clear_Lock
		exit 0
	;;
	enable)
		Entware_Ready
		AutomaticMode enable
		exit 0
	;;
	disable)
		Entware_Ready
		AutomaticMode disable
		exit 0
	;;
	update)
		Update_Version
		exit 0
	;;
	forceupdate)
		Update_Version force
		exit 0
	;;
	amtmupdate)
		shift
		ScriptUpdateFromAMTM "$@"
		exit "$?"
	;;
	postupdate)
		Create_Dirs
		Conf_Exists
		if [ "$(SpeedtestBinary check)" = "builtin" ]
		then
			echo "$BUILTIN_OOKLA_BINARY" > /tmp/spdmerlin-binary
		elif [ "$(SpeedtestBinary check)" = "external" ]
		then
			echo "$EXTERNL_OOKLA_BINARY" > /tmp/spdmerlin-binary
		fi
		ScriptStorageLocation load true
		Create_Symlinks
		Process_Upgrade
		Auto_Startup create 2>/dev/null
		if AutomaticMode check
		then Auto_Cron create 2>/dev/null
		else Auto_Cron delete 2>/dev/null
		fi
		Auto_ServiceEvent create 2>/dev/null
		Auto_OpenVPN_Event create 2>/dev/null
		Auto_WG_ClientEvent create 2>/dev/null
		Shortcut_Script create
		Set_Version_Custom_Settings local "$SCRIPT_VERSION"
		Set_Version_Custom_Settings server "$SCRIPT_VERSION"
		exit 0
	;;
	checkupdate)
		Update_Check
		exit 0
	;;
	uninstall)
		Menu_Uninstall
		exit 0
	;;
	develop)
		SCRIPT_BRANCH="develop"
		SCRIPT_REPO="https://raw.githubusercontent.com/AMTM-OSR/$SCRIPT_NAME/$SCRIPT_BRANCH"
		Update_Version force
		exit 0
	;;
	stable)
		SCRIPT_BRANCH="master"
		SCRIPT_REPO="https://raw.githubusercontent.com/AMTM-OSR/$SCRIPT_NAME/$SCRIPT_BRANCH"
		Update_Version force
		exit 0
	;;
	about)
		ScriptHeader
		Show_About
		exit 0
	;;
	help)
		ScriptHeader
		Show_Help
		exit 0
	;;
	*)
		ScriptHeader
		Print_Output false "Parameter [$*] is NOT recognised." "$ERR"
		Print_Output false "For a list of available commands run: $SCRIPT_NAME_LOWER help" "$SETTING"
		exit 1
	;;
esac
