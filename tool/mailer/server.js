import { existsSync } from 'node:fs';

import nodemailer from 'nodemailer';

import { createApp } from './app.js';

const port = 5700;
const settings = new URL('.env', import.meta.url);

function stop(message) {
  console.error(message);
  process.exit(1);
}

if (existsSync(settings)) process.loadEnvFile(settings);
const user = process.env.GMAIL_ADDRESS?.trim();
// Google shows the password in groups of four letters.
const pass = process.env.GMAIL_APP_PASSWORD?.replaceAll(/\s/g, '');
if (!user || !pass) {
  stop('tool/mailer/.env dosyasına GMAIL_ADDRESS ve GMAIL_APP_PASSWORD yazın.');
}

const transport = nodemailer.createTransport({
  service: 'gmail',
  auth: { user, pass },
  connectionTimeout: 5000,
  socketTimeout: 8000,
});
try {
  await transport.verify();
} catch (error) {
  stop(
    error.code === 'EAUTH'
      ? 'Gmail girişi reddetti. Adresi ve uygulama parolasını kontrol edin.'
      : `Gmail'e bağlanılamadı (${error.code ?? '?'}).`,
  );
}

createApp({
  sendMail: (message) =>
    transport.sendMail({
      ...message,
      from: { name: 'PortföyCep', address: user },
    }),
  fetch,
  allowedOrigin: 'http://localhost:5600',
  log: (line) => console.log(`${new Date().toLocaleTimeString('tr')} ${line}`),
})
  .on('error', (error) => stop(`Sunucu açılamadı (${error.code}).`))
  .listen(port, '127.0.0.1', () =>
    console.log(`E-posta sunucusu hazır: http://127.0.0.1:${port}`),
  );
