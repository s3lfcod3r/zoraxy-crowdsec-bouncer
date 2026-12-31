#!/bin/sh

PLUGIN_DEST="/opt/zoraxy/plugin/zoraxycrowdsecbouncer"
PLUGIN_SRC="/opt/zoraxy/plugin_bundled/zoraxycrowdsecbouncer"

echo "=== Zoraxy CrowdSec Bouncer Setup ==="

# Plugin-Dateien ins Volume kopieren, wenn die Binary fehlt oder nicht zum Image passt
# (nach einem Image-Update liegt im Volume sonst weiter das alte Plugin)
PLUGIN_BIN="zoraxycrowdsecbouncer"

checksum() {
  sha256sum "$1" 2>/dev/null | cut -d' ' -f1
}

install_plugin() {
  rm -rf "$PLUGIN_DEST/.neu" \
    && mkdir -p "$PLUGIN_DEST/.neu" \
    && cp -r "$PLUGIN_SRC/." "$PLUGIN_DEST/.neu/" \
    && chmod +x "$PLUGIN_DEST/.neu/$PLUGIN_BIN" \
    && mv -f "$PLUGIN_DEST/.neu/$PLUGIN_BIN" "$PLUGIN_DEST/$PLUGIN_BIN" \
    && cp -r "$PLUGIN_DEST/.neu/." "$PLUGIN_DEST/"
  RESULT=$?
  rm -rf "$PLUGIN_DEST/.neu"
  return $RESULT
}

if [ ! -f "$PLUGIN_DEST/$PLUGIN_BIN" ]; then
  echo "Plugin nicht im Volume gefunden – kopiere aus Image..."
  if install_plugin; then
    echo "✅ Plugin kopiert nach: $PLUGIN_DEST"
  else
    echo "❌ FEHLER: Plugin konnte nicht kopiert werden (Volume voll oder schreibgeschützt?)"
  fi
elif [ "$(checksum "$PLUGIN_SRC/$PLUGIN_BIN")" != "$(checksum "$PLUGIN_DEST/$PLUGIN_BIN")" ]; then
  echo "Plugin im Volume weicht vom Image ab – wird ersetzt..."
  if install_plugin; then
    echo "✅ Plugin aktualisiert"
  else
    echo "⚠️  WARNUNG: Plugin konnte nicht aktualisiert werden – das bisherige läuft weiter"
  fi
else
  echo "✅ Plugin im Volume ist aktuell."
fi

# Variablen setzen
if [ -z "$CROWDSEC_API_KEY" ]; then
  echo "⚠️  WARNUNG: CROWDSEC_API_KEY ist nicht gesetzt!"
  CROWDSEC_API_KEY="BITTE_API_KEY_EINTRAGEN"
fi

if [ -z "$CROWDSEC_AGENT_URL" ]; then
  CROWDSEC_AGENT_URL="http://crowdsec:8080"
fi

CROWDSEC_LOG_LEVEL="${CROWDSEC_LOG_LEVEL:-warning}"
CROWDSEC_CLOUDFLARE="${CROWDSEC_CLOUDFLARE:-false}"

# config.yaml in den Plugin-Ordner schreiben
cat > "$PLUGIN_DEST/config.yaml" <<YAML
# CrowdSec Bouncer Konfiguration
# Wird bei jedem Start mit den Container-Variablen aktualisiert
api_key: ${CROWDSEC_API_KEY}
agent_url: ${CROWDSEC_AGENT_URL}
log_level: ${CROWDSEC_LOG_LEVEL}
is_proxied_behind_cloudflare: ${CROWDSEC_CLOUDFLARE}
YAML

echo "✅ config.yaml aktualisiert"
echo "=== Starte Zoraxy ==="

# Plugin-Pfad explizit übergeben damit Zoraxy das Plugin findet
# und das Plugin aus seinem eigenen Verzeichnis gestartet wird
exec zoraxy -docker=true -port=:8000 -plugin=/opt/zoraxy/plugin
