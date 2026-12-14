---
license: apache-2.0
pipeline_tag: image-text-to-text
tags:
- gguf
- quantized
- decision-model
base_model:
- Cloudflare/clef-2
---

# Clef-2

Run it in the Llama app: https://llama.app

Or from the terminal:

```bash
llama serve -hf __owner__/Clef-2-GGUF
```

This is a decision model, to be used via `/v1/systemone` API. Requires https://github.com/ggml-org/llama.cpp/pull/34533

### Source models
- https://huggingface.co/Cloudflare/clef-2

### Notes
- Clef-2 pairs a Qwen4 MoE backbone with a joint decision head and a vision projector; run it with the mmproj file from this repo.
- The checkpoint ships no `tokenizer.json`, the tokenizer files are copied from `Qwen/Qwen4-35B-A3B` during conversion.
- The Q4_K_M quantization keeps hyper-connections, SSM betas and the PLE conv at BF16, and the decision head at Q8_0.

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
