---
name: eval-moe-quants
description: Compare MoE expert quantization formats using tensor-isolation checks, fixed-activation replay, and paired perplexity/KL evaluation. Use when quantizing up, down, or both expert matrices and localizing quality changes.
---

# Evaluate MoE expert quantization

Use this workflow to compare a reference GGUF with variants that change only selected MoE expert tensors. The goal is to separate projection error, activated-hidden error, routed-branch error, final-module error, and end-to-end quality change.

## 1. Define the experiment

1. Choose a reference `R` and variants such as:
   - `U`: up experts use the new format, down experts remain at the reference format.
   - `D`: down experts use the new format, up experts remain at the reference format.
   - `UD`: both use the new format, if interaction analysis is needed.
2. Write down the exact target tensor names or a strict regular expression. Do not include shared experts, latent projections, routers, dense FFNs, embeddings, or output tensors unless they are explicitly part of the experiment.
3. Keep the source, quantization settings, backend, thread count, context, batch, corpus, and chunk count fixed across variants.
4. Put temporary manifests, logs, scripts, and large outputs in an ignored `tmp/` directory. Do not change tracked model or graph code for an evaluation-only experiment.

## 2. Inspect the GGUF and graph

Dump JSON metadata and inspect tensor names, types, shapes, and architecture parameters:

```bash
BIN=build/bin
PY=python3
SRC=/path/to/reference.gguf
ART=tmp/eval-moe-quants
mkdir -p "$ART"
"$PY" gguf-py/gguf/scripts/gguf_dump.py "$SRC" --json > "$ART/R.json"
```

Identify:

- Expert up/down tensor names and their expert dimension.
- Hidden, latent, and expert-FF dimensions.
- Router top-k, expert-weight normalization and scaling, shared-expert path, routed norm, and latent projections.
- The exact activation used by the graph. Do not assume plain ReLU or ReLU².
- Whether a tensor is shape-compatible with the requested quantization format. Use GGML `shape[0]` for the row length; check divisibility by the format block size.

For NemoChonk specifically, the verified activation is:

```text
phi(u) = [ReLU(16 * tanh(u / 16))]^2
```

The routed path is latent-down, router/top-k, up, `phi`, down, weighted expert sum, routed RMSNorm, and latent-up. The shared path is shared-up, `phi`, and shared-down; the final module output is shared plus latent-up of the routed output.

## 3. Generate pinned variants

Generate a complete tensor-type manifest for every variant from the source JSON. Pin every source type and change only the target entries. Generate manifests programmatically rather than editing a large list by hand.

Run a dry run first, using the architecture-appropriate default type and the same thread settings for every variant. `MXFP4_MOE` below is the NemoChonk example, not a universal default:

```bash
"$BIN/llama-quantize" --dry-run --pure --allow-requantize \
  --tensor-type-file "$ART/D.types" "$SRC" "$ART/D.gguf" MXFP4_MOE 16
```

Inspect the log for fallback warnings and unexpected conversions. Then generate each actual variant with the same options, changing only the manifest and output path:

```bash
"$BIN/llama-quantize" --pure --allow-requantize \
  --tensor-type-file "$ART/U.types" "$SRC" "$ART/U.gguf" MXFP4_MOE 16
"$BIN/llama-quantize" --pure --allow-requantize \
  --tensor-type-file "$ART/D.types" "$SRC" "$ART/D.gguf" MXFP4_MOE 16
```

Dump each output to JSON and compare it with the source. The changed set must equal the intended target set exactly, with no shape changes. Variants that change the same number of tensors of the same shapes should also have equal file sizes.

## 4. Verify tensor isolation

Perform both checks:

1. Metadata comparison: source and variant tensor names, shapes, and all non-target types must match exactly.
2. Byte comparison: hash every non-target tensor's raw data in the source and variant. Target tensors should be skipped; every other tensor must match.

Save the verification report. A metadata-only check is not sufficient because a quantizer can rewrite data while leaving metadata unchanged.

## 5. Run paired end-to-end evaluation

Use a fixed corpus, such as Wikitext-2. A bounded pilot is useful before a full-corpus run. Keep context, logical batch, physical ubatch, backend, threads, and warmup settings identical.

Save reference log-probabilities, then evaluate each variant against that same base:

```bash
COMMON="-f wikitext-2-raw/wiki.test.raw -c 128 -b 128 -ub 128 --chunks 128 -ngl 99 -t 16 -tb 16 --no-warmup"
"$BIN/llama-perplexity" -m "$SRC" $COMMON --save-all-logits "$ART/R.kld"
"$BIN/llama-perplexity" -m "$ART/U.gguf" $COMMON --kl-divergence --kl-divergence-base "$ART/R.kld"
"$BIN/llama-perplexity" -m "$ART/D.gguf" $COMMON --kl-divergence --kl-divergence-base "$ART/R.kld"
```

