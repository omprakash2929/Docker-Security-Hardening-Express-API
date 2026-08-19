# ---------- Stage 1: Build ----------
FROM node:20.11.1-alpine AS Builder

WORKDIR /app 

COPY package*.json ./

RUN npm install --legacy-peer-deps

COPY . .


# ---------- Stage 2: Runtime ----------
FROM node:20.11.1-alpine 

WORKDIR /app 

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

COPY --chown=appuser:appgroup --from=Builder /app .

USER appuser 

EXPOSE 3000 

CMD [ "node","src/index.js" ]
