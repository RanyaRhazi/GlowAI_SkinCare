const multer = require('multer');
const path = require('path');
const fs = require('fs');
const axios = require('axios');
const FormData = require('form-data');
const asyncHandler = require('express-async-handler');
const openai = require('./deepseekClient.js');
// Add these packages for image processing
const sharp = require('sharp');
const heicConvert = require('heic-convert'); // For iPhone HEIC format

// Configure storage
const UPLOADS_DIR = path.join(__dirname, '..', 'uploads');
const ALLOWED_DIRS = [UPLOADS_DIR];
const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        const uploadDir = './uploads';
        if (!fs.existsSync(uploadDir)) {
            fs.mkdirSync(uploadDir);
        }
        cb(null, uploadDir);
    },
    filename: function (req, file, cb) {
        // Add detailed logging about the incoming file
        console.log(`File Upload Attempt - Name: ${file.originalname}, Size: ${file.size}, Type: ${file.mimetype}`);

        // Clean the filename - replace spaces with underscores
        const cleanName = file.originalname.replace(/\s+/g, '_');
        cb(null, `${Date.now()}-${cleanName}`);
    }
});

const fileFilter = (req, file, cb) => {
    // Log file type information
    console.log(`File Filter Check - Type: ${file.mimetype}, Original Name: ${file.originalname}`);

    // Accept HEIC files from iPhones along with standard image types
    if (
        file.mimetype.startsWith('image/') ||
        file.mimetype === 'image/heic' ||
        file.mimetype === 'image/heif' ||
        file.originalname.toLowerCase().endsWith('.heic') ||
        file.originalname.toLowerCase().endsWith('.heif')
    ) {
        cb(null, true);
    } else {
        console.log(`File rejected - invalid type: ${file.mimetype}`);
        cb(new Error('Only image files are allowed!'), false);
    }
};

const upload = multer({
    storage: storage,
    fileFilter: fileFilter,
    limits: { fileSize: 50 * 1024 * 1024 }
});

// New utility function to process uploaded images - handles iPhone HEIC and orientation
const processUploadedImage = async (filePath) => {
    try {
        console.log(`Processing uploaded image: ${filePath}`);
        const fileExt = path.extname(filePath).toLowerCase();

        // If it's a HEIC/HEIF file (common from iPhones), convert to JPEG
        if (fileExt === '.heic' || fileExt === '.heif') {
            console.log('Converting HEIC/HEIF to JPEG');
            const inputBuffer = await fs.promises.readFile(filePath);
            const outputBuffer = await heicConvert({
                buffer: inputBuffer,
                format: 'JPEG',
                quality: 90
            });

            // Save the converted file
            const jpegPath = filePath.replace(/\.heic$|\.heif$/i, '.jpg');
            await fs.promises.writeFile(jpegPath, outputBuffer);
            console.log(`Converted to JPEG: ${jpegPath}`);

            // Remove the original file
            await fs.promises.unlink(filePath);

            // Use the new jpeg file for further processing
            return jpegPath;
        }

        // For all images, normalize orientation and format using Sharp
        console.log('Normalizing image orientation and format');
        const outputPath = filePath.replace(/\.[^/.]+$/, '') + '_processed.jpg';
        await sharp(filePath)
            .rotate() // Auto-rotate based on EXIF orientation
            .jpeg({ quality: 90 })
            .toFile(outputPath);

        console.log(`Normalized image saved to: ${outputPath}`);
        return outputPath;
    } catch (error) {
        console.error('Error processing image:', error);
        // If something goes wrong, return the original path
        return filePath;
    }
};

// Enhanced logging middleware
const logRequest = (req, res, next) => {
    const clientIP = req.headers['x-forwarded-for'] || req.socket.remoteAddress;
    const userAgent = req.headers['user-agent'];
    console.log(`Request from: ${clientIP} | User Agent: ${userAgent} | URL: ${req.originalUrl}`);
    next();
};

