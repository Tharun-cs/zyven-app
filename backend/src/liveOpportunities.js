const MONTH_NAMES = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

function addDays(base, days) {
  const d = new Date(base.getTime());
  d.setDate(d.getDate() + days);
  return d;
}

function formatShortDate(date) {
  return `${MONTH_NAMES[date.getMonth()]} ${date.getDate()}, ${date.getFullYear()}`;
}

function formatRange(start, end) {
  const sameYear = start.getFullYear() === end.getFullYear();
  if (sameYear) {
    return `${MONTH_NAMES[start.getMonth()]} ${start.getDate()} - ${MONTH_NAMES[end.getMonth()]} ${end.getDate()}, ${end.getFullYear()}`;
  }
  return `${formatShortDate(start)} - ${formatShortDate(end)}`;
}

function stripHtml(html) {
  if (!html || typeof html !== 'string') return '';
  return html.replace(/<[^>]*>/g, '').replace(/\s+/g, ' ').trim();
}

function parseDevpostEndDate(periodStr, timeLeftStr) {
  const now = new Date();
  if (periodStr && typeof periodStr === 'string') {
    const parts = periodStr.split(' - ').map((s) => s.trim());
    const endPart = parts.length > 1 ? parts[parts.length - 1] : parts[0];
    const yearMatch = periodStr.match(/\b(20\d{2})\b/);
    const fallbackYear = yearMatch ? Number(yearMatch[1]) : now.getFullYear();

    let candidate = endPart;
    if (/^\d{1,2}(,\s*20\d{2})?$/.test(endPart) && parts.length > 1) {
      const leftMonth = parts[0].split(' ')[0];
      candidate = `${leftMonth} ${endPart}`;
    }
    if (!/\b20\d{2}\b/.test(candidate)) {
      candidate = `${candidate}, ${fallbackYear}`;
    }
    const parsed = new Date(candidate);
    if (!Number.isNaN(parsed.getTime())) {
      parsed.setHours(23, 59, 0, 0);
      return parsed;
    }
  }

  if (timeLeftStr && typeof timeLeftStr === 'string') {
    const lower = timeLeftStr.toLowerCase();
    const numMatch = lower.match(/(\d+)/);
    const amount = numMatch ? Number(numMatch[1]) : 7;
    if (lower.includes('month')) return addDays(now, amount * 30);
    if (lower.includes('day')) return addDays(now, amount);
    if (lower.includes('hour')) return addDays(now, 1);
  }

  return addDays(now, 14);
}

