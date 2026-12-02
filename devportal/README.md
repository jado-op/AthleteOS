# AthleteOS developer portal

The ecosystem, the sports, what the engine trains when, and a scenario lab that runs the
app's real workout engine (`app/Shared/Sources`, compiled for Linux by `tools/engine-sources.sh`,
the same file list as `tools/engine-harness.sh`).

- `engine/Sources/aos-engine/main.swift` - the engine runner: `aos-engine meta`, `aos-engine plan < scenario.json`.
- `server.mjs` - plain Node: password (`DEVPORTAL_PASSWORD`, any user name), static pages, `/api/meta`, `/api/plan`, `/api/docs`.
- `public/` - the pages (no build step).
- `Dockerfile` - built from the repo root; `render.yaml` at the root deploys it on Render (free plan).

Run locally (needs Docker):

    docker build -f devportal/Dockerfile -t aos-devportal .
    docker run --rm -p 10000:10000 -e DEVPORTAL_PASSWORD=test aos-devportal

A new engine file the app adds must also go into `tools/engine-sources.sh` (the harness uses it too).
