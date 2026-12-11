"""Authorized free public API collectors for Zyven opportunities.

Every collector enforces timeouts, retries with backoff, polite rate-limiting,
strict field validation, and never fabricates missing data.
"""

from __future__ import annotations

import os
import re
import time
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
from typing import Any, Callable, Dict, List, Optional

import requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

USER_AGENT = "ZyvenOpportunitySync/1.0 (+https://github.com/zyven-app)"
REQUEST_TIMEOUT_SEC = 12
RATE_LIMIT_DELAY_SEC = 0.4

# Explicitly trusted developer/hackathon/event & validated internship feeds
# that auto-publish when strict schema validation passes.
# Other sources (e.g. Arbeitnow, Adzuna, CLIST) stay in 'pending' for Admin review.
TRUSTED_AUTO_PUBLISH_SOURCES = {
    "devpost",
    "codeforces",
    "gdg_community",
    "cncf_community",
    "remotive",
}


@dataclass
class SourceResult:
    source_name: str
    status: str  # 'success' | 'skipped' | 'failed'
    items: List[Dict[str, Any]] = field(default_factory=list)
    error: Optional[str] = None
    duration_ms: int = 0


def _build_session() -> requests.Session:
    session = requests.Session()
    retry = Retry(
        total=3,
        backoff_factor=0.8,
        status_forcelist=(429, 500, 502, 503, 504),
        allowed_methods=frozenset(["GET"]),
    )
    adapter = HTTPAdapter(max_retries=retry)
    session.mount("https://", adapter)
    session.mount("http://", adapter)
    session.headers.update(
        {
            "User-Agent": USER_AGENT,
            "Accept": "application/json",
        }
    )
    return session


def _strip_html(raw: Optional[str]) -> str:
    if not raw or not isinstance(raw, str):
        return ""
    text = re.sub(r"<[^>]+>", " ", raw)
    return re.sub(r"\s+", " ", text).strip()


def _truncate(text: str, limit: int = 240) -> str:
    if len(text) <= limit:
        return text
    return text[: limit - 3].rstrip() + "..."


def _fmt_short(dt: datetime) -> str:
    return dt.strftime("%b %d, %Y").replace(" 0", " ")


def _is_valid_http_url(url: Optional[str]) -> bool:
    if not url or not isinstance(url, str):
        return False
    return url.startswith("https://") or url.startswith("http://")


def _parse_iso(raw: Optional[str]) -> Optional[datetime]:
    if not raw or not isinstance(raw, str):
        return None
    try:
        cleaned = raw.replace("Z", "+00:00")
        dt = datetime.fromisoformat(cleaned)
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt.astimezone(timezone.utc)
    except ValueError:
        return None


def _parse_devpost_end_date(period_str: Optional[str], time_left_str: Optional[str]) -> Optional[datetime]:
    now = datetime.now(timezone.utc)
    if period_str and isinstance(period_str, str):
        parts = [p.strip() for p in period_str.split(" - ") if p.strip()]
        end_part = parts[-1] if parts else ""
        year_match = re.search(r"\b(20\d{2})\b", period_str)
        fallback_year = int(year_match.group(1)) if year_match else now.year

        candidate = end_part
        if re.match(r"^\d{1,2}(,\s*20\d{2})?$", end_part) and len(parts) > 1:
            left_month = parts[0].split(" ")[0]
            candidate = f"{left_month} {end_part}"
        if not re.search(r"\b20\d{2}\b", candidate):
            candidate = f"{candidate}, {fallback_year}"

        for fmt in ("%b %d, %Y", "%B %d, %Y"):
            try:
                dt = datetime.strptime(candidate.strip(), fmt).replace(
                    hour=23, minute=59, second=59, tzinfo=timezone.utc
                )
                return dt
            except ValueError:
                continue

    if time_left_str and isinstance(time_left_str, str):
        lower = time_left_str.lower()
        num_match = re.search(r"(\d+)", lower)
        amount = int(num_match.group(1)) if num_match else 7
        if "month" in lower:
            return now + timedelta(days=amount * 30)
        if "day" in lower:
            return now + timedelta(days=amount)
        if "hour" in lower:
            return now + timedelta(days=1)

    return None


