#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"
source "$(dirname "$0")/config.sh"

convert=(python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" --mistral-format --model-name "$DISPLAY_NAME" --outtype bf16)

"${convert[@]}" --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4.gguf"
"${convert[@]}" --mmproj --outfile "$OUTPUT_DIR/mmproj-${DISPLAY_NAME}-BF16.gguf"
"${convert[@]}" --mtp --outfile "$OUTPUT_DIR/mtp-${DISPLAY_NAME}-MXFP4.gguf"
cp "$PATH_PRIMARY/LICENSE.md" "$OUTPUT_DIR/LICENSE.md"

printf '%s\n' "${DISPLAY_NAME}-MXFP4.gguf" "mmproj-${DISPLAY_NAME}-BF16.gguf" \
    "mtp-${DISPLAY_NAME}-MXFP4.gguf" LICENSE.md >> "$OUTPUT_DIR/.produced_files"
