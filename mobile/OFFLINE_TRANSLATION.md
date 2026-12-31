# Offline neural translation for Žavërk

## Goal

Provide fully offline Persian ↔ English translation with neural machine translation (NMT), while keeping the existing Persian/English ↔ Žavërk dictionary and language rules separate. No user text may be sent to a remote translation service.

## Current application behavior

- Persian ↔ Žavërk and English ↔ Žavërk use the local Žavërk lexicon.
- Persian ↔ English currently calls MyMemory from `main.dart`, with a small local dictionary fallback.
- The online path must not be removed until both offline directions pass the acceptance tests below.

## Candidate model strategy

### Preferred footprint: two direction-specific Marian models

- Persian → English candidate: [Neurora/opus-tatoeba-fas-eng](https://huggingface.co/Neurora/opus-tatoeba-fas-eng). The model card reports Apache-2.0 and Tatoeba BLEU 38.2 for Farsi → English (BLEU 18.5 on TICO-19). It is a 0.1B-parameter F16 model; it still needs an Android-compatible ONNX export and INT8 quantization.
- English → Persian candidate: [omid1989ahmadi/marian-en-fa](https://huggingface.co/omid1989ahmadi/marian-en-fa). The model card reports MIT. Its `onnx-int8` directory is about 128 MB and includes encoder/decoder ONNX files and tokenizer assets.

These are candidates, not yet an approved production pair. The models use direction-specific tokenizers and must be integrated and tested independently. The Farsi → English model's published benchmark is not a guarantee of quality on arbitrary conversational text.

### Single-model fallback: SMaLL-100

[casawolice/small100-onnx](https://huggingface.co/casawolice/small100-onnx) is an MIT-licensed INT8 ONNX model supporting both `fa` and `en`. Its deployment files total about 609 MB. The repository includes a Flutter/Dart implementation described as production-verified. It is a useful fallback if the direction-specific pair cannot be integrated reliably, but Persian-specific quality and device performance still need testing.

## Runtime

Use ONNX Runtime on-device. The SMaLL-100 Flutter reference demonstrates the encoder + autoregressive decoder + KV-cache flow and a pure-Dart BPE tokenizer. Before choosing a Flutter ONNX package/version, verify Android ABI support, 16 KB page-size compatibility, and the app's minimum Flutter/Dart SDK.

Model files should be fetched at build time from pinned revisions and verified with SHA-256 checksums. Do not commit hundreds of megabytes of binary model weights to Git history. For the requested APK-bundled mode, package the selected weights as app assets; the installed APK will grow by approximately the model payload size.

## Acceptance criteria before removing MyMemory

1. Both Persian → English and English → Persian work with airplane mode enabled.
2. No translation request is sent to any remote host; remove MyMemory networking and its privacy disclosure only after offline inference is active.
3. Persian normalization handles Arabic Yeh/Kaf variants, ZWNJ, punctuation, digits, and mixed Persian/Latin text.
4. Sentence-level tests cover questions, negation, tense, pronouns, idioms, multi-sentence paragraphs, and unknown names.
5. Compare outputs against a held-out Persian ↔ English evaluation set; manually review meaning preservation, omissions, hallucinations, and fluency.
6. Run on a physical low/mid-range Android device. Record cold-start time, warm translation latency, peak memory, and APK size.
7. Keep the Žavërk lexicon/rules as a separate language feature; do not route Žavërk through a generic translation model.

## Current status

This branch records the model/runtime decision and validation requirements only. The app behavior is unchanged; MyMemory remains active until a model is bundled, tested, and both directions work offline.
