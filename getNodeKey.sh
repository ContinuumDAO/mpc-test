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

echo "Making request to: http://$1:8080/getNodeKey"
curl -X 'GET' 'http://'$1':8080/getNodeKey'