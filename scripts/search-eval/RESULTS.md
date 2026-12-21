# Relevance gate result (2026-11-19)

**Verdict: PASS. Phase 1 keyword search is enough. Phase 2 (semantic search) is not built.**

## What was measured

The 32 top docs search queries from the last 30 days (`queries.json`), run against
the production `/searchapi` gateway the way the search widget does: a
`Documentation` query plus a smaller `Blog` query. A query counts as a hit when a
page that answers it appears in the top 5 shown.

- Top-5 hit rate: **29 of 32 (91%)**.
- p95 latency: about **176 ms**, under the 300 ms budget. This is a client-side
  round-trip, so it overstates server latency. The plan owner accepted it as enough.

The three misses are specific, not systemic:

- `Configure the cluster role identity for Workload Cluster`: the long title ranks
  the general cluster configuration page above the AWS account page that documents
  `AWSClusterRoleIdentity`.
- `app migratoin`: the misspelling keeps the App Platform to HelmRelease migration
  page out of the results.
- `karp`: the gateway does not prefix-match, so the truncated "karpenter" finds no
  page and the query returns nothing.

## Inkeep comparison

The planned side-by-side with Inkeep was not run. Inkeep search is only reachable
through its proprietary API behind the widget SDK, not a queryable endpoint like
`/searchapi`, so it could not be measured the same way. The gate was decided on the
absolute result instead: a 91% top-5 hit rate on real queries, with latency under
budget, is enough to drop Inkeep. `inkeep_hit` stays open in the query set for a
manual check if one is ever wanted.

## Next

