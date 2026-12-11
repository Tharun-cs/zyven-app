"""Firestore upsert, deduplication, moderation preservation, and expiry logic."""

from __future__ import annotations

import hashlib
import json
import os
import re
from datetime import datetime, timezone
from typing import Any, Dict, List, Optional, Tuple

import firebase_admin
from firebase_admin import credentials, firestore

from sources import SourceResult

OPPORTUNITIES_COLLECTION = "opportunities"
SYNC_LOGS_COLLECTION = "sync_logs"
SYNC_METADATA_COLLECTION = "sync_metadata"
SYNC_METADATA_DOC = "status"


def init_firestore() -> firestore.Client:
    """Initializes Firebase Admin SDK from env JSON or local service-account path."""
    if not firebase_admin._apps:
        raw_json = os.environ.get("FIREBASE_SERVICE_ACCOUNT_JSON", "").strip()
        cred_path = os.environ.get("FIREBASE_SERVICE_ACCOUNT_PATH", "").strip()

        if raw_json:
            cert_dict = json.loads(raw_json)
            cred = credentials.Certificate(cert_dict)
            firebase_admin.initialize_app(cred)
        elif cred_path and os.path.exists(cred_path):
            cred = credentials.Certificate(cred_path)
            firebase_admin.initialize_app(cred)
        else:
            default_local = os.path.abspath(
                os.path.join(os.path.dirname(__file__), "..", "backend", "firebase-service-account.json")
            )
            if os.path.exists(default_local):
                cred = credentials.Certificate(default_local)
                firebase_admin.initialize_app(cred)
            else:
                cred = credentials.ApplicationDefault()
                firebase_admin.initialize_app(cred)

    return firestore.client()


def deterministic_doc_id(source_name: str, external_id: str) -> str:
    safe_source = re.sub(r"[^a-zA-Z0-9_-]", "_", source_name.lower())
    safe_ext = re.sub(r"[^a-zA-Z0-9_-]", "_", external_id)
    if len(safe_ext) <= 48:
        return f"sync_{safe_source}_{safe_ext}"
    digest = hashlib.sha256(f"{source_name}:{external_id}".encode("utf-8")).hexdigest()[:24]
    return f"sync_{safe_source}_{digest}"


def _as_utc(value: Any) -> Optional[datetime]:
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.astimezone(timezone.utc) if value.tzinfo else value.replace(tzinfo=timezone.utc)
    if hasattr(value, "to_datetime"):
        dt = value.to_datetime()
        return dt.astimezone(timezone.utc) if dt.tzinfo else dt.replace(tzinfo=timezone.utc)
    if isinstance(value, str):
        try:
            dt = datetime.fromisoformat(value.replace("Z", "+00:00"))
            return dt.astimezone(timezone.utc) if dt.tzinfo else dt.replace(tzinfo=timezone.utc)
        except ValueError:
            return None
    return None


def _meaningful_changes(existing: Dict[str, Any], incoming: Dict[str, Any]) -> bool:
    tracked_keys = (
        "title",
        "summary",
        "dateRange",
        "deadline",
        "mode",
        "location",
        "prize",
        "stipend",
        "applyUrl",
        "officialSource",
        "isActive",
    )
    for key in tracked_keys:
        if existing.get(key) != incoming.get(key):
            return True
    return False


