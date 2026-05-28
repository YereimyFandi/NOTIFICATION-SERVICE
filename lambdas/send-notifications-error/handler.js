import { logger } from "/opt/nodejs/shared/utils/logger.js";
import { notificationRepository } from "./repository.js";
import { parseFailedMessage, prepareErrorRecord } from "./service.js";

export const handler = async (event) => {
  logger.info("Evento recibido de DLQ", { recordCount: event.Records.length });

  for (const record of event.Records) {
    try {
      const parsed = parseFailedMessage(record);
      logger.warn("Procesando mensaje fallido", { messageId: parsed.messageId });

      const errorRecord = prepareErrorRecord(parsed);
      await notificationRepository.save(errorRecord, process.env.NOTIFICATION_ERROR_TABLE);

      logger.info("Mensaje fallido registrado", { messageId: parsed.messageId });
    } catch (error) {
      logger.error("Error procesando mensaje de DLQ", error);
    }
  }
};