const nodemailer = require('nodemailer');

const sendEmail = async (options) => {
  // Create transporter
  const transporter = nodemailer.createTransport({
    host: process.env.EMAIL_HOST,
    port: process.env.EMAIL_PORT,
    secure: false, // true for 465, false for other ports
    auth: {
      user: process.env.EMAIL_USER,
      pass: process.env.EMAIL_PASS,
    },
  });

  // Define email options
  const mailOptions = {
    from: process.env.EMAIL_FROM,
    to: options.email,
    subject: options.subject,
    text: options.message,
    html: options.html,
  };

  // Send email
  const info = await transporter.sendMail(mailOptions);
  console.log('Message sent: %s', info.messageId);
};

// Email templates
const emailTemplates = {
  // Email verification template
  emailVerification: (name, verificationUrl) => ({
    subject: 'Verify Your Email - SplitWithMe',
    html: `
      <!DOCTYPE html>
      <html>
      <head>
        <style>
          .container { max-width: 600px; margin: 0 auto; font-family: Arial, sans-serif; }
          .header { background: #007AFF; color: white; padding: 20px; text-align: center; }
          .content { padding: 30px 20px; }
          .button { display: inline-block; background: #007AFF; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; margin: 20px 0; }
          .footer { background: #f8f9fa; padding: 20px; text-align: center; color: #6c757d; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>SplitWithMe</h1>
          </div>
          <div class="content">
            <h2>Welcome ${name}!</h2>
            <p>Thank you for signing up with SplitWithMe. To complete your registration, please verify your email address by clicking the button below:</p>
            <a href="${verificationUrl}" class="button">Verify Email</a>
            <p>If you can't click the button, copy and paste this link into your browser:</p>
            <p>${verificationUrl}</p>
            <p>This link will expire in 10 minutes.</p>
            <p>If you didn't create an account, please ignore this email.</p>
          </div>
          <div class="footer">
            <p>&copy; 2024 SplitWithMe. All rights reserved.</p>
          </div>
        </div>
      </body>
      </html>
    `,
    message: `Welcome ${name}!\n\nThank you for signing up with SplitWithMe. Please verify your email by visiting: ${verificationUrl}\n\nThis link will expire in 10 minutes.`
  }),

  // Password reset template
  passwordReset: (name, resetUrl) => ({
    subject: 'Reset Your Password - SplitWithMe',
    html: `
      <!DOCTYPE html>
      <html>
      <head>
        <style>
          .container { max-width: 600px; margin: 0 auto; font-family: Arial, sans-serif; }
          .header { background: #007AFF; color: white; padding: 20px; text-align: center; }
          .content { padding: 30px 20px; }
          .button { display: inline-block; background: #007AFF; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; margin: 20px 0; }
          .footer { background: #f8f9fa; padding: 20px; text-align: center; color: #6c757d; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>SplitWithMe</h1>
          </div>
          <div class="content">
            <h2>Password Reset Request</h2>
            <p>Hi ${name},</p>
            <p>You requested to reset your password. Click the button below to set a new password:</p>
            <a href="${resetUrl}" class="button">Reset Password</a>
            <p>If you can't click the button, copy and paste this link into your browser:</p>
            <p>${resetUrl}</p>
            <p>This link will expire in 10 minutes.</p>
            <p>If you didn't request this password reset, please ignore this email and your password will remain unchanged.</p>
          </div>
          <div class="footer">
            <p>&copy; 2024 SplitWithMe. All rights reserved.</p>
          </div>
        </div>
      </body>
      </html>
    `,
    message: `Hi ${name},\n\nYou requested to reset your password. Please visit: ${resetUrl}\n\nThis link will expire in 10 minutes.\n\nIf you didn't request this, please ignore this email.`
  }),

  // Welcome email template
  welcome: (name) => ({
    subject: 'Welcome to SplitWithMe!',
    html: `
      <!DOCTYPE html>
      <html>
      <head>
        <style>
          .container { max-width: 600px; margin: 0 auto; font-family: Arial, sans-serif; }
          .header { background: #007AFF; color: white; padding: 20px; text-align: center; }
          .content { padding: 30px 20px; }
          .feature { margin: 20px 0; padding: 15px; background: #f8f9fa; border-radius: 5px; }
          .footer { background: #f8f9fa; padding: 20px; text-align: center; color: #6c757d; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>Welcome to SplitWithMe!</h1>
          </div>
          <div class="content">
            <h2>Hi ${name}!</h2>
            <p>Your email has been verified and your account is now active. You can start splitting expenses with your friends!</p>
            
            <div class="feature">
              <h3>🧾 Track Expenses</h3>
              <p>Easily add and manage shared expenses with friends and groups.</p>
            </div>
            
            <div class="feature">
              <h3>👥 Create Groups</h3>
              <p>Organize expenses by creating groups for trips, roommates, or any shared activities.</p>
            </div>
            
            <div class="feature">
              <h3>💰 Settle Up</h3>
              <p>Keep track of who owes what and settle up with integrated payment options.</p>
            </div>
            
            <p>Start by adding your first expense or creating a group!</p>
          </div>
          <div class="footer">
            <p>&copy; 2024 SplitWithMe. All rights reserved.</p>
          </div>
        </div>
      </body>
      </html>
    `,
    message: `Welcome to SplitWithMe ${name}!\n\nYour account is now active. Start splitting expenses with your friends today!`
  })
};

module.exports = { sendEmail, emailTemplates };
