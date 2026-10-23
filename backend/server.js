require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const authRoutes = require('./routes/authRoutes');
const swaggerUi = require('swagger-ui-express');
const specs = require('./config/swagger');
const analysisRoutes = require('./routes/analysisRoutes');
const formRoutes = require('./routes/formRoutes');

const app = express();

// Connect to MongoDB
connectDB();

// Middleware
app.use(express.json());
// Configure CORS to allow requests from every origin
app.use(cors({
    origin: '*'
}));
app.use('/uploads', express.static('uploads')); // Serve uploaded files

// Swagger UI
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(specs));

// Health check
app.get('/', (req, res) => {
    res.json({ message: 'API is running' });
});

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/analysis', analysisRoutes);
app.use('/api/forms', formRoutes);

// 404 handler
app.use((req, res) => {
    res.status(404).json({ message: 'Route not found' });
});

// Error handler
app.use((err, req, res, next) => {
    console.error(err.stack);
    const statusCode = err.statusCode || 500;
    res.status(statusCode).json({
        message: err.message || 'Internal Server Error',
        stack: process.env.NODE_ENV === 'production' ? null : err.stack
    });
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`Server running on port ${PORT}`));

// For testing purposes
module.exports = app;
