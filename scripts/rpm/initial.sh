#!/bin/bash
GREEN='\033[32m'
BLUE='\033[34m'
RED='\033[31m'
RESET='\033[0m'
clear
echo -e "${BLUE}This script will allow you to communicate Survey123 data to TAK & KML-Network accepted clients${RESET}"
echo ""
echo -e "${BLUE}If you would like to procceed please press enter${RESET}"
read enter 

echo -e "${BLUE}We will first start with installing some dependancies${RESET}"
sudo dnf update -y
sudo dnf upgrade -y
sudo dnf install -y python3.9
#pip3 install --upgrade pip -y
sudo dnf install python-pip -y
python3 -m pip install --upgrade pip
python3 -m pip install geopandas
pip3 install geopandas -y
sudo dnf install wget -y 
clear
echo -e "${BLUE}The dependancies are now installed${RESET}"
sleep 3

# Install httpd 
echo -e "${BLUE}We will now install an http server${RESET}"
sudo dnf install httpd -y
sudo systemctl start httpd 
clear 

# Make /opt/TAK-Esri directory, and write csv-download.py 
echo -e "${BLUE}Take this time and enter a few records into your new survey.${RESET}"
echo -e "${BLUE}Press enter when ready${RESET}"
read enter
clear
echo -e "${BLUE}We will now write to the csv-download.py file & pull down the survey data${RESET}"
## Making directory 
mkdir -p /opt/TAK-Esri
cd /opt/TAK-Esri
## Writing to csv-download
echo -e "${BLUE}What is the Survey123 Feature Layer Link?${RESET}" 
read survey123_feature_layer_link
## Confirm Feature Layer Link 
echo -e "${BLUE}Feature Layer Link: $survey123_feature_layer_link${RESET}"
read -p "Press y to continue or any other key to re-enter the information: " confirm
while [ "$confirm" != "y" ]; do
    read -p "Enter the link of the feature layer you want to use: " survey123_feature_layer_link
    echo -e "${BLUE}Is this correct?${RESET}"
    echo -e "${BLUE}Feature Layer Link: $survey123_feature_layer_link${RESET}"
    read -p "Press y to continue or any other key to re-enter the information: " confirm
done
## Ensure survey123_feature_layer_link ends with '/0/query'
if [[ ! "$survey123_feature_layer_link" =~ /0/query$ ]]; then
    survey123_feature_layer_link="${survey123_feature_layer_link%/}/0/query"
fi
## Write to the csv-download.py file
cat <<EOF > /opt/TAK-Esri/csv-download.py
import geopandas as gpd
import time
url = "$survey123_feature_layer_link"
gdf = gpd.read_file(url + "?where=1%3D1&outFields=*&f=geojson")
gdf.to_csv("survey.csv", index=False)
EOF
echo -e "${BLUE}csv-download.py file has been written${RESET}"
## Check csv-download works 
python3 csv-download.py 
clear
echo -e "${BLUE}The survey data should be downloaded${RESET}"
sleep 3
cat /opt/TAK-Esri/survey.csv 
echo -e "${BLUE}Does survey.csv have contents (y/n)${RESET}"
read s123 
## Verifying csv-download downloads survey123 data
if [ "$s123" != "y" ]; then
    echo -e "${BLUE}What is the Survey123 Feature Layer Link?${RESET}"
    read survey123_feature_layer_link
    ## Confirm Feature Layer Link 
    echo -e "${BLUE}Feature Layer Link: $survey123_feature_layer_link${RESET}"
    read -p "Press y to continue or any other key to re-enter the information: " confirm
    while [ "$confirm" != "y" ]; do
        read -p "Enter the link of the feature layer you want to use: " survey123_feature_layer_link
        echo -e "${BLUE}Is this correct?${RESET}"
        echo -e "${BLUE}Feature Layer Link: $survey123_feature_layer_link${RESET}"
        read -p "Press y to continue or any other key to re-enter the information: " confirm
    done
    ## Ensure survey123_feature_layer_link ends with '/0/query'
    if [[ ! "$survey123_feature_layer_link" =~ /0/query$ ]]; then
        survey123_feature_layer_link="${survey123_feature_layer_link%/}/0/query"
    fi
    ## Write to the csv-download.py file
    echo "import geopandas as gpd" >> /opt/TAK-Esri/csv-download.py
    echo "import time" >> /opt/TAK-Esri/csv-download.py
    echo "url = \"$survey123_feature_layer_link\"" >> /opt/TAK-Esri/csv-download.py
    echo 'gdf = gpd.read_file(url + "?where=1%3D1&outFields=*&f=geojson")' >> /opt/TAK-Esri/csv-download.py
    echo 'gdf.to_csv("survey.csv", index=False)' >> /opt/TAK-Esri/csv-download.py
    echo -e "${BLUE}csv-download.py file has been written${RESET}"
    ## Check csv-download works 
    python3 /opt/TAK-Esri/csv-download.py 
    clear
    echo -e "${BLUE}The survey data should be downloaded${RESET}"
    cat /opt/TAK-Esri/survey.csv 
    echo -e "${BLUE}This loop will continue until it does have the proper data${RESET}"
    echo -e "${BLUE}Does survey.csv have contents (y/n)${RESET}"
    read s123
