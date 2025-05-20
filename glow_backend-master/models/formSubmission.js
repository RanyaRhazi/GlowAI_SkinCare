// models/formSubmission.js
const mongoose = require('mongoose');

const formSubmissionSchema = mongoose.Schema({
    name: {
        type: String,
        required: [true, 'Name is required'],
        trim: true
    },
    email: {
        type: String,
        required: [true, 'Email is required'],
        trim: true,
        lowercase: true,
        match: [/^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$/, 'Please provide a valid email']
    }
}, {
    timestamps: true
});

module.exports = mongoose.model('FormSubmission', formSubmissionSchema);