# 0006 — Old material is a lead, not a source

**Status:** agreed

**Decision:** earlier standards, workbooks and the old snpp harness are read for leads only. A lead becomes a rule only after the check in `CONTRIBUTING.md` ("Checking a rule before it goes in"): Microsoft does not already cover it, production confirms it or the team agrees it, and it gets an eval.

**Why:** the old material can be outdated. When the old snpp's canvas lessons were checked against Microsoft's current canvas skill, most of them (container shadows, auto-layout fill portions, drop-down display text, `Concurrent` arguments) were already Microsoft's rules. Copying them would duplicate capability that Microsoft keeps current, and our copy would go stale.

**What the old snpp taught about the shape of this repo** (why it grew too big, so we avoid it):
- Most effort went into checking the harness itself; checkers needed checkers.
- Regular-expression checks over prose gave false alarms and were easy to word around.
- Checks that found nothing to check still passed.
- Counts and status written into prose went stale; the same fact lived in several files.
- Rules were only ever added, never removed.
- Review loops did not converge; new findings were about text the last fix added.
- It rebuilt features Microsoft already shipped.
- Platform claims rested on a single test.

**Consequence:** hooks print what they checked and are tested with a known-bad file; rules are removed by turning them off and re-running evals; review rounds are capped; we delete our version when Microsoft ships the same thing.

**Open:** in production, app-only components read the app theme directly ("Access app scope" on) while library components take everything through inputs. The standard currently says every component stays sealed. The team has not decided whether that applies to app-only components; until it does, the rule stands as written.
