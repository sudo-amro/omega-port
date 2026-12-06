#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
  echo "Bitte ohne sudo starten; das Skript fragt bei Bedarf nach sudo." >&2
  exit 1
fi

read -rp "Domain (z. B. ollama.example.com): " DOMAIN
read -rp "Benutzername: " USERNAME
read -rsp "Passwort: " PASSWORD
echo

if [[ -z "$DOMAIN" || -z "$USERNAME" || -z "$PASSWORD" ]]; then
  echo "Domain, Benutzername und Passwort dürfen nicht leer sein." >&2
  exit 1
fi

if ! command -v caddy >/dev/null 2>&1; then
  echo "Caddy ist nicht installiert." >&2
  exit 1
fi

if ! curl -fsS http://127.0.0.1:11434/api/tags >/dev/null; then
  echo "Ollama antwortet nicht auf 127.0.0.1:11434." >&2
  exit 1
fi

HASH="$(caddy hash-password --plaintext "$PASSWORD")"
unset PASSWORD

CONFIG="$(mktemp)"
trap 'rm -f "$CONFIG"' EXIT

cat >"$CONFIG" <<EOF
$DOMAIN {
    basic_auth {
        $USERNAME $HASH
    }
    reverse_proxy 127.0.0.1:11434 {
        header_up -Authorization
    }
}
EOF

sudo install -o root -g root -m 0644 "$CONFIG" /etc/caddy/Caddyfile
sudo caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
sudo systemctl reload caddy

echo "Fertig: https://$DOMAIN"
