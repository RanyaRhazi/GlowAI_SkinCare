// controllers/formController.js
const FormSubmission = require('../models/formSubmission');

// Handle form submission and store in database
const submitForm = async (req, res) => {
    try {
        const { name, email } = req.body;

        // Validation
        if (!name || !email) {
            return res.status(400).json({
                success: false,
                message: 'Please provide both name and email'
            });
        }


        const formSubmission = await FormSubmission.create({
            name,
            email
        });

        res.status(201).json({
            success: true,
            message: 'Form submitted successfully',
            data: formSubmission
        });
    } catch (error) {
        console.error('Form submission error:', error);
        res.status(500).json({
            success: false,
            message: error.message || 'Internal server error'
        });
    }
};

module.exports = {
    submitForm
};