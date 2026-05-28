const LOG_LEVELS = { DEBUG: 0, INFO: 1, WARN: 2, ERROR: 3 };
const currentLogLevel = process.env.LOG_LEVEL || 'INFO';

const formatLog = (level, message, data = null) => ({
  timestamp: new Date().toISOString(),
  level,
  message,
  ...(data && { data })
});

export const logger = {
  debug: (msg, data) => { if (LOG_LEVELS[currentLogLevel] <= LOG_LEVELS.DEBUG) console.debug(JSON.stringify(formatLog('DEBUG', msg, data))); },
  info: (msg, data) => { if (LOG_LEVELS[currentLogLevel] <= LOG_LEVELS.INFO) console.info(JSON.stringify(formatLog('INFO', msg, data))); },
  warn: (msg, data) => { if (LOG_LEVELS[currentLogLevel] <= LOG_LEVELS.WARN) console.warn(JSON.stringify(formatLog('WARN', msg, data))); },
  error: (msg, error, data) => { if (LOG_LEVELS[currentLogLevel] <= LOG_LEVELS.ERROR) console.error(JSON.stringify(formatLog('ERROR', msg, { ...data, error: { message: error?.message, stack: error?.stack } }))); }
};