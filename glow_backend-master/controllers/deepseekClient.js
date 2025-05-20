// deepseekClient.js
const OpenAI = require("openai");

// It's best to store your API key in an environment variable:
// For example, process.env.DEEPSEEK_API_KEY
const openai = new OpenAI({
    baseURL: "https://api.deepseek.com",
    apiKey: process.env.DEEPSEEK_API_KEY || "REDACTED_DEEPSEEK_API_KEY",
});

module.exports = openai;