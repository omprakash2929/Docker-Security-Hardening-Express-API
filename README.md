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

Five approaches were built and scanned with Docker Scout to compare their real-world impact rather than assuming any single technique would work best:

| Metric | Baseline (v1) | DHI (v3) | Distroless | Pruning | **Pruning + Distroless (v4, final)** |
|---|---|---|---|---|---|
| Critical CVEs | 2 | 3 | 1 | 1 | **0** ✅ |
| High CVEs | 23 | 49 | 10 | 8 | **8** |
| Medium CVEs | 17 | 40 | 12 | 13 | 14 |
| Low CVEs | 6 | 4 | 5 | 2 | 5 |
| Total CVEs | 48 | 96 | 28 | 24 | **27** |
| Packages indexed | 610 | 477 | 93 | 286 | **19** |
| Docker Scout Health Score | C (56%) | C (56%) | C (56%) | C (56%) | C (56%) |

> Scanned using `docker scout quickview` and `docker scout cves`.

### Key Findings

- **Combining dependency pruning with a distroless runtime gave the best result**: zero Critical CVEs and a 97% reduction in indexed packages (610 to 19) compared to the baseline. This matches how production teams typically approach hardening, stacking multiple techniques rather than relying on one.
- **The Docker Hardened Image (DHI) attempt underperformed** in this run, actually reporting more High/Medium CVEs than the baseline. Root cause: the build stage used the fuller `-dev` variant, and `pnpm install --ignore-scripts` (needed to work around a non-interactive build failure) may have affected how some transitive dependencies resolved. This was a genuinely useful finding, a "hardened" label doesn't guarantee a lower CVE count without also controlling what gets installed.
- **Most vulnerabilities across every version traced back to devDependencies' transitive packages** (`tar`, `glob`, `minimatch`, `brace-expansion`, `cross-spawn`, `sigstore`), not application code. Pruning them out at build time had a bigger measurable impact than the choice of base image alone.
- **Package count is a strong leading indicator of attack surface**: baseline shipped 610 packages, the final hardened image ships 19, roughly a 32x reduction.

---

## 🐳 Docker Images Used

| Version | Approach | Base Image(s) |
|---|---|---|
| v1 | Baseline (single-stage) | `node:alpine` |
| v3 | DHI attempt | `dhi.io/node:26-alpine-dev` (build), `dhi.io/node:26-alpine` (runtime) |
| v1-distroless | Distroless runtime | `node:24-alpine` (build), `gcr.io/distroless/static-debian12` (runtime) |
| v1-pruning | Dependency pruning | `node:22-alpine` to `node:24-alpine` (production deps only) |
| **v4-final** | Pruning + Distroless combined | `node:24-alpine` (build/prune), `gcr.io/distroless/nodejs24-debian12` (runtime) |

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
- That switching to a "hardened" base image is not a silver bullet, the `-dev` variant used at build time, the package manager flags used (`--ignore-scripts`), and whether devDependencies are excluded at runtime all matter just as much as the base image choice
- How to trace vulnerabilities back to specific npm packages using `docker scout cves`, and how many CVEs in a typical Node project come from transitive devDependencies rather than application code