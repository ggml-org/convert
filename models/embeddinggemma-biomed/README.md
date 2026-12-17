---
license: other
license_name: health-ai-developer-foundations
license_link: https://developers.google.com/health-ai-developer-foundations/terms
pipeline_tag: feature-extraction
tags:
- gguf
- quantized
- embedding
base_model:
- google/embeddinggemma-biomed
base_model_relation: quantized
---

# EmbeddingGemma for Biomedicine

Run with https://llama.app

```bash
llama serve -hf __owner__/embeddinggemma-biomed-GGUF
```

### Source models
- https://huggingface.co/google/embeddinggemma-biomed

### Files

| Quant | Size | Notes |
|---|---|---|
| BF16 | 558 MB | 16-bit precision |
| Q8_0 | 310 MB | Near-lossless (`>0.9996` cosine similarity vs. BF16) |
| mmproj (BF16, Q8_0) | 982 / 555 MB | Vision and audio encoders |

### Notes
- EmbeddingGemma for Biomedicine is a 740M multimodal biomedical embedding model (text, vision, and audio encoders) built on the bidirectional Gemma 4 / EmbeddingGemma 2 architecture.
- See the [Best Practices](https://huggingface.co/google/embeddinggemma-biomed#best-practices) section of the original model card for task instruction prefixes, Matryoshka truncation, and multimodal usage.

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
