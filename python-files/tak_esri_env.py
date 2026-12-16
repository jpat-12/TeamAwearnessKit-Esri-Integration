"""ArcGIS sign-in for the TAK-Esri scripts.

The ArcGIS URL, username and password live in /etc/tak-esri/arcgis.env (owner root,
mode 0600), written by the install scripts. They are never written into the
generated Python files. Format, one per line:

    ARCGIS_URL=https://example.maps.arcgis.com
    ARCGIS_USERNAME=...
    ARCGIS_PASSWORD=...

Environment variables with the same names override the file.
"""
import os
import stat

ENV_FILE = os.environ.get("TAK_ESRI_ARCGIS_ENV", "/etc/tak-esri/arcgis.env")
KEYS = ("ARCGIS_URL", "ARCGIS_USERNAME", "ARCGIS_PASSWORD")


def load_arcgis_credentials(path=ENV_FILE):
    values = {}
    if os.path.exists(path):
        mode = os.stat(path).st_mode
        if mode & (stat.S_IRWXG | stat.S_IRWXO):
            raise PermissionError(f"{path} must not be readable by group or others (run: chmod 600 {path})")
        with open(path, encoding="utf-8") as fh:
            for line in fh:
                line = line.rstrip("\n")
                if not line or line.startswith("#") or "=" not in line:
                    continue
                key, value = line.split("=", 1)
                values[key.strip()] = value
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
