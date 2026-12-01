#!/bin/bash


#tempFile=$(mktemp) #to be used everywhere. No threading and files only need to persist for the duration of the local function so might as well only have one
safeMode="true" #safe mode ensures that no actual harm is done to the system


warn(){
  if [ $# -lt 1 ] ; then
    warn "Undefined warning called!!"
    return 0
  fi
  echo -e -n "[\033[31mWARN\033[0m] "
  echo "$1"
  return 0
}

notify(){
  if [[ $# -lt 1 ]] ; then
    warn "Undefined note called!!"
    return 0
  fi
  echo -e -n "[\033[93mNOTE\033[0m] "
  echo "$1"
  return 0
}


getHelp(){
  if [ $# -ge 1 ] ; then
    : #TODO MAKE SPECIFIC HELP FUNCTIONS
  else
    cat ./helpInfo.txt
    if [ $? -ne 0 ] ; then
      warn "Help text file does not exist! Try recloning/syncing the repo."
      exit 1
      return 1
    fi
  fi
}

getDistro(){
  local distro
  distro="$(lsb_release -is)"
  IFS=$'\n'
  i=()
  for i in $distro; do
    IFS=$OLDDIFS
    #i=$(i)
    if [ "$(wc -w <<< "$i")" -eq 1 ] ; then
      distro=$i
      break
    fi
  done
  #no need to handle if distro line is longer than one word bc the next if statement will handle it anyway bc all supported distros are only one word anyways
  IFS=$OLDDIFS

  if [[ ("$distro" != "Linuxmint") && ("$distro" != "Debian" ) ]] ; then
    safeMode="true"
    notify "Distro: $distro is not officially supported!"
    
  else
    notify "Safe mode is set to FALSE by default for $distro. Is this an OK selection? [y/n]"
    local resp=""
    read -r resp
    while [[  ("$resp" != "n") && ("$resp" != "y") ]] ; do
      read -r resp
    done
    if [ "$resp" = "y" ] ; then
      notify "Safe mode is set to FALSE"
      safeMode="false"
    elif [ "$resp" = "n" ] ; then
      notify "Changing safe mode to TRUE"
      safeMode="true"
    fi
    
  fi
}

createSystemRestorePoint(){
  :
}

restoreFromRestorePoint(){
  :
}

getUserAccountInformation(){
  local line
  local output
  output=$(awk -F':' '{if($3 >= 1000 && $1 != "nobody") print $0}' /etc/passwd)
  while read -r line; do
    echo "$line"
  done <<<"$output"
}
#$1 is list of found users in system $2 should be list of approved users
#Exit code "2" means that the user opted out of account validity checking.
checkUserAccountValidity(){
  local line
  local validUsers
  local foundUserData
  read -r -p "Enter all valid users seperated by a space ONLY (new line will mess everything up and I cant get it to work sry). Enter '' to skip valid user check.   " -a validUsers
  if [ "${validUsers[*]}" = "" ] ; then
    notify "Not checking for valid users!"
    return 2 #the user didn't want to check for account validity. So we are going to skip it.
  fi
  while read -r foundUserData ; do
    local username
    username="$(awk -F':' '{print $1}' <<< "$foundUserData")"
    local validUser
    local found="false"
    #while read -r validUser; do
    for validUser in "${validUsers[@]}"; do
      if [ "$validUser" = "$username" ]; then
        found="true"
        break
      fi
    done <<< "$(validUsers)"
    if [ "$found" = "true" ] ; then
      #don't need to do anything about it because its valid!
      :
    else 
      echo "$username"
    fi
  done <<< "$1"
}



removeUsers(){
   #uncomment if needed
   #IFS=$OLDDIFS
   if [ "$safeMode" = "true" ] ; then
     warn "Safe mode enabled; no actual account deletion will occur!"
     return 2
   fi
   
   invalidUsersArr=("$1")
   local response
   echo "------------------------------------------"
   IFS=$OLDDIFS
   read -p "Proceed with deleting users \n ${invalidUsersArr[*]}? [Y/n]" -r response
   if [ "$response" = "y" ]; then
    :
   elif [ "$response" = "n" ]; then
    echo "Abborting User Deletion!"
    return 2
   else
    :
  fi
   

   for user in "${invalidUsersArr[@]}" ; do
     echo "Deleting user: $user"
     deluser user
   done
}
main(){
  getDistro
  local foundUserAccounts
  foundUserAccounts="$(getUserAccountInformation)"
  local unauthorizedUsers
  unauthorizedUsers=$(checkUserAccountValidity "$foundUserAccounts")
  notify "Found users:"
  echo "$unauthorizedUsers"
  removeUsers "$unauthorizedUsers"


  notify "Done!!"
  exit 0
}



main
