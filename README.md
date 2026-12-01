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

## Analyst handoff

**Disposition:** Investigate event 5. The sequence could reflect a user recovering from a mistyped password or an unauthorized sign-in. The events alone cannot establish which occurred.

**Next evidence:** Check the MFA result and device identifier for event 5. Compare the device with Sam's recent successful sessions, then review activity after the login. Record the event IDs supporting the disposition before closing or escalating the case.

**Coverage limit:** The query correlates a single account and IP. Shared egress addresses can group different devices together, and activity spread across source addresses falls outside the rule.
