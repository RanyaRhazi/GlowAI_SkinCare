const User = require('../models/user');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const nodemailer = require('nodemailer');

// Create JWT token
const generateToken = (id) => {
    return jwt.sign({ id }, process.env.JWT_SECRET, { expiresIn: '30d' });
};

// Register user
const register = async (req, res) => {
    try {
        const { name, email, password, confirmPassword } = req.body;

        // Validation
        if (!name || !email || !password) {
            return res.status(400).json({ message: 'Please fill all required fields' });
        }

        if (password !== confirmPassword) {
            return res.status(400).json({ message: 'Passwords do not match' });
        }

        // Check if user exists
        const userExists = await User.findOne({ email });
        if (userExists) {
            return res.status(400).json({ message: 'User already exists' });
        }

        // Hash password
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);
        const salt2 = await bcrypt.genSalt(10);
        // Create user
        const user = await User.create({
            name,
            email,
            password: hashedPassword
        });

        res.status(201).json({
            _id: user._id,
            name: user.name,
            email: user.email,
            token: generateToken(user._id)
        });
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

// Login user
const login = async (req, res) => {
    try {
        const { email, password } = req.body;

        // Validation
        if (!email || !password) {
            return res.status(400).json({ message: 'Please provide email and password' });
        }

        const user = await User.findOne({ email });
        if (!user) {
            return res.status(400).json({ message: 'Invalid credentials' });
        }

        const isMatch = await bcrypt.compare(password, user.password);
        if (!isMatch) {
            return res.status(400).json({ message: 'Invalid credentials' });
        }

        res.json({
            _id: user._id,
            name: user.name,
            email: user.email,
            token: generateToken(user._id)
        });
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

// Forgot password
const forgotPassword = async (req, res) => {
    try {
        const { email } = req.body;

        if (!email) {
            return res.status(400).json({ message: 'Please provide an email' });
        }

        const user = await User.findOne({ email });
        if (!user) {
            return res.status(404).json({ message: 'User not found' });
        }

        // Generate 6-digit OTP
        const otp = Math.floor(100000 + Math.random() * 900000).toString();

        // Hash OTP before storing
        const hashedOtp = crypto
            .createHash('sha256')
            .update(otp)
            .digest('hex');

        user.resetPasswordToken = hashedOtp;
        user.resetPasswordExpire = Date.now() + 10 * 60 * 1000; // 10 minutes

        await user.save();

        // Send email with OTP
        const transporter = nodemailer.createTransport({
            host: process.env.SMTP_HOST,
            port: Number(process.env.SMTP_PORT || 465),
            secure: true, // use TLS
            auth: {
                user: process.env.SMTP_USER,
                pass: process.env.SMTP_PASS
            }
        });

        await transporter.sendMail({
            from: process.env.SMTP_USER,
            to: user.email,
            subject: 'GlowAI - Password Reset Code',
            html: `
                <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #e6f2ff; border-radius: 8px; background-color: #f9f9f9;">
                    <div style="text-align: center; margin-bottom: 20px;">
                        <h1 style="color: #4A90E2;">GlowAI Password Reset</h1>
                    </div>
                    <p style="font-size: 16px; line-height: 1.5; color: #333;">You requested a password reset for your GlowAI account. Please use the code below to reset your password:</p>
                    <div style="text-align: center; margin: 30px 0;">
                        <div style="font-size: 32px; font-weight: bold; letter-spacing: 8px; color: #4A90E2; background-color: #e6f2ff; padding: 12px; border-radius: 4px;">${otp}</div>
                    </div>
                    <p style="font-size: 16px; line-height: 1.5; color: #333;">If you didn't request this, please ignore this email or contact support if you have concerns.</p>
                    <p style="font-size: 16px; line-height: 1.5; color: #333;">This code will expire in 10 minutes.</p>
                    <div style="margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee; font-size: 12px; color: #777; text-align: center;">
                        <p>© 2025 GlowAI. All rights reserved.</p>
                    </div>
                </div>
            `
        });

        res.json({
            success: true,
            message: 'Password reset code sent to your email'
        });
    } catch (error) {
        console.error('Forgot password error:', error);

        // Clean up if there was an error
        if (typeof user !== 'undefined' && user) {
            user.resetPasswordToken = undefined;
            user.resetPasswordExpire = undefined;
            await user.save();
        }

        res.status(500).json({
            success: false,
            message: 'Error sending reset code: ' + error.message
        });
    }
};

// Reset password
const resetPassword = async (req, res) => {
    try {
        const { email, otp, password, confirmPassword } = req.body;
        const { resetToken } = req.params;

        // Check if this is an OTP-based reset or a token-based reset
        if (email && otp) {
            // OTP-based reset
            if (!password || !confirmPassword) {
                return res.status(400).json({
                    success: false,
                    message: 'Please provide password and confirm password'
                });
            }

            if (password !== confirmPassword) {
                return res.status(400).json({
                    success: false,
                    message: 'Passwords do not match'
                });
            }

            // Hash the received OTP for comparison
            const hashedOtp = crypto
                .createHash('sha256')
                .update(otp)
                .digest('hex');

            // Find user with valid OTP and not expired
            const user = await User.findOne({
                email,
                resetPasswordToken: hashedOtp,
                resetPasswordExpire: { $gt: Date.now() }
            });

            if (!user) {
                return res.status(400).json({
                    success: false,
                    message: 'Invalid or expired verification code'
                });
            }

            // Set new password
            const salt = await bcrypt.genSalt(10);
            user.password = await bcrypt.hash(password, salt);
            user.resetPasswordToken = undefined;
            user.resetPasswordExpire = undefined;

            await user.save();

            return res.json({
                success: true,
                message: 'Password reset successful'
            });
        } else if (resetToken) {
            // Token-based reset (legacy method)
            // ... your existing token-based reset logic ...
        } else {
            return res.status(400).json({
                success: false,
                message: 'Invalid request format'
            });
        }
    } catch (error) {
        res.status(500).json({
            success: false,
            message: error.message
        });
    }
};

// Get user profile
const getProfile = async (req, res) => {
    try {
        const user = await User.findById(req.user._id).select('-password');
        if (!user) {
            return res.status(404).json({ message: 'User not found' });
        }

        res.json(user);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

module.exports = {
    register,
    login,
    forgotPassword,
    resetPassword,
    getProfile
};