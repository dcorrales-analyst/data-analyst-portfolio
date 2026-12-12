"""Reproduce the three reporting snapshots and test cut-off edge cases."""

import sqlite3
import unittest
from contextlib import closing
from pathlib import Path


SQL = Path(__file__).with_name("quarter_end.sql").read_text(encoding="utf-8")
CLOSE, LATE, CORRECTION = "2026-09-30", "2026-10-01", "2026-10-02"


def snapshot(db, known_by):
    """Return both the selected revisions and the totals for one as-of date."""
    db.execute("UPDATE report_dates SET known_by = ? WHERE id = 1", (known_by,))
    rows = db.execute(
        "SELECT check_id, revision_id, value, status FROM quarter_end ORDER BY check_id"
    ).fetchall()
    return rows, db.execute("SELECT * FROM summary").fetchone()


class QuarterEndTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        self.db.executescript(SQL)

    def test_original_snapshot(self):
        rows, totals = snapshot(self.db, CLOSE)
        self.assertEqual(rows, [
            ("A", 2, 0, "WITHIN"),        # Zero is an observation.
            ("B", None, None, "MISSING"), # June is too old, October too late.
            ("C", 5, 4, "BREACH"),        # Keep the last in-period observation.
            ("D", 8, 4, "WITHIN"),        # Last revision wins. Equality is allowed.
        ])
        self.assertEqual(totals, (4, 3, 75.0, 1))

    def test_late_arrival_fills_only_the_gap(self):
        original, _ = snapshot(self.db, CLOSE)
        rows, totals = snapshot(self.db, LATE)
        original[1] = ("B", 4, 5, "WITHIN")
        self.assertEqual(rows, original)
        self.assertEqual(totals, (4, 4, 100.0, 1))

    def test_correction_keeps_october_observations_out(self):
        previous, _ = snapshot(self.db, LATE)
        rows, totals = snapshot(self.db, CORRECTION)
        previous[3] = ("D", 9, 3, "WITHIN")
        self.assertEqual(rows, previous)
        self.assertEqual(totals, (4, 4, 100.0, 1))

    def test_original_report_is_reproducible(self):
        original = snapshot(self.db, CLOSE)
        snapshot(self.db, CORRECTION)
        self.assertEqual(snapshot(self.db, CLOSE), original)

    def test_first_day_of_quarter_is_included(self):
        self.db.execute(
            "INSERT INTO observations VALUES (10,'B','2026-07-01','2026-07-01',7)"
        )
        rows, totals = snapshot(self.db, CLOSE)
        self.assertEqual(rows[1], ("B", 10, 7, "BREACH"))
        self.assertEqual(totals, (4, 4, 100.0, 2))

    def test_late_older_observation_cannot_displace_newer_one(self):
        self.db.execute(
            "INSERT INTO observations VALUES (10,'A','2026-09-15','2026-10-02',9)"
        )
        rows, _ = snapshot(self.db, CORRECTION)
        self.assertEqual(rows[0], ("A", 2, 0, "WITHIN"))

    def test_unreported_check_stays_in_denominator(self):
        self.db.execute("INSERT INTO checks VALUES ('E','New control',1)")
        rows, totals = snapshot(self.db, CLOSE)
        self.assertEqual(rows[-1], ("E", None, None, "MISSING"))
        self.assertEqual(totals, (5, 3, 60.0, 1))

    def test_empty_inventory_has_undefined_coverage(self):
        self.db.execute("DELETE FROM observations")
        self.db.execute("DELETE FROM checks")
        self.assertEqual(snapshot(self.db, CLOSE), ([], (0, 0, None, 0)))


if __name__ == "__main__":
    with closing(sqlite3.connect(":memory:")) as connection:
        connection.executescript(SQL)
        for day in (CLOSE, LATE, CORRECTION):
            _, (expected, reported, pct, breaches) = snapshot(connection, day)
            print(f"{day} | {reported}/{expected} reported | {pct:g}% coverage | "
                  f"{breaches} breach(es)", flush=True)
    unittest.main(verbosity=2)
