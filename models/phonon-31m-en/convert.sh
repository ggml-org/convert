#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"

DISPLAY_NAME="phonon-31m-en"
QUANTIZE="$LLAMA_CPP/build/bin/llama-quantize"

# --- Conversions ---

# tiny flow net, keep F32 as the quantization source
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" \
    --outtype f32 --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-F32.gguf" --model-name "$DISPLAY_NAME"

# mmproj: converter forces F16/F32, outtype only sets file_type
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" \
    --outtype f32 --outfile "$OUTPUT_DIR/mmproj-${DISPLAY_NAME}-F32.gguf" --mmproj --model-name "$DISPLAY_NAME"

# --- Quantizations ---

"$QUANTIZE" "$OUTPUT_DIR/${DISPLAY_NAME}-F32.gguf" "$OUTPUT_DIR/${DISPLAY_NAME}-Q8_0.gguf" Q8_0 1>&2

# --- Produced files ---

echo "${DISPLAY_NAME}-F32.gguf"        >> "$OUTPUT_DIR/.produced_files"
echo "${DISPLAY_NAME}-Q8_0.gguf"       >> "$OUTPUT_DIR/.produced_files"
echo "mmproj-${DISPLAY_NAME}-F32.gguf" >> "$OUTPUT_DIR/.produced_files"
