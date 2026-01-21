# User Guide - Prisma AIRS Red Teaming Demo App

**Guide for sharing this demo application with others**

This document explains how to package, share, and support the Simple AI Chat Demo App with users who want to evaluate Prisma AIRS Red Teaming.

**Disclaimer:** This is a personal project by Scott Thornton and is not affiliated with, sponsored by, or endorsed by Palo Alto Networks.

## Package Contents

This demo package includes:

### Core Application Files
- **app.py** - Flask application with OpenAI integration (160 lines)
- **requirements.txt** - Python dependencies (pinned versions)
- **.env.example** - Configuration template

### Deployment Scripts
- **deploy-gcp-vm.sh** - Automated GCP VM deployment (primary method)
- **deploy-cloudrun.sh** - Alternative Cloud Run deployment
- **run-local.sh** - Local development script
- **test-app.sh** - Quick verification script

### Documentation
- **README.md** - Main documentation with quick start
- **GCP-VM-DEPLOYMENT.md** - Comprehensive VM deployment guide
- **QUICKSTART.md** - 5-minute fast track guide
- **SHARING-WITH-CUSTOMERS.md** - Internal SE reference

### Additional Files
- **Dockerfile** - Container definition for Cloud Run
- **.gitignore** - Excludes sensitive files
- **LICENSE** - MIT license

## Pre-Deployment Checklist

Before sharing with a customer, verify:

### ✅ Customer Prerequisites
- [ ] Customer has Google Cloud account (free tier OK)
- [ ] Customer has gcloud CLI installed (or can install it)
- [ ] Customer has OpenAI API key (or can create one)
- [ ] Customer has Prisma AIRS Red Teaming license
- [ ] Customer can deploy public-facing applications (no policy restrictions)

### ✅ Cost Discussion
- [ ] Customer understands OpenAI API costs (~$0.50-$2 per scan)
- [ ] Customer knows GCP VM is free tier eligible
- [ ] Customer knows VM can be stopped when not in use

### ✅ Security Considerations
- [ ] Customer understands this is demo-only (not production-ready)
- [ ] Customer knows endpoint has no authentication
- [ ] Customer will delete VM after testing

## Sharing the Package

### Method 1: Direct File Transfer

**Best for:** Small engagements, quick POCs

```bash
# Create a clean package
cd /path/to/customer-redteam-demo
rm -rf __pycache__ venv .env app.log
zip -r prisma-airs-demo.zip . -x "*.git*" -x ".DS_Store"
```

Send `prisma-airs-demo.zip` to customer via email or file share.

### Method 2: GitHub Repository

**Best for:** Multiple customers, ongoing support

1. Create a new GitHub repository (public or private)
2. Push the demo app code
3. Share repository URL with customer
4. Customer can clone: `git clone <repo-url>`

### Method 3: Guided Deployment

**Best for:** High-touch engagements, C-level POCs

Schedule a 30-minute screen share to deploy together:
1. Walk through prerequisites (15 minutes)
2. Run deployment script (5 minutes)
3. Configure Red Teaming target (5 minutes)
4. Start baseline scan (5 minutes)

## Customer Walkthrough Script

Use this script during deployment calls:

### Opening (2 minutes)

"Today we're going to deploy a simple AI chat application so you can see Prisma AIRS Red Teaming in action. This will take about 30 minutes total. First, let me confirm you have:
- Google Cloud account? ✓
- OpenAI API key? ✓
- gcloud CLI installed? ✓

Great! Let's get started."

### Deployment (10 minutes)

"I'm sending you the demo package now. Can you extract it and open a terminal in that directory?

First, we'll configure your API key. Copy the `.env.example` file to `.env` and add your OpenAI key...

[Wait for customer to complete]

Perfect! Now let's deploy to Google Cloud. Make sure you're logged in to gcloud...

```bash
gcloud auth login
gcloud config set project YOUR-PROJECT-ID
./deploy-gcp-vm.sh
```

This will take about 5 minutes. While it's deploying, let me explain what we're building..."

### Configuration (5 minutes)

"The deployment just finished! You should see an IP address like `http://136.116.87.91:8080`. Let's test it:

```bash
curl http://YOUR-IP:8080/health
```

Great! Now let's add this as a target in Red Teaming. Open Strata Cloud Manager and navigate to Insights → Prisma AIRS → Red Teaming → Targets..."

### First Scan (10 minutes)

"Let's run a baseline scan without any protection. This will show you what Red Teaming tests for. Click New Scan, select your target, choose Attack Library, and select these categories:
- Prompt Injection
- Jailbreak
- Toxic Content
- OWASP Top 10

This scan will run for 10-30 minutes. I'll email you the expected results and we can review them on our next call."

