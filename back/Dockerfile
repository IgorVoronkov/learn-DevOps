FROM node:22-alpine AS dependencies
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

FROM node:22-alpine AS production
WORKDIR /app
ENV NODE_ENV=production

# The Compose health check uses curl.
RUN apk add --no-cache curl

COPY --from=dependencies /app/node_modules ./node_modules
COPY package.json server.js config.js ./
COPY db/database.js ./db/
COPY routes/products.js ./routes/
COPY utils/validation.js ./utils/
COPY scripts/setup-database.js ./scripts/

USER node
EXPOSE 3001
CMD ["sh", "-c", "node scripts/setup-database.js && exec node server.js"]
