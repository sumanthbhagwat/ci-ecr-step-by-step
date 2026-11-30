# ci-ecr-step-by-step

# Keyless OIDC DevSecOps CI/CD Pipeline — Python FastAPI to Amazon ECR & EKS

A progressive, security-hardened CI/CD pipeline demonstrating automated unit testing, **Trivy** vulnerability scanning, **Keyless GitHub OIDC authentication** to AWS IAM, private **Amazon ECR** image publishing, and rolling deployments to **Amazon EKS**.

---

## Pipeline Architecture

```text
[ Git Push to main ]
        |
        v
[ GitHub Actions Runner ]
  ├── Job 1: Test & Shift-Left Code Scan
  │     ├── Install pinned Python dependencies
  │     ├── Run Pytest unit test suite
  │     └── Trivy Filesystem Scan (Fails build on CRITICAL CVEs)
  │
  └── Job 2: Keyless OIDC Build, Scan & EKS Deploy
        ├── Exchange GitHub OIDC JWT for temporary AWS STS credentials (Zero static keys)
        ├── Build hardened non-root Python 3.12 Docker image
        ├── Trivy Container Image Scan (Fails build on CRITICAL CVEs)
        ├── Push immutable :SHA & :latest tags to Amazon ECR
        └── Authenticate via EKS Access Entries & execute zero-downtime rollout restart
```

---

## Key Security & Engineering Highlights

* **Zero Long-Lived AWS Secrets (Keyless OIDC):** Replaced static `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` secrets with **AWS IAM OIDC Identity Federation (`AssumeRoleWithWebIdentity`)**, issuing short-lived 15-minute STS tokens restricted strictly to this GitHub repository.
* **Shift-Left DevSecOps Gates:** Enforced automated **Trivy** scans on both application source dependencies (`fs`) and the built Docker image (`image`), failing fast (`exit-code: 1`) on any `CRITICAL` vulnerabilities before registry upload.
* **Non-Root Container Hardening:** Built slim Python 3.12 runtime images patched via `apt-get upgrade` and running under a dedicated non-root user (`UID 1001`) with `SIGTERM`-compatible exec-form startup (`CMD ["uvicorn", ...]`).
* **Automated EKS Rolling Releases:** Configured **Amazon EKS Access Entries** for keyless `kubectl` authentication, performing automated `kubectl rollout restart` and rollout health verification.

---

## Repository Structure

```text
ci-ecr-step-by-step/
├── .github/workflows/test-and-scan.yml   # Multi-stage Keyless OIDC CI/CD & Trivy security pipeline
├── app/                                  # Python FastAPI microservice & Pytest unit tests
├── k8s/                                  # Kubernetes Deployment & LoadBalancer Service manifests
├── Dockerfile                            # Multi-layer hardened non-root container definition
└── requirements.txt                      # Pinned Python dependencies
```
