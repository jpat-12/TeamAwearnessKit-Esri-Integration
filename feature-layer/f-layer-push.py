from arcgis.gis import GIS
from tak_esri_env import arcgis_gis, data_path, share_new_layer
from arcgis.features import FeatureLayerCollection
import pandas as pd

# Authentication
gis = arcgis_gis()  # credentials come from /etc/tak-esri/arcgis.env

# Read the CSV data into a pandas DataFrame
csv_file_path = data_path('cot-logged.csv')
df = pd.read_csv(csv_file_path)

# Define the name and description for the new feature layer
layer_name = "TAK Server CoT"
layer_description = "This is a layer hosts parsed CoT messages from a TAK Server"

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
