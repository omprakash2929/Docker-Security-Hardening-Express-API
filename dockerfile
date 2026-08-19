# ---------- Stage 1: Build ----------
FROM node:22-alpine AS builder

WORKDIR /app 

COPY package.json pnpm-lock.yaml ./

RUN npm install -g pnpm && pnpm install --frozen-lockfile

COPY . .


# ---------- Stage 2: Runtime ----------
FROM node:22-alpine 

WORKDIR /app 

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

COPY package.json pnpm-lock.yaml ./

RUN npm install -g pnpm && pnpm install --prod --frozen-lockfile

COPY --chown=appuser:appgroup --from=builder /app .

USER appuser 

EXPOSE 3000 

CMD [ "node","src/index.js" ]
