---
license: cc-by-nc-4.0
pipeline_tag: text-to-speech
tags:
- gguf
- quantized
base_model:
- software-mansion/Reverb-TTS
---

# Reverb-TTS

Run it from the terminal:

```bash
llama-tts -hf __owner__/Reverb-TTS-GGUF -p "Hello! This is a preset voice speaking." --tts-voice en_female_narrator --output out.wav
```

Voice cloning:

```bash
llama-tts -hf __owner__/Reverb-TTS-GGUF \
    --tts-speaker-file reference.wav --tts-speaker-text "The exact transcript of the reference recording." \
    -p "Hello, this is my cloned voice." --output out.wav
```

Or with the server, using the `/tts` endpoint:

```bash
llama serve -hf __owner__/Reverb-TTS-GGUF
```

### Source models
- https://huggingface.co/software-mansion/Reverb-TTS

### Notes
- Reverb is a pruned OmniVoice with a 0.3B Qwen3 backbone and 8 codebooks of the Higgs Audio v2 codec. Text must be in spoken form, write numbers, dates and units as words.
- `--tts-voice` selects one of 16 preset voices; `--tts-lang` sets the text language (`de`, `en`, `es`, `fr`, `it`, `pl`, `pt`). `llama-server` also accepts `speed` and `flow_steps`.
- The mmproj holds the codec decoder and the codec encoder used for voice cloning; both files are required.
- The weights are non-commercial (CC BY-NC 4.0). https://github.com/ggml-org/llama.cpp/pull/34638

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