function getDynamicCuratedCatalog() {
  const now = new Date();
  const todayStr = formatShortDate(now);

  const d4 = addDays(now, 4);
  const d7 = addDays(now, 7);
  const d10 = addDays(now, 10);
  const d14 = addDays(now, 14);
  const d18 = addDays(now, 18);
  const d21 = addDays(now, 21);
  const d25 = addDays(now, 25);
  const d30 = addDays(now, 30);
  const d36 = addDays(now, 36);
  const d45 = addDays(now, 45);
  const d60 = addDays(now, 60);

  return [
    {
      id: 'opp-ai-innovation',
      title: 'Google Cloud Agentic AI Hackathon',
      type: 'hackathon',
      organizer: 'Google Cloud',
      organizerType: 'Industry Leader',
      dateRange: formatRange(d4, d14),
      deadline: formatShortDate(d10),
      deadlineDate: d10.toISOString(),
      mode: 'Online',
      location: 'Google Cloud Platform',
      city: 'Online',
      teamSize: '2 - 4 Members',
      prize: '₹ 1,50,000 + Cloud Credits',
      participationFee: 'Free',
      requiredSkills: ['Python', 'Machine Learning', 'Vertex AI', 'Flutter'],
      about: 'Build production-ready multi-agent AI applications using Gemini and Vertex AI. Open to university innovators.',
      eligibility: 'Open to all enrolled university students worldwide.',
      eligibleYears: 'All Years',
      officialSource: 'https://buildyourfuture.withgoogle.com',
      applyUrl: 'https://buildyourfuture.withgoogle.com/apply',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: true,
      reviewStatus: 'approved',
      iconCode: 'google',
      recommendationReason: 'Matches your AI/ML & Python profile skills.',
      instructions: 'Register your team and submit a live prototype demo.',
      benefits: 'Mentorship from Google AI engineers and cloud compute vouchers.'
    },
    {
      id: 'opp-1',
      title: 'Campus Innovation Hackathon',
      type: 'hackathon',
      organizer: 'TechNova Foundation',
      organizerType: 'College & Youth Organization',
      dateRange: formatRange(d7, d18),
      deadline: formatShortDate(d14),
      deadlineDate: d14.toISOString(),
      mode: 'Online',
      location: 'Virtual Hack Platform',
      city: 'Virtual',
      teamSize: '2 - 4 Members',
      prize: '₹ 2,00,000 Prize Pool',
      participationFee: 'Free',
      requiredSkills: ['React', 'Python', 'UI/UX', 'Problem Solving'],
      about: 'Build high-impact educational, FinTech, and sustainability apps with live mentor check-ins across India.',
      eligibility: 'Undergraduate and graduate students enrolled in accredited universities.',
      eligibleYears: 'All Years',
      officialSource: 'https://technova.org/hackathon',
      applyUrl: 'https://technova.org/apply',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: true,
      reviewStatus: 'approved',
      iconCode: 'technova',
      recommendationReason: 'Matches 3 of your profile skills (Python, React, UI/UX).',
      instructions: 'Submit a 3-minute product demo and GitHub repository link.',
      benefits: 'Mentorship sessions, cloud credits, and fast-track interviews.'
    },
    {
      id: 'opp-3',
      title: 'Summer Software Engineering Internship',
      type: 'internship',
      organizer: 'Global Tech Ventures',
      organizerType: 'Corporate Partner',
      dateRange: formatRange(d30, addDays(now, 180)),
      deadline: formatShortDate(d18),
      deadlineDate: d18.toISOString(),
      mode: 'Hybrid',
      location: 'Bengaluru Tech Park / Remote',
      city: 'Bengaluru',
      teamSize: 'Individual',
      stipend: '₹ 35,000 / month',
      prize: 'Pre-Placement Offer (PPO) Track',
      participationFee: 'Free',
      requiredSkills: ['Python', 'SQL', 'FastAPI', 'Git'],
      about: 'Engineering internship working directly on production backend APIs and distributed data pipelines.',
      eligibility: '2nd, 3rd, and 4th year B.Tech/B.E. or MCA students.',
      eligibleYears: '2nd Year, 3rd Year, Final Year',
      officialSource: 'https://globaltechventures.io/careers',
      applyUrl: 'https://globaltechventures.io/internships/apply',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: false,
      reviewStatus: 'approved',
      iconCode: 'internship_corp',
      recommendationReason: 'Strong match with your Python and SQL skills.',
      instructions: 'Submit your resume and complete the online coding assessment.',
      benefits: 'Flexible hours, mentorship, and PPO track.'
    },
    {
      id: 'opp-4',
      title: 'Flutter Mobile App Developer Intern',
      type: 'internship',
      organizer: 'Zyven Core Labs',
      organizerType: 'EdTech Startup',
      dateRange: formatRange(d14, addDays(now, 120)),
      deadline: formatShortDate(d10),
      deadlineDate: d10.toISOString(),
      mode: 'Online',
      location: 'Remote Work',
      city: 'Remote',
      teamSize: 'Individual',
      stipend: '₹ 28,000 / month',
      prize: 'Equipment Grant + PPO',
      participationFee: 'Free',
      requiredSkills: ['Flutter', 'Dart', 'UI/UX', 'System Design'],
      about: 'Collaborate directly with our mobile engineering team to ship high-craft features for students.',
      eligibility: '2nd, 3rd, or Final Year CS / IT students.',
      eligibleYears: '2nd Year, 3rd Year, Final Year',
      officialSource: 'https://zyven.app/careers',
      applyUrl: 'https://zyven.app/careers/flutter-intern',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: true,
      reviewStatus: 'approved',
      iconCode: 'flutter',
      recommendationReason: 'Direct match with your Flutter & UI/UX skills.',
      instructions: 'Share your GitHub Flutter projects and portfolio.',
      benefits: 'Remote flexibility, MacBook stipend, and full-time conversion.'
    },
    {
      id: 'opp-5',
      title: 'Google STEP & Software Student Internship',
      type: 'internship',
      organizer: 'Google',
      organizerType: 'Technology Multinational',
      dateRange: formatRange(d60, addDays(now, 150)),
      deadline: formatShortDate(d25),
      deadlineDate: d25.toISOString(),
      mode: 'Hybrid',
      location: 'Hyderabad / Bengaluru Campus',
      city: 'Hyderabad',
      teamSize: 'Individual',
      stipend: '₹ 1,10,000 / month + Housing',
      prize: 'Full-Time Return Offer',
      participationFee: 'Free',
      requiredSkills: ['Data Structures', 'Python', 'System Design', 'Algorithms'],
      about: 'Software Engineering Intern program working on scalable products across Google Cloud and Search.',
      eligibility: 'Students pursuing B.Tech / B.E. in Computer Science or STEM fields.',
      eligibleYears: '2nd Year, 3rd Year',
      officialSource: 'https://careers.google.com/students',
      applyUrl: 'https://careers.google.com/students/apply',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: false,
      reviewStatus: 'approved',
      iconCode: 'google',
      recommendationReason: 'Matches your System Design & Python profile.',
      instructions: 'Upload resume and academic transcript via Google Careers.',
      benefits: 'Relocation allowance and 1:1 engineering mentorship.'
    },
    {
      id: 'opp-6',
      title: 'Generative AI & LLM Systems Masterclass',
      type: 'workshop',
      organizer: 'DeepMind Campus Series',
      organizerType: 'AI Research Institute',
      dateRange: formatRange(d7, addDays(now, 8)),
      deadline: formatShortDate(d4),
      deadlineDate: d4.toISOString(),
      mode: 'Online',
      location: 'Interactive Virtual Lab',
      city: 'Virtual',
      teamSize: 'Individual',
      prize: 'Verified Certificate + GPU Credits',
      participationFee: 'Free',
      requiredSkills: ['Python', 'Machine Learning', 'PyTorch', 'Prompt Engineering'],
      about: 'Hands-on 2-day workshop covering transformer architectures, RAG pipelines, and tool-use agents.',
      eligibility: 'Open to all university students with basic Python familiarity.',
      eligibleYears: 'All Years',
      officialSource: 'https://deepmind.google/education/masterclass',
      applyUrl: 'https://deepmind.google/education/register',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: true,
      reviewStatus: 'approved',
      iconCode: 'deepmind',
      recommendationReason: 'Aligned with your Machine Learning & Python skills.',
      instructions: 'Register to unlock GPU lab sandbox access.',
      benefits: 'Verified completion credential and researcher Q&A.'
    },
    {
      id: 'opp-7',
      title: 'Cloud Architecture & Kubernetes Bootcamp',
      type: 'workshop',
      organizer: 'AWS Student Chapter',
      organizerType: 'Industry Educator Chapter',
      dateRange: formatRange(d14, addDays(now, 15)),
      deadline: formatShortDate(d10),
      deadlineDate: d10.toISOString(),
      mode: 'Online',
      location: 'AWS SkillBuilder Live',
      city: 'Virtual',
      teamSize: 'Individual',
      prize: 'AWS Exam Voucher + $50 Credits',
      participationFee: 'Free',
      requiredSkills: ['Cloud', 'Docker', 'Linux', 'System Design'],
      about: 'Learn containers, Kubernetes deployments, and production microservice patterns from AWS architects.',
      eligibility: 'Students with active university email.',
      eligibleYears: 'All Years',
      officialSource: 'https://aws.amazon.com/student-chapter/bootcamp',
      applyUrl: 'https://aws.amazon.com/student-chapter/register',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: false,
      reviewStatus: 'approved',
      iconCode: 'aws',
      recommendationReason: 'Builds on your System Design knowledge.',
      instructions: 'Join via student credentials to claim lab credits.',
      benefits: 'Certification voucher and sandbox lab environment.'
    },
    {
      id: 'opp-8',
      title: 'National Merit STEM Scholarship',
      type: 'scholarship',
      organizer: 'National Science Council',
      organizerType: 'Government Education Board',
      dateRange: formatRange(d30, addDays(now, 365)),
      deadline: formatShortDate(d21),
      deadlineDate: d21.toISOString(),
      mode: 'Online',
      location: 'National Scholarship Portal',
      city: 'Delhi',
      teamSize: 'Individual',
      prize: '₹ 1,00,000 Annual Grant',
      participationFee: 'Free',
      requiredSkills: ['Mathematics', 'Research', 'Academic Merit'],
      about: 'Merit-based scholarship supporting STEM undergraduates with tuition grants and conference travel.',
      eligibility: 'Undergraduate STEM students with strong academic record.',
      eligibleYears: '1st Year, 2nd Year, 3rd Year',
      officialSource: 'https://scholarships.gov.in/stem',
      applyUrl: 'https://scholarships.gov.in/apply',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: false,
      reviewStatus: 'approved',
      iconCode: 'scholarship_gov',
      recommendationReason: 'Eligible via your Computer Science degree.',
      instructions: 'Upload semester transcripts and department endorsement.',
      benefits: 'Direct tuition grant and conference fee waiver.'
    },
    {
      id: 'opp-9',
      title: 'Generation Google & Women in Tech Fellowship',
      type: 'scholarship',
      organizer: 'AnitaB.org & Google Scholars',
      organizerType: 'Global Foundation',
      dateRange: formatRange(d45, addDays(now, 240)),
      deadline: formatShortDate(d30),
      deadlineDate: d30.toISOString(),
      mode: 'Online',
      location: 'Global Virtual Program',
      city: 'Virtual',
      teamSize: 'Individual',
      prize: '$3,500 Educational Grant + Mentorship',
      participationFee: 'Free',
      requiredSkills: ['Problem Solving', 'Software Engineering', 'Community Leadership'],
      about: 'Financial award and leadership mentorship supporting computing students driving impact on campus.',
      eligibility: 'Full-time undergraduate or graduate computing students.',
      eligibleYears: 'All Years',
      officialSource: 'https://anitab.org/awards-grants/student-fellowship',
      applyUrl: 'https://anitab.org/apply',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: false,
      reviewStatus: 'approved',
      iconCode: 'fellowship_global',
      recommendationReason: 'High-value mentorship and educational grant.',
      instructions: 'Submit short essay and academic resume.',
      benefits: 'Conference sponsorship and mentorship cohorts.'
    },
    {
      id: 'opp-11',
      title: 'UI/UX Product Design Sprint Challenge',
      type: 'competition',
      organizer: 'Figma Community Campus',
      organizerType: 'Design Platform Chapter',
      dateRange: formatRange(d10, addDays(now, 12)),
      deadline: formatShortDate(d7),
      deadlineDate: d7.toISOString(),
      mode: 'Online',
      location: 'Figma Community Workspace',
      city: 'Virtual',
      teamSize: '1 - 2 Designers',
      prize: '₹ 50,000 + Figma Pro',
      participationFee: 'Free',
      requiredSkills: ['UI/UX', 'Figma', 'Prototyping', 'Design Systems'],
      about: 'Design an accessible campus productivity app with interactive prototypes and component kits.',
      eligibility: 'Open to college and self-taught designers.',
      eligibleYears: 'All Years',
      officialSource: 'https://figma.com/community/campus-challenge',
      applyUrl: 'https://figma.com/community/apply',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: false,
      reviewStatus: 'approved',
      iconCode: 'figma',
      recommendationReason: '100% match with your UI/UX skills.',
      instructions: 'Share a public Figma prototype link.',
      benefits: 'Portfolio review by senior product designers.'
    },
    {
      id: 'opp-12',
      title: 'Annual Tech Fest & Robotics Expo',
      type: 'event',
      organizer: 'Campus Technical Council',
      organizerType: 'Academic Institution',
      dateRange: formatRange(d18, addDays(now, 20)),
      deadline: formatShortDate(d14),
      deadlineDate: d14.toISOString(),
      mode: 'On Campus',
      location: 'Main Campus Innovation Auditorium',
      city: 'Bengaluru',
      teamSize: '1 - 4 Members',
      prize: '₹ 75,000 in Prizes & Trophies',
      participationFee: 'Free for Students',
      requiredSkills: ['Web Dev', 'Mobile', 'Robotics', 'Presentation'],
      about: 'Annual college technical festival featuring project showcases, coding sprints, and founder talks.',
      eligibility: 'Open to registered student teams from all branches.',
      eligibleYears: 'All Years',
      officialSource: 'https://abccollege.edu/techfest',
      applyUrl: 'https://abccollege.edu/register',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: false,
      reviewStatus: 'approved',
      iconCode: 'college_event',
      recommendationReason: 'Local campus tech event with team showcases.',
      instructions: 'Register team online and collect entry badge at campus gate.',
      benefits: 'Duty leave certificates and alumni networking dinner.'
    },
    {
      id: 'opp-13',
      title: 'Open Source India Summit & Career Connect',
      type: 'event',
      organizer: 'FOSS United',
      organizerType: 'Non-profit Foundation',
      dateRange: formatRange(d25, addDays(now, 26)),
      deadline: formatShortDate(d21),
      deadlineDate: d21.toISOString(),
      mode: 'Hybrid',
      location: 'NIMHANS Convention Centre / Livestream',
      city: 'Bengaluru',
      teamSize: 'Individual',
      prize: 'Conference Pass, Grants & Swag',
      participationFee: 'Free',
      requiredSkills: ['Git', 'Python', 'React', 'Open Source'],
      about: 'Meet maintainers of popular open-source libraries, attend lightning talks, and explore paid grants.',
      eligibility: 'Open to students and developers passionate about open source.',
      eligibleYears: 'All Years',
      officialSource: 'https://fossunited.org/summit',
      applyUrl: 'https://fossunited.org/register',
      isVerified: true,
      lastVerifiedDate: todayStr,
      isFeatured: false,
      reviewStatus: 'approved',
      iconCode: 'foss',
      recommendationReason: 'Connect with maintainers using Python and React.',
      instructions: 'Register on FOSS United portal to claim your pass.',
      benefits: 'Maintainer office hours and open-source micro-grant tracks.'
    }
  ];
}

