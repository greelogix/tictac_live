# Host Tic Tac Infini on GitHub Pages (public demo URL)

Use this public URL for the **YouTube Playables interest form**.  
(The Playables upload ZIP is separate — use `./tool/build_playables.sh` for that.)

Your live URL will look like:

```text
https://greelogix.github.io/tictac_live/
```

---

## Step 1 — Commit your Playables / web changes

In the project folder:

```bash
git add -A
git status
git commit -m "Add YouTube Playables web support and GitHub Pages deploy"
```

(Ask me to create the commit for you if you prefer.)

---

## Step 2 — Create a **public** GitHub repo

The form needs a **public** link. Your current `greelogix/tic-tac-infini` remote is a company repo and isn’t usable from this login for Pages.

### Option A — CLI (recommended)

```bash
# Create public repo under your account (fareed6446)
gh repo create fareed6446/tic-tac-infini --public --source=. --remote=pages --push
```

If `pages` remote already exists, skip create and just push:

```bash
git remote add pages git@github.com:fareed6446/tic-tac-infini.git
git push -u pages main
```

### Option B — Browser

1. Open https://github.com/new  
2. Name: `tic-tac-infini`  
3. Visibility: **Public**  
4. Do **not** add README / .gitignore  
5. Create repository  
6. Then:

```bash
git remote add pages git@github.com:fareed6446/tic-tac-infini.git
git push -u pages main
```

---

## Step 3 — Turn on GitHub Pages (Actions)

1. Open the repo → **Settings** → **Pages**
2. Under **Build and deployment** → **Source**: choose **GitHub Actions**
3. Open the **Actions** tab → wait for **Deploy GitHub Pages** to finish (green check)

The workflow file is already in the project:

`.github/workflows/deploy-pages.yml`

It builds Flutter web with:

`--base-href /tic-tac-infini/`

and publishes `build/web`.

---

## Step 4 — Open your live game

After the workflow succeeds:

**https://greelogix.github.io/tictac_live/**

Test in Chrome (desktop + phone size). Hard-refresh (`Cmd+Shift+R`) if you see an old cache.

---

## Step 5 — Paste into the YouTube form

Example answer:

```text
Tic Tac Infini — endless tic-tac-toe (max 3 marks per player).
Play here: https://greelogix.github.io/tictac_live/
```

How many games: `1`

---

## Local preview (optional)

```bash
flutter build web --release --no-web-resources-cdn --base-href /tic-tac-infini/
cd build/web
python3 -m http.server 8080
```

Then open: http://localhost:8080/tic-tac-infini/

---

## Updating the live site later

```bash
git add -A
git commit -m "Update game"
git push pages main
```

Actions rebuilds and redeploys automatically.

---

## Two different builds (important)

| Purpose | Command | Base href |
|--------|---------|-----------|
| GitHub Pages demo | Actions workflow / `flutter build web --base-href /tic-tac-infini/` | `/tic-tac-infini/` |
| YouTube Playables ZIP | `./tool/build_playables.sh` | `./` |

---

## Troubleshooting

| Problem | Fix |
|--------|-----|
| 404 on GitHub Pages | Pages source must be **GitHub Actions**; wait for workflow |
| White screen / failed assets | Confirm `--base-href` matches repo name exactly |
| Repo is private | Form needs a **public** URL — set repo to Public |
| Workflow fails on Flutter | Check Actions log; Flutter stable must install on runner |
| Company remote confusion | Keep `origin` for work; use `pages` remote for the public demo |
