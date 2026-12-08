---
title: "Core ML in practice: what fits on an iPhone"
date: 2026-11-20T09:00:00-03:00
slug: "core-ml-in-practice"
translationKey: coreml
description: "Real memory and latency limits when running models on device."
tags: [ai, ios]
---

Running a model on device changes the product.

## Converting

```python
import coremltools as ct
```

## Latency

Measure on the oldest device you support.
