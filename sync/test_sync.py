"""Unit tests for deduplication, rejected/hidden preservation, and expiry logic."""

import os
import sys
import unittest
from datetime import datetime, timedelta, timezone
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(__file__))

import firestore_sync  # noqa: E402
from sources import SourceResult  # noqa: E402


class _FakeSnapshot:
    def __init__(self, doc_id, data):
        self.id = doc_id
        self._data = data

    def to_dict(self):
        return dict(self._data)


class _FakeDocRef:
    def __init__(self, store, doc_id):
        self._store = store
        self.id = doc_id

    def set(self, data, merge=False):
        if merge and self.id in self._store:
            self._store[self.id].update(data)
        else:
            self._store[self.id] = dict(data)


class _FakeCollection:
    def __init__(self, store):
        self._store = store

    def document(self, doc_id):
        return _FakeDocRef(self._store, doc_id)

    def stream(self):
        return [_FakeSnapshot(k, v) for k, v in list(self._store.items())]


class _FakeBatch:
    def __init__(self):
        self._ops = []

    def set(self, ref, data, merge=False):
        self._ops.append(("set", ref, data, merge))

    def update(self, ref, data):
        self._ops.append(("update", ref, data, True))

    def commit(self):
        for kind, ref, data, merge in self._ops:
            if kind == "set":
                ref.set(data, merge=merge)
            else:
                ref.set(data, merge=True)
        self._ops.clear()


class _FakeFirestore:
    def __init__(self, initial=None):
        self.collections = initial or {}

    def collection(self, name):
        self.collections.setdefault(name, {})
        return _FakeCollection(self.collections[name])

    def batch(self):
        return _FakeBatch()


class SyncTests(unittest.TestCase):
    def test_dedup_rejected_protection_and_expiry(self):
        now = datetime.now(timezone.utc)
        past = now - timedelta(days=2)
        future = now + timedelta(days=5)

        rejected_id = firestore_sync.deterministic_doc_id("devpost", "rej-1")
        expired_id = "manual_expired_1"

        fake_db = _FakeFirestore(
            {
                "opportunities": {
                    rejected_id: {
                        "id": rejected_id,
                        "title": "Old Rejected",
                        "reviewStatus": "rejected",
                        "isHidden": False,
                        "isActive": True,
                    },
                    expired_id: {
                        "id": expired_id,
                        "title": "Expired Opp",
                        "reviewStatus": "approved",
                        "isActive": True,
                        "deadlineDate": past,
                    },
                }
            }
        )

        item_new = {
            "sourceName": "codeforces",
            "externalId": "cf-999",
            "title": "Codeforces Round 999",
            "organizer": "Codeforces",
            "applyUrl": "https://codeforces.com/contests",
            "officialSource": "https://codeforces.com/contests",
            "reviewStatus": "approved",
            "isVerified": True,
            "isFeatured": False,
            "isActive": True,
            "isHidden": False,
            "deadlineDate": future,
        }
        item_dup = dict(item_new)
        item_rejected = {
            "sourceName": "devpost",
            "externalId": "rej-1",
            "title": "Old Rejected",
            "organizer": "Devpost",
            "applyUrl": "https://devpost.com",
            "officialSource": "https://devpost.com",
            "reviewStatus": "approved",
            "isVerified": True,
            "isFeatured": False,
            "isActive": True,
            "isHidden": False,
            "deadlineDate": future,
        }

        results = [
            SourceResult(
                source_name="codeforces",
                status="success",
                items=[item_new, item_dup],
            ),
            SourceResult(
                source_name="devpost",
                status="success",
                items=[item_rejected],
            ),
        ]

        with patch.object(firestore_sync, "init_firestore", return_value=fake_db):
            summary = firestore_sync.sync_to_firestore(
                results, triggered_by="unit_test", dry_run=False
            )

        self.assertEqual(summary["insertedCount"], 1)
        self.assertEqual(summary["skippedDuplicates"], 1)
        self.assertEqual(summary["skippedProtected"], 1)
        self.assertEqual(summary["expiredMarkedCount"], 1)
        # Rejected listing remains rejected
        self.assertEqual(
            fake_db.collections["opportunities"][rejected_id]["reviewStatus"],
            "rejected",
        )
        # Expired listing was marked inactive
        self.assertFalse(fake_db.collections["opportunities"][expired_id]["isActive"])


if __name__ == "__main__":
    unittest.main()
