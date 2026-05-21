const { GoogleGenerativeAI } = require('@google/generative-ai');
require('dotenv').config({path: './backend/.env'});

async function run() {
  const ai = new GoogleGenerativeAI(process.env.GOOGLE_AI_API_KEY);
  const model = ai.getGenerativeModel({ model: 'gemini-1.5-pro' });
  try {
    const res = await model.generateContent('hello');
    console.log('SUCCESS:', res.response.text());
  } catch (err) {
    console.error('ERROR:', err.message);
  }
}
run();
