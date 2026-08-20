# ---------- Stage 1: Build (dev variant, shell + tools available) ----------
FROM dhi.io/node:26-alpine-dev AS builder

WORKDIR /app

COPY package.json pnpm-lock.yaml ./
RUN npm install -g pnpm && pnpm install --frozen-lockfile --ignore-scripts

COPY . .

# ---------- Stage 2: Runtime (hardened, no shell, non-root) ----------
FROM dhi.io/node:26-alpine

WORKDIR /app

COPY --from=builder /app .

EXPOSE 3000
CMD ["node", "index.js"]