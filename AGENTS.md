# Notes de veu en català

Per generar una nota en català, executa sempre `bash scripts/veu-ca`
des de l'arrel del repositori. Aquest script utilitza la veu femenina
Ona de la UPC amb Piper a velocitat natural. L'ordre global `veu-ca`
pot correspondre a l'antic eSpeak. Utilitza `bash scripts/veu-espeak`
només si l'usuari demana explícitament la veu anterior.

L'ordre llegeix text UTF-8 per stdin i escriu Ogg/Opus per stdout.
Calen Python 3 amb venv, sha256sum, FFmpeg i ffprobe. El primer ús
descarrega Piper de PyPI i el model ca_ES-upc_ona-medium de Hugging Face.
La síntesi s'executa dins del contenidor. Si la instal·lació falla,
informa de l'error sense canviar de veu ni enviar àudio.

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