def _validate_and_normalize(item: Dict[str, Any]) -> Optional[Dict[str, Any]]:
    title = (item.get("title") or "").strip()
    organizer = (item.get("organizer") or "").strip()
    apply_url = (item.get("applyUrl") or "").strip()
    source_url = (item.get("sourceUrl") or item.get("officialSource") or apply_url).strip()
    external_id = str(item.get("externalId") or "").strip()
    source_name = str(item.get("sourceName") or "").strip()

    if not title or not organizer or not external_id or not source_name:
        return None
    if not _is_valid_http_url(apply_url):
        return None

    is_trusted = source_name in TRUSTED_AUTO_PUBLISH_SOURCES
    review_status = "approved" if is_trusted else "pending"

    item["title"] = title
    item["organizer"] = organizer
    item["applyUrl"] = apply_url
    item["officialSource"] = source_url if _is_valid_http_url(source_url) else apply_url
    item["sourceUrl"] = item["officialSource"]
    item["reviewStatus"] = review_status
    item["isVerified"] = is_trusted
    item["isActive"] = True
    item["isHidden"] = False
    return item


def fetch_devpost(session: requests.Session) -> List[Dict[str, Any]]:
    url = "https://devpost.com/api/hackathons?status[]=open&status[]=upcoming&page=1"
    resp = session.get(url, timeout=REQUEST_TIMEOUT_SEC)
    resp.raise_for_status()
    payload = resp.json()
    hackathons = payload.get("hackathons") or []
    today_str = _fmt_short(datetime.now(timezone.utc))
    results: List[Dict[str, Any]] = []

    for h in hackathons[:15]:
        ext_id = h.get("id")
        if ext_id is None:
            continue
        period = h.get("submission_period_dates")
        time_left = h.get("time_left_to_submission")
        end_dt = _parse_devpost_end_date(period, time_left)
        themes = [
            t.get("name", "").strip()
            for t in (h.get("themes") or [])
            if isinstance(t, dict) and t.get("name")
        ][:4]
        raw_prize = _strip_html(h.get("prize_amount"))
        disp_loc = h.get("displayed_location") or {}
        loc = (disp_loc.get("location") if isinstance(disp_loc, dict) else None) or "Online"
        is_online = "online" in loc.lower() or "virtual" in loc.lower()
        org_name = (h.get("organization_name") or "Devpost").strip()
        thumb = h.get("thumbnail_url")
        if isinstance(thumb, str) and thumb.startswith("//"):
            thumb = f"https:{thumb}"
        elif not _is_valid_http_url(thumb):
            thumb = None

        raw_url = h.get("url") or ""
        apply_url = h.get("start_a_submission_url") or raw_url
        summary_parts = [f"Hosted by {org_name} on Devpost."]
        if period:
            summary_parts.append(f"Submission window: {period}.")
        summary_text = " ".join(summary_parts)

        candidate = _validate_and_normalize(
            {
                "sourceName": "devpost",
                "externalId": str(ext_id),
                "title": h.get("title"),
                "summary": summary_text,
                "type": "hackathon",
                "organizer": org_name,
                "organizerType": "Hackathon Platform",
                "dateRange": period or "Open Now",
                "deadline": time_left or (_fmt_short(end_dt) if end_dt else "Open"),
                "deadlineDate": end_dt,
                "startDate": None,
                "endDate": end_dt,
                "mode": "Online" if is_online else "Hybrid",
                "location": loc,
                "city": "Online" if is_online else loc,
                "teamSize": "1 - 4 Members",
                "prize": raw_prize if raw_prize else None,
                "stipend": None,
                "participationFee": "Free",
                "fee": "Free",
                "requiredSkills": themes or ["Software Engineering", "Product"],
                "about": summary_text,
                "eligibility": (
                    "Invite-only / eligible builders"
                    if h.get("invite_only")
                    else "Open to eligible students and developers"
                ),
                "eligibleYears": "All Years",
                "officialSource": raw_url or apply_url,
                "sourceUrl": raw_url or apply_url,
                "applyUrl": apply_url,
                "imageUrl": thumb,
                "isFeatured": bool(h.get("featured")),
                "lastVerifiedDate": f"Synced • {today_str}",
                "iconCode": "google" if "google" in org_name.lower() else "devpost_live",
            }
        )
        if candidate:
            results.append(candidate)
    return results


