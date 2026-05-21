import axios from 'axios';

export const detectAndTranslate = async (text: string) => {
  try {
    const apiKey = process.env.GOOGLE_AI_API_KEY;
    if (!apiKey) throw new Error('No GOOGLE_AI_API_KEY found');

    const prompt = `Analyze the following text. 
1. Detect its language (e.g. 'en', 'ur', 'roman_urdu', 'es').
2. Translate it to English.
Return exactly in this JSON format, nothing else:
{"detectedLanguage": "lang_code", "translated": "english_translation"}
Text: "${text}"`;

    const url = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${apiKey}`;
    const payload = {
      contents: [{ parts: [{ text: prompt }] }],
      generationConfig: { temperature: 0 }
    };

    const res = await axios.post(url, payload);
    const content = res.data.candidates[0].content.parts[0].text.replace(/```json/g, '').replace(/```/g, '').trim();
    
    const result = JSON.parse(content);
    return {
      translated: result.translated,
      detectedLanguage: result.detectedLanguage,
    };
  } catch (error) {
    console.error('Translation error:', error);
    return { translated: text, detectedLanguage: 'en' };
  }
};
