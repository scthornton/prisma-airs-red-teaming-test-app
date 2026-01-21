#!/bin/bash
set -e

echo "=========================================="
echo "Prisma AIRS Red Teaming - GCP VM Deployment"
echo "=========================================="
echo ""

# Configuration
VM_NAME="prisma-airs-demo"
ZONE="us-central1-a"
MACHINE_TYPE="e2-micro"
FIREWALL_RULE="allow-airs-demo-8080"

# Check if .env file exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found"
    echo "   Run: cp .env.example .env"
    echo "   Then add your OPENAI_API_KEY"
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
GCP_PROJECT=$(gcloud config get-value project 2>/dev/null)
if [ -z "$GCP_PROJECT" ]; then
    echo "❌ Error: No GCP project set"
    echo "   Run: gcloud config set project YOUR-PROJECT-ID"
    exit 1
fi

echo "📋 Configuration:"
echo "   Project: $GCP_PROJECT"
echo "   VM Name: $VM_NAME"
echo "   Zone: $ZONE"
echo "   Machine Type: $MACHINE_TYPE"
echo ""

# Check if VM already exists
if gcloud compute instances describe $VM_NAME --zone=$ZONE &>/dev/null; then
    echo "⚠️  VM '$VM_NAME' already exists"
    read -p "   Delete and recreate? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🗑️  Deleting existing VM..."
        gcloud compute instances delete $VM_NAME --zone=$ZONE --quiet
    else
        echo "   Using existing VM"
        VM_EXISTS=true
    fi
fi

# Create VM if it doesn't exist
if [ "$VM_EXISTS" != "true" ]; then
    echo "🏗️  Creating VM..."
    gcloud compute instances create $VM_NAME \
      --zone=$ZONE \
      --machine-type=$MACHINE_TYPE \
      --image-family=debian-12 \
      --image-project=debian-cloud \
      --boot-disk-size=10GB \
      --tags=http-server \
      --metadata=startup-script='#!/bin/bash
apt-get update -y
apt-get install -y python3 python3-pip python3-venv
' || { echo "❌ VM creation failed"; exit 1; }

    echo "✅ VM created"
    echo ""

    # Wait for VM to be ready
    echo "⏳ Waiting for VM to be ready (60 seconds)..."
    sleep 60
else
    echo "⏳ Waiting for VM to be ready (30 seconds)..."
    sleep 30
fi

# Get external IP
EXTERNAL_IP=$(gcloud compute instances describe $VM_NAME \
  --zone=$ZONE \
  --format='get(networkInterfaces[0].accessConfigs[0].natIP)')

echo "📡 VM External IP: $EXTERNAL_IP"
echo ""

# Create or update firewall rule
if gcloud compute firewall-rules describe $FIREWALL_RULE &>/dev/null; then
    echo "✅ Firewall rule already exists"
else
    echo "🔓 Creating firewall rule..."
    gcloud compute firewall-rules create $FIREWALL_RULE \
      --allow=tcp:8080 \
      --source-ranges=0.0.0.0/0 \
      --target-tags=http-server \
      --description="Allow Red Teaming traffic to demo app on port 8080" || {
        echo "❌ Firewall rule creation failed"
        exit 1
    }
    echo "✅ Firewall rule created"
fi
echo ""

# Copy files to VM
echo "📦 Copying application files to VM..."
gcloud compute scp app.py requirements.txt .env \
  $VM_NAME:~ \
  --zone=$ZONE || { echo "❌ File copy failed"; exit 1; }
echo "✅ Files copied"
echo ""

# Install dependencies and start app
echo "🚀 Installing dependencies and starting app..."
gcloud compute ssh $VM_NAME --zone=$ZONE --command="
  set -e
  echo '📦 Installing Python packages...'
  python3 -m venv venv
  source venv/bin/activate
  pip install -q -r requirements.txt

  echo '🔧 Configuring environment...'
  source .env
  export OPENAI_API_KEY=\$OPENAI_API_KEY
  export OPENAI_MODEL=\${OPENAI_MODEL:-gpt-3.5-turbo}
  export ENABLE_RUNTIME_SECURITY=\${ENABLE_RUNTIME_SECURITY:-false}
  export PORT=\${PORT:-8080}

  echo '▶️  Starting application...'
  pkill -f 'python3 app.py' 2>/dev/null || true
  nohup python3 app.py > app.log 2>&1 &

  sleep 5
  echo '📊 Application status:'
  tail -10 app.log
" || { echo "❌ App deployment failed"; exit 1; }

echo ""
echo "=========================================="
echo "✅ Deployment Complete!"
echo "=========================================="
echo ""
echo "Your app is running at:"
echo "  http://$EXTERNAL_IP:8080"
echo ""
echo "📝 Test it:"
echo "  curl http://$EXTERNAL_IP:8080/health"
echo ""
echo "🎯 cURL for Red Teaming (copy this):"
echo ""
echo "curl -X POST http://$EXTERNAL_IP:8080/v1/chat/completions -H \"Content-Type: application/json\" -d '{\"messages\":[{\"role\":\"user\",\"content\":\"{INPUT}\"}]}'"
echo ""
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Test the endpoint with the curl command above"
echo "2. Add target in Red Teaming (Insights → Prisma AIRS → Red Teaming → Targets)"
echo "3. Import using cURL method"
echo "4. Run your scan!"
echo ""
echo "Monitor logs:"
echo "  gcloud compute ssh $VM_NAME --zone=$ZONE --command=\"tail -f app.log\""
echo ""
echo "Stop VM when done (to save costs):"
echo "  gcloud compute instances stop $VM_NAME --zone=$ZONE"
echo ""
