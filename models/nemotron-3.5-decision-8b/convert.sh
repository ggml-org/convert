#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"

DISPLAY_NAME="NVIDIA-Nemotron-3.5-Decision-8B"
QUANTIZE="$LLAMA_CPP/build/bin/llama-quantize"

# --- Conversions ---

python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" \
    --outtype bf16 --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-BF16.gguf" --model-name "$DISPLAY_NAME"

# NVFP4 model: mixed per layer, MLP/attention are NVFP4 or FP8 (F8_E4M3), output and the rest BF16
# (intermediate "raw", token_embd is converted to Q8_0 below)
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_NVFP4" \
    --outtype auto --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-NVFP4-raw.gguf" --model-name "${DISPLAY_NAME}-NVFP4"

# --- Quantizations ---

FLAGS_Q4_K_M="--pure --tensor-type ^output.weight=q8_0 --tensor-type attn_=q8_0 --tensor-type ssm_=q8_0 --tensor-type cls=q8_0"

"$QUANTIZE"               "$OUTPUT_DIR/${DISPLAY_NAME}-BF16.gguf" "$OUTPUT_DIR/${DISPLAY_NAME}-Q8_0.gguf" Q8_0 1>&2
"$QUANTIZE" $FLAGS_Q4_K_M "$OUTPUT_DIR/${DISPLAY_NAME}-BF16.gguf" "$OUTPUT_DIR/${DISPLAY_NAME}-Q4_K_M.gguf" Q4_K_M 1>&2

FLAGS_NVFP4="--pure \
    --tensor-type ^token_embd\.weight=q8_0 \
    --tensor-type ^output\.weight=bf16 \
    --tensor-type ^blk\.(0|1|2|3|33)\.ffn_(gate|up|down)\.weight=f8_e4m3 \
    --tensor-type ffn_(gate|up|down)\.weight=nvfp4 \
    --tensor-type ^blk\.(0|1|2|3|4|5|6|7|8|9|10|11|12|13|14|15|16|17|18|22|25)\.attn_(q|k|v|output)\.weight=f8_e4m3 \
    --tensor-type attn_(q|k|v|output)\.weight=nvfp4 \
    --tensor-type .=bf16 \
    --override-kv general.file_type=int:39 \
"

# NVFP4 quantization to convert token_embd to Q8_0, all other tensors are left unchanged.
"$QUANTIZE" $FLAGS_NVFP4 \
    "$OUTPUT_DIR/${DISPLAY_NAME}-NVFP4-raw.gguf" "$OUTPUT_DIR/${DISPLAY_NAME}-NVFP4.gguf" Q8_0 1>&2
rm -f "$OUTPUT_DIR/${DISPLAY_NAME}-NVFP4-raw.gguf"

# --- Produced files ---

echo "${DISPLAY_NAME}-BF16.gguf"   >> "$OUTPUT_DIR/.produced_files"
echo "${DISPLAY_NAME}-Q8_0.gguf"   >> "$OUTPUT_DIR/.produced_files"
echo "${DISPLAY_NAME}-Q4_K_M.gguf" >> "$OUTPUT_DIR/.produced_files"
echo "${DISPLAY_NAME}-NVFP4.gguf"  >> "$OUTPUT_DIR/.produced_files"
