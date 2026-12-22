#!/bin/bash
GREEN='\033[32m'
BLUE='\033[34m'
RED='\033[31m'
RESET='\033[0m'
## Private directory for the working files (sets TAK_ESRI_DATA_DIR)
source /tmp/TeamAwearnessKit-Esri-Integration/scripts/data-dir.sh || exit 1
#reset csv-download 
current_user=$(whoami)
echo "You are $current_user"

clear
sudo chown $current_user:$current_user /etc/systemd/system/csv-download.service 
sudo rm -rf /etc/systemd/system/csv-download.service
sudo tee /etc/systemd/system/csv-download.service > /dev/null <<EOF
[Unit]
Description=CSV Download
After=network.target

[Service]
ExecStart=/usr/bin/python3.12 /opt/TAK-Esri/csv-download.py
WorkingDirectory=/opt/TAK-Esri
StandardOutput=file:/var/log/csv-download.log
StandardError=file:/var/log/csv-download_error.log
Restart=always
User=root

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
systemctl enable csv-download.service
systemctl start csv-download.service


# Set variables for the feature layer
echo -e "${BLUE}We will now set variables to personalize the install${RESET}"
read -p "Enter the link of the enterprise you want to use (i.e. https://example.maps.arcgis.com): " e_link
read -p "Enter the username of the enterprise: " e_username
read -rsp "Enter the password of the enterprise: " e_password; echo ""
read -p "Enter the name of the feature layer you will create: " feature_layer_name
read -p "Enter the description you want your feature layer to have: " feature_layer_desc
## Double check all variables are set correctly
echo -e "${BLUE}Are all of these correct?${RESET}"
echo -e "${GREEN}Enterprise link: $e_link${RESET}"
echo -e "${BLUE}Enterprise username: $e_username${RESET}"
echo -e "${GREEN}Enterprise password: (hidden)${RESET}"
echo -e "${BLUE}Feature Layer Name: $feature_layer_name${RESET}"
echo -e "${GREEN}Feature Layer Description: $feature_layer_desc${RESET}"
read -p "Press y to continue or any other key to re-enter the information: " confirm
## Loop To Correct incorrect variables
while [ "$confirm" != "y" ]; do
    read -p "Enter the link of the enterprise you want to use (i.e. https://example.maps.arcgis.com): " e_link
    read -p "Enter the username of the enterprise: " e_username
    read -rsp "Enter the password of the enterprise: " e_password; echo ""
    read -p "Enter the name of the feature layer you will create: " feature_layer_name
    read -p "Enter the description you want your feature layer to have: " feature_layer_desc
    echo -e "${BLUE}Are all of these correct?" 
    echo -e "${GREEN}Enterprise link: $e_link${RESET}"
    echo -e "${BLUE}Enterprise username: $e_username${RESET}"
    echo -e "${GREEN}Enterprise password: (hidden)${RESET}"
    echo -e "${BLUE}Feature Layer Name: $feature_layer_name${RESET}"
    echo -e "${GREEN}Feature Layer Description: $feature_layer_desc${RESET}"
    read -p "Press y to continue or any other key to re-enter the information: " confirm
done

# Start Conda & Setup for ArcGIS Push & Ammend Files
## Initialize Conda


# Pinned installer with a checked hash: never run an unverified download as root.
MINICONDA_INSTALLER=Miniconda3-py312_25.11.1-1-Linux-x86_64.sh
sudo wget https://repo.anaconda.com/miniconda/$MINICONDA_INSTALLER
echo "498ddb7c091002e4fd76e3496d91d2d915b183d1d850bef6e060fd45e2523213  $MINICONDA_INSTALLER" | sha256sum -c - || { echo "Miniconda download failed its checksum; stopping."; exit 1; }
sudo bash $MINICONDA_INSTALLER -b -p /home/$current_user/miniconda
cd /home/$current_user/miniconda
source /home/$current_user/miniconda/bin/activate 
conda init


conda create -n arcgis_env python=3.9
conda activate arcgis_env
source /home/$current_user/miniconda/bin/activate arcgis_env

## Check if the environment activation was successful
if [ "$(basename $(which python))" = "python" ] && [[ $(conda info --envs | grep '*') =~ "arcgis_env" ]]; then
    echo -e "${BLUE}Environment 'arcgis_env' is active.${RESET}"
