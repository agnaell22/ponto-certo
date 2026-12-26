FROM node:20-slim AS base
WORKDIR /app

# Instalar dependências apenas
COPY package*.json ./
RUN apt-get update \
    && apt-get install -y --no-install-recommends openssl \
    && rm -rf /var/lib/apt/lists/*
RUN npm ci --omit=dev --ignore-scripts

# Gerar Prisma Client
COPY prisma ./prisma/
RUN npx prisma generate

# Copiar código fonte
COPY src ./src

# Preparar diretório persistente de uploads e permissões
RUN mkdir -p /app/uploads && chown -R node:node /app

# Usuário não-root para segurança
USER node

EXPOSE 3001

CMD ["node", "src/server.js"]

# Stage de desenvolvimento
FROM base AS development
RUN npm ci
CMD ["node_modules/.bin/nodemon", "src/server.js"]
