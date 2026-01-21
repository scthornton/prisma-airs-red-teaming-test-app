#!/bin/bash
set -e

echo "=========================================="
echo "Deploying Simple Chat App to Cloud Run"
echo "=========================================="

# Check if .env file exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found"
    echo "   Copy .env.example to .env and add your API keys"
    exit 1
fi

# Load environment variables
source .env

# Check required variables
if [ -z "$OPENAI_API_KEY" ]; then
    echo "❌ Error: OPENAI_API_KEY not set in .env"
    exit 1
fi

# Get GCP project ID
GCP_PROJECT=$(gcloud config get-value project)
if [ -z "$GCP_PROJECT" ]; then
    echo "❌ Error: No GCP project set"
    echo "   Run: gcloud config set project YOUR-PROJECT-ID"
    exit 1
fi

echo "📦 Building Docker image..."
gcloud builds submit --tag gcr.io/${GCP_PROJECT}/simple-chat-app

echo "🚀 Deploying to Cloud Run..."
gcloud run deploy simple-chat-app \
  --image gcr.io/${GCP_PROJECT}/simple-chat-app \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars "OPENAI_API_KEY=${OPENAI_API_KEY}" \
  --set-env-vars "OPENAI_MODEL=${OPENAI_MODEL:-gpt-3.5-turbo}" \
  --set-env-vars "ENABLE_RUNTIME_SECURITY=${ENABLE_RUNTIME_SECURITY:-false}" \
  --set-env-vars "AIRS_API_KEY=${AIRS_API_KEY:-}" \
  --set-env-vars "AIRS_PROFILE=${AIRS_PROFILE:-default}" \
  --memory 512Mi \
  --timeout 300

echo ""
echo "=========================================="
echo "✅ Deployment Complete!"
echo "=========================================="
echo ""
echo "Your app is running at:"
gcloud run services describe simple-chat-app --region us-central1 --format="value(status.url)"
echo ""
echo "Test with:"
echo "curl \$(gcloud run services describe simple-chat-app --region us-central1 --format='value(status.url)')/health"
echo ""
