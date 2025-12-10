#!/bin/bash

URL="https://www.amfiindia.com/spages/NAVAll.txt"
TSV_FILE="amfi_data.tsv"
JSON_FILE="amfi_data.json"

echo "Downloading AMFI data from $URL..."

curl -s "$URL" -o /tmp/amfi_data.txt

if [ $? -ne 0 ]; then
    echo "Error: Failed to download the file"
    exit 1
fi

echo "Processing data..."

awk -F';' '
BEGIN {
    print "Scheme Name\tAsset Value"
}
{
    if (NF >= 5 && $1 ~ /^[0-9]+$/ && $1 != "") {
        scheme_name = $4
        asset_value = $5
        
        gsub(/^[ \t]+|[ \t]+$/, "", scheme_name)
        gsub(/^[ \t]+|[ \t]+$/, "", asset_value)
        
        if (scheme_name != "" && asset_value != "" && asset_value ~ /^[0-9.]+$/) {
            print scheme_name "\t" asset_value
        }
    }
}' /tmp/amfi_data.txt > "$TSV_FILE"

echo "TSV file created: $TSV_FILE"

echo "Converting to JSON format..."

awk -F'\t' '
BEGIN {
    print "["
    first = 1
}
{
    if (NR > 1) {
        if (!first) print ","
        first = 0
        gsub(/"/, "\\\"", $1)
        gsub(/"/, "\\\"", $2)
        printf "  {\n    \"scheme_name\": \"%s\",\n    \"asset_value\": \"%s\"\n  }", $1, $2
    }
}
END {
    print "\n]"
}' "$TSV_FILE" > "$JSON_FILE"

echo "JSON file created: $JSON_FILE"
echo "Done!"

echo ""
echo "First 5 lines of TSV file:"
head -5 "$TSV_FILE"

echo ""
echo "First entry in JSON file:"
head -10 "$JSON_FILE"