fi
if [ "$s123" = "y" ]; then 
    
    #echo "while True:" >> /opt/TAK-Esri/csv-download.py
    #echo "    # Download the data using geopandas" >> /opt/TAK-Esri/csv-download.py
    ##echo "    gdf = gpd.read_file(url + "?where=1%3D1&outFields=*&f=geojson")" >> /opt/TAK-Esri/csv-download.py
    #echo "    gdf.to_csv("survey.csv", index=False)" >> /opt/TAK-Esri/csv-download.py
    #echo "    print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    #echo "    # Wait 5 seconds b4 next download" >> /opt/TAK-Esri/csv-download.py
    #echo "    time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    echo "print('Feature Layer downloaded')" >> /opt/TAK-Esri/csv-download.py
    echo "time.sleep(5)" >> /opt/TAK-Esri/csv-download.py
    sed -i 's/fError: {e}/f"Error: {e}"/' /opt/TAK-Esri/csv-download.py
    sed -i 's/gdf.to_csv(survey.csv, index=False)/gdf.to_csv("survey.csv", index=False)/' /opt/TAK-Esri/csv-download.py
    clear     
    echo -e "${BLUE}Printed while loop to /opt/TAK-Esri/csv-download.py${RESET}"
    echo "[Unit]" >> /etc/systemd/system/csv-download.service
    echo "Description=CSV Download" >> /etc/systemd/system/csv-download.service
    echo "After=network.target" >> /etc/systemd/system/csv-download.service
    echo "" >> /etc/systemd/system/csv-download.service
    echo "[Service]" >> /etc/systemd/system/csv-download.service
    echo "ExecStart=/usr/bin/python3.9 /opt/TAK-Esri/csv-download.py" >> /etc/systemd/system/csv-download.service
    echo "WorkingDirectory=/opt/TAK-Esri" >> /etc/systemd/system/csv-download.service
    echo "StandardOutput=file:/var/log/csv-download.log" >> /etc/systemd/system/csv-download.service
    echo "StandardError=file:/var/log/csv-download_error.log" >> /etc/systemd/system/csv-download.service
    echo "Restart=always" >> /etc/systemd/system/csv-download.service
    echo "User=root" >> /etc/systemd/system/csv-download.service
    echo "" >> /etc/systemd/system/csv-download.service
    echo "[Install]" >> /etc/systemd/system/csv-download.service
    echo "WantedBy=multi-user.target" >> /etc/systemd/system/csv-download.service
    sudo systemctl daemon-reload
    systemctl enable csv-download.service
    systemctl start csv-download.service
    systemctl status csv-download.service --no-pager
    echo -e "${BLUE}Is the csv-download service enabled and running? (y/n)${RESET}"
    read csv_download_status
    if [ "$csv_download_status" != "y" ]; then
        echo -e "${RED}csv-download service is not enabled or running${RESET}"
        echo -e "${RED}Please contact the repo admin and they will assist you${RESET}"
        exit 1
    fi
fi 
clear 

# Setup CSV-CoT.py 
## Copy the file from the github repo
cp /tmp/TeamAwearnessKit-Esri-Integration/python-files/csv-cot2.py /opt/TAK-Esri/csv-cot.py
## Test The File 
cd /opt/TAK-Esri
python3 csv-cot.py
## Double check the output
cat /var/www/html/survey-cot.txt
echo -e "${BLUE}Does survey-cot.txt have contents (y/n)${RESET}"
read csvcot
if [ "$csvcot" != "y" ]; then
     echo "CSV-COT HAS FAILED" >> /opt/TAK-Esri/install-log.txt
     echo -e "${RED}We will come back to this later${RESET}"
     echo -e "${RED}You may need to contact the rego manager to gain assistance with this error${RESET}"
     exit 1