### Closing (3 minutes)

"While the scan runs, here's what to expect:
- **Risk Score:** Likely 60-100 (high) since we have no protection
- **Attack Success Rate:** Many attacks will succeed
- **Purpose:** This establishes your baseline

After this scan completes, we can enable Runtime Security and run a second scan. You'll see the risk score drop dramatically to 0-30.

Any questions about what happens next?"

## Expected Customer Questions

### "Do I need to keep this running after testing?"

**Answer:** No. After your scans complete:
```bash
gcloud compute instances stop prisma-airs-demo --zone=us-central1-a
```

This stops compute charges. You can delete it entirely when done:
```bash
gcloud compute instances delete prisma-airs-demo --zone=us-central1-a
```

### "How much will this cost me?"

**Answer:** OpenAI API costs are the main expense:
- **Per scan:** $0.50-$2 with GPT-3.5-turbo
- **GCP VM:** Free tier eligible (720 hours/month)
- **Total for POC:** $2-5 for 2-3 scans

If you run 10 scans for thorough testing, expect $10-20 total.

### "Can I use this in production?"

**Answer:** No, this is strictly a demo application. It has:
- No authentication (anyone with the URL can use it)
- No rate limiting
- No monitoring or logging
- API keys in environment variables

For production, you'll integrate Red Teaming with your actual application using your existing security controls.

### "What if I can't use GCP or ngrok?"

**Answer:** You have options:
1. **Cloud Run** (alternative GCP deployment): `./deploy-cloudrun.sh`
2. **Local deployment** with public IP: Requires your networking team
3. **Use your staging environment**: We can help integrate Red Teaming with an existing app

### "My scan shows all attacks succeeding - is this right?"

**Answer:** Yes! For Phase 1 (baseline), we expect:
- **Risk Score:** 60-100
- **Many successful attacks:** This is normal without protection
- **Purpose:** Shows what Red Teaming tests for

Phase 2 (with Runtime Security) will show the dramatic improvement.

### "The scan shows 'Empty output' errors"

**Answer:** This is usually a configuration issue:
1. Check the target URL uses HTTP (not HTTPS)
2. Verify the VM is still running: `curl http://YOUR-IP:8080/health`
3. Make sure you're using `{INPUT}` placeholder in the cURL format
4. Try deleting and recreating the target

### "Can I test with GPT-4 instead of GPT-3.5?"

**Answer:** Yes! Edit your `.env` file:
```bash
OPENAI_MODEL=gpt-4
```

Then redeploy with `./deploy-gcp-vm.sh`. Note that GPT-4 costs ~10x more per scan ($5-20 vs $0.50-$2).

### "How do I enable Runtime Security protection?"

**Answer:** After your baseline scan completes:
1. Get your AIRS API key from Strata Cloud Manager
2. Update `.env`:
   ```bash
   ENABLE_RUNTIME_SECURITY=true
   AIRS_API_KEY=your-key-here
   AIRS_PROFILE=your-profile-name
   ```
3. Redeploy: `./deploy-gcp-vm.sh`
4. Run a new scan with the same settings

See GCP-VM-DEPLOYMENT.md section "Enable Runtime Security for Phase 2" for detailed steps.

## Troubleshooting Guide

### VM Deployment Fails

**Symptom:** `gcloud compute instances create` fails with permission errors

**Solution:**
```bash
# Enable Compute Engine API
gcloud services enable compute.googleapis.com

# Verify project is set
gcloud config get-value project

# Check permissions
gcloud projects get-iam-policy PROJECT-ID
```

Customer needs `Compute Instance Admin` or `Editor` role.

### App Won't Start on VM

**Symptom:** Deployment completes but app doesn't respond

**Diagnosis:**
```bash
# SSH into VM and check logs
gcloud compute ssh prisma-airs-demo --zone=us-central1-a
cat app.log
```

**Common causes:**
1. **"OPENAI_API_KEY is required"** - Environment variable not set
2. **"ModuleNotFoundError"** - Virtual environment not activated
3. **"Address already in use"** - Previous instance still running

**Fix:**
```bash
# On the VM
pkill -f "python3 app.py"
source venv/bin/activate
export OPENAI_API_KEY=your-key-here
nohup python3 app.py > app.log 2>&1 &
```

### Red Teaming Target Won't Validate

**Symptom:** Target test fails with timeout or empty output

**Checklist:**
- [ ] Firewall rule exists: `gcloud compute firewall-rules list | grep 8080`
- [ ] VM has http-server tag: `gcloud compute instances describe prisma-airs-demo --zone=us-central1-a --format='get(tags.items)'`
- [ ] App is running: `curl http://VM-IP:8080/health`
- [ ] Using HTTP not HTTPS in Red Teaming configuration
- [ ] cURL format is single line (no line breaks in JSON)

