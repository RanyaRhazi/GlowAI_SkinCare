// routes/formRoutes.js
const express = require('express');
const router = express.Router();
const { submitForm } = require('../controllers/formController');

/**
 * @swagger
 * components:
 *   schemas:
 *     FormSubmission:
 *       type: object
 *       required:
 *         - name
 *         - email
 *       properties:
 *         name:
 *           type: string
 *           description: Submitter's name
 *         email:
 *           type: string
 *           format: email
 *           description: Contact email address
 *         _id:
 *           type: string
 *           description: MongoDB document ID
 *         createdAt:
 *           type: string
 *           format: date-time
 *         updatedAt:
 *           type: string
 *           format: date-time
 */

/**
 * @swagger
 * /forms/sendEmail:
 *   post:
 *     summary: Store form submission in database
 *     tags: [Forms]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - name
 *               - email
 *             properties:
 *               name:
 *                 type: string
 *               email:
 *                 type: string
 *                 format: email
 *     responses:
 *       201:
 *         description: Form data persisted successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                 data:
 *                   $ref: '#/components/schemas/FormSubmission'
 *       400:
 *         description: Validation error
 *       500:
 *         description: Server error
 */
router.post('/sendEmail', submitForm);

module.exports = router;