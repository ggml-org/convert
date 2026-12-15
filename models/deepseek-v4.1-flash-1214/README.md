---
license: mit
pipeline_tag: image-text-to-text
tags:
- gguf
- quantized
base_model:
- deepseek-ai/DeepSeek-V4.1-Flash-1214
---

# DeepSeek-V4.1-Flash-1214

Run it in the Llama app: https://llama.app

Or from the terminal:

```bash
llama serve -hf __owner__/DeepSeek-V4.1-Flash-1214-GGUF
```

### Source models
- https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214

### Notes
- Includes a Q8_0 mmproj for the vision encoder.
- The Q2_K quantization keeps the routed down experts in MXFP4.
- The Q2_K_S quantization converts the routed down experts to Q2_K.
- The tensors that are FP8 in the source (the Engram KV/PLE tables, the attention projections, the indexer Q_B, the shared experts, and the MTP main projection in the DSpark sidecar) are kept at F8_E4M3, matching the source precision.
- The Q2 models do not use an imatrix calibration.

### TODOs
- add info

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
