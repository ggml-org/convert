#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"

DISPLAY_NAME="Ergo"

# --- Conversions ---

# The source is the MXFP4 release (626 GB), not the 2.2 TB BF16 one.
# The converter repacks the quantized experts as MXFP4 and marks the file MOSTLY_MXFP4_MOE,
# whatever --outtype is requested; the non-expert tensors are BF16/F32.
# No llama-quantize pass: a single ~600 GB file is enough, and a second pass would need another 600 GB.
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$PATH_PRIMARY" \
    --outtype bf16 --outfile "$OUTPUT_DIR/${DISPLAY_NAME}-MXFP4.gguf" --model-name "$DISPLAY_NAME"

# --- Produced files ---

echo "${DISPLAY_NAME}-MXFP4.gguf" >> "$OUTPUT_DIR/.produced_files"
