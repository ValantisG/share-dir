# Linux Shared Directory & Group Setup (Bash Script)

A Bash script that automates the creation of a secure shared directory under `/var/share/`, 
sets up a dedicated Linux group, assigns or creates an administrator and group members, and configures `3770` permissions (`setgid` + `sticky bit`).

## Features
- Validates root privileges (`sudo`) and user inputs.
- Creates a new group (checking for existing group names).
- Creates new users or adds existing users to the group.
- Configures `/var/share/<dir>` with `chmod 3770` so group members share access while only file owners or the directory admin can delete their own files.
