---
title: "Core ML na prática: o que cabe no iPhone"
date: 2026-11-20T09:00:00-03:00
slug: "core-ml-na-pratica"
translationKey: coreml
description: "Limites reais de memória e latência rodando modelos no dispositivo."
tags: [ia, ios]
---

Rodar modelo no dispositivo muda o produto.

## Convertendo o modelo

```python
import coremltools as ct
mlmodel = ct.convert(model)
```

## Memória

Cuidado com picos.

## Latência

Meça no aparelho mais velho que você suporta.