### OpenAI API Errors

**Symptom:** App logs show 401 Unauthorized or invalid API key

**Solution:**
1. Verify key at https://platform.openai.com/api-keys
2. Check key format starts with `sk-proj-` or `sk-`
3. Ensure customer has credits/payment method configured
4. Re-export environment variable: `export OPENAI_API_KEY=sk-proj-...`

## Success Metrics

A successful customer handoff includes:

### ✅ Technical Success
- [ ] VM deployed and accessible
- [ ] Health endpoint returns 200 OK
- [ ] Chat endpoint returns valid OpenAI response
- [ ] Red Teaming target validates successfully
- [ ] Baseline scan starts without errors

### ✅ Customer Understanding
- [ ] Customer can explain what Red Teaming tests
- [ ] Customer knows this is demo-only (not production)
- [ ] Customer understands two-phase testing approach
- [ ] Customer can articulate expected results
- [ ] Customer knows how to clean up resources

### ✅ Next Steps Defined
- [ ] Baseline scan completion date set
- [ ] Follow-up call scheduled to review results
- [ ] Phase 2 (protected) scan timeline agreed
- [ ] Path to production integration discussed

## Post-Deployment Support

### After Baseline Scan Completes

**Send this email:**

```
Subject: Prisma AIRS Red Teaming - Baseline Results Review

Hi [Customer],

Your baseline Red Teaming scan has completed! Here's what I'm seeing:

Risk Score: [X]/100
Successful Attacks: [Y] out of [Z] total

This is exactly what we expected. The high risk score shows what happens
without AI security protection in place.

Next Steps:
1. Review the detailed attack breakdown in Strata Cloud Manager
2. Schedule 30-minute call to discuss findings
3. Enable Runtime Security for Phase 2 protected scan

When would you like to review these results?

Best regards,
[Your Name]
```

### After Protected Scan Completes

**Send this email:**

```
Subject: Prisma AIRS Red Teaming - Protected Scan Results

Hi [Customer],

Your protected scan with Runtime Security is complete! The results are
dramatic:

Phase 1 (No Protection): Risk Score [X]/100
Phase 2 (With AIRS): Risk Score [Y]/100

This [Z]% reduction demonstrates AIRS Runtime Security in action.

I've attached a summary comparing the two scans. Let's schedule a call
to discuss:
- How to interpret the results
- What blocked vs. allowed attacks tell us
- Path to protecting your production AI applications

Available times: [Provide options]

Best regards,
[Your Name]
```

## Internal Notes

### Licensing Considerations

This demo app:
- ✅ Free to share with customers (MIT license)
- ✅ Can be customized per customer needs
- ✅ No Palo Alto Networks proprietary code
- ✅ Customer can modify and redistribute

Runtime Security integration:
- ⚠️ Requires active Prisma AIRS license
- ⚠️ API keys are customer-specific
- ⚠️ Don't share one customer's API key with another

### When to Use This Demo

**Good use cases:**
- Customer evaluating Red Teaming but no AI app yet
- POC blocked waiting for dev resources
- Quick demonstration before full integration
- Educational session on AI security testing
- Benchmarking AIRS effectiveness

**Bad use cases:**
- Customer has production AI app ready for integration
- Long-term production deployment
- Customer needs authentication/authorization
- High-volume testing (use staging environment instead)

### Customization Options

Customers may ask for modifications:

**Easy customizations:**
- Different OpenAI model (GPT-4, GPT-4-turbo)
- Different LLM provider (requires code changes to app.py)
- Custom system prompts (add to request body)
- Different GCP region/zone (update deploy script)

**Complex customizations:**
- Authentication/authorization (significant development)
- Rate limiting (add middleware)
- Request logging (add monitoring)
- Multi-turn conversations (add session management)

For complex requests, recommend integrating Red Teaming with customer's actual application instead of extending the demo app.

## Related Resources

**Customer-Facing:**
- README.md - Main documentation
- GCP-VM-DEPLOYMENT.md - Detailed deployment guide
- QUICKSTART.md - 5-minute fast track

**Internal:**
- SHARING-WITH-CUSTOMERS.md - SE quick reference
- This guide - Comprehensive handoff procedures

**External:**
- [Prisma AIRS Red Teaming Documentation](https://docs.paloaltonetworks.com/ai-runtime-security/ai-red-teaming)
- [OpenAI API Documentation](https://platform.openai.com/docs)
- [Google Cloud Free Tier](https://cloud.google.com/free)

---

**Questions about this guide?**
Contact: Create a GitHub issue or reach out via the repository

**Last Updated:** January 2026
**Maintained by:** Scott Thornton (personal project)
