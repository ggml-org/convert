---
license: apache-2.0
pipeline_tag: text-generation
tags:
- gguf
- quantized
base_model:
- RecursiveSI/flint-v1.1
---

# Flint-v1.1

Run it in the Llama app: https://llama.app

Or from the terminal:

```bash
llama serve -hf __owner__/Flint-v1.1-GGUF
```

### Source models
- https://huggingface.co/RecursiveSI/flint-v1.1
- https://huggingface.co/RecursiveSI/flint-v1.1-nvfp4

### Notes
- Ships `BF16`, `Q8_0`, `Q4_K_M` and `NVFP4`.
- 39.8B MoE (~2.5B active), 49 layers (2 dense + 47 MoE), 256 routed experts with 6 active per token plus a shared expert, 262K context.
- In `Q4_K_M` the small non-expert tensors (embeddings, attention, shared expert) are kept at Q8_0.
- `NVFP4` passes through the native NVFP4 weights from `RecursiveSI/flint-v1.1-nvfp4` with `token_embd.weight` quantized to Q8_0.
- Text-only source: no mmproj, MTP or DFlash sidecars.
- Requires a llama.cpp build with Flint support: https://github.com/ggml-org/llama.cpp/pull/30928

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