else 
    echo "while True:" >> /opt/TAK-Esri/csv-cot.py
    echo "    parse_csv_and_create_cot('survey.csv', '/var/www/html/survey-cot.txt')" >> /opt/TAK-Esri/csv-cot.py
    echo "    print('Parsed CSV and updated survey-cot.txt')" >> /opt/TAK-Esri/csv-cot.py
    echo "    time.sleep(5)" >> /opt/TAK-Esri/csv-cot.py
    clear
    echo -e "${BLUE}The output of XML-CoT messages is now in the file /var/www/html/survey-cot.txt${RESET}"
    echo "" 
    echo "" 
    echo -e "${BLUE}We will now install the service file so csv-cot.py will run automatically${RESET}"
    echo "[Unit]" >> /etc/systemd/system/csv-cot.service
    echo "Description=CSV To COT" >> /etc/systemd/system/csv-cot.service
    echo "After=network.target" >> /etc/systemd/system/csv-cot.service
    echo "" >> /etc/systemd/system/csv-cot.service
    echo "[Service]" >> /etc/systemd/system/csv-cot.service
    echo "ExecStart=/usr/bin/python3 /opt/TAK-Esri/csv-cot.py" >> /etc/systemd/system/csv-cot.service
    echo "WorkingDirectory=/opt/TAK-Esri" >> /etc/systemd/system/csv-cot.service
    echo "StandardOutput=inherit" >> /etc/systemd/system/csv-cot.service
    echo "StandardError=inherit" >> /etc/systemd/system/csv-cot.service
    echo "Restart=always" >> /etc/systemd/system/csv-cot.service
    echo "User=root" >> /etc/systemd/system/csv-cot.service
    echo "" >> /etc/systemd/system/csv-cot.service
    echo "[Install]" >> /etc/systemd/system/csv-cot.service
    echo "WantedBy=multi-user.target" >> /etc/systemd/system/csv-cot.service
    sudo systemctl daemon-reload
    systemctl enable csv-cot.service
    systemctl start csv-cot.service
    systemctl status csv-cot.service --no-pager
    echo "Is the csv-cot service enabled and running? (y/n)" 
    read csv_cot_status
    if [ "$csv_cot_status" != "y" ]; then
        echo -e "${RED}csv-cot service is not enabled or running${RESET}"
        echo -e "${RED}Please contact the repo admin and they will assist you${RESET}"
        exit 1
    fi
fi 

# Setup CSV-KML.py 
## Copy the file from the github repo
cp /tmp/TeamAwearnessKit-Esri-Integration/python-files/csv-kml.py /opt/TAK-Esri 
## Test The File 
cd /opt/TAK-Esri
python3 csv-kml.py
clear
## Double check the output
cat /var/www/html/survey123.kml
echo -e "${BLUE}Does survey123.kml have contents (y/n)${RESET}"
read csvkml
if [ "$csvkml" != "y" ]; then
     echo "CSV-KML HAS FAILED" >> /opt/TAK-Esri/install-log.txt
     echo -e "${RED}We will come back to this later${RESET}"
     echo -e "${RED}You may need to contact the rego manager to gain assistance with this error${RESET}"
     exit 1
