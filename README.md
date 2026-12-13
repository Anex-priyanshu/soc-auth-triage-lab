# SOC Authentication Triage Lab

A self-contained SQLite exercise for investigating a successful sign-in after repeated authentication failures. The dataset uses eight synthetic events and documentation-only IP addresses.

## Run the investigation

Download [investigation.sql](./investigation.sql) and open it with the SQLite CLI:

```sh
sqlite3 -header -column :memory: ".read investigation.sql"
```

## Expected finding

| Success ID | Account | Source IP | Success time (UTC) | Failures in preceding 10 minutes |
| --- | --- | --- | --- | --- |
| 5 | sam | 192.0.2.10 | 2026-05-01 09:10:00 | 3 |

Event 2 lands exactly on the ten-minute boundary and counts. Event 1 falls one second outside it. Lee's login follows only one failure, and Sam's later login comes from a different IP. These cases let you check the threshold, timestamp boundary, and grouping independently.

## Trace finding 5 to its source events

The alert reports a count. To see which failures contributed, open an interactive SQLite session in the directory containing `investigation.sql`:

```sh
sqlite3 -header -column :memory:
```

At the SQLite prompt, enter `.read investigation.sql`, then run this query in the same session so the temporary event table is available:

```sql
SELECT f.event_id, f.occurred_at, f.outcome
FROM auth_events AS s
JOIN auth_events AS f
  ON f.account = s.account AND f.source_ip = s.source_ip
WHERE s.event_id = 5 AND s.outcome = 'success'
  AND f.outcome = 'failure'
  AND f.occurred_at >= datetime(s.occurred_at, '-10 minutes')
  AND f.occurred_at < s.occurred_at
ORDER BY f.occurred_at, f.event_id;
```

The evidence rows are events **2, 3, and 4**, in time order. Cite those IDs alongside success event **5** in the case notes.

## Analyst handoff

**Disposition:** Investigate event 5. The sequence could reflect a user recovering from a mistyped password or an unauthorized sign-in. The events alone cannot establish which occurred.

**Next evidence:** Check the MFA result and device identifier for event 5. Compare the device with Sam's recent successful sessions, then review activity after the login. Record the event IDs supporting the disposition before closing or escalating the case.

**Coverage limit:** The query correlates a single account and IP. Shared egress addresses can group different devices together, and activity spread across source addresses falls outside the rule.
