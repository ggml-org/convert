---
license: apache-2.0
pipeline_tag: automatic-speech-recognition
tags:
- gguf
- quantized
base_model:
- CohereLabs/cohere-transcribe-2.0-nano
---

# Cohere Transcribe 2.0 Nano

Run it in the Llama app: https://llama.app

Or from the terminal:

```bash
llama serve -hf __owner__/cohere-transcribe-2.0-nano-GGUF
```

### Source models
- https://huggingface.co/CohereLabs/cohere-transcribe-2.0-nano

### Notes
- 450M-parameter speech-to-text model for 14 languages, with verbatim or clean transcript modes. Use the `/v1/audio/transcriptions` endpoint of `llama-server`; the `language` field picks the language (empty for auto-detect).
- This is an encoder-decoder model: run it with the mmproj file from this repo.
- Word-level timestamps and forced alignment are not supported, the alignment and CTC heads are not converted.
- Requires a llama.cpp build that includes https://github.com/ggml-org/llama.cpp/pull/34034

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