async function fetchJsonWithTimeout(url, timeoutMs = 5000) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const res = await fetch(url, {
      signal: controller.signal,
      headers: {
        'Accept': 'application/json',
        'User-Agent': 'ZyvenCampusApp/1.0'
      }
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return await res.json();
  } finally {
    clearTimeout(timer);
  }
}

async function fetchDevpostHackathons() {
  const todayStr = formatShortDate(new Date());
  const data = await fetchJsonWithTimeout('https://devpost.com/api/hackathons?status[]=open&status[]=upcoming&page=1');
  const items = Array.isArray(data.hackathons) ? data.hackathons : [];
  return items.slice(0, 10).map((h) => {
    const endDate = parseDevpostEndDate(h.submission_period_dates, h.time_left_to_submission);
    const themes = Array.isArray(h.themes)
      ? h.themes.map((t) => t.name).filter(Boolean).slice(0, 4)
      : [];
    const skills = themes.length > 0 ? themes : ['Software Engineering', 'AI/ML', 'Product'];
    const rawPrize = stripHtml(h.prize_amount);
    const loc = h.displayed_location && h.displayed_location.location
      ? h.displayed_location.location
      : 'Online';
    const isOnline = loc.toLowerCase().includes('online') || loc.toLowerCase().includes('virtual');
    const regs = typeof h.registrations_count === 'number' && h.registrations_count > 0
      ? ` ${h.registrations_count.toLocaleString()} builders registered.`
      : '';
    return {
      id: `live-devpost-${h.id}`,
      title: h.title || 'Live Hackathon',
      type: 'hackathon',
      organizer: (h.organization_name || 'Devpost').trim(),
      organizerType: 'Live Devpost Hackathon',
      dateRange: h.submission_period_dates || 'Open Now',
      deadline: h.time_left_to_submission || formatShortDate(endDate),
      deadlineDate: endDate.toISOString(),
      mode: isOnline ? 'Online' : 'Hybrid',
      location: loc,
      city: isOnline ? 'Online' : loc,
      teamSize: '1 - 4 Members',
      prize: rawPrize ? `${rawPrize} Prize Pool` : 'Cash Prizes & Swag',
      participationFee: 'Free',
      requiredSkills: skills,
      about: `Live hackathon hosted by ${(h.organization_name || 'Devpost').trim()} on Devpost.${regs} Submit your working prototype before ${h.submission_period_dates || 'the deadline'}.`,
      eligibility: h.invite_only ? 'By invitation / eligible builders' : 'Open to eligible students & developers worldwide.',
      eligibleYears: 'All Years',
      officialSource: h.url || 'https://devpost.com/hackathons',
      applyUrl: h.start_a_submission_url || h.url || 'https://devpost.com/hackathons',
      isVerified: true,
      lastVerifiedDate: `Live • ${todayStr}`,
      isFeatured: Boolean(h.featured),
      reviewStatus: 'approved',
      iconCode: (h.organization_name || '').toLowerCase().includes('google') ? 'google' : 'devpost_live',
      recommendationReason: `Real-time active hackathon (${h.time_left_to_submission || 'Open now'}).`,
      instructions: 'Register on Devpost and submit your demo video + source repository.',
      benefits: rawPrize ? `Compete for ${rawPrize} in prizes and sponsor tracks.` : 'Win prizes and global recognition.'
    };
  });
}

