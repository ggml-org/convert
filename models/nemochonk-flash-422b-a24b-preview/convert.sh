#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"

DISPLAY_NAME="NemoChonk-Flash-422B-A24B-Preview"
QUANTIZE="$LLAMA_CPP/build/bin/llama-quantize"

python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" --mistral-format \
    --split-max-size 100G --outtype bf16 --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-BF16.gguf" --no-mtp --model-name "$DISPLAY_NAME"

python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" --mistral-format \
    --outtype bf16 --outfile "$OUTPUT_DIR/mtp-${DISPLAY_NAME}-BF16.gguf" --mtp --model-name "$DISPLAY_NAME"

python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" --mistral-format \
    --outtype q8_0 --outfile "$OUTPUT_DIR/mmproj-${DISPLAY_NAME}-Q8_0.gguf" --mmproj --model-name "$DISPLAY_NAME"

cp "$PATH_PRIMARY/LICENSE.md" "$OUTPUT_DIR/LICENSE.md"

"$QUANTIZE" --keep-split \
    --tensor-type hc_attn_mix.weight=bf16 \
    --tensor-type hc_ffn_mix.weight=bf16 \
    --tensor-type indexer.proj.weight=bf16 \
    "$OUTPUT_DIR/${DISPLAY_NAME}-BF16-00001-of-"*.gguf \
    "$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4.gguf" MXFP4_MOE 1>&2

FLAGS_Q2_K="--pure \
    --tensor-type token_embd.weight=q8_0 \
    --tensor-type ^output.weight=q8_0 \
    --tensor-type hc_attn_mix.weight=bf16 \
    --tensor-type hc_ffn_mix.weight=bf16 \
    --tensor-type indexer.proj.weight=bf16 \
    --tensor-type attn_=q8_0 \
    --tensor-type shexp=q8_0 \
    --tensor-type ssm_=q8_0 \
    --tensor-type hc_=q8_0 \
    --tensor-type indexer=q8_0 \
    --tensor-type ffn_down.weight=q8_0 \
    --tensor-type ffn_up.weight=q8_0 \
    --tensor-type ffn_gate.weight=q8_0 \
    --tensor-type ffn_latent_=q8_0 \
    --tensor-type ffn_gate_inp=q8_0 \
    --tensor-type ffn_down_exps=q2_k \
    --tensor-type ffn_up_exps=mxfp4 \
"

"$QUANTIZE" --keep-split --allow-requantize $FLAGS_Q2_K \
    "$OUTPUT_DIR/${DISPLAY_NAME}-BF16-00001-of-"*.gguf \
    "$OUTPUT_DIR/${DISPLAY_NAME}-Q2_K.gguf" MXFP4_MOE 1>&2

"$QUANTIZE" --tensor-type hc_attn_mix.weight=bf16 \
    --tensor-type hc_ffn_mix.weight=bf16 \
    --tensor-type indexer.proj.weight=bf16 \
    "$OUTPUT_DIR/mtp-${DISPLAY_NAME}-BF16.gguf" \
    "$OUTPUT_DIR/mtp-${DISPLAY_NAME}-MXFP4.gguf" MXFP4_MOE 1>&2

shopt -s nullglob
for shard in "$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4-"*.gguf \
    "$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4.gguf" \
    "$OUTPUT_DIR/${DISPLAY_NAME}-Q2_K-"*.gguf \
    "$OUTPUT_DIR/${DISPLAY_NAME}-Q2_K.gguf"; do
    if [[ -f "$shard" ]]; then
        basename "$shard" >> "$OUTPUT_DIR/.produced_files"
    fi
done
printf '%s\n' "mtp-${DISPLAY_NAME}-MXFP4.gguf" "mmproj-${DISPLAY_NAME}-Q8_0.gguf" \
    LICENSE.md >> "$OUTPUT_DIR/.produced_files"
