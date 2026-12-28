FROM public.ecr.aws/docker/library/node:24.22.3 AS base
WORKDIR /usr/src/app
COPY . .
ENV NODE_OPTIONS="--max-old-space-size=4096"

ARG BUILD_TYPE=prod
ARG APP_VERSION=""
ENV APP_VERSION=$APP_VERSION

RUN npm i
RUN if [ "$BUILD_TYPE" = "embeddedapp" ]; then npm run build:embeddedapp; else npm run build:prod; fi
FROM public.ecr.aws/docker/library/node:24.22.3-alpine

WORKDIR /usr/src/app
COPY --from=base /usr/src/app/dist /usr/src/app/dist
COPY --from=base /usr/src/app/package*.json ./

# Update Alpine package manager and upgrade openssl libcrypto3 libssl3
RUN apk upgrade --no-cache openssl libcrypto3 libssl3 \
 && apk add --no-cache bash

# Create non-root user and switch to it
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Give ownership of /usr/src/app to appuser
RUN chown -R appuser:appgroup /usr/src/app

USER appuser

EXPOSE 9000 9001
CMD [ "/bin/bash", "-c", "npm run serve" ]