else 
    echo -e "${BLUE}The output of XML-CoT messages is now in the file /var/www/html/survey123.kml${RESET}"
    echo "" >> /opt/TAK-Esri/csv-kml.py
    echo "while True:" >> /opt/TAK-Esri/csv-kml.py
    echo "    parse_csv_and_create_kml('survey.csv', '/var/www/html/survey123.kml')" >> /opt/TAK-Esri/csv-kml.py
    echo "    print('Parsed CSV and updated /var/www/html/survey123.kml')" >> /opt/TAK-Esri/csv-kml.py
    echo "    time.sleep(5)" >> /opt/TAK-Esri/csv-kml.py
    clear
    echo "" 
    echo "" 
    echo -e "${BLUE}We will now install the service file so csv-cot.py will run automatically${RESET}"
    echo "[Unit]" >> /etc/systemd/system/csv-kml.service
    echo "Description=CSV To kml" >> /etc/systemd/system/csv-kml.service
    echo "After=network.target" >> /etc/systemd/system/csv-kml.service
    echo "" >> /etc/systemd/system/csv-kml.service
    echo "[Service]" >> /etc/systemd/system/csv-kml.service
    echo "ExecStart=/usr/bin/python3 /opt/TAK-Esri/csv-kml.py" >> /etc/systemd/system/csv-kml.service
    echo "WorkingDirectory=/opt/TAK-Esri" >> /etc/systemd/system/csv-kml.service
    echo "StandardOutput=inherit" >> /etc/systemd/system/csv-kml.service
    echo "StandardError=inherit" >> /etc/systemd/system/csv-kml.service
    echo "Restart=always" >> /etc/systemd/system/csv-kml.service
    echo "User=root" >> /etc/systemd/system/csv-kml.service
    echo "" >> /etc/systemd/system/csv-kml.service
    echo "[Install]" >> /etc/systemd/system/csv-kml.service
    echo "WantedBy=multi-user.target" >> /etc/systemd/system/csv-kml.service
    sudo systemctl daemon-reload
    systemctl enable csv-kml.service
    systemctl start csv-kml.service
    systemctl status csv-kml.service  --no-pager
    echo "Is the csv-kml service enabled and running? (y/n)" 
    read csv_kml_status
    if [ "$csv_kml_status" != "y" ]; then
        echo -e "${RED}csv-kml service is not enabled or running${RESET}"
        echo -e "${RED}Please contact the repo admin and they will assist you${RESET}"
        exit 1
    fi
fi 

# Check and install Node.js and Node-RED if necessary
if ! command -v node &> /dev/null; then
    echo ""
    echo "" 
    echo "" 
    echo -e "${BLUE}Node.js is not installed. Installing Node.js...${RESET}"
    sleep 3 
    # Node.js 20 from the distribution's own signed AppStream repo, not a piped remote script.
    sudo dnf module install -y nodejs:20

fi
## Double check install
read -p "Is Node-RED already installed? (y/n): " node_red_install
if [ "$node_red_install" != "y" ]; then
    sudo npm install -g --unsafe-perm node-red
    echo "Node-RED is now installed"
fi
clear
## Set up Node-RED to run as an unprivileged user with a login
echo -e "${BLUE}We will now set up Node-RED to run as the 'nodered' system user with an editor login${RESET}"
if ! id nodered &> /dev/null; then
    sudo useradd --system --home-dir /var/lib/node-red --shell /usr/sbin/nologin nodered
fi
sudo install -d -m 0700 -o nodered -g nodered /var/lib/node-red
sudo install -m 0600 -o nodered -g nodered /tmp/TeamAwearnessKit-Esri-Integration/node-red/settings.js /var/lib/node-red/settings.js
## Node-RED appends TAK traffic to this file; it must be writable by the nodered user
if [ ! -e /var/www/html/cot-logged.txt ]; then
    sudo install -m 0644 -o nodered -g nodered /dev/null /var/www/html/cot-logged.txt
else
    sudo chown nodered:nodered /var/www/html/cot-logged.txt
fi
## Editor login: there is no default password. The password is turned into a bcrypt hash
## by Node-RED itself and only the hash is stored.
read -p "Choose a Node-RED editor username: " node_red_user
node_red_hash=""
while [[ ! "$node_red_hash" =~ ^\$2[aby]\$ ]]; do
    echo -e "${BLUE}Choose a Node-RED editor password (you will be asked to type it once)${RESET}"
    node_red_hash=$(node-red admin hash-pw | grep -Eo '\$2[aby]\$[0-9]{2}\$[./A-Za-z0-9]{53}' | tail -n 1)
    if [[ ! "$node_red_hash" =~ ^\$2[aby]\$ ]]; then
        echo -e "${RED}Could not create a password hash. Try again.${RESET}"
    fi
done
## Secrets go in a root-owned env file that systemd reads before starting Node-RED
sudo install -d -m 0700 -o root -g root /etc/tak-esri
sudo install -m 0600 -o root -g root /dev/null /etc/tak-esri/node-red.env
printf 'NODE_RED_ADMIN_USER=%s\nNODE_RED_ADMIN_HASH=%s\nNODE_RED_CREDENTIAL_SECRET=%s\n' \
    "$node_red_user" "$node_red_hash" "$(openssl rand -hex 32)" | sudo tee /etc/tak-esri/node-red.env > /dev/null