def sync_to_firestore(
    source_results: List[SourceResult],
    triggered_by: str = "github_actions",
    dry_run: bool = False,
) -> Dict[str, Any]:
    now = datetime.now(timezone.utc)

    # Deduplicate across all collected sources in memory first
    seen_ids: Dict[str, Dict[str, Any]] = {}
    in_run_duplicates = 0
    for sr in source_results:
        for item in sr.items:
            doc_id = deterministic_doc_id(item["sourceName"], item["externalId"])
            if doc_id in seen_ids:
                in_run_duplicates += 1
                continue
            item["id"] = doc_id
            seen_ids[doc_id] = item

    summary: Dict[str, Any] = {
        "totalFetched": sum(len(sr.items) for sr in source_results),
        "uniqueCollected": len(seen_ids),
        "insertedCount": 0,
        "updatedCount": 0,
        "unchangedCount": 0,
        "skippedProtected": 0,
        "skippedDuplicates": in_run_duplicates,
        "expiredMarkedCount": 0,
        "sources": {},
    }

    if dry_run:
        for sr in source_results:
            summary["sources"][sr.source_name] = {
                "status": sr.status,
                "fetched": len(sr.items),
                "error": sr.error,
                "durationMs": sr.duration_ms,
            }
        return summary

    db = init_firestore()
    opp_col = db.collection(OPPORTUNITIES_COLLECTION)

    # Single snapshot read to minimize Firestore read quota while enabling
    # duplicate prevention, rejected/hidden protection, and auto-expiration.
    existing_docs: Dict[str, Dict[str, Any]] = {}
    for snap in opp_col.stream():
        existing_docs[snap.id] = snap.to_dict() or {}

    batch = db.batch()
    batch_ops = 0

    def commit_if_needed(force: bool = False) -> None:
        nonlocal batch, batch_ops
        if batch_ops >= 400 or (force and batch_ops > 0):
            batch.commit()
            batch = db.batch()
            batch_ops = 0

    # 1. Upsert newly collected items
    for doc_id, item in seen_ids.items():
        existing = existing_docs.get(doc_id)
        doc_ref = opp_col.document(doc_id)

        if existing is not None:
            # Never auto-republish rejected, hidden, or admin-deactivated records
            if (
                existing.get("reviewStatus") == "rejected"
                or existing.get("isHidden") is True
                or existing.get("manuallyEdited") is True
            ):
                summary["skippedProtected"] += 1
                continue

            # Preserve admin-curated fields like reviewStatus/isFeatured if already set
            update_payload = {**item}
            update_payload["reviewStatus"] = existing.get("reviewStatus", item["reviewStatus"])
            update_payload["isVerified"] = existing.get("isVerified", item["isVerified"])
            update_payload["isFeatured"] = existing.get("isFeatured", item["isFeatured"])
            update_payload["createdAt"] = existing.get("createdAt") or now
            update_payload["lastSyncedAt"] = now
            update_payload["updatedAt"] = now

            if _meaningful_changes(existing, update_payload):
                batch.set(doc_ref, update_payload, merge=True)
                batch_ops += 1
                summary["updatedCount"] += 1
                commit_if_needed()
            else:
                summary["unchangedCount"] += 1
        else:
            new_payload = {
                **item,
                "lastSyncedAt": now,
                "createdAt": now,
                "updatedAt": now,
            }
            batch.set(doc_ref, new_payload)
            batch_ops += 1
            summary["insertedCount"] += 1
            commit_if_needed()

    # 2. Automatically hide/deactivate expired opportunities when deadline is known
    for doc_id, existing in existing_docs.items():
        if existing.get("isActive", True) is not True:
            continue
        expiry_dt = _as_utc(existing.get("endDate")) or _as_utc(existing.get("deadlineDate"))
        if expiry_dt and expiry_dt < now:
            batch.update(
                opp_col.document(doc_id),
                {
                    "isActive": False,
                    "updatedAt": now,
                },
            )
            batch_ops += 1
            summary["expiredMarkedCount"] += 1
            commit_if_needed()

    commit_if_needed(force=True)

    # 3. Record per-source status & sync log
    any_success = any(sr.status == "success" for sr in source_results)
    for sr in source_results:
        summary["sources"][sr.source_name] = {
            "status": sr.status,
            "fetched": len(sr.items),
            "error": sr.error,
            "durationMs": sr.duration_ms,
        }

    log_id = f"sync_{now.strftime('%Y%m%d_%H%M%S')}"
    db.collection(SYNC_LOGS_COLLECTION).document(log_id).set(
        {
            "id": log_id,
            "triggeredBy": triggered_by,
            "status": "success" if any_success else "failed",
            "totalFetched": summary["totalFetched"],
            "insertedCount": summary["insertedCount"],
            "updatedCount": summary["updatedCount"],
            "unchangedCount": summary["unchangedCount"],
            "skippedProtected": summary["skippedProtected"],
            "skippedDuplicates": summary["skippedDuplicates"],
            "expiredMarkedCount": summary["expiredMarkedCount"],
            "sources": summary["sources"],
            "completedAt": now,
        }
    )

    active_count = sum(
        1
        for d in existing_docs.values()
        if d.get("isActive", True) and d.get("reviewStatus") == "approved"
    ) + sum(
        1
        for doc_id, item in seen_ids.items()
        if doc_id not in existing_docs and item.get("reviewStatus") == "approved"
    ) - summary["expiredMarkedCount"]

    meta_update: Dict[str, Any] = {
        "lastAttemptAt": now,
        "triggeredBy": triggered_by,
        "sourcesStatus": summary["sources"],
        "totalActiveOpportunities": max(0, active_count),
        "lastSummary": {
            "insertedCount": summary["insertedCount"],
            "updatedCount": summary["updatedCount"],
            "expiredMarkedCount": summary["expiredMarkedCount"],
            "skippedDuplicates": summary["skippedDuplicates"],
        },
    }
    if any_success:
        meta_update["lastSuccessfulSyncAt"] = now

    db.collection(SYNC_METADATA_COLLECTION).document(SYNC_METADATA_DOC).set(
        meta_update, merge=True
    )

    return summary
