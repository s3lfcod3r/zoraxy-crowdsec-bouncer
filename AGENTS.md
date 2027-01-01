# AGENTS.md — zoraxy-crowdsec-bouncer

Kurze Orientierung für KI-Assistenten. **Diese Datei zuerst lesen, nicht die große README.**
Zum Finden: `rg -n "BEGRIFF"`. Große Dateien nur zeilenweise lesen (`sed -n`).

## Was ist das?
Fertiges Image: der Reverse-Proxy Zoraxy mit eingebautem CrowdSec-Plugin. Eigener Code ist nur das Drumherum.

## Aufbau
- `Dockerfile`: holt Zoraxy und das Plugin in festen Fassungen (`ZORAXY_VERSION`, `PLUGIN_VERSION`).
- `entrypoint.sh`: legt das Plugin in den Datenordner und ersetzt eine veraltete Fassung.
- `.github/workflows/auto-update.yml`: sucht neue Zoraxy-Versionen und trägt sie ein. Vorabversionen (`-rc`) werden übersprungen.

## Ablauf bei jeder Änderung
1. Stand holen (`git fetch`, `git status -sb`). „behind“ heißt: erst nachholen, dann ändern.
2. Kleinste nötige Änderung, danach die Tests unten.
3. Die Versionsnummer ist die von Zoraxy: `Dockerfile`, Badge in `README.md`, oben in `CHANGELOG.md` eine Zeile 🇬🇧 und eine 🇩🇪. Weil das Repo sich selbst aktualisiert, hier immer zuerst nachholen.
4. Hochladen nur, wenn der Besitzer es ausdrücklich sagt. Das Container-Image baut GitHub nach dem Push auf `main`, nie lokal für den Betrieb.

## Testen
- Image in einem Wegwerf-Container starten: einmal mit leerem Datenordner, einmal mit altem Plugin darin. Im Protokoll muss stehen, dass das Plugin kopiert oder ersetzt wurde.
- Nie am laufenden Proxy ausprobieren: Dahinter hängen alle öffentlichen Dienste.

## Regeln und Fallen
- `entrypoint.sh` läuft mit `sh`, nicht mit Bash. Datei behält LF-Zeilenenden, sonst startet der Container nicht.
- Scheitert das Ersetzen des Plugins, muss das alte weiterlaufen.
- `CROWDSEC_API_KEY` kommt nur als Umgebungsvariable, nie in eine Datei im Repo.
- Zoraxy und Plugin sind fremde Projekte: Lizenz und Nennung in der README lassen.
