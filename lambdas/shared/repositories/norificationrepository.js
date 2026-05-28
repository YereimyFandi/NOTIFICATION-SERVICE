import { PutCommand } from "@aws-sdk/lib-dynamodb";
import { docClient } from "../clients/dynamoClient.js";
import { logger } from "../utils/logger.js";
import { generateUUID } from "../utils/uuid.js";

export const notificationRepository = {
  save: async (notificationItem, tableName) => {
    try {
      const item = {
        uuid: generateUUID(),
        ...notificationItem,
        createdAt: new Date().toISOString()
      };
      await docClient.send(new PutCommand({
        TableName: tableName,
        Item: item
      }));
      return item;
    } catch (error) {
      logger.error("notificationRepository.save", error, { type: notificationItem.type });
      throw error;
    }
  }
};