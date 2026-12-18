---
license: other
license_name: mistral-5-ecosystem-open-weight-license
license_link: LICENSE.md
pipeline_tag: image-text-to-text
tags:
- gguf
- quantized
base_model:
- mistralai/NemoChonk-Flash-422B-A24B-Preview
---

# NemoChonk-Flash-422B-A24B-Preview

Run it in the Llama app: https://llama.app

Or from the terminal:

```bash
llama serve -hf __owner__/NemoChonk-Flash-422B-A24B-Preview-GGUF:MXFP4
```

### Source models
- https://huggingface.co/mistralai/NemoChonk-Flash-422B-A24B-Preview

### Notes
- 422.1B MoE (24.1B active), 92 layers, 512 routed + 1 shared expert in expert blocks, and 1 MTP layer.
- `MXFP4`: routed experts stay at MXFP4 and other quantizable tensors use Q8_0; small hyper-connection and indexer tensors remain BF16.
- `Q2_K`: routed up experts use Q2_K, while routed down experts stay at MXFP4; small non-expert tensors use Q8_0 and the same small tensors remain BF16.
- Includes a separate MXFP4 MTP sidecar for speculative decoding.
- Includes a Q8_0 mmproj for the vision encoder.
- The main model is split into shards; download all shards of a variant and pass the first one to `llama serve`.
- The Q2_K output does not use an imatrix.
- Requires [llama.cpp #35028](https://github.com/ggml-org/llama.cpp/pull/35028) and [llama.cpp #35052](https://github.com/ggml-org/llama.cpp/pull/35052).

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
