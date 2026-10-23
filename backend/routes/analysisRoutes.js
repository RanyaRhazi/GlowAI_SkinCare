const express = require('express');
const router = express.Router();
const {
    upload,
    predictSkinCondition,
    drawDetectionBoxes,
    serveProcessedImage
} = require('../controllers/analysisController');

/**
 * @swagger
 * components:
 *   schemas:
 *     Detection:
 *       type: object
 *       properties:
 *         type:
 *           type: string
 *           description: Type of skin condition detected
 *         confidence:
 *           type: number
 *           format: float
 *           description: Confidence score of the detection (0-1)
 *         bbox:
 *           type: array
 *           items:
 *             type: number
 *           description: Bounding box coordinates [x, y, width, height]
 */

/**
 * @swagger
 * /analysis/predict:
 *   post:
 *     summary: Upload an image, get skin condition predictions, and return image with detection boxes
 *     tags: [Analysis]
 *     consumes:
 *       - multipart/form-data
 *     parameters:
 *       - in: formData
 *         name: image
 *         type: file
 *         required: true
 *         description: Image file to analyze
 *     responses:
 *       200:
 *         description: Successful analysis and processing
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                 detections:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/Detection'
 *                 original_image:
 *                   type: string
 *                   description: Path to the original uploaded image
 *                 processed_image:
 *                   type: string
 *                   description: Path to the image with detection boxes drawn
 *                 message:
 *                   type: string
 *       400:
 *         description: No image uploaded, invalid file, or detection failed
 *       500:
 *         description: Server error
 */
router.post('/predict', upload.single('image'), predictSkinCondition);

/**
 * @swagger
 * /analysis/draw:
 *   post:
 *     summary: Draw bounding boxes on image based on detection results
 *     tags: [Analysis]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - image_path
 *               - detections
 *             properties:
 *               image_path:
 *                 type: string
 *               detections:
 *                 type: array
 *                 items:
 *                   $ref: '#/components/schemas/Detection'
 *     responses:
 *       200:
 *         description: Boxes drawn successfully
 *       400:
 *         description: Missing required data
 *       500:
 *         description: Server error
 */
router.post('/draw', drawDetectionBoxes);

// Add to analysisRoutes.js
/**
 * @swagger
 * /analysis/files/{path}:
 *   get:
 *     summary: Get a processed image with detection boxes
 *     tags: [Analysis]
 *     parameters:
 *       - in: path
 *         name: path
 *         required: true
 *         schema:
 *           type: string
 *         description: Relative path to the processed image
 *     responses:
 *       200:
 *         description: Image file
 *         content:
 *           image/jpeg:
 *             schema:
 *               type: string
 *               format: binary
 *       400:
 *         description: Missing path parameter
 *       403:
 *         description: Forbidden path
 *       404:
 *         description: Image not found
 *       500:
 *         description: Server error
 */
router.get('/files/*', serveProcessedImage);

module.exports = router;