// Combined function for prediction and drawing with mobile improvements
const predictSkinCondition = asyncHandler(async (req, res) => {
    try {
        // Log request headers for debugging
        console.log('Request Headers:', JSON.stringify(req.headers, null, 2));

        if (!req.file) {
            console.log('No file uploaded in request');
            return res.status(400).json({ success: false, message: 'No image uploaded' });
        }

        console.log(`Processing file: ${req.file.originalname} (${req.file.size} bytes) of type ${req.file.mimetype}`);

        // Process the uploaded image (convert HEIC, fix orientation)
        const originalPath = req.file.path;
        const processedImagePath = await processUploadedImage(originalPath);
        console.log(`Using processed image: ${processedImagePath}`);

        const baseUrl = process.env.NGROK_URL || 'http://localhost:8000';
        const headers = { 'ngrok-skip-browser-warning': '1' };

        // Create processed directory if not exists
        const processedDir = path.join(path.dirname(processedImagePath), 'processed');
        if (!fs.existsSync(processedDir)) {
            fs.mkdirSync(processedDir, { recursive: true });
        }

        // STEP 1: Prediction request with increased timeout and retry logic
        console.log(`Sending prediction request to: ${baseUrl}/predict`);
        const formData = new FormData();
        formData.append('image', fs.createReadStream(processedImagePath));

        // Add retry logic for network stability
        let predictionResponse;
        let retries = 0;
        const maxRetries = 3;

        while (retries < maxRetries) {
            try {
                predictionResponse = await axios.post(
                    `${baseUrl}/predict`,
                    formData,
                    {
                        headers: { ...formData.getHeaders(), ...headers },
                        timeout: 120000, // 120 second timeout for mobile networks
                        maxContentLength: 50 * 1024 * 1024, // 50MB
                        maxBodyLength: 50 * 1024 * 1024 // 50MB
                    }
                );
                break; // Success, exit retry loop
            } catch (error) {
                retries++;
                console.log(`Prediction request failed (attempt ${retries}/${maxRetries}): ${error.message}`);
                if (retries >= maxRetries) throw error;
                await new Promise(resolve => setTimeout(resolve, 2000)); // Wait 2 seconds before retry
            }
        }

        console.log('Prediction response received');
        const predictionData = predictionResponse.data;

        if (!predictionData.detections) {
            console.log('No detections found in response');
            return res.status(400).json({
                success: false,
                message: 'Failed to detect skin conditions'
            });
        }

        console.log(`Found ${predictionData.detections.length} detections`);

        // STEP 2: Drawing request with similar retry logic
        console.log(`Sending drawing request to: ${baseUrl}/draw`);
        const drawFormData = new FormData();
        drawFormData.append('image', fs.createReadStream(processedImagePath));
        drawFormData.append('detections', JSON.stringify({ detections: predictionData.detections }));

        let drawingResponse;
        retries = 0;

        while (retries < maxRetries) {
            try {
                drawingResponse = await axios.post(
                    `${baseUrl}/draw`,
                    drawFormData,
                    {
                        headers: { ...drawFormData.getHeaders(), ...headers },
                        responseType: 'arraybuffer', // Important for binary image
                        timeout: 120000, // 120 second timeout
                        maxContentLength: 50 * 1024 * 1024,
                        maxBodyLength: 50 * 1024 * 1024
                    }
                );
                break; // Success, exit retry loop
            } catch (error) {
                retries++;
                console.log(`Drawing request failed (attempt ${retries}/${maxRetries}): ${error.message}`);
                if (retries >= maxRetries) throw error;
                await new Promise(resolve => setTimeout(resolve, 2000)); // Wait 2 seconds before retry
            }
        }

        console.log('Drawing response received');

        // Save processed image
        const processedFilename = `processed-${path.basename(processedImagePath)}`;
        const processedPath = path.join(processedDir, processedFilename);
        fs.writeFileSync(processedPath, drawingResponse.data);
        console.log(`Processed image saved to: ${processedPath}`);

        // DeepSeek integration part
        let deepSeekAnalysis = '';
        try {
            console.log('Starting DeepSeek analysis');
            // Create a more specific description of the detections
            const detectionsFormatted = predictionData.detections.map(d => {
                return `- ${d.class_name || d.class} (confidence: ${(d.confidence * 100).toFixed(1)}%)`;
            }).join('\n');

            // Number of each condition
            const conditionCounts = {};
            predictionData.detections.forEach(d => {
                const condition = d.class_name || d.class;
                conditionCounts[condition] = (conditionCounts[condition] || 0) + 1;
            });

            const conditionsSummary = Object.entries(conditionCounts)
                .map(([condition, count]) => `${condition}: ${count} instance(s)`)
                .join(', ');

            console.log(`Conditions summary: ${conditionsSummary}`);

            // Create a more directive prompt
            const completion = await openai.chat.completions.create({
                model: 'deepseek-chat',
                messages: [
                    {
                        role: 'system',
                        content: `You are a dermatology expert who provides practical skincare advice. 
                          Your responses should include:
                          1. A brief explanation of the detected condition
                          2. Specific product recommendations with active ingredients
                          3. A recommended skincare routine
                          4. Any lifestyle changes that might help
                          
                          Format your response in a way that's easy to read on a mobile app.
                          Use markdown formatting and be concise but thorough.`
                    },
                    {
                        role: 'user',
                        content: `I've had a skin analysis that detected the following conditions:
                          ${conditionsSummary}
                          
                          Details:
                          ${detectionsFormatted}
                          
                          Please provide me with:
                          1. Specific product recommendations for these conditions (cleansers, treatments, moisturizers)
                          2. A morning and evening skincare routine
                          3. Any lifestyle changes that might help
                          4. Expected timeline for improvement
                          
                          Format your response clearly with headings and bullet points.`
                    }
                ],
                temperature: 0.7,
                max_tokens: 1000
            });

            // Retrieve the AI-generated text
            if (completion && completion.choices && completion.choices.length > 0) {
                deepSeekAnalysis = completion.choices[0].message.content;
                console.log('DeepSeek analysis completed successfully');
            }
        } catch (deepSeekErr) {
            console.error('Error calling DeepSeek:', deepSeekErr);
            // You can handle or log this error, but you might still return the rest of the results
        }

        // Return your combined response with both original and processed paths
        console.log('Sending final response to client');
        return res.status(200).json({
            success: true,
            detections: predictionData.detections,     // original detection data
            deepSeekAnalysis,                          // new textual details from DeepSeek
            original_image: processedImagePath,        // Path to the normalized image
            raw_image: originalPath,                   // Path to the original uploaded file
            processed_image: processedPath,            // Path to the image with detections
            message: 'Image analyzed and processed successfully'
        });

    } catch (error) {
        console.error('Error in skin analysis process:', error);
        // Log more details about the error for debugging
        console.error('Error details:', {
            message: error.message,
            stack: error.stack,
            request: error.request ? 'Request made but no response received' : 'No request made',
            response: error.response ? {
                status: error.response.status,
                headers: error.response.headers,
                data: error.response.data
            } : 'No response data'
        });

        return res.status(500).json({
            success: false,
            message: 'Failed to process image',
            error: error.message
        });
    }
});

