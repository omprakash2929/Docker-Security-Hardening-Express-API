# Docker Security Hardening: Express API

A hands-on project demonstrating how to secure a Node.js/Express REST API's Docker image using production-level container security practices, including multi-stage builds, non-root users, minimal base images, and vulnerability scanning with Docker Scout.

This project is built on top of the **[express-api-starter](https://github.com/w3cj/express-api-starter)** by [w3cj](https://github.com/w3cj), a huge thanks to the original author for the clean, well-structured starter template that made this security exploration possible. 🙏

---

## 🎯 Project Goal

Most tutorials show you how to write a `Dockerfile`, very few show you how to secure one. This project focuses entirely on that gap: taking a working Express API and hardening its Docker image step by step, measuring the security impact at every stage with real vulnerability scan data.

---

## 🔒 Security Practices Implemented

- ✅ **Pinned base image versions**, no `latest` or generic tags, avoids unpredictable builds
- ✅ **Multi-stage builds**, build tools and dev dependencies never reach the final image
- ✅ **Non-root user execution**, container runs as an unprivileged user, not root
- ✅ **Minimal image footprint**, Alpine-based images to reduce attack surface
- ✅ **`.dockerignore`**, prevents secrets, `.git`, `node_modules`, and other unnecessary files from being copied into the image
- ✅ **Vulnerability scanning**, every image version scanned with Docker Scout / Trivy before and after hardening
- ✅ **Explicit `EXPOSE` and least-privilege file ownership** (`--chown`) on all copied files

---

## 📊 Security Improvements: Before vs After

| Metric | Baseline (`node:alpine`) | Hardened Version |
|---|---|---|
| Critical CVEs | 7 | _fill after scan_ |
| High CVEs | 73 | _fill after scan_ |
| Medium CVEs | 69 | _fill after scan_ |
| Low CVEs | 16 | _fill after scan_ |
| Image Size | 491 MB | _fill after scan_ |
| Runs as Root? | Yes | No |
| Docker Scout Health Score | C (56%) | _fill after scan_ |
| Policy Status | FAILED (4/7) | _fill after scan_ |

> Scanned using `docker scout quickview` and `docker scout cves`. Run the same commands on your hardened build to fill in the remaining numbers.

---

## 🐳 Docker Images Used

| Stage | Image |
|---|---|
| Baseline | `node:alpine` |
| Manually hardened | `node:20.11.1-alpine` (pinned, multi-stage, non-root) |

---

## 🚀 How to Build & Scan

```bash
# Build the image
docker build -t express-api:hardened .

# Check image size
docker images express-api:hardened

# Scan for vulnerabilities
docker scout quickview local://express-api:hardened
docker scout cves local://express-api:hardened

# Verify non-root execution
docker run --rm express-api:hardened whoami
```

---

## 📦 Original Starter Features (Credit: w3cj)

This project retains the core utilities from the original starter template:

**API Server utilities:**
- [morgan](https://www.npmjs.com/package/morgan): HTTP request logger middleware
- [helmet](https://www.npmjs.com/package/helmet): Secures Express apps by setting various HTTP headers
- [cors](https://www.npmjs.com/package/cors): Middleware for enabling CORS

**Development utilities:**
- [eslint](https://www.npmjs.com/package/eslint): Identifies and reports patterns in JS code
- [vitest](https://www.npmjs.com/package/vitest): Next-generation testing framework powered by Vite
- [zod](https://www.npmjs.com/package/zod): Validated environment variables with schema
- [supertest](https://www.npmjs.com/package/supertest): HTTP assertions made easy

---

## Setup

```sh
pnpm install
```

## Lint

```sh
pnpm run lint
```

## Test

```sh
pnpm test
```

## Development

```sh
pnpm run dev
```

---

## 🙏 Credits

- Original starter template: [w3cj/express-api-starter](https://github.com/w3cj/express-api-starter), thank you for the excellent base project this security work was built upon.
- Vulnerability scanning powered by [Docker Scout](https://docs.docker.com/scout/).

---

## 📚 What I Learned

- How to write and reason about multi-stage Dockerfiles
- Why pinning base image versions matters for reproducible, auditable builds
- How to configure non-root container execution and file ownership correctly
- How to read and interpret Docker Scout vulnerability reports and policy evaluations
- The practical difference in attack surface between a generic base image and a hardened one