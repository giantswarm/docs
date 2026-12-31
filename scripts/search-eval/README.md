# Docs search relevance gate

The decision point for phase 1 of the self-hosted docs search. It measures how
often keyword search over the `/searchapi` gateway returns a correct page, and
compares that with Inkeep. Phase 1 is enough, and the plan stops, when keyword
search hits at least as often as Inkeep with p95 latency under the budget. Only
if it falls short does phase 2 (semantic search) get built.

## Run it

```sh
python3 run.py --queries queries.json
```

No dependencies beyond the Python standard library. It queries the production
`/searchapi` the way the widget does (a `Documentation` query plus a smaller
`Changes` query for release notes) and prints a Markdown report: a per-query
table, the top-k hit rate, the p95 latency, and, once Inkeep results are filled
in, a verdict.

## The query set

`queries.json` holds the queries. Each entry is:

```json
{"q": "how do I resize a cluster", "expect": ["/cluster-management"], "inkeep_hit": null}
```

- `q` is a real query. Use about 30 from real search behaviour, not invented ones.
- `expect` lists URL fragments. A result counts as a hit when any fragment is a
  substring of the result's URL, so keep them specific enough to mean the right
  page but not so exact they miss a valid anchor.
- `inkeep_hit` records how Inkeep did, filled in by hand (see below). `null`
  until judged.

Top of the file, `top_k` sets how many docs results count as the visible top
(the Changes group is always included), and `latency_budget_ms` sets the p95 budget.

## Judging Inkeep

Inkeep is still live on the production docs site, so compare against it there.
For each query, open the Inkeep search on <https://docs.giantswarm.io/>, run the
query, and set `inkeep_hit` to `true` if a correct page is in its top 5, `false`
if not. Re-run `run.py` and it prints the comparison and the verdict.

The query set and this script stay in the repo so the gate can be re-run after
any tuning or a model change.

Phase 2 model scoring lives in [`semantic/`](semantic/README.md). It reuses this
query set and these scoring rules.

## The three query sets

Phase 2 uses three query sets with the same format. Each has its own rule, so
keep them in separate files and pass the one you need with `--queries`.

| File | What it's for | Rule |
| --- | --- | --- |
| `queries.json` | The gate: real searches | No change may lose a query that keyword search answers |
| `queries-tuning.json` | Picking settings, like the fusion weight or the model | Run it as often as you like |
| `queries-heldout.json` | The phase 2 decision | Never tune on it. Run it once, with the model and settings already fixed |

If a held-out result makes you want to change a setting, change it on the
tuning set and say so where the result is reported.

## Measuring a change before it ships

`run.py` measures the deployed gateway, so it only tells you what ranking does
today. To measure a change to the gateway's ranking before deploying it, see
[`local/`](local/README.md). It runs these same query sets against a local
replica of the search stack: the OpenSearch image sitesearch runs, the gateway
with its field list swapped, and the real corpus indexed by the real indexer.

You cannot do this against production. The gateway builds its OpenSearch query
itself and takes no field list from the caller, because sitesearch runs
unauthenticated and holds the intranet index.
