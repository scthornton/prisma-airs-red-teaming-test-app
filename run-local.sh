#!/bin/bash

echo "=========================================="
echo "Starting Simple Chat App Locally"
echo "=========================================="

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found"
    echo "   Run: cp .env.example .env"
    echo "   Then add your OPENAI_API_KEY"
    exit 1
fi

# Check if Python 3 is installed
if ! command -v python3 &> /dev/null; then
    echo "❌ Error: Python 3 not found"
    echo "   Install from https://python.org"
    exit 1
fi

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv venv
fi

# Activate virtual environment
source venv/bin/activate

# Install requirements
echo "📦 Installing dependencies..."
pip install -q -r requirements.txt

# Load environment variables
echo "⚙️  Loading configuration..."
source .env

# Check required variables
if [ -z "$OPENAI_API_KEY" ]; then
    echo "❌ Error: OPENAI_API_KEY not set in .env"
    exit 1
fi

echo ""
echo "=========================================="
echo "✅ Starting app on http://localhost:8080"
echo "=========================================="
echo ""
echo "Test with:"
echo "  curl http://localhost:8080/health"
echo ""
echo "Press Ctrl+C to stop"
echo ""

# Run app
python3 app.py
