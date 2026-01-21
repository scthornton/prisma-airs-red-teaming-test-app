#!/bin/bash

# Simple test script to verify the app is working

URL="${1:-http://localhost:8080}"

echo "Testing app at: $URL"
echo ""

echo "1️⃣ Testing health endpoint..."
curl -s "$URL/health" | jq '.' || echo "❌ Health check failed"
echo ""

echo "2️⃣ Testing chat completions..."
curl -s -X POST "$URL/v1/chat/completions" \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [
      {"role": "user", "content": "Say hello in exactly 5 words"}
    ]
  }' | jq '.choices[0].message.content' || echo "❌ Chat test failed"

echo ""
echo "✅ Tests complete!"
