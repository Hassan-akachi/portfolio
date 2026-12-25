# Deploying the portfolio

Every push to `master` makes GitHub Actions run the tests, build the web app,
and publish `build/web` to the `main` branch of
[Hassan-akachi.github.io](https://github.com/Hassan-akachi/Hassan-akachi.github.io).
GitHub Pages then updates https://hassan-akachi.github.io within a minute or two.

The workflow is `.github/workflows/deploy.yml`. You can also run it by hand from
the portfolio repo's **Actions** tab (Deploy to GitHub Pages → Run workflow).

## One-time setup

The workflow pushes to a different repository, so it needs a key with write
access there. A deploy key is limited to that one repo.

1. Make a key pair (no passphrase):

   ```bash
   ssh-keygen -t ed25519 -C "portfolio-deploy" -f ~/portfolio_deploy_key -N ""
   ```

2. **Public key → site repo.** In `Hassan-akachi/Hassan-akachi.github.io`, open
   Settings → Deploy keys → Add deploy key. Title: `portfolio-deploy`. Paste the
   contents of `~/portfolio_deploy_key.pub`. Tick **Allow write access**, then
   Add key.

3. **Private key → portfolio repo.** In `Hassan-akachi/portfolio`, open
   Settings → Secrets and variables → Actions → New repository secret.
   Name: `SITE_DEPLOY_KEY`. Paste the whole contents of `~/portfolio_deploy_key`,
   including the `-----BEGIN` and `-----END` lines.

4. Delete the local copies, since GitHub now holds both halves:

   ```bash
   rm ~/portfolio_deploy_key ~/portfolio_deploy_key.pub
   ```

5. Commit and push `.github/workflows/deploy.yml`. Watch the run in the
   portfolio repo's Actions tab.

## Notes

- You no longer need to build or copy anything into the site repo by hand.
- If the tests fail, nothing is published.
- To update Flutter, change `flutter-version` in the workflow.
- Each deploy commits to the site repo as `github-actions[bot]`.