else
    echo -e "${BLUE}Failed to activate 'arcgis_env'.${RESET}"
    exit 1
fi
## Install required packages
conda install -c esri arcgis -y
pip install arcgis
## Create necessary directories and files
sudo install -d -m 0700 -o root -g root /opt/TAK-Esri/ArcGIS
## Keep the ArcGIS credentials out of the generated scripts: they go in a root-only env file
sudo install -d -m 0700 -o root -g root /etc/tak-esri
sudo install -m 0600 -o root -g root /dev/null /etc/tak-esri/arcgis.env
printf 'ARCGIS_URL=%s\nARCGIS_USERNAME=%s\nARCGIS_PASSWORD=%s\n' "$e_link" "$e_username" "$e_password" | sudo tee /etc/tak-esri/arcgis.env > /dev/null
sudo install -m 0600 -o root -g root /tmp/TeamAwearnessKit-Esri-Integration/python-files/tak_esri_env.py /opt/TAK-Esri/ArcGIS/tak_esri_env.py


# Test connection to Esri servers
echo -e "${BLUE}Testing connection to Esri servers${RESET}"
## Print to sign in file

# Create the sign-in.py script
sudo tee /opt/TAK-Esri/ArcGIS/sign-in.py > /dev/null <<EOF
from arcgis.gis import GIS
from tak_esri_env import arcgis_gis
from arcgis.features import FeatureLayer
#
gis = arcgis_gis()
print("Logged in as: " + gis.properties.user.username)
EOF
## Run the sign-in.py script and capture its output
sudo "$(command -v python3)" /opt/TAK-Esri/ArcGIS/sign-in.py | sudo tee /opt/TAK-Esri/ArcGIS/output.log > /dev/null
## Display the contents of the output file
sudo cat /opt/TAK-Esri/ArcGIS/output.log
## Extract the username from the output file
output_username=$(sudo grep "Logged in as:" /opt/TAK-Esri/ArcGIS/output.log | awk -F": " '{print $2}')
## Compare the extracted username to the expected username
if [ "$output_username" = "$e_username" ]; then
    echo -e "${GREEN}Username matches: $e_username${RESET}"
else
    echo -e "${RED}Username does not match. Expected: $e_username, Found: $output_username${RESET}"
    echo ""
    echo ""
    echo -e "${BLUE}Would you like to try entering your credentials again? (y/n)${RESET}"
    read credentials
    if [ "$credentials" = "y" ]; then
        # Credential re-entry loop
        while true; do
            read -p "Enter the link of the enterprise you want to use (i.e. https://example.maps.arcgis.com): " e_link
            read -p "Enter the username of the enterprise: " e_username
            read -rsp "Enter the password of the enterprise: " e_password
            echo ""
            echo ""
            echo -e "${GREEN}Are all of these correct?${RESET}"
            echo -e "${BLUE}Enterprise link: $e_link${RESET}"
            echo -e "${GREEN}Enterprise username: $e_username${RESET}"
            echo -e "${BLUE}Enterprise password: (hidden)${RESET}"
            read -p "Press y to continue or any other key to re-enter the information: " confirm
            if [ "$confirm" = "y" ]; then
                echo -e "${RED}You either need to restart the script or contact the repo owner for help${RESET}"
                exit 1
            fi
        done
    else
        echo -e "${RED}You need to restart the script or contact the repo owner for help${RESET}"
        exit 1
    fi
fi

# Making test data in $TAK_ESRI_DATA_DIR/cot-logged.csv
clear 
echo -e "${BLUE}Now printing test data to $TAK_ESRI_DATA_DIR/cot-logged.csv${RESET}"
sudo tee $TAK_ESRI_DATA_DIR/cot-logged.csv > /dev/null <<EOF
uid,type,how,time,start,stale,lat,long,hae,ce,le,contactcallsign,parent_callsign,production_time,iconpath,group_name,group_role,battery,device,platform,os,version,speed,course,droid_uid
00000000-0000-4000-8000-000000000001,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.0,-150.0,0.0,9999999.0,9999999.0,CAP Repeater 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/CAP Repeater.png,,,,,,,,,,
00000000-0000-4000-8000-000000000002,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.0,-149.9,0.0,9999999.0,9999999.0,Area Command Post 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Area Command Post.png,,,,,,,,,,
EOF


