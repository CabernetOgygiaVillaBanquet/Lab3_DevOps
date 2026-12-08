# Lab answers: CI Pipeline with Docker and GitHub Actions

## 1. Why use GitHub secrets (`DOCKER_USERNAME`, `DOCKER_PASSWORD`) in `ci.yml`?

The workflow has to log in to Docker Hub before it can push an image, so it needs credentials. `ci.yml` is committed to the repository, which means anyone who can read the repo can read it, and it stays in the Git history forever. If the username and password were written directly in the file, they would be exposed.

GitHub secrets fix this:
- They are **encrypted** and stored outside the code. The workflow only refers to them by name (`${{ secrets.DOCKER_PASSWORD }}`).
- They are **masked** in the logs: if a value is printed, it shows as `***`.
- They are **not passed to workflows triggered from forks**, so an outside contributor can't steal them by opening a Pull Request.
- You can **change or revoke** a credential in one place without editing or committing code.

## 2. Risks of storing sensitive information in CI/CD pipelines, and best practices

**Risks**
- **Leaks in the code or Git history**: a hard-coded secret stays in the history even after it is deleted from the file.
- **Leaks in the logs**: `echo`, debug output or verbose tools can print secrets, and anyone with access can read build logs.
- **Malicious or compromised code**: a Pull Request, a dependency or a third-party action can read environment variables and send them somewhere else (supply-chain attack).
- **Too many permissions**: a token with full access (for example, an admin password) gives an attacker full control if it leaks.
- **Long-lived credentials**: a stolen password that never expires stays usable indefinitely.
- **Lateral movement**: the CI system becomes a target because it holds keys to production, registries and the cloud.

**Best practices**
- Never commit secrets. Use the CI secret store (GitHub Secrets / Environments) or a vault (HashiCorp Vault, AWS/Azure/GCP Secret Manager).
- Use **Docker Hub access tokens** instead of the account password. Give them the smallest scope possible (read/write on one repo only) so you can revoke them on their own.
- Apply **least privilege**: set `permissions:` in the workflow, use `GITHUB_TOKEN` (which is short-lived and scoped to the repo) whenever possible, and use **OIDC** to log in to the cloud without any stored secret.
- **Rotate** secrets regularly and revoke them as soon as a leak is suspected.
- Protect them with **GitHub Environments** (required reviewers, restricted branches) for deployment secrets.
- **Pin third-party actions** to a commit SHA and only use trusted actions.
- Don't expose secrets to Pull Requests from forks (avoid `pull_request_target` with untrusted code).
- Never print secrets. Turn on **secret scanning / push protection** to catch accidental commits.
- Audit who has access to the repository and to the secrets.

## 3. Pushing the same image to several registries

Log in to each registry with `docker/login-action`, then tag the same image once for each registry and push every tag. You can do this in separate steps (as in `ci.yml`: Docker Hub, then `ghcr.io`) or with a single `docker/build-push-action` step that lists several tags:

```yaml
- uses: docker/build-push-action@v6
  with:
    push: true
    tags: |
      ${{ secrets.DOCKER_USERNAME }}/flaskapp:latest
      ghcr.io/<owner>/flaskapp:latest
      registry.mycompany.com/team/flaskapp:latest
```

## 4. Other changes made to `ci.yml`
| Requirement | How it is done |
|---|---|
| Trigger on Pull Requests too | `on: pull_request: branches: [main]` |
| Unit tests in parallel with the Docker build | separate `test` and `docker-build` jobs with no `needs` between them |
| Push only if the tests pass | `docker-push` has `needs: [test, docker-build]` + `if: success() && github.event_name == 'push'` |
| E-mail when the tests fail | `notify-on-failure` job, `needs: test`, `if: failure()`, using `dawidd6/action-send-mail` (there is no official `actions/send-mail`) |
