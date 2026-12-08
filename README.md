# Lab3_DevOps

A small Flask app ("Hello, World!") that is containerized with Docker and tested and published by a GitHub Actions CI pipeline.

## Run locally
```
pip install -r requirements.txt
python app.py        # http://localhost:5000
pytest
```

## Run with Docker
```
docker build -t flaskapp .
docker run -p 5000:5000 flaskapp
```

## CI pipeline (`.github/workflows/ci.yml`)
- Triggered on pushes and Pull Requests to `main`
- `test` and `docker-build` run in parallel
- `docker-push` pushes the image to Docker Hub and GHCR, but only if both jobs succeed (and only on a push)
- `notify-on-failure` sends an e-mail when the tests fail

The answers to the lab questions are in [ANSWERS.md](ANSWERS.md).
