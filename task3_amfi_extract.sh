#!/bin/bash

# Task 3: Shell script to extract Scheme Name and Asset Value from AMFI data
# URL: https://www.amfiindia.com/spages/NAVAll.txt

URL="https://www.amfiindia.com/spages/NAVAll.txt"
TSV_FILE="amfi_data.tsv"
JSON_FILE="amfi_data.json"

echo "Downloading AMFI data from $URL..."

# Download the file
curl -s "$URL" -o /tmp/amfi_data.txt

if [ $? -ne 0 ]; then
    echo "Error: Failed to download the file"
    exit 1
fi

echo "Processing data..."

# AMFI file format is semicolon-delimited:
# Scheme Code;ISIN Div Payout/ISIN Growth;ISIN Div Reinvestment;Scheme Name;Net Asset Value;Date
# Column 4 = Scheme Name, Column 5 = Net Asset Value

# Extract Scheme Name and Asset Value (Net Asset Value)
awk -F';' '
BEGIN {
    print "Scheme Name\tAsset Value"
}
{
    # Skip header lines and empty lines
    # Process lines that have at least 5 columns and don't start with header text
    if (NF >= 5 && $1 !~ /^[A-Za-z ]*Code/ && $1 !~ /^[0-9]*$/ || NF >= 5) {
        # Check if first column looks like a scheme code (numeric or alphanumeric)
        if ($1 ~ /^[0-9A-Z]+$/ && length($1) > 0) {
            scheme_name = $4
            asset_value = $5  # Net Asset Value
            
            # Clean up whitespace
            gsub(/^[ \t]+|[ \t]+$/, "", scheme_name)
            gsub(/^[ \t]+|[ \t]+$/, "", asset_value)
            
            # Only print if we have valid data (asset value should be numeric)
            if (scheme_name != "" && asset_value != "" && asset_value ~ /^[0-9.]+$/) {
                print scheme_name "\t" asset_value
            }
        }
    }
}' /tmp/amfi_data.txt > "$TSV_FILE"

echo "TSV file created: $TSV_FILE"

# Convert to JSON
echo "Converting to JSON format..."

awk -F'\t' '
BEGIN {
    print "["
    first = 1
}
{
    if (NR > 1) {  # Skip header
        if (!first) print ","
        first = 0
        gsub(/"/, "\\\"", $1)  # Escape quotes in scheme name
        gsub(/"/, "\\\"", $2)  # Escape quotes in asset value
        printf "  {\n    \"scheme_name\": \"%s\",\n    \"asset_value\": \"%s\"\n  }", $1, $2
    }
}
END {
    print "\n]"
}' "$TSV_FILE" > "$JSON_FILE"

echo "JSON file created: $JSON_FILE"
echo "Done!"

# Display first few lines of TSV file
echo ""
echo "First 5 lines of TSV file:"
head -5 "$TSV_FILE"

echo ""
echo "First entry in JSON file:"
head -10 "$JSON_FILE"

