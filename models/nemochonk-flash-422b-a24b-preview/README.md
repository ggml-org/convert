---
license: other
license_name: mistral-5-ecosystem-open-weight-license
license_link: LICENSE.md
pipeline_tag: image-text-to-text
base_model: mistralai/NemoChonk-Flash-422B-A24B-Preview
tags:
- gguf
---

# Mistral 5 Flash Preview

GGUF conversion of [NemoChonk Flash 422B-A24B](https://huggingface.co/mistralai/NemoChonk-Flash-422B-A24B-Preview).

```bash
llama-server -hf __owner__/NemoChonk-Flash-422B-A24B-Preview-GGUF
```

The main model and the optional `mtp-` draft model retain the original MXFP4 expert weights.
For local use, download all main model shards and pass the first one to `-m`.
Use the BF16 `mmproj-` file for image input.

Requires [llama.cpp #35028](https://github.com/ggml-org/llama.cpp/pull/35028) or later.

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
