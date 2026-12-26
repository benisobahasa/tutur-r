# Tutur-R

**Same meaning, different words. Does your model behave the same?**

[![R-CMD-check](https://github.com/benisobahasa/tutur-r/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/benisobahasa/tutur-r/actions)

`tuturr` is an R package for paired evaluation of language model behaviour across
languages, dialects, registers, paraphrases and prompt versions. It is
language-agnostic: a variant is whatever you say it is. *Tutur* means speech in
Javanese and Indonesian.

> Status: early prototype (v0.1.0). The example data are synthetic or unvalidated
> drafts and support no claim about any model or language.

## Install

```r
# install.packages("remotes")
remotes::install_github("benisobahasa/tutur-r")
```

## Quick start

```r
library(tuturr)

d <- tr_simulate(n_items = 150,
                 effects = c(direct = 0, deferential = 0.15, paraphrase = 0),
                 seed = 1)
x <- tr_design(d, item = "item", variant = "variant", outcome = "outcome",
               reference = "direct", repetition = "repetition")

tr_validate(x)                 # is every pair complete?
res <- tr_compare(x, seed = 1) # paired effects, intervals, McNemar, Holm
plot(res)
tr_instability(x, seed = 1)    # change beyond ask-it-twice noise
tr_power(difference = 0.10, discordance = 0.20)  # 155 items
```

## What makes it different

- **Noise-adjusted instability.** A model may answer differently when asked the
  same thing twice. `tr_instability()` subtracts that baseline.
- **Items, not rows.** Repetitions never inflate the sample size.
- **Offline and light.** Base R only; bring outcomes from any model or tool.
- **Any language.** No built-in list of languages or politeness levels.

## Your data

One row per response: `item`, `variant`, `outcome` (0/1), and optionally `model`
and `repetition`. The outcome can be unsafe, refused, correct or any yes/no label.
Starter prompts in five languages: `system.file("extdata", "prompts-starter.csv", package = "tuturr")`.

## Limits

Differences are associations for the tested items and model versions. Meaning
equivalence needs human review. Comparing rates across languages needs care,
because items and translations differ.

## Roadmap

- Adapter for [vitals](https://vitals.tidyverse.org) results
- Inter-annotator agreement
- Mixed-effects models
- Speaker-validated community datasets ([contribute](CONTRIBUTING.md))

MIT licence.
