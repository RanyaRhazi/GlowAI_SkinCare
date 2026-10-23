// deepseekClient.js
const OpenAI = require("openai");

// DeepSeek exposes an OpenAI-compatible API. The key comes from the environment.
const openai = new OpenAI({
    baseURL: "https://api.deepseek.com",
    apiKey: process.env.DEEPSEEK_API_KEY,
});

module.exports = openai;
