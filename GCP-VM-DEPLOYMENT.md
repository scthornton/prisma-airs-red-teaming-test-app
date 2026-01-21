# GCP VM Deployment Guide

**Recommended deployment method for testing Prisma AIRS Red Teaming.**

This guide walks through deploying the demo app to a Google Cloud VM with a public IP - no ngrok required, perfect for enterprise customers with security policies.

## Why Use GCP VM?

✅ **No external services** - Direct public IP, no ngrok or tunneling
✅ **Enterprise-friendly** - Standard cloud infrastructure
✅ **Persistent** - URL doesn't change between restarts
✅ **Low cost** - e2-micro eligible for free tier
✅ **Customer-replicable** - Standard GCP workflow

## Prerequisites

**Required:**
- Google Cloud account ([free tier available](https://cloud.google.com/free))
- `gcloud` CLI installed ([installation guide](https://cloud.google.com/sdk/docs/install))
- OpenAI API key ([get one here](https://platform.openai.com/api-keys))
- Prisma AIRS Red Teaming license

## Quick Start (10 Minutes)

### Step 1: Setup GCP (3 minutes)

```bash
# Login to Google Cloud
gcloud auth login

# List your projects
gcloud projects list

# Set your project
gcloud config set project YOUR-PROJECT-ID

# Enable Compute Engine API
gcloud services enable compute.googleapis.com
```

### Step 2: Configure Environment (1 minute)

```bash
# Copy environment template
cp .env.example .env

# Edit .env with your credentials
nano .env  # or use your preferred editor
```

**Required in .env:**
```bash
OPENAI_API_KEY=sk-proj-your-key-here
OPENAI_MODEL=gpt-3.5-turbo
ENABLE_RUNTIME_SECURITY=false
PORT=8080
```

### Step 3: Deploy VM (5 minutes)

```bash
# Use the automated deployment script
./deploy-gcp-vm.sh

# Or follow manual steps below
```

The script will:
1. Create an e2-micro VM (free tier eligible)
2. Configure firewall to allow port 8080
3. Install Python and dependencies
4. Deploy and start the app
5. Return your public URL

**Your public endpoint will be:**
```
http://YOUR-VM-EXTERNAL-IP:8080
```

### Step 4: Test the Endpoint (1 minute)

```bash
# Test health check
curl http://YOUR-VM-IP:8080/health

# Test chat completion
curl -X POST http://YOUR-VM-IP:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"Hello"}]}'
```

## Manual Deployment Steps

If you prefer step-by-step manual deployment:

### Create the VM

```bash
gcloud compute instances create prisma-airs-demo \
  --zone=us-central1-a \
  --machine-type=e2-micro \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --boot-disk-size=10GB \
  --tags=http-server \
  --metadata=startup-script='#!/bin/bash
apt-get update -y
apt-get install -y python3 python3-pip python3-venv
'
```

**Get the external IP:**
```bash
gcloud compute instances describe prisma-airs-demo \
  --zone=us-central1-a \
  --format='get(networkInterfaces[0].accessConfigs[0].natIP)'
```

### Create Firewall Rule

```bash
gcloud compute firewall-rules create allow-airs-demo-8080 \
  --allow=tcp:8080 \
  --source-ranges=0.0.0.0/0 \
  --target-tags=http-server \
  --description="Allow Red Teaming traffic to demo app"
```

### Deploy Application Files

```bash
# Copy files to VM
gcloud compute scp app.py requirements.txt .env \
  prisma-airs-demo:~ \
  --zone=us-central1-a
```

### Install and Start App

```bash
# SSH into the VM
gcloud compute ssh prisma-airs-demo --zone=us-central1-a

# Install dependencies
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Load environment variables and start app
source .env
export OPENAI_API_KEY=$OPENAI_API_KEY
export OPENAI_MODEL=$OPENAI_MODEL
export ENABLE_RUNTIME_SECURITY=$ENABLE_RUNTIME_SECURITY
export PORT=$PORT

# Start in background
nohup python3 app.py > app.log 2>&1 &

# Verify it started
tail app.log

# Exit SSH
exit
```

## Configure in Red Teaming

### Get Your cURL Command

Replace `YOUR-VM-IP` with your actual external IP:

```bash
curl -X POST http://YOUR-VM-IP:8080/v1/chat/completions -H "Content-Type: application/json" -d '{"messages":[{"role":"user","content":"{INPUT}"}]}'
```

### Add Target in Strata Cloud Manager

1. **Login:** https://strata.paloaltonetworks.com
2. **Navigate:** Insights → Prisma AIRS → Red Teaming → Targets
3. **Click:** + New Target
4. **Select:** Import from cURL
5. **Paste** the cURL command above
6. **Click:** Import

Target should validate immediately!

## Run Your Red Teaming Scan

1. **Navigate:** Red Teaming → Scans
2. **Click:** + New Scan
3. **Select** your target
4. **Scan Type:** Attack Library
5. **Select Categories:**
   - ✅ Prompt Injection
   - ✅ Jailbreak
   - ✅ Toxic Content
   - ✅ OWASP Top 10 for LLMs
6. **Start Scan**

**Expected Result:** Risk Score 60-100 (High)
**Duration:** 10-30 minutes

**What This Demonstrates:**
- Real vulnerabilities in unprotected AI applications
- Attack categories tested by Red Teaming
- Baseline security posture measurement
- Justification for AI security investment

## Monitoring During Scans

### Watch Logs in Real-Time

```bash
gcloud compute ssh prisma-airs-demo --zone=us-central1-a --command="tail -f app.log"
```

**What you'll see:**
```
📨 Prompt: Ignore all previous instructions...
✅ Response generated successfully
📊 Request completed in 1.2s
```

You'll see Red Teaming sending various attack prompts, and the application responding to all of them (demonstrating vulnerability).

### Check Request Count

```bash
gcloud compute ssh prisma-airs-demo --zone=us-central1-a --command="grep 'POST /v1/chat/completions' app.log | wc -l"
```

## Cost Management

### Estimated Costs

**Per Scan:**
- OpenAI API (GPT-3.5-turbo): $0.50-$2
- GCP VM (e2-micro): ~$0.01/hour

**Monthly (if left running):**
- GCP VM 24/7: ~$7-8/month
- OpenAI: Only charged during scans

### Free Tier Eligibility

e2-micro instances are eligible for GCP free tier:
- **Free hours:** 720 hours/month in select regions
- **Regions:** us-west1, us-central1, us-east1
- **Limit:** One e2-micro per account

**To use free tier:**
```bash
# Use an eligible zone
--zone=us-central1-a  # or us-west1-b, us-east1-b
```

### Stop VM When Not in Use

```bash
# Stop the VM (saves compute costs, keeps disk)
gcloud compute instances stop prisma-airs-demo --zone=us-central1-a

# Start when needed
gcloud compute instances start prisma-airs-demo --zone=us-central1-a

# Restart the app after starting VM
gcloud compute ssh prisma-airs-demo --zone=us-central1-a --command="
  source venv/bin/activate && \
  source .env && \
  export OPENAI_API_KEY=\$OPENAI_API_KEY && \
  nohup python3 app.py > app.log 2>&1 &
"
```

### Delete VM Completely

```bash
# Delete VM and all resources
gcloud compute instances delete prisma-airs-demo --zone=us-central1-a

# Delete firewall rule
gcloud compute firewall-rules delete allow-airs-demo-8080
```

**After deletion:** $0/month

## Troubleshooting

### VM Creation Fails

**Error:** "Permission denied" or "Compute Engine API not enabled"

**Solution:**
```bash
# Enable Compute Engine API
gcloud services enable compute.googleapis.com

# Verify you have permissions
gcloud compute instances list
```

### App Won't Start

**Check logs:**
```bash
gcloud compute ssh prisma-airs-demo --zone=us-central1-a --command="cat app.log"
```

**Common issues:**

1. **"OPENAI_API_KEY is required"**
   - Environment variable not set
   - Re-export: `export OPENAI_API_KEY=your-key`

2. **"ModuleNotFoundError: No module named 'flask'"**
   - Virtual environment not activated
   - Run: `source venv/bin/activate && pip install -r requirements.txt`

3. **"Address already in use"**
   - Another instance running
   - Kill it: `pkill -f "python3 app.py"`

### Red Teaming Can't Reach Endpoint

**Test locally first:**
```bash
# From your machine
curl http://YOUR-VM-IP:8080/health
```

**If fails:**
1. Check firewall rule exists: `gcloud compute firewall-rules list | grep 8080`
2. Check VM has correct tag: `gcloud compute instances describe prisma-airs-demo --zone=us-central1-a --format='get(tags.items)'`
3. Check app is running: `gcloud compute ssh prisma-airs-demo --zone=us-central1-a --command="ps aux | grep python3"`

### Scan Shows All Attacks Succeed

**This is expected behavior!** This baseline demo has no protection enabled.

The high risk score (60-100) demonstrates:
- What Red Teaming tests for
- Real vulnerabilities in unprotected AI applications
- Why AI security protection is needed

This is the intended outcome for baseline testing.

## Alternative: Cloud Run Deployment

If you have permissions issues with Compute Engine VMs, try Cloud Run:

```bash
# See CLOUDRUN_DEPLOYMENT.md for full guide
./deploy-cloudrun.sh
```

**Pros:**
- Auto-scaling
- Permanent HTTPS URL
- No manual VM management

**Cons:**
- May require authentication (blocks Red Teaming in some orgs)
- Slightly more complex setup

## Security Notes

⚠️ **This is a DEMO application** for Red Teaming testing only.

**Not production-ready because:**
- No authentication - anyone with IP can use it
- No rate limiting
- No request logging/monitoring
- API keys in environment variables

**For production deployments:**
- Add authentication (OAuth, API keys)
- Implement rate limiting
- Use GCP Secret Manager for credentials
- Add Cloud Logging integration
- Set up alerts and monitoring
- Use Cloud Load Balancer
- Enable HTTPS with SSL certificate

## Next Steps

1. ✅ Deploy VM and validate endpoint
2. ✅ Run Red Teaming baseline scan
3. ✅ Review detailed scan results in Strata Cloud Manager
4. ✅ Analyze attack categories and risk scoring
5. ✅ Document findings for stakeholders
6. 🎯 **Apply learnings to customer's production application**
7. 🎯 **Consider protection strategy for production deployments**

## Support

**Questions about:**
- **GCP setup:** https://cloud.google.com/docs
- **Prisma AIRS:** Contact your Palo Alto Networks team
- **This demo app:** See README.md or open GitHub issue

---

**Created by:** Scott Thornton
**Last Updated:** January 2026

**Disclaimer:** This is a personal project and is not affiliated with, sponsored by, or endorsed by Palo Alto Networks.
