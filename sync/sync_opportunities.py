"""CLI entrypoint for Zyven's scheduled and manual opportunity sync."""

from __future__ import annotations

import argparse
import json
import os
import sys

from firestore_sync import sync_to_firestore
from sources import collect_all_sources


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Collect real-time student opportunities and sync to Cloud Firestore."
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Fetch and validate APIs without writing to Firestore.",
    )
    parser.add_argument(
        "--source",
        type=str,
        default=None,
        help="Optional single source name (e.g. devpost, codeforces, gdg_community).",
    )
    parser.add_argument(
        "--triggered-by",
        type=str,
        default=os.environ.get("SYNC_TRIGGERED_BY", "manual_cli"),
        help="Identifier recorded in sync_logs.",
    )
    args = parser.parse_args()

    results = collect_all_sources(only_source=args.source)
    summary = sync_to_firestore(
        results,
        triggered_by=args.triggered_by,
        dry_run=args.dry_run,
    )

    print(json.dumps(summary, indent=2, default=str))

    any_success = any(r.status == "success" for r in results)
    return 0 if any_success else 1


if __name__ == "__main__":
    sys.exit(main())