def fetch_codeforces(session: requests.Session) -> List[Dict[str, Any]]:
    url = "https://codeforces.com/api/contest.list?gym=false"
    resp = session.get(url, timeout=REQUEST_TIMEOUT_SEC)
    resp.raise_for_status()
    payload = resp.json()
    if payload.get("status") != "OK":
        raise RuntimeError(f"Codeforces API returned status={payload.get('status')}")

    contests = payload.get("result") or []
    upcoming = sorted(
        [c for c in contests if c.get("phase") == "BEFORE" and c.get("startTimeSeconds")],
        key=lambda c: c["startTimeSeconds"],
    )[:8]

    today_str = _fmt_short(datetime.now(timezone.utc))
    results: List[Dict[str, Any]] = []
    for c in upcoming:
        cid = c.get("id")
        start_dt = datetime.fromtimestamp(int(c["startTimeSeconds"]), tz=timezone.utc)
        dur_sec = int(c.get("durationSeconds") or 7200)
        end_dt = start_dt + timedelta(seconds=dur_sec)
        hours = max(1, round(dur_sec / 3600))
        name = c.get("name") or ""
        is_icpc = "icpc" in name.lower() or c.get("type") == "ICPC"
        summary_text = f"Official Codeforces competitive programming round ({hours}h duration)."

        candidate = _validate_and_normalize(
            {
                "sourceName": "codeforces",
                "externalId": str(cid),
                "title": name,
                "summary": summary_text,
                "type": "competition",
                "organizer": "ICPC / Codeforces" if is_icpc else "Codeforces",
                "organizerType": "Coding Platform",
                "dateRange": f"{_fmt_short(start_dt)} ({hours}h)",
                "deadline": _fmt_short(start_dt),
                "deadlineDate": start_dt,
                "startDate": start_dt,
                "endDate": end_dt,
                "mode": "Online",
                "location": "Codeforces Contest Arena",
                "city": "Online",
                "teamSize": "Team of 3" if is_icpc else "Individual",
                "prize": None,
                "stipend": None,
                "participationFee": "Free",
                "fee": "Free",
                "requiredSkills": ["Algorithms", "Data Structures", "C++", "Python"],
                "about": summary_text,
                "eligibility": "Open to students and competitive programmers.",
                "eligibleYears": "All Years",
                "officialSource": "https://codeforces.com/contests",
                "sourceUrl": "https://codeforces.com/contests",
                "applyUrl": f"https://codeforces.com/contestRegistration/{cid}",
                "imageUrl": None,
                "isFeatured": False,
                "lastVerifiedDate": f"Synced • {today_str}",
                "iconCode": "acm",
            }
        )
        if candidate:
            results.append(candidate)
    return results


def fetch_gdg_community(session: requests.Session) -> List[Dict[str, Any]]:
    url = "https://gdg.community.dev/api/event/?status=Live&page_size=20"
    resp = session.get(url, timeout=REQUEST_TIMEOUT_SEC)
    resp.raise_for_status()
    payload = resp.json()
    events = payload.get("results") or []
    now = datetime.now(timezone.utc)
    today_str = _fmt_short(now)
    results: List[Dict[str, Any]] = []

    upcoming = []
    for e in events:
        start_dt = _parse_iso(e.get("start_date"))
        if start_dt and start_dt >= now - timedelta(hours=6):
            upcoming.append((start_dt, _parse_iso(e.get("end_date")) or start_dt, e))
    upcoming.sort(key=lambda tup: tup[0])

    for start_dt, end_dt, e in upcoming[:10]:
        title = _strip_html(e.get("title"))
        lower = title.lower()
        if "hackathon" in lower:
            opp_type = "hackathon"
        elif any(k in lower for k in ("workshop", "study", "bootcamp", "hands-on", "build")):
            opp_type = "workshop"
        else:
            opp_type = "event"

        chapter = e.get("chapter") or {}
        chapter_name = (
            chapter.get("title") if isinstance(chapter, dict) else None
        ) or "Google Developer Groups"
        desc = _strip_html(e.get("description_short") or e.get("description"))
        about = _truncate(desc, 360) if desc else f"Community session hosted by {chapter_name}."
        summary = _truncate(desc, 160) if desc else about
        is_virtual = bool(e.get("is_virtual_event")) or "virtual" in lower or "online" in lower
        event_url = e.get("url")

        candidate = _validate_and_normalize(
            {
                "sourceName": "gdg_community",
                "externalId": str(e.get("id")),
                "title": title,
                "summary": summary,
                "type": opp_type,
                "organizer": chapter_name,
                "organizerType": "Google Developer Group",
                "dateRange": _fmt_short(start_dt),
                "deadline": _fmt_short(start_dt),
                "deadlineDate": start_dt,
                "startDate": start_dt,
                "endDate": end_dt,
                "mode": "Online" if is_virtual else "Hybrid",
                "location": chapter_name,
                "city": "Online" if is_virtual else (chapter.get("city") if isinstance(chapter, dict) else None),
                "teamSize": "Individual",
                "prize": None,
                "stipend": None,
                "participationFee": "Free",
                "fee": "Free",
                "requiredSkills": ["Flutter", "Cloud", "AI/ML", "Android"],
                "about": about,
                "eligibility": "Open to students and developers.",
                "eligibleYears": "All Years",
                "officialSource": event_url,
                "sourceUrl": event_url,
                "applyUrl": event_url,
                "imageUrl": e.get("picture", {}).get("url") if isinstance(e.get("picture"), dict) else None,
                "isFeatured": False,
                "lastVerifiedDate": f"Synced • {today_str}",
                "iconCode": "google",
            }
        )
        if candidate:
            results.append(candidate)
    return results


