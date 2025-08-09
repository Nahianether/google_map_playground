#!/bin/bash

# Load environment variables from .env file
if [ -f "../.env" ]; then
  export $(cat ../.env | xargs)
fi

# Create a plist with the environment variables
/usr/libexec/PlistBuddy -c "Set :GoogleMapsAPIKey $GOOGLE_MAPS_API_KEY" "${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/Info.plist"