# Create push.py file
echo -e "${BLUE}We will now update the python script to use the feature layer link and name${RESET}"
sudo tee /opt/TAK-Esri/ArcGIS/push.py > /dev/null <<EOF
from arcgis.gis import GIS
from tak_esri_env import arcgis_gis, data_path, share_new_layer
from arcgis.features import FeatureLayerCollection
import pandas as pd

# Authentication
gis = arcgis_gis()

# Read the CSV data into a pandas DataFrame
csv_file_path = data_path('cot-logged.csv')
df = pd.read_csv(csv_file_path)

# Define the name and description for the new feature layer
layer_name = "$feature_layer_name"
layer_description = "$feature_layer_desc"

# Create a new feature layer
csv_item_properties = {
    'title': layer_name,
    'type': 'CSV',
    'description': layer_description,
    'tags': 'your, tags, here'
}

# Upload the CSV to ArcGIS Online
csv_item = gis.content.add(item_properties=csv_item_properties, data=csv_file_path)

# Publish the CSV as a feature layer
csv_lyr = csv_item.publish()

# Private unless TAK_ESRI_SHARE_LAYER in /etc/tak-esri/tak-esri.env says otherwise
share_new_layer(csv_lyr)

print(f"Feature layer created: {csv_lyr.url}")
EOF

