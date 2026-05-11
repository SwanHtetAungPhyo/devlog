#!/usr/bin/env bash
# Creates a GitHub App for devlog using the GitHub App Manifest flow.
#
# Flow:
#   1. Starts a local HTTP server on :3333
#   2. Opens your browser — a form auto-submits the app manifest to GitHub
#   3. You click "Create GitHub App" on GitHub
#   4. GitHub redirects back with ?code=  →  server writes code to /tmp
#   5. Script exchanges the code via gh api and writes credentials to .env
#
# Requirements: gh (authenticated), python3, macOS open / Linux xdg-open
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$REPO_ROOT/.env"
PORT=3333
REDIRECT_URL="http://localhost:${PORT}/callback"
CALLBACK_URL="http://localhost:8080/v1/auth/github/callback"
WEBHOOK_URL="http://localhost:8080/v1/webhooks/github"
CODE_FILE="$(mktemp /tmp/devlog-ghapp-code.XXXXXX)"
trap 'rm -f "$CODE_FILE"' EXIT

# ── pre-flight ────────────────────────────────────────────────────────────────
command -v gh     >/dev/null 2>&1 || { echo "error: gh CLI not found"; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "error: python3 not found"; exit 1; }
gh auth status    >/dev/null 2>&1 || { echo "error: run 'gh auth login' first"; exit 1; }

# ── build manifest JSON ───────────────────────────────────────────────────────
MANIFEST=$(python3 - <<PYEOF
import json
print(json.dumps({
  "name": "devlog",
  "url": "https://github.com/SwanHtetAungPhyo/devlog",
  "hook_attributes": {"url": "$WEBHOOK_URL", "active": True},
  "redirect_url": "$REDIRECT_URL",
  "callback_urls": ["$CALLBACK_URL"],
  "description": "Devlog — tracks commits, PRs, and issues for your projects",
  "public": False,
  "default_events": ["push", "pull_request", "installation", "installation_repositories"],
  "default_permissions": {
    "contents": "read",
    "metadata": "read",
    "pull_requests": "read",
    "issues": "read"
  }
}))
PYEOF
)

MANIFEST_ESCAPED=$(python3 -c "import sys, html; print(html.escape(sys.argv[1]))" "$MANIFEST")

# ── start local server ────────────────────────────────────────────────────────
python3 - "$CODE_FILE" "$PORT" "$MANIFEST_ESCAPED" &
SERVER_PID=$!

wait_server() {
    python3 <<PYEOF
import http.server, urllib.parse, sys, os, signal, threading

code_file = sys.argv[1]
port      = int(sys.argv[2])
manifest  = sys.argv[3]

setup_html = f"""<!DOCTYPE html>
<html>
<head><meta charset="utf-8"><title>Creating devlog GitHub App…</title></head>
<body>
<p>Redirecting to GitHub — click <strong>Create GitHub App</strong> on the next page.</p>
<form id="f" action="https://github.com/settings/apps/new" method="post">
  <input type="hidden" name="manifest" value="{manifest}" />
</form>
<script>document.getElementById('f').submit();</script>
</body>
</html>"""

done_html = b"""<!DOCTYPE html>
<html><body>
<h2 style="font-family:sans-serif">GitHub App created!</h2>
<p style="font-family:sans-serif">You can close this tab — the script is finishing up.</p>
</body></html>"""

stop = threading.Event()

class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, *_): pass

    def do_GET(self):
        p = urllib.parse.urlparse(self.path)
        if p.path == '/setup':
            body = setup_html.encode()
            self.send_response(200)
            self.send_header('Content-Type', 'text/html; charset=utf-8')
            self.send_header('Content-Length', str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        elif p.path == '/callback':
            qs = urllib.parse.parse_qs(p.query)
            code = qs.get('code', [None])[0]
            self.send_response(200 if code else 400)
            self.send_header('Content-Type', 'text/html; charset=utf-8')
            self.end_headers()
            if code:
                open(code_file, 'w').write(code)
                self.wfile.write(done_html)
                stop.set()
            else:
                self.wfile.write(b'Missing code — something went wrong.')
        else:
            self.send_response(404)
            self.end_headers()

srv = http.server.HTTPServer(('localhost', port), Handler)
t = threading.Thread(target=srv.serve_forever)
t.daemon = True
t.start()

stop.wait(timeout=120)
srv.shutdown()
PYEOF
}

