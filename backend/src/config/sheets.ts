import { google } from 'googleapis';
import dotenv from 'dotenv';
dotenv.config();

const SCOPES = ['https://www.googleapis.com/auth/spreadsheets'];

// Assuming the same service account from Firebase can be used, or another specific one.
// The user provided FIREBASE_CLIENT_EMAIL and FIREBASE_PRIVATE_KEY in env, we'll use them here.
const auth = new google.auth.GoogleAuth({
  credentials: {
    client_email: process.env.FIREBASE_CLIENT_EMAIL,
    private_key: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
  },
  scopes: SCOPES,
});

const sheets = google.sheets({ version: 'v4', auth });

export const appendBookingRow = async (bookingData: any[]) => {
  try {
    const spreadsheetId = process.env.GOOGLE_SHEETS_ID;
    if (!spreadsheetId) {
      console.warn('GOOGLE_SHEETS_ID not defined, skipping Sheets append.');
      return;
    }
    
    await sheets.spreadsheets.values.append({
      spreadsheetId,
      range: 'Sheet1!A1:J1', // Append to the first available row
      valueInputOption: 'USER_ENTERED',
      requestBody: {
        values: [bookingData],
      },
    });
  } catch (error) {
    console.error('Error appending to Google Sheets:', error);
  }
};
