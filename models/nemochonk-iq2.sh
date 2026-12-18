#!/bin/bash
set -euox pipefail

LLAMA_CPP="$1"
INPUT="$2"
OUTPUT="$3"
shift 3

mtp=$(PYTHONPATH="$LLAMA_CPP/gguf-py" python3 - "$INPUT" <<'PY'
import sys
from gguf import GGUFReader

reader = GGUFReader(sys.argv[1])
nextn = reader.get_field("nemochonk.nextn_predict_layers")
if not nextn or nextn.contents() != 1:
    sys.exit("Expected built-in MTP, see llama.cpp PR #35052")
print(reader.get_field("nemochonk.block_count").contents() - 1)
PY
)

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cmake --build "$LLAMA_CPP/build" --target llama-imatrix
hf download froggeric/imatrix groups_merged.txt --repo-type dataset \
    --revision 4cb52cf0af4ba963fca22a083efac534d13b873d --local-dir "$work"

calibrate() {
    "$LLAMA_CPP/build/bin/llama-imatrix" -m "$1" -f "$work/groups_merged.txt" \
        -c 512 -b 512 --chunks 64 --output-frequency 1000000 --no-ppl -o "$work/imatrix.gguf"
}

if ! calibrate "$INPUT" 2>&1 | tee "$work/calibrate.log"; then
    [[ "$INPUT" == *-00001-of-*.gguf ]] && grep -q 'is a NextN draft' "$work/calibrate.log" || exit 1
    cmake --build "$LLAMA_CPP/build" --target llama-gguf-split
    "$LLAMA_CPP/build/bin/llama-gguf-split" --merge "$INPUT" "$work/merged.gguf"
    calibrate "$work/merged.gguf"
    rm "$work/merged.gguf"
fi

"$LLAMA_CPP/build/bin/llama-quantize" "$@" --allow-requantize \
    --imatrix "$work/imatrix.gguf" \
    --tensor-type "^blk[.]$mtp[.]ffn_(up|down)_exps[.]weight$=mxfp4" \
    --tensor-type '^(?!.*_exps[.]weight$).*=q8_0' \
    "$INPUT" "$OUTPUT" IQ2_M
