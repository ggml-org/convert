#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"
source "$(dirname "$0")/config.sh"

convert=(python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" --mistral-format --model-name "$DISPLAY_NAME" --outtype bf16)

"${convert[@]}" --split-max-size 100G --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4.gguf"
"${convert[@]}" --mmproj --outfile "$OUTPUT_DIR/mmproj-${DISPLAY_NAME}-BF16.gguf"
cp "$PATH_PRIMARY/LICENSE.md" "$OUTPUT_DIR/LICENSE.md"

shopt -s failglob
bash "$(dirname "$0")/../nemochonk-iq2.sh" "$LLAMA_CPP" \
    "$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4-00001-of-"*.gguf "$OUTPUT_DIR/${DISPLAY_NAME}-IQ2_M.gguf" --keep-split

for shard in "$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4-"*.gguf "$OUTPUT_DIR/${DISPLAY_NAME}-IQ2_M-"*.gguf; do
    basename "$shard" >> "$OUTPUT_DIR/.produced_files"
done
printf '%s\n' "mmproj-${DISPLAY_NAME}-BF16.gguf" LICENSE.md >> "$OUTPUT_DIR/.produced_files"
