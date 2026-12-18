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
llama-server -hf __owner__/NemoChonk-Nano-95B-A7B-Preview-GGUF:MXFP4 --spec-type draft-mtp
```

Both variants include the MTP head. Omit `--spec-type draft-mtp` to disable speculative decoding.

The MXFP4 model retains the original MXFP4 expert weights.
The smaller `IQ2_M` variant requantizes the routed experts using an importance matrix
computed from [groups_merged.txt](https://huggingface.co/datasets/froggeric/imatrix/blob/4cb52cf0af4ba963fca22a083efac534d13b873d/groups_merged.txt).
The MTP experts stay in MXFP4. Other quantizable weights use Q8_0.

Use the BF16 `mmproj-` file for image input.

Built-in MTP requires [llama.cpp #35052](https://github.com/ggml-org/llama.cpp/pull/35052).

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
