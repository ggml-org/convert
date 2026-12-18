---
license: other
license_name: mistral-5-ecosystem-open-weight-license
license_link: LICENSE.md
pipeline_tag: image-text-to-text
base_model: mistralai/NemoChonk-Nano-95B-A7B-Preview
tags:
- gguf
---

# Mistral 5 Nano Preview

GGUF conversion of [NemoChonk Nano 95B-A7B](https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview).

```bash
llama-server -hf __owner__/NemoChonk-Nano-95B-A7B-Preview-GGUF
```

The main model and the optional `mtp-` draft model retain the original MXFP4 expert weights.
Use the BF16 `mmproj-` file for image input.

Requires [llama.cpp #35028](https://github.com/ggml-org/llama.cpp/pull/35028) or later.

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
