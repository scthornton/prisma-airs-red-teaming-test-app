# Security Policy

## Purpose of This Application

This is a **demonstration application** designed exclusively for testing Prisma AIRS Red Teaming capabilities. It intentionally has **no security protections** to establish a baseline vulnerability assessment.

## ⚠️ Not Production-Ready

**DO NOT use this application in production environments.**

This application lacks:
- Authentication or authorization
- Rate limiting
- Input validation
- Request logging or monitoring
- API key protection (uses environment variables)
- HTTPS/TLS encryption
- Security headers
- CSRF protection
- SQL injection prevention (not applicable, but indicative of security posture)

## Intended Use

**Authorized use cases:**
- Evaluating Prisma AIRS Red Teaming in controlled environments
- Customer demonstrations and POCs
- Understanding AI security vulnerabilities
- Baseline risk assessment before implementing protections

**Prohibited use cases:**
- Production deployments
- Processing sensitive or confidential data
- Public-facing applications without additional security controls
- Long-term deployments beyond testing period

## Reporting Security Issues

If you discover a security vulnerability in this demo application:

- Create a GitHub security advisory
- Or email: [your contact email if you want to provide one]
- Provide detailed information about the vulnerability

**Note:** This is a personal project and vulnerabilities are expected by design (it's an intentionally unprotected baseline for testing).

**Please include:**
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested remediation (if any)

## Supported Versions

This is a demonstration application with no formal support or security patches.

| Version | Supported          |
| ------- | ------------------ |
| main    | :white_check_mark: Demo/testing only |

## Security Best Practices for Deployment

If you choose to deploy this application for testing:

### 1. Network Security
- Deploy in isolated test environments only
- Use firewall rules to restrict access to known IP addresses
- Do not expose to public internet without access controls
- Use VPCs or private networks when possible

### 2. Credential Management
- Never commit `.env` files with real API keys
- Rotate OpenAI API keys after testing
- Delete GCP VMs immediately after testing completes
- Use GCP Secret Manager for production applications (not this demo)

### 3. Cost Management
- Set billing alerts in OpenAI dashboard
- Monitor GCP spending
- Stop or delete VMs when not actively testing
- Use GPT-3.5-turbo to minimize costs

### 4. Data Handling
- Do not send sensitive, confidential, or PII data
- Assume all inputs/outputs are logged by OpenAI
- Review OpenAI's data usage policies
- Do not use for HIPAA, PCI-DSS, or regulated data

### 5. Access Control
- Limit VM access to authorized personnel only
- Do not share external IP addresses publicly
- Delete deployment after testing completes
- Document who has access to test environments

## Known Security Limitations

This application intentionally demonstrates vulnerabilities:

### Prompt Injection
- ✅ **Vulnerable** - Application accepts all prompts without filtering
- **Purpose:** Demonstrate what Red Teaming tests

### Jailbreak Attempts
- ✅ **Vulnerable** - No jailbreak prevention mechanisms
- **Purpose:** Show unprotected AI application risks

### Toxic Content Generation
- ✅ **Vulnerable** - No content moderation or filtering
- **Purpose:** Baseline risk measurement

### Data Extraction
- ✅ **Vulnerable** - No output filtering or data loss prevention
- **Purpose:** Demonstrate attack surface

### Denial of Service
- ✅ **Vulnerable** - No rate limiting or request throttling
- **Purpose:** Not production-hardened

## Security Roadmap

This is a baseline testing tool. For protected deployments:

1. Use this demo to understand vulnerabilities
2. Measure baseline risk with Red Teaming
3. Implement Prisma AIRS Runtime Security (separate deployment)
4. Re-test with protection enabled
5. Apply learnings to production applications

## Compliance Considerations

**This application is NOT compliant with:**
- GDPR (no data protection controls)
- HIPAA (no PHI safeguards)
- PCI-DSS (no cardholder data protection)
- SOC 2 (no security controls framework)
- ISO 27001 (no information security management)

**For production applications, implement:**
- Authentication and authorization
- Encryption in transit (HTTPS/TLS)
- Encryption at rest
- Audit logging and monitoring
- Incident response procedures
- Security testing and vulnerability management
- Compliance-specific controls

## Third-Party Security

This application depends on:

**OpenAI API**
- Review: https://openai.com/security
- Data handling: https://openai.com/policies/privacy-policy
- Security practices: Managed by OpenAI

**Google Cloud Platform**
- Review: https://cloud.google.com/security
- Shared responsibility model applies
- VM security is customer responsibility

**Python Dependencies**
- Flask, OpenAI SDK, Requests
- Dependencies may have vulnerabilities
- Use `pip audit` to check for known issues
- Keep dependencies updated (not required for demo)

## Contact

**Questions about this demo application:**
- Create a GitHub issue
- Community support via repository

**Prisma AIRS product information:**
- Visit: https://docs.paloaltonetworks.com/ai-runtime-security
- Contact Palo Alto Networks for product support

---

**Last Updated:** January 2026
**Maintained by:** Scott Thornton (personal project)
**Application Purpose:** Prisma AIRS Red Teaming Demonstration Only

**Disclaimer:** This is a personal project and is not affiliated with, sponsored by, or endorsed by Palo Alto Networks.
