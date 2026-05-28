import { s3Client } from "/opt/nodejs/shared/clients/s3Client.js";
import { sesClient } from "/opt/nodejs/shared/clients/sesClient.js";
import { GetObjectCommand } from "@aws-sdk/client-s3";
import { SendEmailCommand } from "@aws-sdk/client-ses";
import { renderTemplate } from "/opt/nodejs/shared/utils/htmlRenderer.js";

export const getTemplateFromS3 = async (bucket, type) => {
  const key = `${type}.html`;
  const response = await s3Client.send(new GetObjectCommand({
    Bucket: bucket,
    Key: key
  }));
  const template = await streamToString(response.Body);
  return template;
};

const streamToString = (stream) => {
  return new Promise((resolve, reject) => {
    const chunks = [];
    stream.on('data', (chunk) => chunks.push(chunk));
    stream.on('error', reject);
    stream.on('end', () => resolve(Buffer.concat(chunks).toString('utf-8')));
  });
};

export const sendEmail = async (toEmail, subject, htmlContent) => {
  await sesClient.send(new SendEmailCommand({
    Destination: { ToAddresses: [toEmail] },
    Message: {
      Body: { Html: { Data: htmlContent } },
      Subject: { Data: subject }
    },
    Source: process.env.SOURCE_EMAIL
  }));
};

export const extractDataFromMessage = (message) => {
  const { type, data } = message;
  if (!type || !data) {
    throw new Error("Mensaje inválido: faltan type o data");
  }
  if (!data.email) {
    throw new Error("Mensaje inválido: falta email en data");
  }
  return { type, data };
};