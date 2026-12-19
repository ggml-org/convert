---
license: other
license_name: mistral-5-ecosystem-open-weight-license
license_link: LICENSE.md
pipeline_tag: image-text-to-text
tags:
- gguf
- quantized
base_model:
- mistralai/NemoChonk-Nano-95B-A7B-Preview
---

# NemoChonk-Nano-95B-A7B-Preview

Run it in the Llama app: https://llama.app

Or from the terminal:

```bash
llama serve -hf __owner__/NemoChonk-Nano-95B-A7B-Preview-GGUF:MXFP4
```

### Source models
- https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview

### Notes
- 95.2B MoE (6.7B active), 512 routed + 1 shared expert per layer, and 1 MTP layer.
- `MXFP4`: routed experts stay at MXFP4 and other quantizable tensors use Q8_0.
- `Q2_K`: routed down experts use Q2_K, while routed up experts stay at MXFP4; small non-expert tensors use Q8_0.
- Includes a separate MXFP4 MTP sidecar for speculative decoding.
- Includes a Q8_0 mmproj for the vision encoder.
- The Q2_K output does not use an imatrix.
- Requires [llama.cpp #35028](https://github.com/ggml-org/llama.cpp/pull/35028) and [llama.cpp #35052](https://github.com/ggml-org/llama.cpp/pull/35052).

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
