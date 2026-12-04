---
license: apache-2.0
pipeline_tag: image-text-to-text
tags:
- gguf
- quantized
base_model:
- Qwen/Qwen4-35B-A3B
---

# Qwen4-35B-A3B

Run it in the Llama app: https://llama.app

Or from the terminal:

```bash
llama serve -hf __owner__/Qwen4-35B-A3B-GGUF-wip
```

### Source models
- https://huggingface.co/Qwen/Qwen4-35B-A3B

### Notes
- The text model ships as `Q8_0` and `Q4_K`, the vision encoder as a Q8_0 `mmproj-`, and the 1-layer MTP head as `mtp-` sidecars (BF16 / Q8_0 / Q4_0). To enable the MTP draft: `llama serve -hf __owner__/Qwen4-35B-A3B-GGUF-wip --spec-type draft-mtp --spec-draft-n-max 3`.
- The 20B n-gram PLE embedding table (`per_layer_token_embd.weight`) is at IQ4_NL in both quants. Under llama.cpp's default `--lazy-mode auto` it stays on disk and is read on demand, so it does not count towards the resident memory.
- `token_embd`, `output`, the attention and linear-attention projections (`attn_`, `ssm_`), the shared experts (`shexp`) and the PLE projections (`ple_`) are kept at Q8_0. The hyper-connection mixers (`hc_`), the fused linear-attention gate (`ssm_beta_alpha`) and the PLE depthwise convolution (`ple_conv1d`) stay at the BF16 source precision; `ssm_conv1d` is never quantized by llama.cpp.
- No imatrix calibration yet, so the routed experts simply take the base type of each quant.
- Needs a llama.cpp build with `qwen4_moe` support, merged in https://github.com/ggml-org/llama.cpp/pull/33626.
- This is a work-in-progress repo. The published conversion remains https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF until this one is validated.

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
