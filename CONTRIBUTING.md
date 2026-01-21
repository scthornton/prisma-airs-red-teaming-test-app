# Contributing to Simple AI Chat App for Red Teaming

Thank you for your interest in improving this Prisma AIRS Red Teaming demonstration tool!

## Purpose of This Project

This is a **demonstration application** designed to help customers evaluate Prisma AIRS Red Teaming without building their own AI application. It provides a baseline (unprotected) AI chat endpoint for vulnerability assessment.

## Who Can Contribute

**Internal Contributors (Palo Alto Networks Employees):**
- Solutions Engineers
- Security Researchers
- Product Management
- Technical Marketing

**External Contributors:**
- Customers using this for evaluation
- Security researchers (with appropriate context)
- Open source community members

## Types of Contributions Welcome

### ✅ Encouraged Contributions

1. **Documentation Improvements**
   - Clarifying setup instructions
   - Fixing typos or broken links
   - Adding troubleshooting tips
   - Improving deployment guides

2. **Bug Fixes**
   - Deployment script errors
   - Compatibility issues with newer dependencies
   - Platform-specific installation problems

3. **Deployment Options**
   - Additional cloud platforms (Azure, AWS)
   - Alternative deployment methods
   - Improved automation scripts

4. **Testing Improvements**
   - Better validation scripts
   - Health check enhancements
   - Error handling improvements

5. **Dependency Updates**
   - Security patches for Python dependencies
   - Compatibility fixes for newer versions
   - Performance improvements

### ⚠️ Contributions Requiring Discussion

1. **Feature Additions**
   - Must maintain simplicity (this is a demo)
   - Should not add production features (defeats purpose)
   - Discuss with maintainers before implementing

2. **Security Controls**
   - This tool is intentionally unprotected
   - Adding security defeats its baseline testing purpose
   - For protected versions, use separate repo/deployment

3. **LLM Provider Changes**
   - Currently OpenAI-focused
   - Other providers could be added
   - Must maintain OpenAI compatibility

### ❌ Contributions Not Accepted

1. **Production-Readiness Features**
   - Authentication/authorization
   - Rate limiting
   - Request logging
   - These defeat the baseline testing purpose

2. **Security Protections**
   - Prompt filtering
   - Content moderation
   - Input validation (beyond basic safety)
   - Use Prisma AIRS Runtime Security instead

3. **Complex Features**
   - Multi-turn conversations
   - Session management
   - User management
   - Keeps demo simple

## How to Contribute

### 1. Before You Start

- Check existing issues and pull requests
- Discuss significant changes in an issue first
- Ensure contribution aligns with project purpose

### 2. Setting Up Development Environment

```bash
# Clone the repository
git clone https://github.com/paloaltonetworks/prisma-airs-redteaming-demo
cd prisma-airs-redteaming-demo

# Create virtual environment
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Copy environment template
cp .env.example .env

# Add your OpenAI API key to .env
# OPENAI_API_KEY=sk-proj-your-key-here

# Run locally
python3 app.py
```

### 3. Making Changes

```bash
# Create a feature branch
git checkout -b feature/your-feature-name

# Make your changes
# ... edit files ...

# Test your changes locally
python3 app.py
curl http://localhost:8080/health

# Test deployment (if applicable)
./deploy-gcp-vm.sh  # or other deployment method
```

### 4. Code Standards

**Python Code:**
- Follow PEP 8 style guidelines
- Keep functions simple and focused
- Add docstrings for new functions
- Maintain Flask best practices

**Shell Scripts:**
- Use `set -e` for error handling
- Add comments for complex operations
- Test on multiple platforms if possible
- Use portable bash syntax

**Documentation:**
- Use clear, concise language
- Include code examples
- Test all instructions
- Update Table of Contents if needed

### 5. Testing Your Changes

**Minimum Testing:**
- [ ] App starts without errors
- [ ] `/health` endpoint returns 200 OK
- [ ] `/v1/chat/completions` returns valid response
- [ ] Deployment script completes successfully
- [ ] Documentation is accurate

**Recommended Testing:**
- [ ] Test on fresh GCP project
- [ ] Verify with actual Red Teaming scan
- [ ] Check all links in documentation
- [ ] Test with GPT-3.5-turbo and GPT-4

### 6. Submitting Changes

```bash
# Commit your changes
git add .
git commit -m "Brief description of changes

- Bullet points explaining what changed
- Why the change was necessary
- Any breaking changes or migration notes"

# Push to your fork
git push origin feature/your-feature-name

# Create Pull Request on GitHub
```

**Pull Request Guidelines:**
- Clear title describing the change
- Description explaining the problem and solution
- Reference any related issues
- Include testing steps
- Add screenshots for UI/documentation changes

## Pull Request Review Process

1. **Automated Checks**
   - No automated tests currently (this is a simple demo)
   - Future: May add linting and basic validation

2. **Maintainer Review**
   - Solutions Engineering team reviews
   - Typically within 3-5 business days
   - May request changes or additional testing

3. **Approval & Merge**
   - Requires 1 maintainer approval
   - Squash merge to keep history clean
   - Delete branch after merge

## Reporting Issues

### Bug Reports

**Include:**
- Operating system and version
- Python version
- GCP or Cloud Run deployment
- Complete error messages
- Steps to reproduce
- Expected vs actual behavior

**Template:**
```
**Environment:**
- OS: macOS 14.1
- Python: 3.11.2
- Deployment: GCP VM (e2-micro)

**Problem:**
Deployment script fails at step X with error Y

**Steps to Reproduce:**
1. Run ./deploy-gcp-vm.sh
2. Observe error at line 123

**Expected:** VM should deploy successfully
**Actual:** Error: "Permission denied"

**Logs:**
[Paste relevant logs here]
```

### Feature Requests

**Include:**
- Use case or problem being solved
- Proposed solution
- Why existing alternatives don't work
- Impact on simplicity/demo purpose

Remember: This is a **demo** application. Feature requests should maintain simplicity.

## Documentation Contributions

Documentation is highly valued! Help improve:

- **README.md** - Main getting started guide
- **GCP-VM-DEPLOYMENT.md** - Detailed VM deployment
- **QUICKSTART.md** - 5-minute fast track
- **CUSTOMER-HANDOFF-GUIDE.md** - Internal SE guide
- **SHARING-WITH-CUSTOMERS.md** - SE reference

**Documentation Standards:**
- Clear, actionable steps
- Code examples that work
- Screenshots where helpful
- Troubleshooting sections
- Keep audience in mind (customers vs internal)

## Code of Conduct

**Be respectful and professional:**
- Constructive feedback
- Assume good intentions
- Focus on the technical merits
- Help newcomers
- Follow Palo Alto Networks values

**Prohibited behavior:**
- Harassment or discrimination
- Personal attacks
- Publishing others' private information
- Unethical or illegal activities
- Spam or self-promotion

## Questions or Help?

**For Palo Alto Networks Employees:**
- Slack: #prisma-airs-se
- Email: [internal team contact]

**For External Contributors:**
- Create a GitHub issue
- Tag with "question" label
- Be patient - we're a small team

## License

By contributing, you agree that your contributions will be licensed under the MIT License (same as the project).

---

**Thank you for helping improve this tool for the security community!**
