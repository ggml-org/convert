---
license: apache-2.0
pipeline_tag: text-classification
tags:
- gguf
- quantized
- decision-model
base_model:
- nvidia/NVIDIA-Nemotron-3.5-Decision-8B-BF16
---

# NVIDIA Nemotron 3.5 Decision 8B

Run it in the Llama app: https://llama.app

Or from the terminal:

```bash
llama serve -hf __owner__/NVIDIA-Nemotron-3.5-Decision-8B-GGUF
```

This is a decision model, to be used via `/v1/systemone` API. See https://github.com/ggml-org/llama.cpp/pull/29818

### Source models
- https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Decision-8B-BF16
- https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Decision-8B-NVFP4

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