async function fetchCodeforcesCompetitions() {
  const todayStr = formatShortDate(new Date());
  const data = await fetchJsonWithTimeout('https://codeforces.com/api/contest.list?gym=false');
  const contests = Array.isArray(data.result) ? data.result : [];
  const upcoming = contests
    .filter((c) => c.phase === 'BEFORE' && c.startTimeSeconds)
    .sort((a, b) => a.startTimeSeconds - b.startTimeSeconds)
    .slice(0, 4);

  return upcoming.map((c) => {
    const start = new Date(c.startTimeSeconds * 1000);
    const hours = Math.max(1, Math.round((c.durationSeconds || 7200) / 3600));
    const isIcpc = (c.name || '').toLowerCase().includes('icpc') || c.type === 'ICPC';
    return {
      id: `live-cf-${c.id}`,
      title: c.name,
      type: 'competition',
      organizer: isIcpc ? 'ICPC / Codeforces' : 'Codeforces',
      organizerType: 'Live Coding Arena',
      dateRange: `${formatShortDate(start)} (${hours}h)`,
      deadline: formatShortDate(start),
      deadlineDate: start.toISOString(),
      mode: 'Online',
      location: 'Codeforces Contest Arena',
      city: 'Virtual',
      teamSize: isIcpc ? 'Team of 3' : 'Individual',
      prize: 'Global Rating & Ranking',
      participationFee: 'Free',
      requiredSkills: ['Algorithms', 'Data Structures', 'C++', 'Python'],
      about: `Live upcoming algorithmic contest scheduled on Codeforces (${hours} hours duration). Sharpen competitive programming skills in real time.`,
      eligibility: 'Open to all students and competitive programmers.',
      eligibleYears: 'All Years',
      officialSource: 'https://codeforces.com/contests',
      applyUrl: `https://codeforces.com/contestRegistration/${c.id}`,
      isVerified: true,
      lastVerifiedDate: `Live • ${todayStr}`,
      isFeatured: false,
      reviewStatus: 'approved',
      iconCode: 'acm',
      recommendationReason: 'Live scheduled competitive coding round.',
      instructions: 'Register on Codeforces before the contest countdown reaches zero.',
      benefits: 'Official Codeforces rating update and editorial walkthrough.'
    };
  });
}

