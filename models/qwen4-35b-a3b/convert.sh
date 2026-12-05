#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"

DISPLAY_NAME="Qwen4-35B-A3B"
QUANTIZE="$LLAMA_CPP/build/bin/llama-quantize"

# --- Conversions ---

# Main model (no MTP layers): BF16 (intermediate for quantization only)
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" --no-tensor-first-split --split-max-size 100G \
    --outtype bf16 --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-BF16.gguf" --no-mtp --model-name "$DISPLAY_NAME"

# MTP sidecar: BF16
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" \
    --outtype bf16 --outfile "$OUTPUT_DIR/mtp-${DISPLAY_NAME}-BF16.gguf" --mtp --model-name "$DISPLAY_NAME"

# mmproj
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" \
    --outtype q8_0 --outfile "$OUTPUT_DIR/mmproj-${DISPLAY_NAME}-Q8_0.gguf" --mmproj --model-name "$DISPLAY_NAME"

# --- Quantizations ---

FLAGS_KEEP="--pure \
    --tensor-type per_layer_token_embd.weight=iq4_nl \
    --tensor-type token_embd.weight=q8_0 \
    --tensor-type ^output.weight=q8_0 \
    --tensor-type attn_=q8_0 \
    --tensor-type shexp=q8_0 \
    --tensor-type hc_=bf16 \
    --tensor-type ssm_beta_alpha=bf16 \
    --tensor-type ssm_=q8_0 \
    --tensor-type ple_conv1d=bf16 \
    --tensor-type ple_=q8_0 \
"

FLAGS_Q4_K="--pure \
    --tensor-type per_layer_token_embd.weight=iq4_nl \
    --tensor-type token_embd.weight=q8_0 \
    --tensor-type ^output.weight=q8_0 \
    --tensor-type attn_=q8_0 \
    --tensor-type shexp=q8_0 \
    --tensor-type hc_=bf16 \
    --tensor-type ssm_beta_alpha=bf16 \
    --tensor-type ssm_=q8_0 \
    --tensor-type ple_conv1d=bf16 \
    --tensor-type ple_=q8_0 \
"

hf download "pcuenq/qwen4-imatrix" imatrix-Qwen4-35B-A3B.gguf --local-dir "$OUTPUT_DIR" 1>&2

# note: only the routed gate/up experts get the imatrix, the routed down experts stay at Q4_K
FLAGS_Q2_K="$FLAGS_Q4_K \
    --imatrix $OUTPUT_DIR/imatrix-Qwen4-35B-A3B.gguf \
    --include-weights ffn_gate_exps \
    --include-weights ffn_up_exps \
    --tensor-type ffn_down_exps=q4_k \
"

# Main model: Q8_0, Q4_K_M, Q2_K
"$QUANTIZE" --keep-split $FLAGS_KEEP \
    "$OUTPUT_DIR/${DISPLAY_NAME}-BF16-00001-of-"*.gguf "$OUTPUT_DIR/${DISPLAY_NAME}-Q8_0.gguf" Q8_0 1>&2
"$QUANTIZE" --keep-split $FLAGS_Q4_K \
    "$OUTPUT_DIR/${DISPLAY_NAME}-BF16-00001-of-"*.gguf "$OUTPUT_DIR/${DISPLAY_NAME}-Q4_K_M.gguf" Q4_K 1>&2
"$QUANTIZE" --keep-split $FLAGS_Q2_K \
    "$OUTPUT_DIR/${DISPLAY_NAME}-BF16-00001-of-"*.gguf "$OUTPUT_DIR/${DISPLAY_NAME}-Q2_K.gguf" Q2_K 1>&2

FLAGS_MTP_Q4_0="--pure \
    --tensor-type attn_=q8_0 \
    --tensor-type shexp=q8_0 \
"

# MTP: Q8_0, Q4_0
"$QUANTIZE"                 "$OUTPUT_DIR/mtp-${DISPLAY_NAME}-BF16.gguf" "$OUTPUT_DIR/mtp-${DISPLAY_NAME}-Q8_0.gguf" Q8_0 1>&2
"$QUANTIZE" $FLAGS_MTP_Q4_0 "$OUTPUT_DIR/mtp-${DISPLAY_NAME}-BF16.gguf" "$OUTPUT_DIR/mtp-${DISPLAY_NAME}-Q4_0.gguf" Q4_0 1>&2

# --- Produced files ---

# note: the main quants keep the split layout of the BF16 shards, so list them by glob
shopt -s nullglob
for f in "$OUTPUT_DIR/${DISPLAY_NAME}-Q8_0"*.gguf "$OUTPUT_DIR/${DISPLAY_NAME}-Q4_K_M"*.gguf "$OUTPUT_DIR/${DISPLAY_NAME}-Q2_K"*.gguf; do
    basename "$f" >> "$OUTPUT_DIR/.produced_files"
done
shopt -u nullglob

echo "mmproj-${DISPLAY_NAME}-Q8_0.gguf" >> "$OUTPUT_DIR/.produced_files"
echo "mtp-${DISPLAY_NAME}-BF16.gguf" >> "$OUTPUT_DIR/.produced_files"
echo "mtp-${DISPLAY_NAME}-Q8_0.gguf" >> "$OUTPUT_DIR/.produced_files"
echo "mtp-${DISPLAY_NAME}-Q4_0.gguf" >> "$OUTPUT_DIR/.produced_files"
