#!/bin/bash

# Script to generate Environment.xcconfig from .env file
# This ensures the Google Maps API key is available during iOS build

ENV_FILE="../../.env"
OUTPUT_FILE="../Flutter/Environment.xcconfig"

# Check if .env file exists
if [ ! -f "$ENV_FILE" ]; then
    echo "Error: .env file not found at $ENV_FILE"
    echo "Please create a .env file with your Google Maps API key"
    exit 1
fi

# Create the xcconfig file
echo "// Generated from .env file - do not edit manually" > "$OUTPUT_FILE"
echo "// Run ios/scripts/setup_env.sh to regenerate" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

# Read the .env file and convert to xcconfig format
while IFS= read -r line || [ -n "$line" ]; do
    # Skip empty lines and comments
    if [[ -n "$line" && ! "$line" =~ ^[[:space:]]*# ]]; then
        # Extract key=value and format for xcconfig
        if [[ "$line" =~ ^[[:space:]]*([^=]+)=(.*)$ ]]; then
            key="${BASH_REMATCH[1]}"
            value="${BASH_REMATCH[2]}"
            # Remove any leading/trailing whitespace from key and value
            key=$(echo "$key" | xargs)
            value=$(echo "$value" | xargs)
            echo "$key = $value" >> "$OUTPUT_FILE"
        fi
    fi
done < "$ENV_FILE"

echo "✅ Generated $OUTPUT_FILE from .env file"