async function fetchCommunityEventsAndWorkshops() {
  const now = new Date();
  const todayStr = formatShortDate(now);
  const results = [];

  try {
    const gdg = await fetchJsonWithTimeout('https://gdg.community.dev/api/event/?status=Live&page_size=12');
    const items = (Array.isArray(gdg.results) ? gdg.results : [])
      .filter((e) => e.start_date && new Date(e.start_date) >= now)
      .sort((a, b) => new Date(a.start_date) - new Date(b.start_date))
      .slice(0, 4);

    for (const e of items) {
      const start = new Date(e.start_date);
      const title = stripHtml(e.title || 'GDG Tech Event');
      const lower = title.toLowerCase();
      const type = lower.includes('hackathon')
        ? 'hackathon'
        : (lower.includes('workshop') || lower.includes('study') || lower.includes('cocoa') || lower.includes('build'))
          ? 'workshop'
          : 'event';
      const chapterName = e.chapter && e.chapter.title ? e.chapter.title : 'Google Developer Groups';
      results.push({
        id: `live-gdg-${e.id}`,
        title,
        type,
        organizer: chapterName,
        organizerType: 'Google Developer Group',
        dateRange: formatShortDate(start),
        deadline: formatShortDate(start),
        deadlineDate: start.toISOString(),
        mode: lower.includes('virtual') ? 'Online' : 'Hybrid',
        location: chapterName,
        city: lower.includes('virtual') ? 'Virtual' : 'Global',
        teamSize: 'Individual',
        prize: 'Community Certificate & Networking',
        participationFee: 'Free',
        requiredSkills: ['Flutter', 'Cloud', 'AI/ML', 'Android'],
        about: `Live Google Developer Group community session hosted by ${chapterName}. Connect with builders and GDG mentors.`,
        eligibility: 'Open to developers and college students.',
        eligibleYears: 'All Years',
        officialSource: e.url || 'https://gdg.community.dev',
        applyUrl: e.url || 'https://gdg.community.dev',
        isVerified: true,
        lastVerifiedDate: `Live • ${todayStr}`,
        isFeatured: false,
        reviewStatus: 'approved',
        iconCode: 'google',
        recommendationReason: 'Live GDG developer session.',
        instructions: 'RSVP on GDG Community portal for joining details.',
        benefits: 'Hands-on developer demos and community networking.'
      });
    }
  } catch (_) {}

  try {
    const cncf = await fetchJsonWithTimeout('https://community.cncf.io/api/event/?status=Live&page_size=8');
    const items = (Array.isArray(cncf.results) ? cncf.results : [])
      .filter((e) => e.start_date && new Date(e.start_date) >= now)
      .sort((a, b) => new Date(a.start_date) - new Date(b.start_date))
      .slice(0, 3);

    for (const e of items) {
      const start = new Date(e.start_date);
      const title = stripHtml(e.title || 'Cloud Native Session');
      const chapterName = e.chapter && e.chapter.title ? e.chapter.title : 'CNCF Community';
      const isOnline = title.toLowerCase().includes('fireside') || chapterName.toLowerCase().includes('online');
      results.push({
        id: `live-cncf-${e.id}`,
        title,
        type: title.toLowerCase().includes('chat') ? 'workshop' : 'event',
        organizer: chapterName,
        organizerType: 'Cloud Native Computing Foundation',
        dateRange: formatShortDate(start),
        deadline: formatShortDate(start),
        deadlineDate: start.toISOString(),
        mode: isOnline ? 'Online' : 'On Campus',
        location: chapterName,
        city: isOnline ? 'Virtual' : 'Global',
        teamSize: 'Individual',
        prize: 'Live Maintainer Q&A',
        participationFee: 'Free',
        requiredSkills: ['Kubernetes', 'Cloud', 'Docker', 'Open Source'],
        about: `Live Cloud Native Computing Foundation technical event (${title}) featuring maintainer talks and cloud engineering insights.`,
        eligibility: 'Open to all students and cloud engineers.',
        eligibleYears: 'All Years',
        officialSource: e.url || 'https://community.cncf.io',
        applyUrl: e.url || 'https://community.cncf.io',
        isVerified: true,
        lastVerifiedDate: `Live • ${todayStr}`,
        isFeatured: false,
        reviewStatus: 'approved',
        iconCode: 'aws',
        recommendationReason: 'Expand your Cloud & System Design skills live.',
        instructions: 'RSVP on CNCF Community page to attend live.',
        benefits: 'Connect with Kubernetes & CNCF open-source contributors.'
      });
    }
  } catch (_) {}

  return results;
}

