---
license: apache-2.0
pipeline_tag: text-to-speech
tags:
- gguf
- quantized
base_model:
- gradium/phonon-31m-en
---

# phonon-31m-en

Run it from the terminal:

```bash
llama-tts -hf __owner__/phonon-31m-en-GGUF -p "Hello from Phonon." --tts-voice default --output out.wav
```

Or with the server, using the `/tts` endpoint:

```bash
llama serve -hf __owner__/phonon-31m-en-GGUF
```

### Source models
- https://huggingface.co/gradium/phonon-31m-en

### Notes
- Phonon is a 31M-parameter English TTS model built on Pocket TTS. Use `--tts-voice` to select a voice; this conversion ships the `default` voice from the source repo.
- Voice cloning (`--tts-speaker-file`) is not supported. The text is not normalized, write numbers, dates and symbols as words.
- The mmproj holds the flow head and the Mimi decoder; both files are required.
- For more voices, place `voices/<name>.safetensors` from https://huggingface.co/gradium/phonon-voices next to the weights before conversion.
- Requires a llama.cpp build that includes https://github.com/ggml-org/llama.cpp/pull/34439

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
