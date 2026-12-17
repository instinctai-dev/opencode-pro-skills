---
name: performance-work
description: Use when something is slow, a page or query feels heavy, a build drags, or before launch. Measures first, finds the actual bottleneck with a plan or a profile, fixes the one that matters, and shows the before and after number.
---

# Performance work

No number, no optimisation. "Feels slow" is not a diagnosis, and the bottleneck is rarely where you guessed.

## 1. Measure

```sh
# an endpoint, five times
for i in 1 2 3 4 5; do curl -s -o /dev/null -w '%{time_total} %{time_starttransfer} %{size_download}\n' https://HOST/api/thing; done
```

- **Browser**: DevTools performance and network, throttled to a mid-range phone on 3G. Note the largest contentful paint, total transferred bytes, and the request count.
- **Database**: `explain analyze` the slow query. A sequential scan on a big table, or a nested loop over ten thousand rows, is the answer most of the time.
- **Flutter**: DevTools timeline on a real device in profile mode. Rebuild counts and jank, not intuition.
- **Worker**: `wrangler tail` for duration and CPU. The 10 ms CPU limit is the ceiling that matters.

## 2. The usual causes, in the order they pay

1. A query in a loop (N+1). The fix is one query with a join or an `in`, not a cache.
2. A missing index on the column being filtered or sorted.
3. Selecting every column and every row, then throwing most away. `select *` on a table with a text blob.
4. No pagination, so the endpoint returns ten thousand rows.
5. A payload carrying the whole object graph to render a list of names.
6. Work in the request that should be a job: sending email, resizing images, calling a slow third party.
7. No cache where the data changes hourly.
8. A 4000px image displayed at 300px, unoptimised fonts, a whole icon set for three icons.
9. A dependency imported for one function.
10. A rebuild loop in a widget, or a list that builds every child.

## 3. Fix one thing, re-measure

Same command, same conditions, before and after, both numbers written down. If the number did not move, revert the change: it added complexity for nothing.

## 4. Caching, in the order that pays

1. Edge or CDN cache for public GETs: `Cache-Control: public, s-maxage=60, stale-while-revalidate=300`.
2. Server cache (KV, Redis) keyed by the real inputs, with a TTL.
3. Client cache, and invalidation on write.

Every cache needs an invalidation story. A cache without one is a bug that shows up as "the data is wrong sometimes", which is worse than slow.

## 5. Budgets

One number per surface, checked before each release: largest contentful paint under 2.5s on 3G, endpoint p95 under 300ms, first frame under 1s, Worker CPU under 10ms. A budget nobody checks is decoration.

## Rules

- Do not add a cache to hide a bad query. Fix the query.
- Do not optimise a cold path.
- Do not trade correctness for speed without saying so in the report.
- Report the number, the change, and what it cost: memory, complexity, staleness, an extra moving part.