# Making test data in $TAK_ESRI_DATA_DIR/cot-logged.csv
clear 
echo -e "${BLUE}Now printing more test data to $TAK_ESRI_DATA_DIR/cot-logged.csv${RESET}"
sudo tee $TAK_ESRI_DATA_DIR/cot-logged.csv > /dev/null <<'EOF'
uid,type,how,time,start,stale,lat,long,hae,ce,le,contactcallsign,parent_callsign,production_time,iconpath,group_name,group_role,battery,device,platform,os,version,speed,course,droid_uid
00000000-0000-4000-8000-000000000001,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.0,-150.0,0.0,9999999.0,9999999.0,CAP Repeater 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/CAP Repeater.png,,,,,,,,,,
00000000-0000-4000-8000-000000000002,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.0,-149.9,0.0,9999999.0,9999999.0,Area Command Post 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Area Command Post.png,,,,,,,,,,
00000000-0000-4000-8000-000000000003,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.0,-149.8,0.0,9999999.0,9999999.0,CAP Asset Report 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/CAP Asset Report.png,,,,,,,,,,
00000000-0000-4000-8000-000000000004,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.0,-149.7,0.0,9999999.0,9999999.0,CLUE 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/CLUE.png,,,,,,,,,,
00000000-0000-4000-8000-000000000005,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.0,-149.6,0.0,9999999.0,9999999.0,Command Post 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Command Post.png,,,,,,,,,,
00000000-0000-4000-8000-000000000006,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.0,-149.5,0.0,9999999.0,9999999.0,Crash Site 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Crash Site.png,,,,,,,,,,
00000000-0000-4000-8000-000000000007,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.1,-150.0,0.0,9999999.0,9999999.0,Electrical 2,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Electrical.png,,,,,,,,,,
00000000-0000-4000-8000-000000000008,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.1,-149.9,0.0,9999999.0,9999999.0,ELT Signal 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/ELT Signal.png,,,,,,,,,,
00000000-0000-4000-8000-000000000009,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.1,-149.8,0.0,9999999.0,9999999.0,Emergency Operations Center 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Emergency Operations Center.png,,,,,,,,,,
00000000-0000-4000-8000-000000000010,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.1,-149.7,0.0,9999999.0,9999999.0,EMS 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/EMS.png,,,,,,,,,,
00000000-0000-4000-8000-000000000011,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.1,-149.6,0.0,9999999.0,9999999.0,Fire 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Fire.png,,,,,,,,,,
00000000-0000-4000-8000-000000000012,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.1,-149.5,0.0,9999999.0,9999999.0,Flood 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Flood.png,,,,,,,,,,
00000000-0000-4000-8000-000000000013,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.2,-150.0,0.0,9999999.0,9999999.0,"Hazard, Haz Materials 1",TEST-CALLSIGN,2024-01-01T00:00:00Z,"412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Hazard, Haz Materials.png",,,,,,,,,,
00000000-0000-4000-8000-000000000014,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.2,-149.9,0.0,9999999.0,9999999.0,"Hazard, Other 1",TEST-CALLSIGN,2024-01-01T00:00:00Z,"412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Hazard, Other.png",,,,,,,,,,
00000000-0000-4000-8000-000000000015,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.2,-149.8,0.0,9999999.0,9999999.0,Helicopter Landing Zone 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Helicopter Landing Zone.png,,,,,,,,,,
00000000-0000-4000-8000-000000000016,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.2,-149.7,0.0,9999999.0,9999999.0,Incident Command Post 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Incident Command Post.png,,,,,,,,,,
00000000-0000-4000-8000-000000000017,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.2,-149.6,0.0,9999999.0,9999999.0,Initial Planning Point 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Initial Planning Point.png,,,,,,,,,,
00000000-0000-4000-8000-000000000018,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.2,-149.5,0.0,9999999.0,9999999.0,Joint Operations Center 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Joint Operations Center.png,,,,,,,,,,
00000000-0000-4000-8000-000000000019,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.3,-150.0,0.0,9999999.0,9999999.0,Multi-Agency Coordination Center 3,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Multi-Agency Coordination Center.png,,,,,,,,,,
00000000-0000-4000-8000-000000000020,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.3,-149.9,0.0,9999999.0,9999999.0,No Cellular Connection 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/No Cellular Connection.png,,,,,,,,,,
00000000-0000-4000-8000-000000000021,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.3,-149.8,0.0,9999999.0,9999999.0,Placeholder Other 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Placeholder Other.png,,,,,,,,,,
00000000-0000-4000-8000-000000000022,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.3,-149.7,0.0,9999999.0,9999999.0,PLT SIgnal 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/PLT SIgnal.png,,,,,,,,,,
00000000-0000-4000-8000-000000000023,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.3,-149.6,0.0,9999999.0,9999999.0,Reporting-Party 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Reporting-Party.png,,,,,,,,,,
00000000-0000-4000-8000-000000000024,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.3,-149.5,0.0,9999999.0,9999999.0,Staging Area 1,TEST-CALLSIGN,2024-01-01T00:00:00Z,412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Staging Area.png,,,,,,,,,,
00000000-0000-4000-8000-000000000025,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.4,-150.0,0.0,9999999.0,9999999.0,"Structure, Damaged 1",TEST-CALLSIGN,2024-01-01T00:00:00Z,"412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Structure, Damaged.png",,,,,,,,,,
00000000-0000-4000-8000-000000000026,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.4,-149.9,0.0,9999999.0,9999999.0,"Structure, Destroyed 1",TEST-CALLSIGN,2024-01-01T00:00:00Z,"412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Structure, Destroyed.png",,,,,,,,,,
00000000-0000-4000-8000-000000000027,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.4,-149.8,0.0,9999999.0,9999999.0,"Structure, Failed 1",TEST-CALLSIGN,2024-01-01T00:00:00Z,"412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Structure, Failed.png",,,,,,,,,,
00000000-0000-4000-8000-000000000028,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.4,-149.7,0.0,9999999.0,9999999.0,"Structure, No-Damage 1",TEST-CALLSIGN,2024-01-01T00:00:00Z,"412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Structure, No-Damage.png",,,,,,,,,,
00000000-0000-4000-8000-000000000029,a-u-G,h-g-i-g-o,2024-01-01T00:00:00Z,2024-01-01T00:00:00Z,2024-01-02T00:00:00Z,10.4,-149.6,0.0,9999999.0,9999999.0,"Transportation, Route Block 1",TEST-CALLSIGN,2024-01-01T00:00:00Z,"412c43f948b1664a3a0b513336b6c32382b13289a6ed2e91dd31e23d9d52a683/Incident Icons/Transportation, Route Block.png",,,,,,,,,,
EOF

# Run push.py
sudo "$(command -v python3)" /opt/TAK-Esri/ArcGIS/push.py | sudo tee -a /opt/TAK-Esri/ArcGIS/output.log > /dev/null