const drawDetectionBoxes = asyncHandler(async (req, res) => {
    console.log('Drawing detection boxes request received');
    try {
        const { image_path, detections } = req.body;

        if (!image_path || !detections) {
            console.log('Missing data in drawDetectionBoxes request');
            return res.status(400).json({
                success: false,
                message: 'Missing required data (image_path or detections)'
            });
        }

        const flaskApiUrl = `${process.env.NGROK_URL || 'http://localhost:8000'}/draw`;
        console.log(`Sending request to: ${flaskApiUrl}`);

        // Add retry logic for network stability
        let response;
        let retries = 0;
        const maxRetries = 3;

        while (retries < maxRetries) {
            try {
                response = await axios.post(flaskApiUrl, {
                    image_path,
                    detections
                }, {
                    headers: {
                        'Content-Type': 'application/json',
                        'ngrok-skip-browser-warning': '1'
                    },
                    timeout: 120000, // 120 second timeout
                    maxContentLength: 50 * 1024 * 1024,
                    maxBodyLength: 50 * 1024 * 1024
                });
                break; // Success, exit retry loop
            } catch (error) {
                retries++;
                console.log(`Drawing request failed (attempt ${retries}/${maxRetries}): ${error.message}`);
                if (retries >= maxRetries) throw error;
                await new Promise(resolve => setTimeout(resolve, 2000)); // Wait 2 seconds before retry
            }
        }

        console.log('Drawing response received');
        res.status(200).json(response.data);
    } catch (error) {
        console.error('Error drawing detection boxes:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to draw detection boxes',
            error: error.message
        });
    }
});

const serveProcessedImage = asyncHandler(async (req, res) => {
    console.log(`Image serving request received: ${req.params[0]}`);
    try {
        const relativePath = req.params[0];
        console.log(`Requested relative path: ${relativePath}`);

        if (!relativePath) {
            return res.status(400).json({
                success: false,
                message: 'Image path parameter is required'
            });
        }

        // Point to the top-level 'uploads' directory
        const UPLOADS_BASE = path.join(__dirname, '..', 'uploads');
        const absolutePath = path.resolve(UPLOADS_BASE, relativePath);
        console.log(`Resolved absolute path: ${absolutePath}`);

        // Security check: ensure the resolved path is still within uploads
        if (!absolutePath.startsWith(UPLOADS_BASE)) {
            console.log(`Security check failed - path traversal attempt: ${absolutePath}`);
            return res.status(403).json({
                success: false,
                message: 'Access to this file is forbidden'
            });
        }

        // Check if the file actually exists
        if (!fs.existsSync(absolutePath)) {
            console.log(`File not found: ${absolutePath}`);
            return res.status(404).json({
                success: false,
                message: 'Image not found'
            });
        }

        console.log(`Serving file: ${absolutePath}`);
        // Send the file with appropriate headers
        res.sendFile(absolutePath, {
            headers: {
                'Content-Type': 'image/jpeg',
                'Cache-Control': 'public, max-age=86400' // Cache for 24h
            }
        });
    } catch (error) {
        console.error('Error serving image:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to retrieve image',
            error: error.message
        });
    }
});

module.exports = {
    upload,
    predictSkinCondition,
    drawDetectionBoxes,
    serveProcessedImage,
    logRequest  // Export the logging middleware
};