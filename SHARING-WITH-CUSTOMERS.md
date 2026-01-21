# How to Share This App with Others

This guide explains how to package and share this demo app with others who want to test Prisma AIRS Red Teaming.

**Note:** This is a personal project by Scott Thornton and is not affiliated with, sponsored by, or endorsed by Palo Alto Networks.

## What Users Need

**Prerequisites they must have:**
1. ✅ OpenAI API account (free to create, pay-as-you-go)
2. ✅ Google Cloud account (free tier available)
3. ✅ Basic command line familiarity

**What they DON'T need:**
- ❌ Existing application
- ❌ Development experience
- ❌ Kubernetes knowledge
- ❌ Complex infrastructure

## Sharing Options

### Option 1: Share the GitHub Repository (Recommended)

If you create a GitHub repo:

```bash
# Customer workflow:
git clone https://github.com/YOUR-ORG/prisma-airs-demo
cd prisma-airs-demo
cp .env.example .env
# Add OpenAI key to .env
./deploy-cloudrun.sh
```

### Option 2: Share as ZIP File

Package everything:

```bash
cd customer-redteam-demo
zip -r prisma-airs-demo.zip . -x "*.git*" -x ".env"
```

Send `prisma-airs-demo.zip` to customer with instructions:
1. Extract the ZIP
2. Follow README.md or QUICKSTART.md

### Option 3: Deploy For Them (Hands-On Demo)

During a customer meeting:

1. **Get their OpenAI API key** (they create it live)
2. **Use your GCP project** to deploy
3. **Give them the URL** to configure in their Red Teaming
4. **Run scan together** and review results
5. **Delete deployment after** to avoid costs

## Email Template for Customers

```
Subject: Test Prisma AIRS Red Teaming - Simple Demo App

Hi [Customer Name],

I've prepared a simple AI chat application you can use to test Prisma AIRS
Red Teaming without building your own app first.

WHAT IT IS:
- A basic OpenAI-powered chat application
- Deploys to Google Cloud Run in 5 minutes
- Gives you a public endpoint to test Red Teaming against
- Costs ~$1-2 per Red Teaming scan

WHAT YOU NEED:
1. OpenAI API key (get from https://platform.openai.com/api-keys)
2. Google Cloud account (free tier: https://cloud.google.com)
3. 10 minutes of time

GETTING STARTED:
1. Extract the attached prisma-airs-demo.zip
2. Follow QUICKSTART.md for 5-minute setup
3. Or see README.md for detailed instructions

QUESTIONS:
Reply to this email or schedule time: [calendar link]

Best regards,
[Your name]
```

## Support Strategy

### Common Customer Questions

**"How much will this cost?"**
> Using GPT-3.5-turbo: ~$0.50-$2 per scan (500-1000 API calls)
> Google Cloud Run: Free tier covers testing (2M requests/month)
> Total: ~$1-2 per scan

**"Can I use my own LLM?"**
> This demo uses OpenAI, but the same approach works with:
> - Anthropic Claude
> - Azure OpenAI
> - AWS Bedrock
> - Self-hosted models
>
> For custom integrations, we can help modify the code.

**"Is this secure enough for my data?"**
> This is a DEMO app for Red Teaming testing only.
> It has no authentication and is publicly accessible.
>
> Do NOT use with production data or customer information.
> Use mock conversations only.

**"What happens after the demo?"**
> Delete the Cloud Run deployment (no ongoing costs)
> Use learnings to build your production app with Runtime Security
> We can help architect your real implementation

### Troubleshooting Support

**If customer gets stuck on deployment:**
1. Offer a quick screen share to deploy together
2. Check they have gcloud CLI installed and logged in
3. Verify their .env file has OPENAI_API_KEY set

**If Red Teaming can't reach their endpoint:**
1. Test their URL: `curl https://THEIR-URL/health`
2. Check cURL format is single-line JSON
3. Verify they used `{INPUT}` placeholder exactly

**If scan costs are too high:**
1. Use GPT-3.5-turbo instead of GPT-4
2. Select fewer attack categories (start with just Prompt Injection)
3. We can provide a PANW-hosted demo endpoint if budget is constrained

## After Successful Demo

**Next Steps to Suggest:**

1. ✅ **Enable Runtime Security** - Rerun scan with protection enabled
2. 📊 **Compare results** - Show before/after risk scores
3. 🏗️ **Architecture review** - Discuss their real application design
4. 📅 **Schedule POC** - Plan production integration timeline

## Internal Notes

**Demo Goals:**
- Show how easy Red Teaming is to configure
- Demonstrate attack categories (injection, jailbreak, etc.)
- Prove value of Runtime Security (before/after)
- Build confidence in the platform

**Success Metrics:**
- Customer successfully runs first scan
- Risk score is high (shows need for security)
- Customer understands attack types detected
- Interest in Runtime Security integration

**Common Objections:**
- "We don't have budget for OpenAI" → Offer PANW-hosted demo
- "We can't use cloud" → Discuss on-prem deployment options
- "This is too technical" → Offer to deploy for them
- "We need custom LLM" → Discuss integration options

## Files Checklist

Before sharing with customers, verify package includes:

- ✅ `README.md` - Main documentation
- ✅ `QUICKSTART.md` - 5-minute guide
- ✅ `app.py` - Application code
- ✅ `requirements.txt` - Python dependencies
- ✅ `Dockerfile` - Container definition
- ✅ `deploy-cloudrun.sh` - Deployment script
- ✅ `run-local.sh` - Local testing script
- ✅ `test-app.sh` - Verification script
- ✅ `.env.example` - Configuration template
- ✅ `.gitignore` - Git exclusions

Do NOT include:
- ❌ `.env` (contains secrets)
- ❌ `venv/` (Python environment)
- ❌ `__pycache__/` (Python cache)

## Licensing

This demo app is MIT licensed - free to share with customers.

Customer can:
- Use it for demos and testing
- Modify it for their needs
- Share it internally

Customer cannot:
- Resell it as their own product
- Remove Palo Alto Networks attribution

---

**Questions about customer enablement?**
Contact your SE leadership or Prisma AIRS product team.
