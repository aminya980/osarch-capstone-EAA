#!/usr/bin/env bash
# Creates one employee on the Ubuntu node. Safe to run more than once.
# Usage: sudo bash onboard.sh <login> "<Full Name>" <group>
set -euo pipefail

# 1. Check sudo and the number of values
if [[ $EUID -ne 0 || $# -ne 3 ]]; then
  echo 'Usage: sudo bash onboard.sh <login> "<Full Name>" <group>' >&2
  exit 1
fi

login=$1
full_name=$2
group=$3
folder="/srv/company/$login"

# 2. Check allowed characters
name_rule='^[a-z][a-z0-9-]{0,19}$'
if [[ ! $login =~ $name_rule || ! $group =~ $name_rule ]]; then
  echo "Error: login and group may use only a-z, 0-9 and '-' (max 20 characters)" >&2
  exit 1
fi

# 3. Group
if getent group "$group" >/dev/null; then
  echo "Group $group: already exists"
else
  groupadd "$group"
  echo "Group $group: created"
fi

# 4. User with a home folder and a personal group of the same name
if id "$login" &>/dev/null; then
  echo "User $login: already exists"
else
  useradd -m -U -c "$full_name" -s /bin/bash "$login"
  echo "User $login: created"
fi

# 5. Membership: -a keeps the user's other groups
if id -nG "$login" | tr ' ' '\n' | grep -Fx -- "$group" >/dev/null; then
  echo "Membership $login in $group: already exists"
else
  usermod -aG "$group" "$login"
  echo "Membership $login in $group: created"
fi

# 6. Work folder: only the employee can open it
if [[ -d $folder ]]; then
  folder_state="already exists"
else
  folder_state="created"
fi
# Runs every time, so a wrong owner or wrong permissions are repaired
install -d -m 700 -o "$login" -g "$login" "$folder"
echo "Folder $folder: $folder_state"

echo "Done: $login is ready on $(hostname)"