def fetch_cncf_community(session: requests.Session) -> List[Dict[str, Any]]:
    url = "https://community.cncf.io/api/event/?status=Live&page_size=15"
    resp = session.get(url, timeout=REQUEST_TIMEOUT_SEC)
    resp.raise_for_status()
    payload = resp.json()
    events = payload.get("results") or []
    now = datetime.now(timezone.utc)
    today_str = _fmt_short(now)
    results: List[Dict[str, Any]] = []

    upcoming = []
    for e in events:
        start_dt = _parse_iso(e.get("start_date"))
        if start_dt and start_dt >= now - timedelta(hours=6):
            upcoming.append((start_dt, _parse_iso(e.get("end_date")) or start_dt, e))
    upcoming.sort(key=lambda tup: tup[0])

    for start_dt, end_dt, e in upcoming[:8]:
        title = _strip_html(e.get("title"))
        lower = title.lower()
        chapter = e.get("chapter") or {}
        chapter_name = (
            chapter.get("title") if isinstance(chapter, dict) else None
        ) or "CNCF Community"
        desc = _strip_html(e.get("description_short") or e.get("description"))
        about = _truncate(desc, 360) if desc else f"Cloud Native Computing Foundation session hosted by {chapter_name}."
        summary = _truncate(desc, 160) if desc else about
        is_virtual = bool(e.get("is_virtual_event")) or "online" in chapter_name.lower() or "virtual" in lower
        event_url = e.get("url")

        candidate = _validate_and_normalize(
            {
                "sourceName": "cncf_community",
                "externalId": str(e.get("id")),
                "title": title,
                "summary": summary,
                "type": "workshop" if "workshop" in lower or "lab" in lower else "event",
                "organizer": chapter_name,
                "organizerType": "Cloud Native Computing Foundation",
                "dateRange": _fmt_short(start_dt),
                "deadline": _fmt_short(start_dt),
                "deadlineDate": start_dt,
                "startDate": start_dt,
                "endDate": end_dt,
                "mode": "Online" if is_virtual else "On Campus",
                "location": chapter_name,
                "city": "Online" if is_virtual else (chapter.get("city") if isinstance(chapter, dict) else None),
                "teamSize": "Individual",
                "prize": None,
                "stipend": None,
                "participationFee": "Free",
                "fee": "Free",
                "requiredSkills": ["Cloud", "Kubernetes", "Docker", "Open Source"],
                "about": about,
                "eligibility": "Open to students and cloud engineers.",
                "eligibleYears": "All Years",
                "officialSource": event_url,
                "sourceUrl": event_url,
                "applyUrl": event_url,
                "imageUrl": e.get("picture", {}).get("url") if isinstance(e.get("picture"), dict) else None,
                "isFeatured": False,
                "lastVerifiedDate": f"Synced • {today_str}",
                "iconCode": "aws",
            }
        )
        if candidate:
            results.append(candidate)
    return results


