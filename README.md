# Survey123 To Team Awearness Kit

[!["Buy Me A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://www.buymeacoffee.com/jpat)

Shows Survey123 reports on your team's TAK map, and saves TAK positions and points back to ArcGIS.

> **Setting up something new? Use [infra-TAK](https://github.com/takwerx/infra-TAK).** It is the maintained route for this
> integration. This repository is kept for existing installs and gets fixes only.

![TAK-Esri](img/TAK-EsriBreakdown1.png?raw=true "TAK-Esri")

**The words used here**

| Word | Meaning |
|---|---|
| **TAK** | Team Awareness Kit: map apps that show a team where everyone is. **TAK Server** connects them |
| **CoT** | Cursor on Target: the message format TAK uses for a point on the map |
| **ArcGIS** | Esri's mapping system. A **feature layer** is one set of map data in it |
| **[Survey123](https://survey123.arcgis.com)** | Esri's app for forms. Its answers are stored in a feature layer |
| **Node-RED** | A tool that passes data between systems. The installer sets it up |

## What this repo does

1. Takes Survey123 answers and sends them as CoT messages to TAK Server and the people connected to it.
2. Records CoT messages from TAK Server and sends them to a feature layer in ArcGIS Online. Only units and points are
   sent, not shapes or lines.

You can install part 1 alone.

## What you need

- An **ArcGIS Online or ArcGIS Enterprise** account
- A **survey** in Survey123 with a few test answers already sent in, and the link to its feature layer
- A **TAK Server**, its address and port, and its CA certificate
- A machine to run this on, with **Ubuntu 24.04** or **Rocky Linux 8 or 9**. Ubuntu 20.04 and 22.04 are not supported.
  It can be the TAK Server itself
- An account on that machine that can use `sudo`, and about an hour

Helpful: the [video walkthrough](https://youtu.be/H09OvsmY5X0), the [Esri-TAK group](https://arcg.is/1DyOD80) and
[Survey123's templates](https://survey123.arcgis.com/surveys).

> **Your survey's questions matter.** The scripts expect certain field names, such as `mission_number`,
> `team_callsign` and `select_a_waypoint_of_what_you_a`. If your survey uses other names, change them in
> `python-files/csv-cot.py`.

## Install

The scripts ask questions as they go. Keep your ArcGIS and TAK Server details at hand. Run everything as `root`: type
`sudo -i` first.

### Step 1: Survey123 to TAK

**Ubuntu 24.04**

```bash
sudo apt install git -y
cd /tmp
sudo git clone https://github.com/jpat-12/TeamAwearnessKit-Esri-Integration.git
cd /tmp/TeamAwearnessKit-Esri-Integration/scripts/ubuntu
sudo chmod +x initial.sh
./initial.sh
```

**Rocky Linux 8 or 9**

```bash
sudo dnf install git -y
cd /tmp
sudo git clone https://github.com/jpat-12/TeamAwearnessKit-Esri-Integration.git
cd /tmp/TeamAwearnessKit-Esri-Integration/scripts/rpm
sudo chmod +x initial.sh
./initial.sh
```

Keep the folder in `/tmp`: the scripts look for it there.

### Step 2: connect Node-RED to TAK Server

1. Open `http://<this machine>:1880` and sign in with the user name and password you chose during step 1.
2. Import [`json-flows/One-Flow.json`](json-flows/One-Flow.json) (menu → **Import**).
3. Enter your TAK Server's address and port, and add its CA certificate in the **TAK Server** TLS setting.
4. Click **Deploy**.

### Step 3 (optional): TAK to ArcGIS

If the first script told you to open a new terminal, do that first.

**Ubuntu 24.04**

```bash
cd /tmp/TeamAwearnessKit-Esri-Integration/scripts/ubuntu
sudo chmod +x arcgis.sh
sudo systemctl restart csv-download.service --no-pager
./arcgis.sh
```

**Rocky Linux 8 or 9**

```bash
cd /tmp/TeamAwearnessKit-Esri-Integration/scripts/rpm
sudo chmod +x arcgis.sh
./arcgis.sh
sudo systemctl restart csv-download.service --no-pager
```

## Check that it works

1. Send in a test answer in Survey123.
2. Wait a minute, then look at the map in a TAK app that is connected to your TAK Server. The point should appear.
3. If you did step 3, move a TAK user and look at the new layer in ArcGIS.

# Troubleshooting
1. Ensure all services are running. Check one with `sudo systemctl status csv-cot.service`, for example 
    - `feature-layer-update.service`
    - `cot-csv.service`
    - `csv-cot.service`
    - `csv-download.service`
    - `csv-kml.service`
    - `node-red.service`

2. Ensure Node-RED is running with no errors 

3. ArcGIS - If the Feature layer is not updating do the following 
    - Make sure that the `append.py`, `push.py`, or `sign-in.py` is being run from inside the Conda environment 
    - To activate the Conda environment: `conda activate arcgis_env`
    - Check that `/etc/tak-esri/arcgis.env` contains the correct Enterprise Link (`ARCGIS_URL`), Account Username (`ARCGIS_USERNAME`), and Account Password (`ARCGIS_PASSWORD`). The scripts read the credentials from this file; it must be owned by root with mode `0600`.



# Settings
Settings live in `/etc/tak-esri/tak-esri.env` (root, `0600`), one `KEY=value` per line:

| Setting | Default | Purpose |
|---|---|---|
| `TAK_ESRI_DATA_DIR` | `/var/lib/tak-esri` | Private directory for all working files: CoT log, survey CSV, CoT and KML output |
| `TAK_ESRI_SHARE_LAYER` | `private` | Who can see a **new** ArcGIS layer: `private`, `org` or `everyone` |

To pick another data directory, run `export TAK_ESRI_DATA_DIR=/your/dir` before the install
script. The install scripts create the directory (owner `root`, group `nodered`, `2750`), so
don't just edit the setting on a running server: re-run `scripts/data-dir.sh` and restart the
services. `cot-logged.txt` in it is writable by Node-RED only.

# Updating an existing install
1. Stop the services listed under Troubleshooting, then clone the new version to
   `/tmp/TeamAwearnessKit-Esri-Integration` and run `sudo bash scripts/data-dir.sh` from it.
   This creates the data directory and moves the existing working files into it.
2. Copy the new `node-red/settings.js` to `/var/lib/node-red/settings.js` and
   `service-files/node-red.service` to `/etc/systemd/system/`, then `systemctl daemon-reload`.
3. In Node-RED, delete the old flow and import the new one from `json-flows/` (fill in the TAK
   Server host, port and certificates again).
4. The scripts in `/opt/TAK-Esri` contain the old paths. Remove `csv-download.service`,
   `csv-cot.service`, `csv-kml.service` and `cot-csv.service` from `/etc/systemd/system/`, then
   run the install scripts again.
5. In ArcGIS, review the sharing of your existing layers. The setting above only
   applies to new layers.

# Security notes
- **Working files** live in the private data directory. `survey123.kml` is not
  served as a network link; if you need one, publish it yourself behind a login.
- **New ArcGIS layers** are private to the account that creates them, unless you set
  `TAK_ESRI_SHARE_LAYER`.
- **ArcGIS credentials** are stored only in `/etc/tak-esri/arcgis.env` (root, `0600`); the generated `sign-in.py`, `push.py` and `append.py` read them through `tak_esri_env.py`. `/opt/TAK-Esri/ArcGIS` is root-only (`0700`).
- **Node-RED** runs as the unprivileged `nodered` user from `/var/lib/node-red` and the editor requires a login. The install script asks for a username and password and stores only the bcrypt hash, plus a random credential secret that encrypts any TLS keys saved in the flows, in `/etc/tak-esri/node-red.env` (root, `0600`). There is no default password. To change it: `node-red admin hash-pw`, put the hash in `NODE_RED_ADMIN_HASH`, then `systemctl restart node-red`.
- **TAK Server TLS**: the flows verify the TAK Server certificate. In the "TAK Server" TLS config node, add your TAK Server CA certificate (and your client certificate/key) after importing a flow.
- Survey123 answers are XML-escaped when they are written into CoT and KML.

#### Changing ArcGIS Account & Layer Information 
```bash
cd /tmp && sudo rm -rf  TeamAwearnessKit-Esri-Integration && sudo dnf install git -y && sudo git clone https://github.com/jpat-12/TeamAwearnessKit-Esri-Integration.git && cd /tmp/TeamAwearnessKit-Esri-Integration/scripts/ && chmod +x arcgis-account-change.sh && ./arcgis-account-change.sh && cd /opt/TAK-Esri && ls -la 
```

# Tests
```bash
python3 -m unittest discover -s tests
```
