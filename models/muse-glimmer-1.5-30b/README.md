---
license: apache-2.0
pipeline_tag: image-text-to-text
tags:
- gguf
- quantized
base_model:
- meta-models/Muse-Glimmer-1.5-30B
- meta-models/Muse-Glimmer-1.5-30B-assistant
---

# Muse Glimmer 1.5 30B

Run the model with image and video support using [llama.cpp #35153](https://github.com/ggml-org/llama.cpp/pull/35153) or later:

```bash
llama-server -hf __owner__/Muse-Glimmer-1.5-30B-GGUF:Q4_K_M
```

Add `--spec-type draft-dflash2` to download and use the DFlash-2 assistant for speculative decoding.

| Component | Files | Quantizations |
|---|---|---|
| [Main model](https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B) | `Muse-Glimmer-1.5-30B-*` | BF16, Q8_0, Q4_K_M |
| Image and video projector | `mmproj-*` | BF16, Q8_0 |
| [DFlash-2 assistant](https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B-assistant) | `dflash-*` | BF16, Q8_0, Q4_0 |

The Q4_K_M conversion keeps the token embeddings, output and attention weights at Q8_0.
Use the 1.5 projector for this model. The original Glimmer projector uses a different image position encoding.

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
