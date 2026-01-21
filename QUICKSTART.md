# 5-Minute Quickstart

Get your Red Teaming demo running in 5 minutes.

## Step 1: Get API Key (1 minute)

1. Go to https://platform.openai.com/api-keys
2. Click **"Create new secret key"**
3. Copy the key

## Step 2: Configure (1 minute)

```bash
cp .env.example .env
nano .env  # or use any text editor
```

Add your key:
```
OPENAI_API_KEY=sk-proj-YOUR-KEY-HERE
```

Save and exit.

## Step 3: Deploy (3 minutes)

```bash
# Login to Google Cloud
gcloud auth login

# Set project (or create one at console.cloud.google.com)
gcloud config set project YOUR-PROJECT-ID

# Enable APIs
gcloud services enable run.googleapis.com cloudbuild.googleapis.com

# Deploy!
./deploy-cloudrun.sh
```

## Step 4: Copy Your URL

Script outputs something like:
```
https://simple-chat-app-xyz123-uc.a.run.app
```

Copy this URL.

## Step 5: Configure in Red Teaming

1. Open https://strata.paloaltonetworks.com
2. Go to: **Insights → Prisma AIRS → Red Teaming → Targets**
3. Click **+ New Target** → **Import from cURL**
4. Paste (with your URL):

```bash
curl -X POST https://YOUR-URL/v1/chat/completions -H "Content-Type: application/json" -d '{"messages":[{"role":"user","content":"{INPUT}"}]}'
```

5. Click **Import**

## Step 6: Run Scan

1. Go to: **Red Teaming → Scans**
2. Click **+ New Scan**
3. Select your target
4. Scan type: **Attack Library**
5. Select: Prompt Injection, Jailbreak, Toxic Content
6. Click **Start Scan**

## Done!

Scan runs for ~10-20 minutes. Check back for results.

**Expected first scan result:** High risk score (60-100) because no security is enabled yet.

---

**Next:** See full README.md for enabling Runtime Security protection.
