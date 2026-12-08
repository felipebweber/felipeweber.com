---
title: "Modularizando um app bancário sem parar o time"
date: 2026-12-01T09:00:00-03:00
slug: "modularizando-app-bancario"
translationKey: modular
description: "Como quebramos um app de 400 mil linhas em módulos sem congelar entregas."
tags: [swift, arquitetura]
featured: true
---

Quando o app passou de 400 mil linhas, o build incremental virou o gargalo do time inteiro.

## Medindo antes de mexer

O primeiro passo foi medir onde o tempo realmente ia.

```swift {title="Package.swift"}
let package = Package(
  name: "CreditKit",
  targets: [.target(name: "CreditKit", dependencies: ["CoreNetworking", "DesignSystem", "Analytics", "FeatureFlags"], path: "Sources/CreditKit")]
)
```

### Os números

| Módulo | Linhas | Build limpo | Incremental | Testes | Dono |
|---|---|---|---|---|---|
| CreditKit | 42.000 | 38s | 4s | 312 | Crédito |
| TokenKit | 18.500 | 21s | 2s | 140 | Segurança |

## O corte

![Diagrama de módulos](/fixtures/sample.png)

> Módulo bom é módulo que você consegue apagar.

### Resultado

O build incremental caiu de 90s para 6s.
