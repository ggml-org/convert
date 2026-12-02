---
license: other
license_name: amazon-ergo-open-weight-license
license_link: https://huggingface.co/Amazon-FMR/Ergo/blob/main/LICENSE.md
pipeline_tag: text-generation
tags:
- gguf
- quantized
base_model:
- Amazon-FMR/Ergo-bf16
---

# Ergo

Run it in the Llama app: https://llama.app

Or from the terminal:

```bash
llama serve -hf __owner__/Ergo-GGUF
```

### Source models
- https://huggingface.co/Amazon-FMR/Ergo

### Notes
- 1.1T total parameters, 55B active per token, 1M context window.
- This GGUF is converted from the MXFP4 release: the routed experts stay MXFP4 and the rest of the tensors are BF16/F32. It is not a BF16 model.
- The GGUF is split into ~100 GB shards because it is ~622 GB in total. llama.cpp loads them automatically from the `-00001-of-000NN` file names; pass only the first shard if you use `-m`.
- Requires a llama.cpp build that includes https://github.com/ggml-org/llama.cpp/pull/33485
- Converted with `convert_hf_to_gguf.py --remote`: the weights are streamed from the Hub, so the recipe needs no local copy of the 626 GB source.

> [!NOTE]
> The weights are released under the Amazon Ergo Open-Weights License, which restricts some Model-as-a-Service uses, see the license.

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
