#!/bin/bash
# Sourced by the install scripts. Prepares the private directory for the pipeline's
# working files (CoT log, survey CSV, CoT and KML output) and sets TAK_ESRI_DATA_DIR.
#
# The one setting is TAK_ESRI_DATA_DIR in /etc/tak-esri/tak-esri.env. Node-RED gets it
# from systemd, the Python scripts read it through tak_esri_env.py. To choose another
# directory at install time: export TAK_ESRI_DATA_DIR=/some/dir before the script.

TAK_ESRI_REPO=/tmp/TeamAwearnessKit-Esri-Integration
TAK_ESRI_SETTINGS=/etc/tak-esri/tak-esri.env

current_data_dir=$(sudo sed -n 's/^TAK_ESRI_DATA_DIR=//p' "$TAK_ESRI_SETTINGS" 2>/dev/null | tail -n 1)
TAK_ESRI_DATA_DIR="${TAK_ESRI_DATA_DIR:-${current_data_dir:-/var/lib/tak-esri}}"
if [[ ! "$TAK_ESRI_DATA_DIR" =~ ^/[A-Za-z0-9._/-]+$ || "$TAK_ESRI_DATA_DIR" == *..* || "$TAK_ESRI_DATA_DIR" == /var/www* ]]; then
    echo "TAK_ESRI_DATA_DIR must be an absolute path outside the web root: $TAK_ESRI_DATA_DIR"
    exit 1
fi

sudo install -d -m 0700 -o root -g root /etc/tak-esri
if ! sudo test -e "$TAK_ESRI_SETTINGS"; then
    sudo install -m 0600 -o root -g root /dev/null "$TAK_ESRI_SETTINGS"
fi
if [ "$TAK_ESRI_DATA_DIR" != "$current_data_dir" ]; then
    sudo sed -i '/^TAK_ESRI_DATA_DIR=/d' "$TAK_ESRI_SETTINGS"
    echo "TAK_ESRI_DATA_DIR=$TAK_ESRI_DATA_DIR" | sudo tee -a "$TAK_ESRI_SETTINGS" > /dev/null
fi

# The Python services run as root and own the directory. Node-RED only gets to read it
# through its group (setgid keeps new files in it) and to append to its own log file: if it could create files here,
# it could plant links that the root services would then follow.
if ! id nodered &> /dev/null; then
    sudo useradd --system --home-dir /var/lib/node-red --shell /usr/sbin/nologin nodered
fi
sudo install -d -m 2750 -o root -g nodered "$TAK_ESRI_DATA_DIR"

# Move working files from an earlier install into the data directory.
for old in /var/www/html/{cot-logged.txt,cot-logged.csv,survey-cot.txt,survey123.kml,cot-messages-logged} /opt/TAK-Esri/survey.csv; do
    new="$TAK_ESRI_DATA_DIR/${old##*/}"
    if sudo test -e "$old" && sudo test -e "$new"; then
        echo "Warning: $old was left in place because $new exists. Remove the one you don't need."
    elif sudo test -e "$old"; then
        sudo mv "$old" "$new"
    fi
done

if ! sudo test -e "$TAK_ESRI_DATA_DIR/cot-logged.txt"; then
    sudo install -m 0600 /dev/null "$TAK_ESRI_DATA_DIR/cot-logged.txt"
fi
sudo chown nodered:nodered "$TAK_ESRI_DATA_DIR/cot-logged.txt"
sudo chmod 0600 "$TAK_ESRI_DATA_DIR/cot-logged.txt"

# Shared settings module for the scripts in /opt/TAK-Esri
sudo mkdir -p /opt/TAK-Esri
sudo install -m 0644 -o root -g root "$TAK_ESRI_REPO/python-files/tak_esri_env.py" /opt/TAK-Esri/tak_esri_env.py
