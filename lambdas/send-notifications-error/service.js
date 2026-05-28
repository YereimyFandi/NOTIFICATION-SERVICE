export const parseFailedMessage = (record) => {
  const message = JSON.parse(record.body);
  return {
    originalMessage: message,
    messageId: record.messageId,
    receiveCount: record.attributes?.ApproximateReceiveCount || 1,
    errorTime: new Date().toISOString()
  };
};

export const prepareErrorRecord = (parsed) => ({
  type: "DLQ_FAILED",
  data: {
    originalMessage: parsed.originalMessage,
    receiveCount: parsed.receiveCount,
    messageId: parsed.messageId
  },
  status: "DLQ_RECEIVED"
});