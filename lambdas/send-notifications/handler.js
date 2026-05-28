import { logger } from "/opt/nodejs/shared/utils/logger.js";
import { notificationRepository } from "./repository.js";
import { getTemplateFromS3, sendEmail, extractDataFromMessage } from "./service.js";

export const handler = async (event) => {
  logger.info("Evento recibido de SQS", { recordCount: event.Records.length });
  
  const results = { processed: [], failed: [] };

  for (const record of event.Records) {
    try {
      const message = JSON.parse(record.body);
      logger.debug("Procesando mensaje", { messageId: record.messageId, type: message.type });

      const { type, data } = extractDataFromMessage(message);

      // Obtener plantilla de S3
      const template = await getTemplateFromS3(process.env.TEMPLATE_BUCKET, type);

      // Renderizar HTML
      const htmlContent = renderTemplate(template, data);

      // Enviar email
      const subject = `Notificación PigBank: ${type.replace('.', ' - ')}`;
      await sendEmail(data.email, subject, htmlContent);

      // Guardar en DynamoDB
      await notificationRepository.save({
        type,
        data,
        status: "SENT",
        sentAt: new Date().toISOString()
      }, process.env.NOTIFICATION_TABLE);

      logger.info("Notificación enviada exitosamente", { type, email: data.email });
      results.processed.push({ messageId: record.messageId, type });

    } catch (error) {
      logger.error("Error procesando mensaje", error, { messageId: record.messageId });
      results.failed.push({ messageId: record.messageId, error: error.message });
      
      // Guardar en tabla de errores (opcional)
      try {
        await notificationRepository.save({
          type: "ERROR",
          data: { originalMessage: record.body, error: error.message },
          status: "FAILED"
        }, process.env.NOTIFICATION_ERROR_TABLE);
      } catch (dbError) {
        logger.error("Error guardando en tabla de errores", dbError);
      }
    }
  }

  logger.info("Procesamiento completado", { processed: results.processed.length, failed: results.failed.length });

  if (results.processed.length === 0 && results.failed.length > 0) {
    throw new Error(`Todos los mensajes fallaron (${results.failed.length})`);
  }

  return results;
};