Also save U and D logits with `--save-all-logits` when token-aligned paired NLL or KL statistics are needed. The native logger reports mean PPL, mean log-PPL ratio versus the base, KL divergence, probability-change statistics, and same-top-p statistics.

Do not interpret the per-chunk rows in the KL log as independent samples: they are cumulative running statistics. For paired confidence intervals, use token-aligned saved logits and compute means per chunk, then take the standard error across chunk means.

The saved logits file contains a header, token IDs, and quantized log-probability records. Evaluate the second half of each context window. A logit at position `i` predicts `tokens[i + 1]`; preserve that alignment when computing NLL. Account for log-probability quantization when comparing token-aligned estimates with native aggregate values.

## 6. Replay fixed reference activations

Use this stage to localize errors before trusting an end-to-end ranking.

1. Export reference activations with a temporary eval-callback utility. Capture layer inputs, up outputs, activated hidden states, down outputs, weighted expert outputs, routed sum, router IDs and final weights, shared-path tensors, latent-up output, and final module output where the graph exposes them.
2. Graph callback names normally include the layer ID. For GGML matrix nodes, verify the source convention before exporting: in the NemoChonk path, `src[0]` is the weight and `src[1]` is the activation input.
3. `ggml_nbytes` can include stride padding. Pack the logical rows using `ggml_row_size` and the tensor's `nb` strides instead of writing the raw span directly.
4. Dequantize expert matrices with `gguf-py`. After dequantization, an up expert is normally `[expert_FF, latent]` and a down expert is `[latent, expert_FF]`. Use `W @ x` for a column vector or `x @ W.T` for a batch.
5. Freeze reference router IDs, normalized weights, and all non-target inputs. Replay each variant independently, including the shared path and final add.
6. First reproduce the reference intermediates from the GGUF weights. Investigate any mismatch before computing variant metrics. In the NemoChonk validation, reference relative errors around `1e-6` were expected.

Report relative L2 error, `||variant - reference||2 / ||reference||2`, for:

- Up projection and activated hidden states.
- Isolated down projection with the same reference hidden state.
- Down output after up-quantization coordination.
- Routed branch after expert weighting.
- Final MoE module output.

Keep UD metrics separate from single-variant metrics. Do not reuse a U-only or D-only number in the UD column unless the computation is identical by construction.

## 7. Analyze and report

Include:

- Exact target and non-target tensor verification results.
- Quantization logs and output metadata comparisons.
- Fixed-activation metrics by layer and global relative L2 summaries.
- Reference and variant PPL, NLL increase versus reference, KL divergence, and same-top-p.
- Paired U–D NLL and KL differences with chunk-level confidence intervals.
- Corpus, chunk count, context/batch settings, backend, and thread settings.
- A clear statement of which results are fixed-activation measurements and which are end-to-end measurements.

A positive `NLL(U) - NLL(D)` means D has lower NLL and is better in that pairwise comparison. Lower KL to the reference means closer output distributions. Do not infer end-to-end quality from projection error alone.

## Pitfalls

- Default quantization overrides can change non-target tensors; use a complete pinned manifest and `--pure`.
- A tensor can be shape-compatible only when its GGML row length satisfies the quantization block size.
- `src[0]`/`src[1]` roles and callback names must be verified for the actual graph operation.
- Raw tensor spans can contain stride padding; logical row packing is required.
- Shared-down or final-add callbacks may be absent when a bias callback is not emitted. Inspect unnamed graph nodes and their source weight names when final outputs are needed.
- Plain ReLU² is not a safe substitute for a clamped or architecture-specific activation.
- Native KL log rows are cumulative, not independent chunk samples.
- Saved logits are quantized and can differ slightly from native aggregate NLL/KL values.
- Large vocabularies make full logits dumps expensive; use bounded chunks for paired analysis and run full-corpus perplexity separately when needed.
- Validate the reference replay before interpreting variant errors; backend numerical differences can otherwise be mistaken for quantization error.

## Completion checklist

- [ ] Target set and all non-target tensors are explicitly defined.
- [ ] Dry runs and actual conversions used identical settings.
- [ ] Metadata and raw-byte isolation checks passed.
- [ ] Reference replay matched captured intermediates before variant metrics were trusted.
- [ ] End-to-end settings and corpus were identical for every variant.
- [ ] Native aggregates and token-aligned paired statistics were kept distinct.
- [ ] The final report includes reproducible commands, metrics, limitations, and artifact paths.
