FROM node:lts-alpine AS builder

# Create /app as root and give it to node. The legacy Docker builder creates
# a WORKDIR as root even after USER, and npm then cannot write node_modules.
WORKDIR /app
RUN chown node:node /app
USER node
COPY --chown=node:node app/ ./

RUN npm ci \
    && npx tsc

FROM node:lts-alpine AS runner

WORKDIR /app
RUN chown node:node /app
USER node
COPY --from=builder --chown=node:node app/ ./

RUN npm ci --omit=dev

ARG PACKAGE_VERSION
ENV APP_VERSION=${PACKAGE_VERSION}
ENV NODE_ENV=production

CMD ["node", "dist/index.js" ]
