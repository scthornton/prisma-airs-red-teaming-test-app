# Repository Structure

**Prisma AIRS Red Teaming Demo Application**

Last Updated: January 2026

## Core Application Files

```
├── app.py                    # Main Flask application (160 lines)
├── requirements.txt          # Python dependencies
├── .env.example              # Configuration template
└── Dockerfile                # Container definition (for Cloud Run)
```

**Purpose:** Minimal OpenAI-compatible chat endpoint for Red Teaming baseline testing.

## Deployment Scripts

```
├── deploy-gcp-vm.sh          # Automated GCP VM deployment (primary method)
├── deploy-cloudrun.sh        # Alternative Cloud Run deployment
├── run-local.sh              # Local development server
└── test-app.sh               # Quick validation script
```

**Deployment Methods:**
1. **GCP VM** (recommended) - Persistent public IP, no tunneling
2. **Cloud Run** (alternative) - Auto-scaling, HTTPS URL
3. **Local** (development) - Quick testing on localhost

## Documentation

### Customer-Facing
```
├── README.md                 # Main documentation with quick start
├── GCP-VM-DEPLOYMENT.md      # Comprehensive VM deployment guide
└── QUICKSTART.md             # 5-minute fast track guide
```

### Internal (Solutions Engineers)
```
├── CUSTOMER-HANDOFF-GUIDE.md # Complete SE handoff procedures
└── SHARING-WITH-CUSTOMERS.md # SE quick reference
```

### GitHub Best Practices
```
├── LICENSE                   # MIT License
├── SECURITY.md               # Security policy and disclosure
├── CONTRIBUTING.md           # Contribution guidelines
└── REPO-STRUCTURE.md         # This file
```

## Configuration Files

```
├── .env.example              # Environment template (commit to repo)
├── .env                      # Local config with API keys (gitignored)
└── .gitignore                # Excludes sensitive and temp files
```

**Environment Variables:**
- `OPENAI_API_KEY` - Required for all deployments
- `OPENAI_MODEL` - Optional (default: gpt-3.5-turbo)
- `PORT` - Optional (default: 8080)

## Excluded from Repository

**Gitignored files:**
```
.env                          # Contains API keys
venv/                         # Python virtual environment
__pycache__/                  # Python bytecode
*.log                         # Application logs
*.pid                         # Process IDs
.DS_Store                     # macOS metadata
```

## File Purposes

### app.py
- Flask web server
- OpenAI API integration
- OpenAI-compatible `/v1/chat/completions` endpoint
- Health check endpoint `/health`
- Streaming support (SSE format)
- **Intentionally unprotected** for baseline testing

### deploy-gcp-vm.sh
- Creates e2-micro VM (free tier eligible)
- Configures firewall for port 8080
- Installs Python dependencies
- Deploys and starts application
- Returns public URL for Red Teaming configuration
- **Fully automated** - single command deployment

### requirements.txt
```
flask==3.0.0
openai==1.12.0         # Pinned version for compatibility
requests==2.31.0
gunicorn==21.2.0
httpx==0.27.0
```

### Documentation Breakdown

**README.md** (9.4 KB)
- Overview and purpose
- 10-minute quick start
- Red Teaming configuration
- Expected results (risk score 60-100)
- Troubleshooting
- Cost estimates

**GCP-VM-DEPLOYMENT.md** (10 KB)
- Detailed prerequisites
- Manual and automated deployment
- Red Teaming target setup
- Monitoring during scans
- Cost management
- Complete troubleshooting guide

**CUSTOMER-HANDOFF-GUIDE.md** (13.6 KB)
- Internal SE guide
- Pre-deployment checklist
- Customer walkthrough script
- Expected questions and answers
- Support procedures
- Success metrics

**SECURITY.md** (5.6 KB)
- Security disclosure policy
- Known vulnerabilities (intentional)
- Deployment best practices
- Compliance considerations
- Third-party dependencies

**CONTRIBUTING.md** (7.6 KB)
- Contribution guidelines
- Development setup
- Code standards
- Pull request process
- Issue reporting templates

## Repository Statistics

**Total Files:** 18 committed files
**Documentation:** ~50 KB (6 markdown files)
**Code:** ~6 KB (1 Python file)
**Scripts:** ~8 KB (4 shell scripts)

**Lines of Code:**
- Python: ~160 lines (app.py)
- Shell: ~200 lines (deployment scripts)
- Markdown: ~1,200 lines (documentation)

## Deployment Workflow

```
1. Clone Repository
   └─> git clone [repo-url]

2. Configure Environment
   └─> cp .env.example .env
   └─> Add OPENAI_API_KEY

3. Deploy
   └─> ./deploy-gcp-vm.sh
   └─> Returns: http://VM-IP:8080

4. Configure Red Teaming
   └─> Import cURL to Strata Cloud Manager
   └─> Start baseline scan

5. Review Results
   └─> Risk Score: 60-100 (expected)
   └─> Analyze vulnerabilities
   └─> Document findings

6. Clean Up
   └─> gcloud compute instances delete prisma-airs-demo
   └─> Delete firewall rule
```

## Maintenance

**Regular Updates:**
- Monitor OpenAI SDK for breaking changes
- Update Python dependencies for security patches
- Refresh documentation for new GCP features
- Test deployment scripts quarterly

**Version Control:**
- Main branch is production-ready
- All changes via pull requests
- Tag releases for customer distribution

## Support Channels

**Community Support:**
- GitHub Issues: Bug reports and feature requests
- GitHub Discussions: Questions and community help
- Documentation: All guides in repository

**Product Support:**
- For Prisma AIRS product questions, contact Palo Alto Networks

## Future Enhancements

**Potential Additions:**
- Azure deployment script
- AWS deployment script
- Docker Compose for local development
- Automated testing framework
- More comprehensive health checks

**Not Planned:**
- Security protections (defeats baseline purpose)
- Production features (authentication, rate limiting)
- Complex features (session management, multi-turn)

## Related Repositories

**Separate Repos (Future):**
- Protected version with Prisma AIRS Runtime Security
- Multi-LLM provider support
- Enterprise deployment templates

---

**Repository Purpose:** Baseline AI vulnerability assessment for Prisma AIRS Red Teaming
**Target Audience:** Users evaluating Red Teaming, security practitioners
**Deployment Environment:** Test/demo only - NOT production-ready
**Maintained by:** Scott Thornton (personal project)

**Disclaimer:** This is a personal project and is not affiliated with, sponsored by, or endorsed by Palo Alto Networks.
