#!/bin/bash
# Runs the query sets in the parent directory against a local replica of the
# search stack, so a change to the gateway's field list can be measured
# before it is deployed.
#
# With no arguments it runs the baseline alone: the field list exactly as the
# gateway has it. That run has to reproduce the numbers production scores, or
# the replica does not match production and nothing measured against it counts.
#
# Each further argument is a replacement field list, measured in turn.
#
#   ./sweep.sh
#   ./sweep.sh "'title^5', 'title.prefix^2', 'headings^2', 'body', 'text'"
#
# DOCS_PROXY_REF picks the docs-proxy checkout to build the gateway from,
# main by default. Point it at a branch to measure a change that also touches
# search.js itself.
set -euo pipefail
cd "$(dirname "$0")"

DOCS_PROXY_REF="${DOCS_PROXY_REF:-main}"
COMPOSE="docker compose -p docs-search-eval -f compose.yaml"

mkdir -p build work results

if [ ! -d proxy ]; then
    echo "== fetching docs-proxy at ${DOCS_PROXY_REF} =="
    mkdir -p proxy
    curl -fsSL "https://codeload.github.com/giantswarm/docs-proxy/tar.gz/refs/heads/${DOCS_PROXY_REF}" \
        | tar xz --strip-components=1 -C proxy
fi

# The gateway's own field list is the baseline. Reading it from the checkout
# rather than repeating it here keeps the two from drifting apart.
BASE_FIELDS=$(sed -n "s/^    const fields = \[\(.*\)\];$/\1/p" proxy/search.js)
[ -n "$BASE_FIELDS" ] || { echo "FAIL: no field list found in proxy/search.js" >&2; exit 1; }
echo "baseline field list: $BASE_FIELDS"

# A GitHub token lifts the API rate limit the indexer hits. Public
# repositories work without one, just more slowly.
if [ -z "${GITHUB_TOKEN:-}" ] && command -v gh >/dev/null 2>&1; then
    GITHUB_TOKEN=$(gh auth token 2>/dev/null || true)
    export GITHUB_TOKEN
fi

# $1 is a field list. Writes the gateway configuration the next run uses.
configure() {
    sed "s|    const fields = \[.*\];|    const fields = [$1];|" proxy/search.js > build/search.js
    grep -qF "const fields = [$1];" build/search.js || {
        echo "FAIL: could not rewrite the field list in search.js" >&2
        exit 1
    }
    # The gateway limits /searchapi to 5 requests a second per client. The
    # eval fires several hundred back to back from one address and would be
    # throttled into errors, which run.py drops from the denominator rather
    # than reporting. The limit has no bearing on ranking, so it is lifted
    # here and nothing else about the gateway is changed.
    sed 's|rate=5r/s|rate=10000r/s|' proxy/nginx.conf > build/nginx.conf
    $COMPOSE up -d --force-recreate docs-proxy >/dev/null
    sleep 3
}

# $1 label, $2 query set.
evaluate() {
    local out="results/$1--$2.md"
    sed 's|"endpoint": "https://docs.giantswarm.io/searchapi/"|"endpoint": "http://docs-proxy:8000/searchapi/"|' \
        "../$2" > "work/$2"
    $COMPOSE run --rm -T eval python3 -I -B run.py --queries "$2" > "$out"
    printf '  %-12s %-22s %s\n' "$1" "$2" \
        "$(grep -o 'hit rate: \*\*[0-9]*%\*\* ([0-9]*/[0-9]*)' "$out" | head -1 | sed 's/hit rate: \*\*//; s/\*\*//')"
}

echo "== bringing up the stack =="
$COMPOSE up -d --build sitesearch-app docs-app coredns.kube-system.svc.cluster.local

echo "== waiting for OpenSearch =="
for _ in $(seq 1 90); do
    $COMPOSE exec -T sitesearch-app curl -sf localhost:9200/_cluster/health >/dev/null 2>&1 && break
    sleep 2
done
$COMPOSE exec -T sitesearch-app curl -sf localhost:9200/_cluster/health >/dev/null \
    || { echo "FAIL: OpenSearch did not come up" >&2; exit 1; }

echo "== indexing the real corpora (a few minutes on the first run) =="
cp ../run.py work/
$COMPOSE run --rm -T indexer-docs
$COMPOSE run --rm -T indexer-handbook
# The gateway searches docs,handbook,blog in one request, so the blog index
# has to exist or OpenSearch answers 404. That corpus comes from Hubspot and
# cannot be rebuilt here, so it is created empty. It costs the measurement
# nothing: OpenSearch computes the term statistics behind a score per shard,
# so an empty index moves no score in docs or handbook.
$COMPOSE exec -T sitesearch-app curl -sf -X PUT localhost:9200/blog >/dev/null 2>&1 || true

$COMPOSE exec -T sitesearch-app curl -s "localhost:9200/_cat/indices?v&h=index,docs.count,store.size"

echo
echo "== baseline =="
configure "$BASE_FIELDS"
for set in queries.json queries-tuning.json queries-heldout.json; do
    evaluate baseline "$set"
done

i=0
for fields in "$@"; do
    i=$((i + 1))
    echo
    echo "== candidate $i: $fields =="
    configure "$fields"
    # The held-out set is deliberately absent. It is run once, by hand, with
    # the change already fixed. See the README.
    for set in queries-tuning.json queries.json; do
        evaluate "candidate$i" "$set"
    done
done

echo
echo "Per-query reports are in results/. Diff two of them to see which"
echo "queries moved, which the hit rate on its own will not tell you."