# Find Layer ID
clear
echo ""
echo -e "${BLUE}STOPPING HERE TEMPORARILY ${RESET}"
echo ""
echo -e "${BLUE}Go find the feature layer we just created${RESET}"
echo ""
echo -e "${BLUE}press enter when you have your feature layer id${RESET}"
read stop 
## Intake F-L-ID
echo -e "${BLUE}Sleeping for 5 seconds${RESET}" 
sleep 5
echo ""
read -p "Enter the Feature layer ID: " file_id
## Double check all variables are set correctly
echo -e "${BLUE}Is this correct? (y/n)${RESET}"
echo -e "${BLUE}Feature layer ID: $file_id${RESET}"
read -p "Press y to continue or any other key to re-enter the information: " confirm
while [ "$confirm" != "y" ]; do
    read -p "Enter the Feature layer ID " file_id
    echo -e "${BLUE}Are all of these correct?${RESET}"
    echo -e "${BLUE}Feature layer ID: $file_id${RESET}"
    read -p "Press y to continue or any other key to re-enter the information: " confirm
done

#Print append.py
sudo tee /opt/TAK-Esri/ArcGIS/append.py > /dev/null <<EOF
from arcgis import GIS
from tak_esri_env import arcgis_gis, data_path
from arcgis.features import FeatureLayerCollection
import pandas as pd
import time

def overwrite_feature_layer(csv_file_path, existing_layer_item_id):
    try:
        # Authentication
        gis = arcgis_gis()

# Read the CSV data into a pandas DataFrame
        df = pd.read_csv(csv_file_path)

        # Find the existing feature layer item
        existing_layer_item = gis.content.get(existing_layer_item_id)

        if existing_layer_item is None:
            print(f"Could not find item with ID: {existing_layer_item_id}")
            return

        # Get the feature layer collection
        feature_layer_collection = FeatureLayerCollection.fromitem(existing_layer_item)

        # Overwrite the feature layer
        overwrite_result = feature_layer_collection.manager.overwrite(csv_file_path)

        if overwrite_result['success']:
            print(f"Feature layer updated successfully: {existing_layer_item.url}")
        else:
            print("Failed to overwrite the feature layer.")
            print(f"Error details: {overwrite_result.get('error', 'No error details available')}")

    except Exception as e:
        print(f"An error occurred: {e}")

if __name__ == "__main__":
    csv_file_path = data_path('cot-logged.csv')
    existing_layer_item_id = "$file_id"  # Replace with your existing layer item ID

    while True:
        overwrite_feature_layer(csv_file_path, existing_layer_item_id)
        print('Waiting before the next overwrite...')
        time.sleep(60)  # Sleep for 60 seconds before the next iteration
EOF

# Create shell script to be run from a service  
cd /opt/TAK-Esri/ArcGIS 


sudo tee /opt/TAK-Esri/ArcGIS/append.sh > /dev/null <<EOF
#!/bin/bash
source /home/$current_user/miniconda/etc/profile.d/conda.sh
conda activate arcgis_env
cd /opt/TAK-Esri/ArcGIS
python3 append.py
EOF
sudo chmod 0700 /opt/TAK-Esri/ArcGIS/append.sh

# Create service file to run /opt/TAK-Esri/ArcGIS/append.sh

sudo tee /etc/systemd/system/feature-layer-update.service > /dev/null <<'EOF'
[Unit]
Description=feature-layer-update
After=network.target

[Service]
ExecStart=/bin/bash /opt/TAK-Esri/ArcGIS/append.sh
WorkingDirectory=/opt/TAK-Esri/ArcGIS
StandardOutput=inherit
StandardError=inherit
Restart=always
User=root

[Install]
WantedBy=multi-user.target
EOF

# Setup cot-csv.py 
## Copy the file from the github repo
sudo cp /tmp/TeamAwearnessKit-Esri-Integration/python-files/cot-csv.py /opt/TAK-Esri 
## Test The File 
cd /opt/TAK-Esri
sudo python3 cot-csv.py
## Double check the output
sudo cat $TAK_ESRI_DATA_DIR/cot-logged.csv
echo -e "${BLUE}Does cot-logged.csv have contents (y/n)${RESET}" 
read cotcsv
if [ "$csvcot" = "n" ]; then
    echo "COT-CSV HAS FAILED" | sudo tee -a /opt/TAK-Esri/install-log.txt > /dev/null
    echo -e "${RED}We will come back to this later${RESET}"
    echo -e "${RED}You may need to contact the rego manager to gain assistance with this error${RESET}"
    exit 1