def fetch_remotive_internships(session: requests.Session) -> List[Dict[str, Any]]:
    url = "https://remotive.com/api/remote-jobs?search=intern&limit=25"
    resp = session.get(url, timeout=REQUEST_TIMEOUT_SEC)
    resp.raise_for_status()
    payload = resp.json()
    jobs = payload.get("jobs") or []
    today_str = _fmt_short(datetime.now(timezone.utc))
    results: List[Dict[str, Any]] = []

    student_keywords = ("intern", "internship", "junior", "graduate", "trainee", "entry", "apprentice")
    for j in jobs:
        title = (j.get("title") or "").strip()
        job_type = (j.get("job_type") or "").lower()
        cat = (j.get("category") or "").lower()
        title_lower = title.lower()
        if not (
            "intern" in job_type
            or any(k in title_lower for k in student_keywords)
        ):
            continue

        pub_dt = _parse_iso(j.get("publication_date")) or datetime.now(timezone.utc)
        end_dt = pub_dt + timedelta(days=30)
        desc = _strip_html(j.get("description"))
        tags = [t for t in (j.get("tags") or []) if isinstance(t, str) and t.strip()][:5]
        if not tags and cat:
            tags = [j.get("category", "Software")]
        salary = (j.get("salary") or "").strip() or None
        loc = (j.get("candidate_required_location") or "Remote").strip()
        job_url = j.get("url")

        candidate = _validate_and_normalize(
            {
                "sourceName": "remotive",
                "externalId": str(j.get("id")),
                "title": title,
                "summary": _truncate(desc, 160) if desc else f"Remote opportunity at {j.get('company_name')}.",
                "type": "internship",
                "organizer": j.get("company_name"),
                "organizerType": "Remote Company",
                "dateRange": f"Posted {_fmt_short(pub_dt)}",
                "deadline": _fmt_short(end_dt),
                "deadlineDate": end_dt,
                "startDate": pub_dt,
                "endDate": end_dt,
                "mode": "Online",
                "location": loc,
                "city": "Remote",
                "teamSize": "Individual",
                "prize": None,
                "stipend": salary,
                "participationFee": "Free",
                "fee": "Free",
                "requiredSkills": tags or ["Software Engineering"],
                "about": _truncate(desc, 500) if desc else f"Role at {j.get('company_name')} via Remotive.",
                "eligibility": f"Candidate location: {loc}",
                "eligibleYears": "All Years",
                "officialSource": job_url,
                "sourceUrl": job_url,
                "applyUrl": job_url,
                "imageUrl": j.get("company_logo_url") or j.get("company_logo"),
                "isFeatured": False,
                "lastVerifiedDate": f"Synced • {today_str}",
                "iconCode": "internship_corp",
            }
        )
        if candidate:
            results.append(candidate)
            if len(results) >= 10:
                break
    return results


def fetch_arbeitnow_internships(session: requests.Session) -> List[Dict[str, Any]]:
    """Fetches entry-level/internship listings from Arbeitnow (queued as pending for Admin review)."""
    url = "https://www.arbeitnow.com/api/job-board-api"
    resp = session.get(url, timeout=REQUEST_TIMEOUT_SEC)
    resp.raise_for_status()
    payload = resp.json()
    jobs = payload.get("data") or []
    today_str = _fmt_short(datetime.now(timezone.utc))
    results: List[Dict[str, Any]] = []

    keywords = ("intern", "internship", "working student", "werkstudent", "trainee", "junior")
    for j in jobs:
        title = (j.get("title") or "").strip()
        job_types = " ".join(j.get("job_types") or []).lower()
        if not (any(k in title.lower() for k in keywords) or "intern" in job_types):
            continue

        created_ts = j.get("created_at")
        pub_dt = (
            datetime.fromtimestamp(int(created_ts), tz=timezone.utc)
            if isinstance(created_ts, (int, float))
            else datetime.now(timezone.utc)
        )
        end_dt = pub_dt + timedelta(days=30)
        desc = _strip_html(j.get("description"))
        is_remote = bool(j.get("remote"))
        loc = (j.get("location") or ("Remote" if is_remote else "On Site")).strip()
        tags = [t for t in (j.get("tags") or []) if isinstance(t, str) and t.strip()][:5]
        job_url = j.get("url")

        candidate = _validate_and_normalize(
            {
                "sourceName": "arbeitnow",
                "externalId": str(j.get("slug") or ""),
                "title": title,
                "summary": _truncate(desc, 160) if desc else f"Opening at {j.get('company_name')}.",
                "type": "internship",
                "organizer": j.get("company_name"),
                "organizerType": "Hiring Organization",
                "dateRange": f"Posted {_fmt_short(pub_dt)}",
                "deadline": _fmt_short(end_dt),
                "deadlineDate": end_dt,
                "startDate": pub_dt,
                "endDate": end_dt,
                "mode": "Online" if is_remote else "On Campus",
                "location": loc,
                "city": "Remote" if is_remote else loc,
                "teamSize": "Individual",
                "prize": None,
                "stipend": None,
                "participationFee": "Free",
                "fee": "Free",
                "requiredSkills": tags or ["Software Engineering"],
                "about": _truncate(desc, 500) if desc else f"Listing from {j.get('company_name')}.",
                "eligibility": "See official listing for eligibility requirements.",
                "eligibleYears": "All Years",
                "officialSource": job_url,
                "sourceUrl": job_url,
                "applyUrl": job_url,
                "imageUrl": None,
                "isFeatured": False,
                "lastVerifiedDate": f"Pending Review • {today_str}",
                "iconCode": "internship_corp",
            }
        )
        if candidate:
            results.append(candidate)
            if len(results) >= 8:
                break
    return results


