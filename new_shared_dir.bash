#!/bin/bash
# Execute only as a root
if [[ "$EUID" -ne 0 ]]; then
   echo "Execute with sudo."
   exit 1
fi

# Prompt for dir name, admin,group name, members of shared dir
read -r -t 20 -p "Please enter dir name: " dir

# Check for empty or inapropriate variable
if [[ -z "$dir" || ! "$dir" =~ ^[a-z0-9]+$ ]]; then
   echo "The dir name should have a-z and 0-9."
   exit 1
fi

# Prompt for new group name
read -r -t 20 -p "Please enter group name: " grp

# Check for empty group name
if [[ -z "$grp" ]]; then
   echo "Group name not given."
   exit 1
fi

# Prompt for administrator name
read -r -t 20 -p "Please enter admin name: " adm

# Check for empty admin name
if [[ -z "$adm" ]]; then
   echo "No admin!"
   exit 1
fi

# Prompt for number of group users
read -r -t 20 -p "please enter how many users: " memb

# Check for member number
if [[ -z "$memb"  ||  "$memb" -eq 0 ]]; then
   echo "You did not put any member. Continuing..."
elif [[ "$memb" -gt 0 ]]; then
   echo "Alright new additions."
fi
# Create new group
# Check if name exist
while getent group "$grp" &> /dev/null; do
   echo "This group already exists"
   read -r -t 20 -p "Give a new group name: " grp
   if [[ -z "$grp" || ! "$grp" =~ ^[a-z0-9]+$ ]] ; then
      echo "Give a group name!"
      exit 1
   fi
done
groupadd "$grp"
echo "You just made a new group!"
# Check admin and give him his group
if ! id "$adm" &> /dev/null; then
   useradd -m -s /bin/bash -G "$grp" "$adm"       #if he is new
   echo "The administrator is new."
else
   usermod -a -G "$grp" "$adm"                    #if he exists
   echo "New group for $adm added."
fi
# Add users to the group
counter=1
while [[ "$counter" -le "$memb" ]]; do
    read -p "Enter user: " user
       if [[ -z "$user" ]]; then
           echo "Empty prompt."
           break
       fi
       if ! id "$user" &> /dev/null; then
          useradd -m -s /bin/bash -G "$grp" "$user"
          echo "User added"
       else
         usermod -aG "$grp" "$user"
         echo "User added"
       fi
counter=$((counter + 1))
done
# Create shared directory and give ownership to the adm
# Validate directory
if [[ -z "$dir" || "$dir" == ".." || "$dir" == "." || "$dir" == */* ]]; then
   echo "Invalid name"
   exit 1
elif [[ -d "/var/share/$dir" ]]; then
   echo "Directory exists."
   exit 1
else
   mkdir -p -- "/var/share/$dir"
fi
chown "$adm:$grp" "/var/share/$dir"
chmod 3770 "/var/share/$dir"                   # setgid and sticky bit to the folder

echo "Job done!"
