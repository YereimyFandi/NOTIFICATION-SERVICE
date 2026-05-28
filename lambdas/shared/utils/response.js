export const successResponse = (data, statusCode = 200) => ({
  statusCode,
  headers: {
    "Content-Type": "application/json",
    "Access-Control-Allow-Origin": "*"
  },
  body: JSON.stringify(data)
});

export const errorResponse = (message, statusCode = 500) => ({
  statusCode,
  headers: {
    "Content-Type": "application/json",
    "Access-Control-Allow-Origin": "*"
  },
  body: JSON.stringify({ error: true, message, timestamp: new Date().toISOString() })
});

export const badRequestResponse = (msg = "Solicitud inválida") => errorResponse(msg, 400);
export const notFoundResponse = (msg = "Recurso no encontrado") => errorResponse(msg, 404);