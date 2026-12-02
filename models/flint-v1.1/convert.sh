#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"

DISPLAY_NAME="Flint-v1.1"
QUANTIZE="$LLAMA_CPP/build/bin/llama-quantize"

# --- Conversions ---

# Main model: BF16 (text-only, no MTP layers)
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" \
    --outtype bf16 --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-BF16.gguf" --model-name "$DISPLAY_NAME"

# NVFP4 model: linear weights NVFP4, rest BF16/F32
# (intermediate "raw", token_embd is converted to Q8_0 below)
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_NVFP4" \
    --outtype auto --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-NVFP4-raw.gguf" --model-name "${DISPLAY_NAME}-NVFP4"

# --- Quantizations ---

# note: ^output.weight is anchored, otherwise it also matches attn_output.weight
FLAGS_Q4_K_M="--pure \
    --tensor-type token_embd.weight=q8_0 \
    --tensor-type ^output.weight=q8_0 \
    --tensor-type attn_=q8_0 \
    --tensor-type shexp=q8_0 \
"

# Main model: Q8_0, Q4_K_M
"$QUANTIZE"               "$OUTPUT_DIR/${DISPLAY_NAME}-BF16.gguf" "$OUTPUT_DIR/${DISPLAY_NAME}-Q8_0.gguf" Q8_0 1>&2
"$QUANTIZE" $FLAGS_Q4_K_M "$OUTPUT_DIR/${DISPLAY_NAME}-BF16.gguf" "$OUTPUT_DIR/${DISPLAY_NAME}-Q4_K_M.gguf" Q4_K_M 1>&2

FLAGS_NVFP4="--pure \
    --tensor-type ^token_embd.weight=q8_0 \
    --tensor-type ^output.weight=nvfp4 \
    --tensor-type attn_(q|k|v|output).weight=nvfp4 \
    --tensor-type ffn_(gate|up|down).weight=nvfp4 \
    --tensor-type ffn_(gate|up|down)_shexp.weight=nvfp4 \
    --tensor-type ffn_(gate|up|down)_exps.weight=nvfp4 \
    --tensor-type .=bf16 \
    --override-kv general.file_type=int:39 \
"

# NVFP4 quantization to convert token_embd to Q8_0, all other tensors are left unchanged.
"$QUANTIZE" $FLAGS_NVFP4 \
    "$OUTPUT_DIR/${DISPLAY_NAME}-NVFP4-raw.gguf" "$OUTPUT_DIR/${DISPLAY_NAME}-NVFP4.gguf" Q8_0 1>&2
rm -f "$OUTPUT_DIR/${DISPLAY_NAME}-NVFP4-raw.gguf"

# --- Produced files ---

echo "${DISPLAY_NAME}-BF16.gguf" >> "$OUTPUT_DIR/.produced_files"
echo "${DISPLAY_NAME}-Q8_0.gguf" >> "$OUTPUT_DIR/.produced_files"
echo "${DISPLAY_NAME}-Q4_K_M.gguf" >> "$OUTPUT_DIR/.produced_files"
echo "${DISPLAY_NAME}-NVFP4.gguf" >> "$OUTPUT_DIR/.produced_files"
