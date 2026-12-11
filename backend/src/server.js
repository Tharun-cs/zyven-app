const dns = require('dns');
dns.setDefaultResultOrder('ipv4first');

const express = require('express');
const cors = require('cors');
const path = require('path');
const crypto = require('crypto');
const fs = require('fs');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

let admin = null;
try {
  admin = require('firebase-admin');
} catch {
  console.warn('[Firebase Admin] firebase-admin not installed. Run "npm install".');
}

let Resend = null;
try {
  Resend = require('resend').Resend;
} catch {}

let nodemailer = null;
try {
  nodemailer = require('nodemailer');
} catch {}

const app = express();
const PORT = process.env.PORT || 5000;

// Initialize Firebase Admin SDK safely
try {
  if (admin && !admin.apps.length) {
    let credential = null;
    const credPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
    if (credPath) {
      const resolvedPath = path.isAbsolute(credPath)
        ? credPath
        : path.resolve(__dirname, '..', credPath);
      let targetPath = resolvedPath;
      if (!fs.existsSync(targetPath) && fs.existsSync(`${resolvedPath}.json`)) {
        targetPath = `${resolvedPath}.json`;
      }
      if (fs.existsSync(targetPath)) {
        const serviceAccount = JSON.parse(fs.readFileSync(targetPath, 'utf8'));
        credential = admin.credential.cert(serviceAccount);
        console.log('[Firebase Admin] Loaded service account.');
      }
    }

    if (credential || process.env.FIREBASE_PROJECT_ID) {
      admin.initializeApp({
        credential: credential || admin.credential.applicationDefault(),
        projectId: process.env.FIREBASE_PROJECT_ID,
      });
    }
  }
} catch (error) {
  console.warn('[Firebase Admin] Initialization note:', error.message);
}

app.use(cors({
  origin: true,
  credentials: true,
  methods: ['GET', 'POST', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'Accept'],
}));
app.options('*', cors());
app.use(express.json());

// Health Check Routes
app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'zyven-otp-utility', timestamp: new Date() });
});

app.get('/api/health', (req, res) => {
  res.json({ status: 'healthy', service: 'zyven-otp-utility', timestamp: new Date() });
});

app.get('/api/v1/health', (req, res) => {
  res.json({ status: 'healthy', service: 'zyven-otp-utility', timestamp: new Date() });
});

// Email OTP State & Verified Firebase Token Middleware
const challenges = new Map();
const OTP_LIFETIME_MS = 5 * 60 * 1000;
const RESEND_WAIT_MS = 60 * 1000;
const MAX_ATTEMPTS = 5;

function hashOtp(uid, otp) {
  return crypto.createHash('sha256').update(`${uid}:${otp}`).digest('hex');
}

async function authenticateFirebase(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : '';
    if (!token) {
      return res.status(401).json({ error: 'Valid Firebase ID token required.' });
    }

    if (admin && admin.apps && admin.apps.length > 0) {
      req.user = await admin.auth().verifyIdToken(token);
      return next();
    }

    return res.status(503).json({ error: 'Firebase Admin SDK not configured on OTP server.' });
  } catch (err) {
    return res.status(401).json({ error: 'Invalid or expired Firebase session.' });
  }
}

const handleSendOtp = async (req, res) => {
  try {
    const { uid, email } = req.user;
    if (!email) {
      return res.status(403).json({ error: 'A valid email address is required.' });
    }

    const previous = challenges.get(uid);
    const now = Date.now();
    if (previous && now - previous.sentAt < RESEND_WAIT_MS) {
      return res.status(429).json({ error: 'Please wait before requesting another code.' });
    }

    const otp = crypto.randomInt(0, 1000000).toString().padStart(6, '0');
    challenges.set(uid, {
      email,
      otpHash: hashOtp(uid, otp),
      expiresAt: now + OTP_LIFETIME_MS,
      sentAt: now,
      attempts: 0,
    });

    let emailSent = false;

    if (process.env.SMTP_EMAIL && process.env.SMTP_PASSWORD && nodemailer) {
      try {
        const transporter = nodemailer.createTransport({
          service: 'gmail',
          auth: {
            user: process.env.SMTP_EMAIL,
            pass: process.env.SMTP_PASSWORD,
          },
        });

        await transporter.sendMail({
          from: `"Zyven" <${process.env.SMTP_EMAIL}>`,
          to: email,
          subject: 'Your Zyven verification code',
          text: `Your Zyven verification code is ${otp}. It expires in 5 minutes.`,
        });
        emailSent = true;
      } catch (smtpErr) {
        console.error('[Gmail SMTP Error]:', smtpErr.message);
      }
    }

    if (!emailSent && Resend && process.env.RESEND_API_KEY && !process.env.RESEND_API_KEY.includes('your_actual')) {
      try {
        const fromAddress = process.env.EMAIL_FROM || 'onboarding@resend.dev';
        const resendResponse = await fetch('https://api.resend.com/emails', {
          method: 'POST',
          headers: {
            'Authorization': `Bearer ${process.env.RESEND_API_KEY}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            from: fromAddress,
            to: [email],
            subject: 'Your Zyven verification code',
            text: `Your Zyven verification code is ${otp}. It expires in 5 minutes.`,
          }),
        });
        if (resendResponse.ok) emailSent = true;
      } catch (err) {
        console.error('[Resend Error]:', err.message);
      }
    }

    if (!emailSent) {
      challenges.delete(uid);
      return res.status(500).json({
        error: 'Failed to send verification email. Configure SMTP or Resend credentials.',
      });
    }

    return res.json({
      message: 'Verification code sent to your email inbox.',
      expiresInSeconds: 300,
      resendAfterSeconds: 60,
    });
  } catch (error) {
    console.error('OTP send error:', error);
    return res.status(500).json({ error: 'Could not send OTP.' });
  }
};

const handleVerifyOtp = async (req, res) => {
  const { uid, email } = req.user;
  const { otp } = req.body;
  const challenge = challenges.get(uid);

  if (!email) {
    return res.status(403).json({ error: 'Verified email required.' });
  }
  if (!challenge || challenge.email !== email) {
    return res.status(400).json({ error: 'Request a new verification code.' });
  }
  if (Date.now() > challenge.expiresAt) {
    challenges.delete(uid);
    return res.status(400).json({ error: 'Code expired. Request a new one.' });
  }
  if (challenge.attempts >= MAX_ATTEMPTS) {
    challenges.delete(uid);
    return res.status(429).json({ error: 'Too many attempts. Request a new code.' });
  }

  challenge.attempts += 1;
  if (
    typeof otp !== 'string' ||
    !/^\d{6}$/.test(otp) ||
    hashOtp(uid, otp) !== challenge.otpHash
  ) {
    return res.status(400).json({ error: 'Incorrect verification code.' });
  }

  challenges.delete(uid);
  return res.json({
    verified: true,
    message: 'Email OTP verified successfully.',
  });
};

app.post('/auth/email-otp/send', authenticateFirebase, handleSendOtp);
app.post('/api/v1/auth/email-otp/send', authenticateFirebase, handleSendOtp);
app.post('/auth/email-otp/verify', authenticateFirebase, handleVerifyOtp);
app.post('/api/v1/auth/email-otp/verify', authenticateFirebase, handleVerifyOtp);

if (require.main === module) {
  app.listen(PORT, '0.0.0.0', () => {
    console.log(`[Zyven OTP Utility] Listening on http://0.0.0.0:${PORT}`);
  });
}

module.exports = app;
