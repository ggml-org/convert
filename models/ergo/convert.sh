#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"

DISPLAY_NAME="Ergo"

# --- Conversions ---

# The source is the MXFP4 release (626 GB), not the 2.2 TB BF16 one.
# The converter repacks the quantized experts as MXFP4 and marks the file MOSTLY_MXFP4_MOE,
# whatever --outtype is requested; the non-expert tensors are BF16/F32.
# Split into ~100 GB shards: a single ~622 GB file exceeds the HF Hub 500 GB per-file limit
# (recommended < 200 GB), and llama.cpp loads split GGUFs from the -00001-of-000NN name.
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" \
    --split-max-size 100G \
    --outtype bf16 --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4.gguf" --model-name "$DISPLAY_NAME"

# --- Produced files ---

shopt -s nullglob
shards=("$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4-"*.gguf)
if [ ${#shards[@]} -eq 0 ]; then
    echo "Error: no GGUF shards produced" >&2
    exit 1
fi
for f in "${shards[@]}"; do
    basename "$f" >> "$OUTPUT_DIR/.produced_files"
done
