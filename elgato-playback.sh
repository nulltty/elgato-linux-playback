#!/bin/bash

# ===============================
# CONFIG
# ===============================
RESOLUTION="1920x1080"
FPS="60"
FORMAT="nv12"

WINDOW_SIZE="1920x1080"
WINDOW_POS="+100+100"

# ===============================
# DETECT VALID VIDEO NODES
# ===============================
VALID_DEVICES=()
DEVICE_NAMES=()
CURRENT_NAME=""

while IFS= read -r line; do
  if [[ "$line" != *"/dev/video"* ]]; then
    CURRENT_NAME="$line"
  else
    DEV=$(echo "$line" | xargs)
    if v4l2-ctl --device="$DEV" --list-formats-ext 2>/dev/null | grep -q "\["; then
      VALID_DEVICES+=("$DEV")
      DEVICE_NAMES+=("$CURRENT_NAME")
    fi
  fi
done < <(v4l2-ctl --list-devices)

[ ${#VALID_DEVICES[@]} -eq 0 ] && echo "❌ Tidak ada video capture device valid" && exit 1

# ===============================
# MENU VIDEO
# ===============================
echo "=== Capture Card (VIDEO) ==="
for i in "${!VALID_DEVICES[@]}"; do
  echo "[$i] ${DEVICE_NAMES[$i]} → ${VALID_DEVICES[$i]}"
done

echo
read -rp "Pilih video device: " IDX
VIDEO_DEV="${VALID_DEVICES[$IDX]}"

[ -z "$VIDEO_DEV" ] && echo "❌ Pilihan tidak valid" && exit 1

# ===============================
# DETECT AUDIO SOURCE (Pulse) - FILTER ELGATO ONLY
# ===============================
mapfile -t AUDIO_DEVICES < <(
  pactl list short sources | grep -i elgato
)

if [ ${#AUDIO_DEVICES[@]} -eq 0 ]; then
  echo
  echo "⚠️  Tidak ada audio source Elgato terdeteksi (Pulse)"
else
  echo
  echo "=== Capture Card (AUDIO - Elgato Only) ==="
  for i in "${!AUDIO_DEVICES[@]}"; do
    echo "[$i] ${AUDIO_DEVICES[$i]}"
  done

  echo
  read -rp "Pilih audio source Elgato (kosong = tanpa audio): " AIDX

  AUDIO_SRC=""
  if [[ -n "$AIDX" ]]; then
    AUDIO_SRC=$(echo "${AUDIO_DEVICES[$AIDX]}" | awk '{print $2}')
  fi
fi


# ===============================
# INFO
# ===============================
echo
echo "▶ Video : $VIDEO_DEV"
echo "▶ Audio : ${AUDIO_SRC:-DISABLED}"
echo "▶ Mode  : ${RESOLUTION}@${FPS} (${FORMAT})"
sleep 0.5

# ===============================
# ENABLE AUDIO LOOPBACK
# ===============================
LOOPBACK_ID=""

if [[ -n "$AUDIO_SRC" ]]; then
  LOOPBACK_ID=$(pactl load-module module-loopback source="$AUDIO_SRC" latency_msec=20)
  echo "🔊 Audio loopback aktif (module id: $LOOPBACK_ID)"
fi

# ===============================
# RUN VIDEO (mpv)
# ===============================
mpv av://v4l2:$VIDEO_DEV \
  --demuxer-lavf-o=video_size=$RESOLUTION,framerate=$FPS,input_format=$FORMAT \
  --profile=low-latency \
  --untimed \
  --no-cache \
  --video-sync=display-resample \
  --autofit=$WINDOW_SIZE \
  --geometry=$WINDOW_POS

# ===============================
# CLEANUP
# ===============================
if [[ -n "$LOOPBACK_ID" ]]; then
  pactl unload-module "$LOOPBACK_ID"
  echo "🔇 Audio loopback dimatikan"
fi
