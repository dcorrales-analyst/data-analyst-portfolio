-- Which figures were available at quarter-end?
-- SQLite 3.25+ | Synthetic data | Run once in a new session.
-- Both date ranges are inclusive. Assume a single reporting time zone.
PRAGMA foreign_keys = ON;

CREATE TEMP TABLE checks (
    check_id TEXT PRIMARY KEY NOT NULL,
    label    TEXT NOT NULL,
    ceiling  INTEGER NOT NULL CHECK (ceiling >= 0)
);

CREATE TEMP TABLE observations (
    revision_id      INTEGER PRIMARY KEY,
    check_id         TEXT NOT NULL REFERENCES checks (check_id),
    observation_date TEXT NOT NULL,
    received_date    TEXT NOT NULL CHECK (received_date >= observation_date),
    value            INTEGER NOT NULL CHECK (value >= 0)
);

INSERT INTO checks VALUES
    ('A', 'Open incidents',   3),
    ('B', 'Pending reviews',  6),
    ('C', 'Unmatched records',2),
    ('D', 'Delayed batches',  4);

-- Store corrections as additional records, so the first report can be rebuilt.
INSERT INTO observations VALUES
    (1, 'A', '2026-09-29', '2026-09-29', 2),
    (2, 'A', '2026-09-30', '2026-09-30', 0),
    (3, 'B', '2026-06-30', '2026-06-30', 3),
    (4, 'B', '2026-09-30', '2026-10-01', 5),
    (5, 'C', '2026-09-29', '2026-09-30', 4),
    (6, 'C', '2026-10-01', '2026-10-01', 1),
    (7, 'D', '2026-09-30', '2026-09-30', 5),
    (8, 'D', '2026-09-30', '2026-09-30', 4),
    (9, 'D', '2026-09-30', '2026-10-02', 3);

-- The observation period stays fixed. Only the information available changes.
CREATE TEMP TABLE report_dates (
    id           INTEGER PRIMARY KEY CHECK (id = 1),
    period_start TEXT NOT NULL,
    period_end   TEXT NOT NULL,
    known_by     TEXT NOT NULL,
    CHECK (period_start <= period_end AND period_end <= known_by)
);

INSERT INTO report_dates VALUES (1, '2026-07-01', '2026-09-30', '2026-09-30');

CREATE TEMP VIEW quarter_end AS
WITH eligible AS (
    SELECT o.*
    FROM observations AS o
    CROSS JOIN report_dates AS d
    WHERE o.observation_date BETWEEN d.period_start AND d.period_end
      AND o.received_date <= d.known_by
), ranked AS (
    -- On a same-day tie, the highest revision_id is the last arrival.
    SELECT e.*,
           ROW_NUMBER() OVER (
               PARTITION BY check_id
               ORDER BY observation_date DESC, received_date DESC, revision_id DESC
           ) AS position
    FROM eligible AS e
)
SELECT c.check_id, c.label, r.observation_date, r.received_date, r.revision_id,
       r.value, c.ceiling,
       CASE
           WHEN r.revision_id IS NULL THEN 'MISSING'
           WHEN r.value > c.ceiling THEN 'BREACH'
           ELSE 'WITHIN'
       END AS status
FROM checks AS c
-- Keep the rank condition in the join so unreported checks remain visible.
LEFT JOIN ranked AS r ON r.check_id = c.check_id AND r.position = 1;

CREATE TEMP VIEW summary AS
SELECT COUNT(*) AS expected,
       COUNT(value) AS reported,
       ROUND(100.0 * COUNT(value) / NULLIF(COUNT(*), 0), 1) AS coverage_pct,
       COUNT(CASE WHEN status = 'BREACH' THEN 1 END) AS breaches
FROM quarter_end;

SELECT * FROM quarter_end ORDER BY check_id;
SELECT * FROM summary;