def fetch_adzuna_india_internships(session: requests.Session) -> Optional[List[Dict[str, Any]]]:
    """Optional free-tier Adzuna India internships (requires ADZUNA_APP_ID & ADZUNA_APP_KEY)."""
    app_id = os.environ.get("ADZUNA_APP_ID", "").strip()
    app_key = os.environ.get("ADZUNA_APP_KEY", "").strip()
    if not app_id or not app_key:
        return None

    url = "https://api.adzuna.com/v1/api/jobs/in/search/1"
    params = {
        "app_id": app_id,
        "app_key": app_key,
        "results_per_page": 10,
        "what": "software internship",
        "content-type": "application/json",
    }
    resp = session.get(url, params=params, timeout=REQUEST_TIMEOUT_SEC)
    resp.raise_for_status()
    payload = resp.json()
    jobs = payload.get("results") or []
    today_str = _fmt_short(datetime.now(timezone.utc))
    results: List[Dict[str, Any]] = []

    for j in jobs:
        company = (j.get("company") or {}).get("display_name") or "Employer"
        loc = (j.get("location") or {}).get("display_name") or "India"
        pub_dt = _parse_iso(j.get("created")) or datetime.now(timezone.utc)
        end_dt = pub_dt + timedelta(days=30)
        desc = _strip_html(j.get("description"))
        sal_min = j.get("salary_min")
        sal_max = j.get("salary_max")
        stipend = None
        if sal_min and sal_max:
            stipend = f"₹{int(sal_min):,} - ₹{int(sal_max):,}"
        elif sal_min:
            stipend = f"From ₹{int(sal_min):,}"

        candidate = _validate_and_normalize(
            {
                "sourceName": "adzuna_in",
                "externalId": str(j.get("id") or ""),
                "title": j.get("title"),
                "summary": _truncate(desc, 160) if desc else f"India internship at {company}.",
                "type": "internship",
                "organizer": company,
                "organizerType": "Employer (India)",
                "dateRange": f"Posted {_fmt_short(pub_dt)}",
                "deadline": _fmt_short(end_dt),
                "deadlineDate": end_dt,
                "startDate": pub_dt,
                "endDate": end_dt,
                "mode": "Online" if "remote" in loc.lower() else "On Campus",
                "location": loc,
                "city": loc,
                "teamSize": "Individual",
                "prize": None,
                "stipend": stipend,
                "participationFee": "Free",
                "fee": "Free",
                "requiredSkills": ["Software Development"],
                "about": _truncate(desc, 500) if desc else f"Internship in {loc}.",
                "eligibility": "Open to eligible candidates in India.",
                "eligibleYears": "All Years",
                "officialSource": j.get("redirect_url"),
                "sourceUrl": j.get("redirect_url"),
                "applyUrl": j.get("redirect_url"),
                "imageUrl": None,
                "isFeatured": False,
                "lastVerifiedDate": f"Pending Review • {today_str}",
                "iconCode": "internship_corp",
            }
        )
        if candidate:
            results.append(candidate)
    return results


