#!/bin/bash

# Check if IP address parameter is provided
if [ -z "$1" ]; then
    echo "Error: IP address parameter is required"
    echo "Usage: $0 <ip_address>"
    exit 1
fi

# Basic IP address format validation (IPv4)
if ! [[ $1 =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
    echo "Error: Invalid IP address format: $1"
    echo "Please provide a valid IPv4 address (e.g., 192.168.1.100)"
    exit 1
fi

# Validate each octet is between 0-255
IFS='.' read -ra ADDR <<< "$1"
for i in "${ADDR[@]}"; do
    if [ "$i" -gt 255 ] || [ "$i" -lt 0 ]; then
        echo "Error: Invalid IP address: $1 (octet $i is out of range 0-255)"
        exit 1
    fi
done

echo "Making request to: http://$1:8080/listNewGroupRequests"

# Check if jq is available for JSON formatting
if ! command -v jq &> /dev/null; then
    echo "Warning: jq is not installed. JSON will not be formatted."
    echo "To install jq: sudo apt-get install jq (Ubuntu/Debian) or brew install jq (macOS)"
    echo ""
    curl -X 'GET' 'http://'$1':8080/listNewGroupRequests'
else
    # Make the request and format JSON output
    response=$(curl -s -X 'GET' 'http://'$1':8080/listNewGroupRequests')
    
    # Check if the response is valid JSON
    if echo "$response" | jq . > /dev/null 2>&1; then
        echo "$response" | jq .
    else
        echo "Error: Invalid JSON response from server"
        echo "Raw response:"
        echo "$response"
        exit 1
    fi
fi