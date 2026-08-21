# ---------- Stage 1: Build ----------
FROM node:24-alpine AS builder
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN npm install -g pnpm && pnpm install --frozen-lockfile --ignore-scripts
COPY . .

# ---------- Stage 2: Prune (production-only) ----------
FROM node:24-alpine AS pruner
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN npm install -g pnpm && pnpm install --prod --frozen-lockfile --ignore-scripts

# ---------- Stage 3: Distroless Runtime ----------
FROM gcr.io/distroless/nodejs24-debian12
WORKDIR /app
COPY --from=builder /app/src ./src
COPY --from=pruner /app/node_modules ./node_modules
COPY package.json ./
USER nonroot
EXPOSE 3000
CMD ["src/index.js"]