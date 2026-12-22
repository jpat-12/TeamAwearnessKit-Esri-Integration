"""Settings and ArcGIS sign-in for the TAK-Esri scripts.

The ArcGIS URL, username and password live in /etc/tak-esri/arcgis.env (owner root,
mode 0600), written by the install scripts. They are never written into the
generated Python files. Format, one per line:

    ARCGIS_URL=https://example.maps.arcgis.com
    ARCGIS_USERNAME=...
    ARCGIS_PASSWORD=...

Other settings live in /etc/tak-esri/tak-esri.env (same format):

    TAK_ESRI_DATA_DIR=/var/lib/tak-esri   private directory for the working files
    TAK_ESRI_SHARE_LAYER=private          who sees a new layer: private, org or everyone

Environment variables with the same names override the files.
"""
import os
import stat

ENV_FILE = os.environ.get("TAK_ESRI_ARCGIS_ENV", "/etc/tak-esri/arcgis.env")
SETTINGS_FILE = "/etc/tak-esri/tak-esri.env"
DEFAULT_DATA_DIR = "/var/lib/tak-esri"
SHARE_CHOICES = ("private", "org", "everyone")
KEYS = ("ARCGIS_URL", "ARCGIS_USERNAME", "ARCGIS_PASSWORD")


def read_env_file(path):
    values = {}
    try:
        with open(path, encoding="utf-8") as fh:
            for line in fh:
                line = line.rstrip("\n")
                if not line or line.startswith("#") or "=" not in line:
                    continue
                key, value = line.split("=", 1)
                values[key.strip()] = value
    except FileNotFoundError:
        pass
    return values


def setting(key, default):
    return os.environ.get(key) or read_env_file(SETTINGS_FILE).get(key) or default


def data_path(name):
    """Path of a working file in the private data directory."""
    return os.path.join(setting("TAK_ESRI_DATA_DIR", DEFAULT_DATA_DIR), name)


def share_new_layer(item):
    """New layers stay private to the ArcGIS account unless TAK_ESRI_SHARE_LAYER says otherwise."""
    choice = setting("TAK_ESRI_SHARE_LAYER", "private")
    if choice not in SHARE_CHOICES:
        raise ValueError(f"TAK_ESRI_SHARE_LAYER must be one of {', '.join(SHARE_CHOICES)}")
    if choice == "everyone":
        item.share(everyone=True)
    elif choice == "org":
        item.share(org=True)
    print(f"Layer sharing: {choice}")


def load_arcgis_credentials(path=ENV_FILE):
    values = {}
    if os.path.exists(path):
        mode = os.stat(path).st_mode
        if mode & (stat.S_IRWXG | stat.S_IRWXO):
            raise PermissionError(f"{path} must not be readable by group or others (run: chmod 600 {path})")
        values = read_env_file(path)
    for key in KEYS:
        if os.environ.get(key):
            values[key] = os.environ[key]
    missing = [key for key in KEYS if not values.get(key)]
    if missing:
        raise RuntimeError(f"Missing {', '.join(missing)} (expected in {path})")
    return values["ARCGIS_URL"], values["ARCGIS_USERNAME"], values["ARCGIS_PASSWORD"]


def arcgis_gis():
    from arcgis.gis import GIS
    url, username, password = load_arcgis_credentials()
    return GIS(url, username, password)
