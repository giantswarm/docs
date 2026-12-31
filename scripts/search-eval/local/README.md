# Measuring a ranking change locally

`run.py` in the parent directory measures the production gateway. This runs the
same query sets against a local replica of the whole search stack, so you can
measure a change to the gateway's ranking before it goes anywhere near a
cluster.

You need this because the gateway will not let you ask the question any other
way. `search.js` builds the OpenSearch query itself and takes no field list
from the caller, deliberately: sitesearch runs unauthenticated and holds the
confidential intranet index, so a caller-supplied query body could read indices
it has no business reading. There is therefore no request you can send
production that answers "what would a different weighting return".

## What it builds

- the OpenSearch image sitesearch runs
- the gateway, built from a docs-proxy checkout, with `search.js` mounted so
  the field list can change without rebuilding the image
- the indexer image, with the same environment as the production CronJobs,
  indexing the real `giantswarm/docs` and `giantswarm/handbook`
- `run.py` and the query sets from the parent directory, unchanged apart from
  each set's `endpoint`

The corpus has to be the real one. A score in OpenSearch depends on the term
statistics of the whole index, so the gateway's handful of test fixtures cannot
stand in for 4,700 real pages. A weighting tuned against fixtures would mean
nothing.

## Run it

Docker has to be running. The first run pulls images and indexes both
repositories, which takes a few minutes. The OpenSearch volume persists, so
later runs reuse the index.

```sh
./sweep.sh
```

With no arguments it runs the baseline alone, which is the gateway's own field
list, read out of the checkout. Each further argument is a replacement field
list:

```sh
./sweep.sh "'title^5', 'title.prefix^2', 'headings^2', 'description^2', 'body', 'text'"
```

Set `DOCS_PROXY_REF` to build the gateway from a branch rather than `main`,
when the change you are measuring also touches `search.js` itself.

## Read the baseline first

The baseline has to reproduce the numbers production scores:

| Query set | Expected |
| --- | --- |
| `queries.json` (gate) | 30 of 32 |
| `queries-tuning.json` | 51 of 60 |
| `queries-heldout.json` | 19 of 32 |

If it does not, the replica does not match production and no candidate number
from it counts. Fix that before reading anything else.

## The query sets keep their rules

They are the rules in the parent `README.md` and this does not relax them.
`queries-tuning.json` is where a change is tried, as often as you like.
`queries.json` is the gate, and nothing may drop out of the top 5 that keyword
search answers today. `queries-heldout.json` is the number that counts: run it
once, with the change already fixed. `sweep.sh` runs it on the baseline only,
and never on a candidate, on purpose.

## Diff the reports, not just the hit rates

A hit rate hides most of what a ranking change does. It only moves when a query
crosses in or out of the top 5, and a change can reorder every result without
moving it at all. The per-query reports in `results/` carry the top result for
each query, so diff two of them:

```sh
diff results/baseline--queries-tuning.json.md results/candidate1--queries-tuning.json.md
```

The first time this was used, that diff was the entire finding. See below.

## What it does not measure

Latency. `run.py` reports p95, but it is timing a container on a laptop over a
Docker network, which says nothing about the 300 ms production budget. Confirm
that against the deployed gateway.

It also lifts the gateway's rate limit, from 5 requests a second to a number
the eval cannot reach. The eval fires several hundred requests back to back
from one address and would otherwise be throttled into errors, which `run.py`
drops from the denominator rather than reporting. The limit has no bearing on
ranking. Nothing else about the gateway is changed, and the baseline
`search.js` is generated from the checkout's own field list, so it is identical
to what the gateway ships.

The blog index is created empty, because that corpus comes from Hubspot and
cannot be rebuilt here. Term statistics are per shard, so an empty index moves
no score in docs or handbook.

## Worked example: weighing a page's headings

The first use of this rig was
[docs-proxy#378](https://github.com/giantswarm/docs-proxy/issues/378), which
proposed adding a page's own headings to the fields search looks at. The
indexer had started storing them, and the idea was that a heading says what a
section is about.

Measured at `headings^1`, `^1.5`, `^2` and `^3` across 92 queries, it moved
nothing. Not one query changed between hit and miss on either set. It changed
exactly two results, both at position one, and the clearer of the two was worse:
a general introduction page took first place from a specific networking page.

Two things cancelled the idea out, and both are worth knowing before proposing
a similar change. The query uses `multi_match` with `best_fields`, which scores
a document by its best single field rather than by a sum, and heading text is
already part of `body`, so for most pages the new field never becomes the
winning field. Where it did win, it won for the wrong reason: `headings` is a
very short field and BM25 divides by field length, so the same term match
scores higher there than in a long body. Boosting it lifts pages that merely
mention a term in a heading above pages the term is about.

The change was not made. The measurement took one afternoon and is the only
reason anyone knows.
