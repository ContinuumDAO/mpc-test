#!/bin/bash

# Check if required parameters are provided
if [ -z "$1" ] || [ -z "$2" ]; then
    echo "Error: Both IP address and request ID are required"
    echo "Usage: $0 <ip_address> <request_id>"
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

# Basic request ID validation (should not be empty and should be alphanumeric)
if ! [[ $2 =~ ^[a-zA-Z0-9_-]+$ ]]; then
    echo "Error: Invalid request ID format: $2"
    echo "Request ID should contain only alphanumeric characters, underscores, and hyphens"
    exit 1
fi

echo "Making request to: http://$1:8080/newGroupRequestAgree"
echo "Request ID: $2"

# Check if jq is available for JSON formatting
if ! command -v jq &> /dev/null; then
    echo "Warning: jq is not installed. JSON will not be formatted."
    echo "To install jq: sudo apt-get install jq (Ubuntu/Debian) or brew install jq (macOS)"
    echo ""
    response=$(curl -s -X 'POST' 'http://'$1':8080/newGroupRequestAgree' \
      -H 'accept: application/json' -H 'Content-Type: application/json' \
      -d '{
      "nonce": 0,
      "requestId": "'$2'",
      "sig": "string"
    }')
    echo "$response"
else
    # Make the request and format JSON output
    response=$(curl -s -X 'POST' 'http://'$1':8080/newGroupRequestAgree' \
      -H 'accept: application/json' -H 'Content-Type: application/json' \
      -d '{
      "nonce": 0,
      "requestId": "'$2'",
      "sig": "string"
    }')
    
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