# CampusConnect AI — Smart Campus Opportunity Platform

**CampusConnect AI** is a mobile application and full-stack platform built with **Flutter**, **Dart**, **Node.js**, **Express.js**, and **Prisma/PostgreSQL**. It replicates the UI/UX design specifications from the official CampusConnect AI design reference.

---

## 📱 Visual Design System & Screens Implemented

1. **Brand Showcase & Splash Screen** (`/splash`)
   - CampusConnect AI graduation logo with sparkles
   - Tagline: *"Discover Opportunities. Build Teams. Grow Your Career."*
   - Category badges (Hackathons, Internships, Events, Scholarships)
   - Metrics banner (1000+ Opportunities, 500+ Colleges, 10K+ Students, 200+ Organizers)

2. **Welcome & Onboarding Screen** (`/welcome`)
   - Headline: *"Your Campus. More Opportunities."*
   - Student collaboration illustration
   - Primary purple **Get Started** button & outlined **Sign In** button
   - 3-step page indicators

3. **Student Home Dashboard** (`/home`)
   - Header with student greeting (*"Hi, Alex! 👋"*), notification badge, and avatar
   - Search bar: *"Search opportunities, skills, teams..."*
   - **Featured Hackathon** purple gradient banner (*Campus Innovation Hackathon 2025, ₹2,00,000 Prize Pool*)
   - **Upcoming Opportunities** cards (*GDSC, Summer Internship Program, College Tech Fest 2025*)
   - **Deadline Reminder** card in lavender
   - Bottom navigation bar with 5 destinations and unread notification badge

4. **Explore Opportunities Screen** (`/explore`)
   - Filterable search bar with tune icon
   - 4 Category cards: **Hackathons**, **Internships**, **Events**, **Scholarships**
   - **Popular Opportunities** list
   - Floating action pill bar: **Filter**, **Sort**, **Grid/List View**
   - Interactive filter modal (Mode: Online, Hybrid, On Campus; Categories)

5. **Opportunity Details Screen** (`/opportunity/:id`)
   - Visual header with technology motifs & bookmark button
   - Badges: `[Hackathon]` and `[Verified]`
   - Organizer profile: *TechNova Foundation (College & Youth Organization)*
   - 4-tile grid: Dates *(Apr 12 - Apr 14)*, Mode *(Online)*, Team Size *(2 - 4)*, Prize Pool *(₹2,00,000)*
   - Required skills chips: `React`, `Python`, `UI/UX`, `Problem Solving`
   - About & Eligibility sections
   - Sticky bottom bar: **Apply Now** and **Visit Official Source**

6. **My Applications Screen** (`/applications`)
   - Filter tabs: **All**, **Applied**, **Interview**, **Offer**
   - Application cards with status badges and submission dates
   - Tap-to-update application status modal

7. **AI Career Assistant Screen** (`/ai-assistant`)
   - Header: *AI Career Assistant* with `[Beta]` badge
   - Right-aligned student prompt bubble: *"Analyze my profile and suggest improvements for my career."*
   - Left-aligned AI response with bot avatar:
     - Bulleted **Skill Gap Analysis** (*Advanced Python, System Design, Cloud Computing, Communication Skills*)
     - **Personalized Learning Roadmap** card with step durations
   - Quick prompt suggestion chips
   - Bottom input field with send button

8. **Student Profile Screen** (`/profile`)
   - Alex Johnson avatar, degree (*B.Tech Computer Science*), year and college
   - Stats row: **12 Applications | 8 Saved | 2 Teams**
   - Verified Skills chips with *+3* counter and *View All*
   - Navigation links: Saved Opportunities, My Teams, Application History, Submit Opportunity, Administrator Review Queue, Settings, Logout

9. **Find Your Team Screen** (`/teams`)
   - Category filters: *All*, *Hackathon*, *Internship*, *Event*
   - Team cards: *AI & ML Dream Team (3/4 members, 2 needed)*, *Web Development Squad (2/4 members, 1 needed)*
   - Dynamic **Join Team** request action
   - **Create Team** flow with max members and required skills

10. **Submit Opportunity Screen** (`/submit-opportunity`)
    - 3-step progress stepper: **1. Details**, **2. Requirements**, **3. Review**
    - Multi-step validation and source link verification
    - Directly routes new submissions into the pending review queue

11. **Administrator Review Queue** (`/admin`)
    - Status tabs: **Pending (8)**, **Approved**, **Rejected**
    - One-click **Approve** (publishes immediately to public explore feed)
    - **Reject** with required rejection reason dialog

---

## 🚀 Running the Project (Windows PowerShell)

### 1. Flutter Mobile App

Navigate into the Flutter application folder:

```powershell
cd f:\app\campusconnect_ai
flutter pub get
```

To run the application on Chrome:
```powershell
flutter run -d chrome
```

To run on Windows Desktop:
```powershell
flutter run -d windows
```

To run on Android Emulator (if started):
```powershell
flutter run -d android
```

To run automated tests and static analysis:
```powershell
flutter analyze
flutter test
```

### 2. Node.js / Express Backend

Open a separate terminal window and navigate into the backend folder:

```powershell
cd f:\app\backend
npm install
npm test
npm start
```

The backend server runs on `http://localhost:5000`.

---

## 🎨 Color Tokens & Theme Configuration

| Token | Hex Value | Role |
|---|---|---|
| Primary Purple | `#6547FF` | Brand buttons, active tabs, accents |
| Deep Purple | `#4930DB` | Gradient end, headers |
| Light Lavender | `#F1EEFF` | Card backgrounds, pill tags |
| Background | `#F8F8FF` | Main scaffold surface |
| Primary Text | `#101D54` | Headings and titles |
| Secondary Text | `#6B76A4` | Subtitles, labels, metadata |
| Success Green | `#28C995` | Verified badges, Applied status |
| Warning Yellow | `#FFB800` | Interview status, scholarships |
| Error Red | `#FF647C` | Rejections, unread notifications |
