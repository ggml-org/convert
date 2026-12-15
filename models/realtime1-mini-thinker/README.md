---
license: other
license_name: fish-audio-community-license-1.1
license_link: https://huggingface.co/fishaudio/realtime1-mini-thinker/blob/main/LICENSE
pipeline_tag: audio-text-to-text
tags:
- gguf
- quantized
base_model:
- fishaudio/realtime1-mini-thinker
---

# Fish Audio Realtime1-Mini-Thinker

Run it with the server:

```bash
llama-server -hf __owner__/Realtime1-Mini-Thinker-GGUF
```

### Source models
- https://huggingface.co/fishaudio/realtime1-mini-thinker

### Notes
- 35B total / 3B active MoE thinker: streaming audio in, text out. Use the `/v1/realtime` WebSocket endpoint of `llama-server` with PCM16 mono audio at 16 kHz; audio is encoded in 1-second blocks.
- It has no audio output. The companion turn detector (`fishaudio/realtime1-mini-atd`) and a streaming TTS model are separate; a follow-up upstream PR will wire TTS output.
- The `mtp-*.gguf` files hold the 1-layer MTP head for speculative decoding, kept out of the main model with `--no-mtp`.
- Q4_K_M keeps output, shared expert, attention and SSM tensors at Q8_0. The mmproj holds the causal audio tower; use it together with the main model.
- Requires a llama.cpp build that includes https://github.com/ggml-org/llama.cpp/pull/34738
- The weights use the Fish Audio Community License 1.1, which restricts hosted services and commercial use above a revenue threshold; see the license link.

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
