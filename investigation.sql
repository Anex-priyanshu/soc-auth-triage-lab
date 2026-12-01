-- Synthetic identity-provider events. All timestamps are UTC.
DROP TABLE IF EXISTS temp.auth_events;
CREATE TEMP TABLE auth_events (
  event_id INTEGER PRIMARY KEY,
  occurred_at TEXT NOT NULL,
  account TEXT NOT NULL,
  source_ip TEXT NOT NULL,
  outcome TEXT NOT NULL CHECK (outcome IN ('failure', 'success'))
);

INSERT INTO auth_events VALUES
  (1, '2026-05-01 08:59:59', 'sam', '192.0.2.10', 'failure'),
  (2, '2026-05-01 09:00:00', 'sam', '192.0.2.10', 'failure'),
  (3, '2026-05-01 09:04:00', 'sam', '192.0.2.10', 'failure'),
  (4, '2026-05-01 09:07:00', 'sam', '192.0.2.10', 'failure'),
  (5, '2026-05-01 09:10:00', 'sam', '192.0.2.10', 'success'),
  (6, '2026-05-01 09:11:00', 'lee', '198.51.100.8', 'failure'),
  (7, '2026-05-01 09:12:00', 'lee', '198.51.100.8', 'success'),
  (8, '2026-05-01 09:13:00', 'sam', '203.0.113.9', 'success');

-- Each candidate is one successful sign-in. The start of the lookback is inclusive.
SELECT s.event_id AS success_id, s.account, s.source_ip,
       s.occurred_at AS success_utc, COUNT(*) AS prior_failures
FROM auth_events AS s
JOIN auth_events AS f
  ON f.account = s.account AND f.source_ip = s.source_ip
 AND f.occurred_at >= datetime(s.occurred_at, '-10 minutes')
 AND f.occurred_at < s.occurred_at
WHERE s.outcome = 'success' AND f.outcome = 'failure'
GROUP BY s.event_id
HAVING COUNT(*) >= 3
ORDER BY s.occurred_at, s.event_id;