wait_server "$CODE_FILE" "$PORT" "$MANIFEST_ESCAPED" &
SERVER_PID=$!

sleep 0.4  # let the server bind

# ── open browser ──────────────────────────────────────────────────────────────
echo "→ Opening GitHub App creation form in your browser…"
if command -v open >/dev/null 2>&1; then
    open "http://localhost:${PORT}/setup"
elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "http://localhost:${PORT}/setup"
else
    echo "  Open this URL in your browser: http://localhost:${PORT}/setup"
fi

# ── wait for code file ────────────────────────────────────────────────────────
echo "→ Waiting for you to click 'Create GitHub App' on GitHub (up to 120 s)…"
ELAPSED=0
until [[ -s "$CODE_FILE" ]] || [[ $ELAPSED -ge 120 ]]; do
    sleep 1
    ELAPSED=$((ELAPSED + 1))
done

wait $SERVER_PID 2>/dev/null || true

if [[ ! -s "$CODE_FILE" ]]; then
    echo "error: timed out waiting for GitHub redirect — did you click 'Create GitHub App'?"
    exit 1
fi

CODE="$(<"$CODE_FILE")"
echo "→ Received code — exchanging for app credentials…"

# ── exchange code ─────────────────────────────────────────────────────────────
RESPONSE=$(gh api \
    --method POST \
    "/app-manifests/${CODE}/conversions" \
    --header "Accept: application/vnd.github+json")

CLIENT_ID=$(     echo "$RESPONSE" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['client_id'])")
CLIENT_SECRET=$( echo "$RESPONSE" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['client_secret'])")
WEBHOOK_SECRET=$(echo "$RESPONSE" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('webhook_secret',''))")
APP_ID=$(        echo "$RESPONSE" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['id'])")
APP_SLUG=$(      echo "$RESPONSE" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['slug'])")

# ── write .env ────────────────────────────────────────────────────────────────
upsert_env() {
    local key="$1" val="$2" file="$3"
    if grep -q "^${key}=" "$file" 2>/dev/null; then
        sed -i.bak "s|^${key}=.*|${key}=${val}|" "$file" && rm -f "${file}.bak"
    else
        echo "${key}=${val}" >> "$file"
    fi
}

# Ensure the section header exists in .env
if ! grep -q "GITHUB_CLIENT_ID" "$ENV_FILE" 2>/dev/null; then
    printf '\n# GitHub App / OAuth\nGITHUB_CLIENT_ID=\nGITHUB_CLIENT_SECRET=\nGITHUB_WEBHOOK_SECRET=\nGITHUB_APP_ID=\nCALLBACK_URL=%s\n' \
        "$CALLBACK_URL" >> "$ENV_FILE"
fi

upsert_env "GITHUB_CLIENT_ID"     "$CLIENT_ID"     "$ENV_FILE"
upsert_env "GITHUB_CLIENT_SECRET" "$CLIENT_SECRET" "$ENV_FILE"
upsert_env "GITHUB_APP_ID"        "$APP_ID"        "$ENV_FILE"
[[ -n "$WEBHOOK_SECRET" ]] && upsert_env "GITHUB_WEBHOOK_SECRET" "$WEBHOOK_SECRET" "$ENV_FILE"

# ── done ──────────────────────────────────────────────────────────────────────
echo ""
echo "✓ GitHub App '${APP_SLUG}' created (ID: ${APP_ID})"
echo "✓ .env updated:"
echo "    GITHUB_CLIENT_ID     = ${CLIENT_ID}"
echo "    GITHUB_CLIENT_SECRET = (set)"
echo "    GITHUB_APP_ID        = ${APP_ID}"
[[ -n "$WEBHOOK_SECRET" ]] && echo "    GITHUB_WEBHOOK_SECRET = (set)"
echo ""
echo "Install URL (share with users):"
echo "  https://github.com/apps/${APP_SLUG}/installations/new"
echo ""
echo "Next: set JWT_SECRET in .env, then 'make dev' or 'docker-compose up'."
