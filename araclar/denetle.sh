#!/bin/sh
# Biçim, düzen ve testler. Hepsi geçmeden git kaydı yapılmaz.
set -eu
cd "$(dirname "$0")/../oyun"
GODOT="${GODOT:-$HOME/.local/bin/godot}"

gdformat --check .
gdlint .
"$GODOT" --headless --path . --import >/dev/null 2>&1
"$GODOT" --headless --path . -s res://testler/calistir.gd

beklenen=""
for fps in 30 60 120; do
	cikti=$("$GODOT" --headless --path . --fixed-fps "$fps" --quit-after 2000 \
		-s res://testler/oyun/sefer/kare_hizi_testi.gd 2>&1) || { echo "$cikti"; exit 1; }
	case "$cikti" in *"SCRIPT ERROR"*) echo "$cikti"; exit 1 ;; esac
	sonuc=$(echo "$cikti" | grep '^taş=') || { echo "KALDI: test sonuç vermedi"; echo "$cikti"; exit 1; }
	echo "$fps FPS: $sonuc"
	[ -z "$beklenen" ] && beklenen="$sonuc"
	[ "$sonuc" = "$beklenen" ] || { echo "KALDI: görüntü hızları arasında fark var"; exit 1; }
done
echo "Denetim geçti."