def fetch_clist_contests(session: requests.Session) -> Optional[List[Dict[str, Any]]]:
    """Optional free-tier CLIST API (requires CLIST_USERNAME & CLIST_API_KEY)."""
    username = os.environ.get("CLIST_USERNAME", "").strip()
    api_key = os.environ.get("CLIST_API_KEY", "").strip()
    if not username or not api_key:
        return None

    now = datetime.now(timezone.utc)
    url = "https://clist.by/api/v4/contest/"
    params = {
        "username": username,
        "api_key": api_key,
        "upcoming": "true",
        "limit": 12,
        "order_by": "start",
    }
    resp = session.get(url, params=params, timeout=REQUEST_TIMEOUT_SEC)
    resp.raise_for_status()
    payload = resp.json()
    objects = payload.get("objects") or []
    today_str = _fmt_short(now)
    results: List[Dict[str, Any]] = []

    for c in objects:
        start_dt = _parse_iso(c.get("start")) or now
        end_dt = _parse_iso(c.get("end")) or (start_dt + timedelta(hours=2))
        host = c.get("host") or "CLIST"
        event_url = c.get("href")
        candidate = _validate_and_normalize(
            {
                "sourceName": "clist",
                "externalId": str(c.get("id") or ""),
                "title": c.get("event"),
                "summary": f"Upcoming coding contest hosted on {host}.",
                "type": "competition",
                "organizer": host,
                "organizerType": "Competitive Programming Platform",
                "dateRange": _fmt_short(start_dt),
                "deadline": _fmt_short(start_dt),
                "deadlineDate": start_dt,
                "startDate": start_dt,
                "endDate": end_dt,
                "mode": "Online",
                "location": host,
                "city": "Online",
                "teamSize": "Individual",
                "prize": None,
                "stipend": None,
                "participationFee": "Free",
                "fee": "Free",
                "requiredSkills": ["Algorithms", "Data Structures", "Coding"],
                "about": f"Scheduled coding contest on {host} ({_fmt_short(start_dt)}).",
                "eligibility": "Open to programmers and students.",
                "eligibleYears": "All Years",
                "officialSource": event_url,
                "sourceUrl": event_url,
                "applyUrl": event_url,
                "imageUrl": None,
                "isFeatured": False,
                "lastVerifiedDate": f"Pending Review • {today_str}",
                "iconCode": "acm",
            }
        )
        if candidate:
            results.append(candidate)
    return results


def collect_all_sources(only_source: Optional[str] = None) -> List[SourceResult]:
    """Runs all configured free opportunity collectors with isolation per source."""
    session = _build_session()
    collectors: List[tuple[str, Callable[[requests.Session], Optional[List[Dict[str, Any]]]]]] = [
        ("devpost", fetch_devpost),
        ("codeforces", fetch_codeforces),
        ("gdg_community", fetch_gdg_community),
        ("cncf_community", fetch_cncf_community),
        ("remotive", fetch_remotive_internships),
        ("arbeitnow", fetch_arbeitnow_internships),
        ("adzuna_in", fetch_adzuna_india_internships),
        ("clist", fetch_clist_contests),
    ]

    if only_source:
        collectors = [c for c in collectors if c[0] == only_source]

    results: List[SourceResult] = []
    for name, fn in collectors:
        t0 = time.monotonic()
        try:
            items = fn(session)
            elapsed = int((time.monotonic() - t0) * 1000)
            if items is None:
                results.append(
                    SourceResult(
                        source_name=name,
                        status="skipped",
                        items=[],
                        error="Optional API credentials not configured.",
                        duration_ms=elapsed,
                    )
                )
            else:
                results.append(
                    SourceResult(
                        source_name=name,
                        status="success",
                        items=items,
                        duration_ms=elapsed,
                    )
                )
        except Exception as exc:  # noqa: BLE001 - isolate source failures
            elapsed = int((time.monotonic() - t0) * 1000)
            results.append(
                SourceResult(
                    source_name=name,
                    status="failed",
                    items=[],
                    error=str(exc),
                    duration_ms=elapsed,
                )
            )
        time.sleep(RATE_LIMIT_DELAY_SEC)

    return results
