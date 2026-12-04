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
llama serve -hf __owner__/Qwen4-35B-A3B-GGUF
```

### Source models
- https://huggingface.co/Qwen/Qwen4-35B-A3B

### Notes
- 35B MoE (3B active) with 256 routed + 1 shared expert per layer, and 1 MTP layer.
- `Q8_0` and `Q4_K_M`, without an imatrix; the 20B PLE n-gram table is at IQ4_NL.
- `Q2_K`: the routed gate/up experts are at Q2_K, the routed down experts stay at Q4_K.
- The gate/up expert tensors of `Q2_K` are calibrated with the imatrix from https://huggingface.co/pcuenq/qwen4-imatrix
- Small non-expert tensors (embeddings, attention, shared experts, PLE) are kept at Q8_0, the hyper-connections at BF16.
- The PLE n-gram table is lazy-loaded from disk under the default `--lazy-mode auto`, so it is not resident in RAM.
- Includes a Q8_0 mmproj for the vision encoder and MTP sidecars (BF16 / Q8_0 / Q4_0) for speculative decoding.
- Requires a llama.cpp build with `qwen4_moe` support: https://github.com/ggml-org/llama.cpp/pull/33626

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
