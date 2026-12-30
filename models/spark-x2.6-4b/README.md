---
license: apache-2.0
pipeline_tag: text-generation
tags:
- gguf
- quantized
base_model:
- XHToken/Spark-X2.6-4B
---

# Spark-X2.6-4B

Run with https://llama.app

```bash
llama serve -hf __owner__/Spark-X2.6-4B-GGUF
```

### Source models
- https://huggingface.co/XHToken/Spark-X2.6-4B

### Notes
- Q8_0 and Q4_K_M use the same quantization as XHToken's own GGUFs: https://huggingface.co/XHToken/Spark-X2.6-4B-GGUF
- Thinking is controllable via `chat_template_kwargs` (`enable_thinking`, `reasoning_effort`): https://huggingface.co/XHToken/Spark-X2.6-4B-GGUF/blob/main/THINKING-BUDGET.md

> [!IMPORTANT]
> This model is automatically converted using https://github.com/ggml-org/convert
