---
title: "Modularizing a banking app without stopping the team"
date: 2026-12-01T09:00:00-03:00
slug: "modularizing-banking-app"
translationKey: modular
description: "How we split a 400k-line app into modules without freezing delivery."
tags: [swift, architecture]
featured: true
---

When the app passed 400k lines, incremental builds became the whole team's bottleneck.

## Measure first

```swift {title="Package.swift"}
let package = Package(name: "CreditKit")
```

## The cut

Incremental builds went from 90s to 6s.
