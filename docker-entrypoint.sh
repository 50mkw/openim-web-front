#!/bin/sh
set -e

HTML=/usr/share/nginx/html/index.html

# Inject config script into index.html if env vars are set
if [ -n "$IM_WS_URL" ] || [ -n "$IM_API_URL" ] || [ -n "$CHAT_URL" ]; then
  SCRIPT="<script>"
  [ -n "$IM_WS_URL" ]  && SCRIPT="${SCRIPT}localStorage.setItem('wsUrl','${IM_WS_URL}');"
  [ -n "$IM_API_URL" ] && SCRIPT="${SCRIPT}localStorage.setItem('apiUrl','${IM_API_URL}');"
  [ -n "$CHAT_URL" ]   && SCRIPT="${SCRIPT}localStorage.setItem('chatUrl','${CHAT_URL}');"
  SCRIPT="${SCRIPT}</script>"

  # Inject before </head> (only if not already injected)
  if ! grep -q 'localStorage.setItem' "$HTML"; then
    sed -i "s|</head>|${SCRIPT}</head>|" "$HTML"
    echo "openim-web: config injected (wsUrl=$IM_WS_URL apiUrl=$IM_API_URL chatUrl=$CHAT_URL)"
  fi
fi

exec /docker-entrypoint.sh "$@"
