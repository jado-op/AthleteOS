# AthleteOS developer portal (Render). Built from the repo root:
#   docker build -f devportal/Dockerfile .
# 1. content packs, 2. the app's real engine compiled for Linux, 3. a small Node server.

FROM node:22-bookworm-slim AS content
WORKDIR /src/content
COPY content/ ./
RUN node scripts/build.mjs

FROM swift:6.0-jammy AS engine
WORKDIR /src
COPY app/Shared/Sources app/Shared/Sources
# Generated/*.swift isn't in git: the content build above writes it.
COPY --from=content /src/app/Shared/Sources/Generated app/Shared/Sources/Generated
COPY tools/engine-sources.sh tools/engine-sources.sh
COPY devportal/engine devportal/engine
RUN sh tools/engine-sources.sh devportal/engine/Sources/aos-engine copy \
 && cd devportal/engine \
 && swift build -c release --static-swift-stdlib \
 && cp .build/release/aos-engine /aos-engine

FROM node:22-bookworm-slim
WORKDIR /app
COPY --from=engine /aos-engine bin/aos-engine
COPY --from=content /src/content/dist content
COPY devportal/server.mjs server.mjs
COPY devportal/public public
COPY docs/ docs/
COPY CLAUDE.md docs/CLAUDE.md
ENV AOS_CONTENT_DIST=/app/content PORT=10000 NODE_ENV=production
EXPOSE 10000
USER node
CMD ["node", "server.mjs"]
