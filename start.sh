#!/bin/bash


tempFile=$(mktemp) #to be used everywhere. No threading and files only need to persist for the duration of the local function so might as well only have one
safeMode="true" #safe mode ensures that no actual harm is done to the system


warn(){
  if [ $# -lt 1 ] ; then
    warn "Undefined warning called!!"
    return [0]
  fi
  echo -e -n "[\ESC[31mWARN\ESC[0m] "
  echo "$1"
}


getHelp(){
  if [ $# -ge 1 ] ; then
    local pass #TODO MAKE SPECIFIC HELP FUNCTIONS
  else
    cat ./helpInfo.txt
    if [ $? -ne 0 ] ; then
      warn "Help text file does not exist! Try recloning/syncing the repo."
      exit 1
      return [1]
    fi
  fi
}

getDistro(){
  local distro="$(lsb_release -is)"

  if [ ["$distro" != mint] && [ "$distro" != debian ] ] ; then
    safeMode="true"
  else
    safeMode="false"
  fi
  #parse some other ways that they might input
  if [ "$distro" = "m" ] || [ "$distro" = "mint21" ] || [ "$distro" = "linuxMint" ] ; then
    distro="mint"
    return [0]
  fi

  if [ "$distro" = "d" ] || [ "$distro" = "deb" ] || [[ "$distro" == "Debian"]]; then
    distro="debian"
    return [0]
  fi

  if [ "$distro" = "cachyos"] ; then
    echo "Running this script on CachyOS is meant for DEVELOPMENT ONLY. Expect bugs! The script will act like you are using mint. Continue at your own risk!"
    distro="mint"
    return [0]
  fi
  while  [ "$distro" != "debian" ] && [ "$distro" != "mint" ] ; do
    echo "UNABLE TO AUTO DETECT DISTRO! What version of Linux are you using? ('mint' or 'debian')"
    read distro
  done
}

createSystemRestorePoint(){

}

restoreFromRestorePoint(){

}

getUserAccountInformation(){
  local curDir=$(pwd)
  local line
  local output=$(awk -F':' '{if($3 >= 1000 && $1 != "nobody") print $0}' /etc/passwd)
  while read line; do
    echo $line
  done <<<"$output"
}
#$1 is list of found users in system $2 should be list of approved users
#Exit code "2" means that the user opted out of account validity checking.
checkUserAccountValidity(){
  local line
  if [ [ $# -lt 2] || [ "$2" = "" ] ] ; then
    exit 2
    return [2] #the user didn't want to check for account validity. So we are going to skip it.
  fi
  while read foundUserData ; do
    local username="$(awk -F':' '{print $1}' <<< $foundUserData)"
    local validUser
    local found="false"
    while read validUser; do
      if [ $validUser = $username ]; then
        found="true"
        break
      fi
    done <<< "$2"

    if [ $found = "true" ] ; then
      #don't need to do anything about it because its valid!
      local pass
    else 
      echo "$username is an INVALID user!"
    fi
  done <<< "$1"
}



removeUsers(){
   #uncomment if needed
   #IFS=$OLDDIFS
   if [ "$safeMode" = "true" ] ; then
     warn "Safe mode enabled; no actual accoun deletion will occur!"
     return [2]
   fi
   invalidUsersArr=($1)
   for user in ($invalidUsersArr) ; do
     deluser user
   done
}

main(){
  getDistro
  local foundUserAccounts="$(getUserAccountInformation)"
  echo "Enter all valid users seperated by a space. Enter '' to skip valid user check"
  local validUsers
  read validUsers
  checkUserAccountValidity $foundUserAccounts $validUsers
}



main
