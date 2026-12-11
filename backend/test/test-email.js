const nodemailer = require('nodemailer');
require('dotenv').config();

const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: process.env.SMTP_EMAIL,
    pass: process.env.SMTP_PASSWORD
  }
});

const otp = Math.floor(100000 + Math.random() * 900000).toString();
console.log('Sending test OTP:', otp, 'to:', process.env.SMTP_EMAIL);

transporter.sendMail({
  from: `"Zyven / CampusConnect" <${process.env.SMTP_EMAIL}>`,
  to: process.env.SMTP_EMAIL,
  subject: `Your Zyven verification code: ${otp}`,
  html: `<h2 style="color:#FF5E36;">Your Verification Code is: ${otp}</h2><p>This code was sent to confirm email delivery.</p>`
}).then(info => {
  console.log('Test email successfully sent! MessageId:', info.messageId);
  process.exit(0);
}).catch(err => {
  console.error('Test email failed:', err);
  process.exit(1);
});