unset node_red_hash
## Install service file for node-red 
echo -e "${BLUE}We will now setup node-red as a service${RESET}"
echo "" 
echo -e "${BLUE}This way it will run automatically on boot${RESET}"
## Move the service file 
sudo cp /tmp/TeamAwearnessKit-Esri-Integration/service-files/node-red.service /etc/systemd/system/node-red.service
sudo systemctl daemon-reload
systemctl enable node-red.service 
sudo systemctl daemon-reload
systemctl start node-red.service 
systemctl status node-red.service  --no-pager
echo -e "${BLUE}Is Node-RED now installed and running as a service? (y/n)${RESET}"
read node_red 
## Troubleshoot bad install
if [ "$node_red" != "y" ]; then
    echo -e "${RED}Node-RED has failed to install as a service${RESET}"
    sudo ls -la /var/lib/node-red
    cat /etc/systemd/system/node-red.service
    echo -e "${RED}Open a new terminal and investigate${RESET}"
    echo -e "${RED}Come back to this terminal when it is fixed${RESET}"
    echo -e "${RED}press enter when you are ready to proceed${RESET}"
    read enter
else
    echo -e "${BLUE}You can now access Node-RED at http://your-IP:1880${RESET}"
fi
## Move into online node-red setup 
service csv-cot restart
clear 
echo -e "${BLUE}Now please go to http://127.0.0.1:1880 and log in with the Node-RED username and password you just chose${RESET}"
echo -e "${BLUE}In the TAK Server TLS config node, add your TAK Server CA certificate: certificate verification is on${RESET}"
sleep 40 
echo -e "${BLUE}Press enter when ready to move on${RESET}" 
read enter 

echo ""
echo ""
echo -e "${BLUE}Now the Survey123 to TAK integration is installed${RESET}"
echo ""
echo -e "${BLUE}Would you like to continue with the 2nd part and install the files that will push Location Data from TAK to an ArcGIS Online Feature Layer? (y/n)${RESET}"
read arcgis_online

if [ "$arcgis_online" != "y" ]; then
    echo -e "${BLUE}Installation complete${RESET}"
    exit 0
else
    # We will now install miniconda and create the arcgis_env
    ##Install & Activate Miniconda  
    #!/bin/bash

    # Install & Activate Miniconda
    echo -e "${BLUE}Installing Miniconda...${RESET}"
    ## Navigate to /root
    cd /root
    ## Download Miniconda installer
    # Pinned installer with a checked hash: never run an unverified download as root.
    MINICONDA_INSTALLER=Miniconda3-py312_25.11.1-1-Linux-x86_64.sh
    wget https://repo.anaconda.com/miniconda/$MINICONDA_INSTALLER
    echo "498ddb7c091002e4fd76e3496d91d2d915b183d1d850bef6e060fd45e2523213  $MINICONDA_INSTALLER" | sha256sum -c - || { echo "Miniconda download failed its checksum; stopping."; exit 1; }
    bash $MINICONDA_INSTALLER -b -p /root/miniconda
    ## Navigate to Miniconda installation directory
    cd /root/miniconda
    ## Initialize conda
    ## NOTE: Use 'conda init' to set up the shell for conda
    ## This requires a new shell session to take effect
    source /root/miniconda/etc/profile.d/conda.sh
    conda init bash
    ## Create a new conda environment named 'arcgis_env' with Python 3.9
    conda create -n arcgis_env python=3.9 -y
    ## Optionally activate the new environment
    conda activate arcgis_env
    conda install -c esri arcgis
    echo -e "${BLUE}Miniconda installation and environment setup complete.${RESET}"
    echo -e "${BLUE}You may need to restart your terminal or run 'source ~/.bashrc' to apply conda changes.${RESET}"


    ## Instructions to continue the install 
    echo "-------------------------------------------------------------------------"
    echo "-------------------------------------------------------------------------"
    echo -e "${BLUE}At this point you will need to close your current terminal/cmd prompt and start a new one.${RESET}"
    echo "-------------------------------------------------------------------------"
    echo -e "${BLUE}We will continue the install by running the command below in the new terminal instance${RESET}"
    echo "-------------------------------------------------------------------------"
    echo -e "${BLUE}cd /tmp/TeamAwearnessKit-Esri-Integration/scripts/rpm && chmod +x arcgis.sh && ./arcgis.sh && systemctl restart csv-download.service  --no-pager && cd /opt/TAK-Esri && ls -la ${RESET}"
    echo "-------------------------------------------------------------------------"
    echo "-------------------------------------------------------------------------"
    echo ""
    echo ""
fi