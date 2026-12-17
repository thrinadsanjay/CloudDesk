FROM node:20-alpine@sha256:fb4cd12c85ee03686f6af5362a0b0d56d50c58a04632e6c0fb8363f609372293

ARG GUAC_VERSION=1.6.0

WORKDIR /app

COPY package.json ./
RUN npm install --omit=dev

COPY src ./src
COPY public ./public

RUN apk add --no-cache openssl \
  && apk add --no-cache --virtual .fetch curl unzip \
  && mkdir -p /app/public/vendor \
  && curl -fsSL "https://downloads.apache.org/guacamole/${GUAC_VERSION}/binary/guacamole-${GUAC_VERSION}.war" -o /tmp/guac.war \
  && unzip -j /tmp/guac.war "guacamole-common-js/all.min.js" -d /app/public/vendor \
  && rm /tmp/guac.war \
  && apk del .fetch \
  && chown -R node:node /app

# Built-in logos are copied into the logos volume at start (scripts/docker-entrypoint.sh).
# The data, logos and certs directories exist in the image so named volumes start owned by node.
COPY logos /app/logos-default
COPY scripts/docker-entrypoint.sh /usr/local/bin/clouddesk-entrypoint
RUN mkdir -p /app/data /app/logos /certs \
  && chown -R node:node /app/data /app/logos /app/logos-default /certs

ENV NODE_ENV=production
EXPOSE 9080 9443
USER node
ENTRYPOINT ["clouddesk-entrypoint"]
CMD ["node", "src/server.js"]