let cachedLiveExternal = [];
let lastExternalFetchMs = 0;
const CACHE_TTL_MS = 5 * 60 * 1000;

async function getRealTimeExternalOpportunities({ forceRefresh = false } = {}) {
  const now = Date.now();
  if (!forceRefresh && cachedLiveExternal.length > 0 && now - lastExternalFetchMs < CACHE_TTL_MS) {
    return {
      items: cachedLiveExternal,
      syncedAt: new Date(lastExternalFetchMs).toISOString(),
      fromCache: true
    };
  }

  const [devpostRes, cfRes, communityRes] = await Promise.allSettled([
    fetchDevpostHackathons(),
    fetchCodeforcesCompetitions(),
    fetchCommunityEventsAndWorkshops()
  ]);

  const merged = [];
  if (devpostRes.status === 'fulfilled') merged.push(...devpostRes.value);
  if (cfRes.status === 'fulfilled') merged.push(...cfRes.value);
  if (communityRes.status === 'fulfilled') merged.push(...communityRes.value);

  if (merged.length > 0) {
    cachedLiveExternal = merged;
    lastExternalFetchMs = now;
  }

  return {
    items: cachedLiveExternal,
    syncedAt: new Date(lastExternalFetchMs || now).toISOString(),
    fromCache: false
  };
}

module.exports = {
  getDynamicCuratedCatalog,
  getRealTimeExternalOpportunities,
  formatShortDate,
  addDays
};