else 
    echo "" | sudo tee -a /opt/TAK-Esri/cot-csv.py > /dev/null
    echo "while True:" | sudo tee -a /opt/TAK-Esri/cot-csv.py > /dev/null
    echo "    main(input_file, output_file)" | sudo tee -a /opt/TAK-Esri/cot-csv.py > /dev/null
    echo "    print('CoT-CSV parsed')" | sudo tee -a /opt/TAK-Esri/cot-csv.py > /dev/null
    echo "    time.sleep(5)" | sudo tee -a /opt/TAK-Esri/cot-csv.py > /dev/null

    clear
    echo -e "${BLUE}The parsed CoT messages are now in the file $TAK_ESRI_DATA_DIR/cot-logged.csv${RESET}"
    echo ""
    echo -e "${BLUE}We will now install the service file so csv-cot.py will run automatically${RESET}"

    # HEREDOC must be flush-left, unindented
sudo tee /etc/systemd/system/cot-csv.service > /dev/null <<'EOF'
[Unit]
Description=cot - csv
After=network.target

[Service]
ExecStart=/usr/bin/python3 /opt/TAK-Esri/cot-csv.py
WorkingDirectory=/opt/TAK-Esri
StandardOutput=inherit
StandardError=inherit
Restart=always
User=root

[Install]
WantedBy=multi-user.target
EOF

    sudo systemctl daemon-reload
    sudo systemctl enable cot-csv.service
    sudo systemctl start cot-csv.service
    sudo systemctl status cot-csv.service

    echo -e "${BLUE}Is the cot-csv service enabled and running? (y/n)${RESET}"
    read cot_csv_status
    if [ "$cot_csv_status" != "y" ]; then
        echo -e "${RED}cot-csv service is not enabled or running${RESET}"
        echo -e "${RED}Please contact the repo admin and they will assist you${RESET}"
        exit 1
    fi
fi


# Add Logging capabilities for $TAK_ESRI_DATA_DIR/cot-logged.txt
echo -e "${BLUE}Adding logging capabilities for the $TAK_ESRI_DATA_DIR/cot-logged.txt file${RESET}"
sudo tee /opt/TAK-Esri/copy-cot-intake.py > /dev/null <<'EOF'
import shutil
import os
from datetime import datetime
from tak_esri_env import data_path

# Define source and base destination directories
source_file = data_path('cot-logged.txt')
base_destination_dir = data_path('cot-messages-logged')

# Get current UTC date and time
current_utc_time = datetime.utcnow()
date_folder = current_utc_time.strftime('%d-%B-%Y')
formatted_time = current_utc_time.strftime('%H:%M:%S')

# Create destination directory path for the current day
destination_dir = os.path.join(base_destination_dir, date_folder)
os.makedirs(destination_dir, exist_ok=True)

# Create destination file path
destination_file = os.path.join(destination_dir, f'cot-messages-pulled-{formatted_time}.txt')

# Copy the file
shutil.copy2(source_file, destination_file)

print(f'File copied to {destination_file}')
EOF

## Add the cron job
# Define the cron job schedule and command
CRON_SCHEDULE="0 * * * *"
CRON_COMMAND="/opt/TAK-Esri/ArcGIS/append.sh"
## Full cron job entry
CRON_JOB="$CRON_SCHEDULE $CRON_COMMAND"
## Check if the cron job already exists
## append.sh reads the root-only ArcGIS env file, so it runs from root's crontab
(sudo crontab -l 2>/dev/null | grep -F "$CRON_COMMAND") || {
    # Add the cron job if it doesn't exist
    (sudo crontab -l 2>/dev/null; echo "$CRON_JOB") | sudo crontab -
    echo "Cron job added: $CRON_JOB"
}

# Reload the daemon and start the service
conda deactivate 
#pip3 install geopandas
sudo systemctl daemon-reload
sudo systemctl enable feature-layer-update.service
sudo systemctl enable cot-csv.service
sudo systemctl daemon-reload
sudo systemctl start feature-layer-update.service
sudo systemctl start cot-csv.service
sudo systemctl start node-red.service 
sudo systemctl start csv-cot.service
sudo systemctl start csv-kml.service 
sudo service csv-download restart
clear
echo -e "${BLUE}You should be good to go${RESET}"
echo -e "${BLUE}It looks like everything has installed properly${RESET}"
echo -e "${BLUE}If this is not the case please let the repo owner know${RESET}"