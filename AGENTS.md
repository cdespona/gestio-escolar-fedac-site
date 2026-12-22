# Notes de veu en català

Quan es demani una nota de veu en català, utilitza `bash scripts/veu-ca`
des de l'arrel del repositori encara que `command -v veu-ca` falli.
L'ordre llegeix text UTF-8 per stdin i escriu Ogg/Opus per stdout.
El primer ús instal·la eSpeak NG a la carpeta personal amb paquets
signats de Debian trixie. Calen FFmpeg, ffprobe i accés a deb.debian.org.

Prova local sense enviament:

```bash
(
  set -euo pipefail
  nota=$(mktemp --suffix=.ogg)
  trap 'rm -f -- "$nota"' EXIT
  printf '%s\n' 'Bon dia! Soc l’Hermione.' | bash scripts/veu-ca > "$nota"
  test -s "$nota"
  ffprobe -v error -show_entries stream=codec_name:format=duration,size "$nota"
)
```

Per als enviaments autoritzats, valida que el còdec sigui Opus i la durada
sigui positiva. Adjunta el fitxer local a sendVoice abans de suprimir-lo.
Si la generació falla, no enviïs el fitxer. Mantén les credencials i els
àudios fora del repositori. Conserva els resums de text existents.
