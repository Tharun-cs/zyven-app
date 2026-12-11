# Zyven — Real-Time Firestore & GitHub Actions Setup Guide

## 1. Firebase Configuration (`zyven-41288`)

### A. Enable Authentication Providers
In **Firebase Console → Build → Authentication → Sign-in method**:
1. Enable **Email/Password**.
2. Enable **Google** (ensure your Android SHA-1 from `android/app/google-services.json` is added under Project Settings).

### B. Deploy Firestore Rules & Indexes
From PowerShell inside `f:\app\campusconnect_ai`:
```powershell
firebase login
firebase deploy --only firestore --project zyven-41288
```
Rules file: [firestore.rules](campusconnect_ai/firestore.rules)  
Indexes file: [firestore.indexes.json](campusconnect_ai/firestore.indexes.json)

### C. Grant Administrator Access (`admins/{uid}`)
Client apps cannot self-assign admin privileges. To authorize an admin user:
1. Have the user register or sign in once (or create their user in Firebase Authentication).
2. Copy their **User UID** from **Firebase Console → Authentication → Users**.
3. Open **Firestore Database → Start collection → `admins`**, set **Document ID = `<USER_UID>`**, and add field `grantedAt` (timestamp or string) + `email` (string).

---

## 2. GitHub Actions Automatic 6-Hour Sync (Zero Cost)

Workflow file: [.github/workflows/sync_opportunities.yml](.github/workflows/sync_opportunities.yml)  
Python collector: [sync/sync_opportunities.py](sync/sync_opportunities.py)

### A. Add Repository Secrets
In your GitHub repository → **Settings → Secrets and variables → Actions → New repository secret**:

- **Required**:
  - `FIREBASE_SERVICE_ACCOUNT_JSON`: Full contents of your Firebase Admin service account JSON key *(never commit `firebase-service-account.json` to Git)*.
- **Optional Free-Tier APIs** *(skipped cleanly if omitted)*:
  - `ADZUNA_APP_ID` and `ADZUNA_APP_KEY` (India internships via Adzuna free developer tier)
  - `CLIST_USERNAME` and `CLIST_API_KEY` (Multi-platform coding contests via CLIST free tier)

### B. Schedule & Manual Testing
- Automatic schedule: `0 */6 * * *` (every 6 hours, runs even when your laptop is off).
- Manual trigger: **GitHub → Actions → Zyven Opportunity Sync → Run workflow**.

---

## 3. PowerShell Commands (Local Testing & Mobile Run)

### Python Sync Collector
```powershell
cd f:\app
python -m pip install -r sync/requirements.txt
python -m unittest sync/test_sync.py -v
python sync/sync_opportunities.py --dry-run
python sync/sync_opportunities.py
```

### Flutter App (Analyze, Test, Build, Run on Mobile)
```powershell
cd f:\app\campusconnect_ai
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
adb devices -l
adb reverse tcp:5000 tcp:5000
flutter run
```

### Optional Email OTP Helper (`f:\app\backend`)
Only needed if you want custom SMTP/Resend 6-digit email OTP verification in addition to Firebase Auth:
```powershell
cd f:\app\backend
npm install
npm test
npm start
```

---

## 4. Verified Free Opportunity Sources & Free-Tier Limitations

| Source | Category | Publication Policy | Auth Required |
|---|---|---|---|
| **Devpost** (`devpost.com/api/hackathons`) | Hackathons | Auto-published if valid | None |
| **Codeforces** (`codeforces.com/api/contest.list`) | Coding Competitions | Auto-published if valid | None |
| **GDG Community** (`gdg.community.dev/api/event/`) | Workshops / Events | Auto-published if valid | None |
| **CNCF Community** (`community.cncf.io/api/event/`) | Cloud Events / Workshops | Auto-published if valid | None |
| **Remotive** (`remotive.com/api/remote-jobs`) | Remote Internships | Auto-published if valid | None |
| **Arbeitnow** (`arbeitnow.com/api/job-board-api`) | Internships / Junior | Queued `pending` for Admin | None |
| **Adzuna India** (`api.adzuna.com`) | India Internships | Queued `pending` for Admin | Optional free key |
| **CLIST** (`clist.by/api/v4/contest/`) | Coding Contests | Queued `pending` for Admin | Optional free key |

### Free-Tier & Source Limitations
- **Scholarships**: No free, official, open REST API exists for Indian government (`scholarships.gov.in`) or university scholarships that permits automated API redistribution without scraping. To comply with zero-scraping/no-fake-data rules, Scholarships are managed directly through Admin publishing or approved Student submissions in Firestore.
- **Firebase Spark Plan**: Cloud Firestore includes 50K reads / 20K writes / 20K deletes per day free. The Python collector reads existing IDs once per 6-hour run and skips unchanged records (`unchangedCount`) to preserve write quota.
- **GitHub Actions**: Public repositories get unlimited free minutes; private repositories include 2,000 free minutes/month (a 6-hour sync taking ~30s uses ~60 minutes/month).