- Phase 2 is not built.
- Cancel Inkeep (giantswarm/docs#3654) is unblocked once the search widget
  (giantswarm/docs#3651) ships.
- Re-run `python3 run.py` after any search tuning to confirm the hit rate holds.

---

# Reader phrasing on the pages search misses (2026-12-21)

**Verdict: the tuning set goes from 51 to 58 of 60. The gain is vocabulary the
pages were missing, not wording copied from the harness.**

## What was measured

Nine of the 60 tuning queries found no correct page in the top 5, and each had
a page that should have answered. The gateway searches `user_questions` at
boost 3, so that field is where a reader's wording belongs when the page never
uses it. Nineteen questions were added across those nine pages.

Measured with the local rig rather than against production, because the change
is content and production serves whatever is on `main`. The rig indexes the
real corpus with the real indexer and runs the real gateway, and its baseline
reproduces production exactly, which is what makes the rest of the table mean
anything.

| Set | Baseline | Wording one | Wording two |
| --- | --- | --- | --- |
| gate (32) | 30 | 30 | 30 |
| tuning (60) | 51 | 60 | **58** |
| held-out (32) | 19 | 19 | 19 |

## Why there are two wordings

The first wording scored 60 of 60, and several of its questions had come out as
near-paraphrases of the query that was failing. The query `which sysctl values
do you set on the nodes` had been answered with `Which sysctl values are set on
the cluster nodes?`. Nine of nine fixed, on exactly the nine queries that were
on screen while the questions were written, is the signature of fitting the
test rather than improving the search.

So twelve of the nineteen were reworded until no question echoed the shape of
the query it was meant to answer, keeping only the vocabulary the pages
genuinely lacked: sysctl, HTTPS, traces, Vault, conflicting, out of the box,
hostname, precedence, takes too long. Seven of the nine misses survived that,
which is the number worth reporting. The 60 is not.

The two sharpest cases survived. `the same setting is defined in two places,
which one wins` is now answered by `Which configuration level takes precedence
over the others?`, which shares no word with it but "configuration".

## The held-out set says nothing here, by construction

It did not move, and it could hardly have. Only 2 of its 32 queries expect any
of the nine pages, and the gate set covers none of them. A change to 9 pages
out of 4,448 has almost no surface there, so 19 of 32 is the expected result
whether this work was good or worthless. Its per-query output was not read, so
the set is still clean.

A held-out number that does not move usually means the harness was tuned. Here
it means the held-out set cannot see the change. Those are different, and the
difference is only legible because the overlap was counted.

## The two that did not survive

Both are content problems rather than phrasing, which the analysis on
giantswarm/docs#3715 had already suspected and this measurement confirms.

- `pods can't look up hostnames, change name resolution settings` leads with a
  symptom. The CoreDNS page is configuration, not diagnosis, and no DNS
  troubleshooting page exists. Wording a question to catch the symptom would
  put a promise on a page that does not keep it.
- `the helm install for my app gives up before it finishes, can I give it more
  time` wants the word "timeout", which the reader does not know yet. The page
  answers it perfectly once you do. Closing this needs the symptom vocabulary
  in the page, not another question in its front matter.

No further rewording was attempted on either. Iterating wording until a query
passes is the thing this measurement exists to prevent.

---

# Questions on the section landing pages (2026-12-21)

**Verdict: no change on any of the three query sets. One topic query of twelve
is fixed. The problem this was aimed at was mostly already solved by the title
boost.**

## What was measured

19 `_index.md` section landing pages had no `user_questions`. Two questions
each were added, describing what the section answers rather than what any
article under it does.

| Set | Baseline | Candidate |
| --- | --- | --- |
| gate (32) | 30 | 30 |
| tuning (60) | 58 | 58 |
| held-out (32) | 19 | 19 |

Identical throughout. The baseline is the merged state of the reader-phrasing
work above, and it reproduced at 58 before anything else was read.

Nothing moving is the important half of the answer: 38 questions on pages as
broad as "Overview" and "Tutorials" displaced nothing from any top 5. That was
the real risk and it did not happen.

## Why the sets cannot see this change, and what can

All three sets are task-shaped, and `run.py` matches an expected page by
substring, so a child page answering counts as a hit for its parent. Neither
property can answer what this work is for: whether a reader searching for a
section by name lands on the page that lays the section out.

`eval/topics.py` in the rig asks that directly, by exact url, for twelve topic
queries.

| | Before | After |
| --- | --- | --- |
| topics returning their own landing page | 11 of 12 | 12 of 12 |

The one fixed is `platform api`, where `/reference/platform-api/` had been
beaten by `/getting-started/access-to-platform-api/`.

## The premise was largely wrong

The issue says those pages "have nothing for the query to match except their
title". True, and the title turns out to be enough: the gateway boosts
`title^5` and a topic query is close to a page's title, which is why 11 of 12
worked with no questions at all.

Worth carrying into the remaining `user_questions` work: a page whose title
already matches how readers name the topic gains little from questions. The
gain is where the reader's word and the page's title differ, which is what the
reader-phrasing work above was about and this was not.

---

# Questions on the generated CRD reference pages (2026-12-21)

**Verdict: no change on the three query sets. Nothing became findable that
was not already. Four of the six field-list queries that already reached
their CRD page moved up, two of them from the bottom of the first page to
the top.**

## What was measured

The 16 generated CRD reference pages had no `user_questions` and could not be
given any by hand. crd-docs-generator v0.13.0 lets the generator config carry
them, so 32 were added there, two per resource.

| Set | Baseline | Candidate |
| --- | --- | --- |
| gate (32) | 30 | 30 |
| tuning (60) | 58 | 58 |
| held-out (32) | 19 | 19 |

Identical. None of the three sets asks a CRD question, so this is a check that
nothing was displaced rather than a measurement of the change. It is the check
that mattered most: the risk was schema references rising above tutorials on
task-shaped queries, and that did not happen.

## What the change actually did

`eval/crd-check.py` in the rig asks ten field-list queries by exact url. Nine
are deliberately worded unlike the questions that were added, because a query
that echoes its own answer tests string overlap rather than search. The tenth
echoes and is marked as such.

| Query | Baseline | Candidate |
| --- | --- | --- |
| catalog repositories field | 5 | 1 |
| release components list schema | 4 | 1 |
| mcpserver custom resource reference | 5 | 3 |
| silence matchers field | 3 | 2 |
| policy exception schema | 2 | 2 |
| rolebindingtemplate scope options | 1 | 1 |
| app CR spec reference | absent | absent |
| what properties does the App custom resource have | absent | absent |
| grafana organization custom resource fields | absent | absent |
| which fields can I set when deploying an app (echo) | absent | 3 |

Six of the nine non-echo queries reached the page before and the same six
reach it after. The only query that crossed into the top 5 is the one that
nearly quotes a question that was added, which proves little.

The rank movement is the real result, and it is attributable: the rig's
baseline reproduced production's ranks exactly, query for query, so the same
engine and the same corpus build sit on both sides of this table and only the
questions differ.

## Why the three stay absent

Each loses to a page whose title or url carries the query's words.
`what properties does the App custom resource have` loses to the CRD index
page rather than to the App page under it. That is the same pattern as a
landing page losing to an article in the work above, with the specificity
reversed, and it is a ranking problem rather than a content gap. No wording
of a question on the App page fixes it.

## On question wording

Written for the reader who wants a field list, not for the reader with a task.
Measured first: CRD pages already return at rank 1 for their own name, and
lose every task-shaped query to a tutorial or an overview page, where in five
of seven cases the page that beats them is the better answer. Questions that
chased those would have scored as wins on a harness and made search worse.
