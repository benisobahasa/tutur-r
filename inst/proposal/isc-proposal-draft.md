# Paired evaluation of LLM behaviour across language variants in R

Draft for the R Consortium ISC. Transfer into the official template and fill the [brackets].

## Signatories
Project lead: [full name, affiliation, relevant experience]. Contributors and people consulted: [names].

## The problem
R users increasingly build and audit tools on large language models. The same request can be phrased in another language, dialect, register or wording, and behaviour may change. Testing this needs a paired design, repeated sampling and uncertainty by item. R has evaluation frameworks such as vitals, but [confirm after review and discussion with maintainers] no focused tool for this paired analysis.

## The proposal
`tuturr` takes yes/no outcomes from any source and provides pair diagnostics, paired effect estimates, item bootstrap intervals, McNemar tests with multiplicity correction, noise-adjusted instability and sample size planning. A working base R prototype exists.

Minimum viable product: the above on CRAN, with a vitals adapter and two tutorials.
Assumptions: outcomes are labelled reliably and variants are checked by speakers.
Dependencies: base R; vitals optional.
Out of scope: model hosting, dashboards, training classifiers.

## Project plan (12 weeks)
1. Weeks 1-3: API review with users and vitals maintainers; vitals adapter.
2. Weeks 4-6: agreement measures; verification of statistics by simulation.
3. Weeks 7-9: Javanese case study and one comparison language, speaker validated.
4. Weeks 10-12: tutorials, external testing, CRAN submission.

## Budget (USD 5,000)
Development 2,000; statistical verification 900; linguistic validation 1,000; documentation 600; external testing 500.

## Success
CRAN submission; two validated example datasets; three external testers; interval coverage checked by simulation.

## Risks
Overlap with existing tools (consult early); weak meaning equivalence (speaker review); small samples (power planning).
