#!/usr/bin/env bash
# Afegir al final de la configuració de gestio-escolar-fedac-site.
(
set -euo pipefail
umask 077
base="$HOME/.local/share/veu-ca"
bin="$HOME/.local/bin/veu-ca"
root="$base/trixie-v1"
mkdir -p "$base" "$HOME/.local/bin"
export TMPDIR="$base"
stage=$(mktemp -d "$base/install.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
command -v ffmpeg >/dev/null
command -v ffprobe >/dev/null

# APT local amb índexs signats i paquets verificats de Debian.
if [[ ! -x "$root/usr/bin/espeak-ng" ]]; then
  cd "$stage"
  mkdir -p lists/partial packages tree empty
  echo 'deb [signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] https://deb.debian.org/debian trixie main' > sources.list
  cat > apt.conf <<APT
Dir::Etc::parts "$stage/empty";
Dir::Etc::main "-";
Dir::Etc::sourcelist "$stage/sources.list";
Dir::Etc::sourceparts "-";
Dir::State::Lists "$stage/lists";
Dir::Cache "$stage";
Acquire::Languages "none";
APT
  export APT_CONFIG="$stage/apt.conf"
  apt-get --error-on=any update
  cd packages
  apt-get download espeak-ng espeak-ng-data libespeak-ng1 libpcaudio0 libsonic0
  for deb in *.deb; do dpkg-deb -x "$deb" ../tree; done
  cd "$base"
  mv -T "$stage/tree" "$root"
fi

cat > "$stage/veu-ca" <<'VOICE'
#!/usr/bin/env bash
# veu-ca local per a gestio-escolar-fedac-site
set -euo pipefail
umask 077
base="$HOME/.local/share/veu-ca"
usr="$base/trixie-v1/usr"
libs=("$usr"/lib/*/espeak-ng-data)
lib=${libs[0]%/espeak-ng-data}
ESPEAK_DATA_PATH="$lib" LD_LIBRARY_PATH="$lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
  "$usr/bin/espeak-ng" -v ca -s 150 -b 1 --stdin --stdout |
  ffmpeg -nostdin -loglevel error -i pipe:0 -ac 1 -ar 48000 -c:a libopus -application voip -b:a 32k -f ogg pipe:1
VOICE
if [[ -e "$bin" || -L "$bin" ]]; then
  cmp "$stage/veu-ca" "$bin" || { echo "Es conserva el veu-ca existent" >&2; exit 1; }
else
  install -m 700 "$stage/veu-ca" "$bin"
fi

# ~/.profile ja incorpora ~/.local/bin en iniciar una sessió.
bash -lc '
  set -euo pipefail
  test "$(command -v veu-ca)" = "$HOME/.local/bin/veu-ca"
  echo "Bon dia, Patles! Soc l’Hermione." | veu-ca > "$1"
' bash "$stage/prova.ogg"
test -s "$stage/prova.ogg"
ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 "$stage/prova.ogg" | grep -Fx opus
ffprobe -v error -show_entries format=duration,size -of csv=p=0 "$stage/prova.ogg" | awk -F, '$1 > 0 && $2 > 0 {ok=1; print} END {exit !ok}'
)
