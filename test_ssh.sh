#!/bin/bash
# Test SSH connection to DigitalOcean server

echo "Testing SSH connection to 143.198.141.12..."
echo ""

# Try default port 22
echo "Trying port 22 (default)..."
ssh -o ConnectTimeout=5 -o BatchMode=yes -p 22 root@143.198.141.12 echo "✅ Connected on port 22!" 2>&1 | grep -q "Connected" && echo "✅ Port 22 works!" || echo "❌ Port 22 failed"

echo ""
echo "If port 22 works, you can connect with:"
echo "  ssh root@143.198.141.12"
echo ""
echo "If it asks for a password, that's normal."
echo "Try connecting now to test:"
echo ""
echo "  ssh root@143.198.141.12"
