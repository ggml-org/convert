#!/bin/bash
set -euox pipefail

OUTPUT_DIR="$1"
LLAMA_CPP="$2"

DISPLAY_NAME="Ergo"
SRC_REPO="Amazon-FMR/Ergo"

# --remote streams the safetensors over http, so the 626 GB source never lands on disk.
# only the ~622 GB of shards is written, which fits the 1024 GB of cpu-performance.
# the converter's snapshot_download skips *.jinja, so pre-fetch the chat template into the same snapshot dir
# (SpecialVocab reads chat_template.jinja from there and would otherwise drop it from the GGUF)
python3 - "$SRC_REPO" <<'PY'
import sys
from huggingface_hub import snapshot_download, hf_hub_download

repo = sys.argv[1]
snapshot_download(repo_id=repo, allow_patterns=["LICENSE", "*.json", "*.md", "*.txt", "tokenizer.model"])
hf_hub_download(repo_id=repo, filename="chat_template.jinja")
PY

# --- Conversions ---

# the source is the MXFP4 release, not the 2.2 TB BF16 one.
# the converter repacks the experts as MXFP4 and marks the file MOSTLY_MXFP4_MOE, whatever --outtype is requested.
# split into ~100 GB shards: a single ~622 GB file exceeds the HF Hub 500 GB per-file limit.
python3 "$LLAMA_CPP/convert_hf_to_gguf.py" "$SRC_REPO" --remote \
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
