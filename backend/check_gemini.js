const { GoogleGenerativeAI } = require('@google/generative-ai');
require('dotenv').config({path: './.env'});

async function run() {
  const ai = new GoogleGenerativeAI(process.env.GOOGLE_AI_API_KEY);
  const models = ['gemini-1.5-flash', 'gemini-1.5-pro-latest', 'gemini-pro', 'gemini-1.0-pro'];
  for (const modelName of models) {
    try {
      const model = ai.getGenerativeModel({ model: modelName });
      await model.generateContent('hello');
      console.log(`SUCCESS: ${modelName}`);
    } catch (err) {
      console.error(`ERROR ${modelName}:`, err.message);
    }
  }
}
run();
