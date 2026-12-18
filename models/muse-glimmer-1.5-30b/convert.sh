#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"
source "$(dirname "$0")/config.sh"

convert=(python3 "$LLAMA_CPP/convert_hf_to_gguf.py" --model-name "$DISPLAY_NAME")
QUANTIZE="$LLAMA_CPP/build/bin/llama-quantize"
main="$OUTPUT_DIR/$DISPLAY_NAME"
draft="$OUTPUT_DIR/dflash-$DISPLAY_NAME"
proj="$OUTPUT_DIR/mmproj-$DISPLAY_NAME"

"${convert[@]}" "$PATH_PRIMARY" --outtype bf16 --outfile "$main-BF16.gguf"
"${convert[@]}" "$PATH_DFLASH" --target-model-dir "$PATH_PRIMARY" --outtype bf16 --outfile "$draft-BF16.gguf"
"${convert[@]}" "$PATH_PRIMARY" --mmproj --outtype bf16 --outfile "$proj-BF16.gguf"
"${convert[@]}" "$PATH_PRIMARY" --mmproj --outtype q8_0 --outfile "$proj-Q8_0.gguf"

"$QUANTIZE" --pure --tensor-type token_embd.weight=q8_0 --tensor-type '^output.weight=q8_0' \
    --tensor-type attn_=q8_0 "$main-BF16.gguf" "$main-Q4_K_M.gguf" Q4_K_M
"$QUANTIZE" "$main-BF16.gguf" "$main-Q8_0.gguf" Q8_0
"$QUANTIZE" "$draft-BF16.gguf" "$draft-Q8_0.gguf" Q8_0
"$QUANTIZE" --pure "$draft-BF16.gguf" "$draft-Q4_0.gguf" Q4_0

cp "$PATH_PRIMARY/LICENSE" "$PATH_PRIMARY/USAGE_POLICY.md" "$OUTPUT_DIR/"
printf '%s\n' "$DISPLAY_NAME"-{BF16,Q8_0,Q4_K_M}.gguf \
    "mmproj-$DISPLAY_NAME"-{BF16,Q8_0}.gguf \
    "dflash-$DISPLAY_NAME"-{BF16,Q8_0,Q4_0}.gguf \
    LICENSE USAGE_POLICY.md >> "$OUTPUT_DIR/.produced_files"
