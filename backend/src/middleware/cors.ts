// src/middleware/cors.ts
import { Request, Response, NextFunction } from 'express';

export const corsMiddleware = (req: Request, res: Response, next: NextFunction) => {
  // Permite todas as origens em desenvolvimento
  res.header('Access-Control-Allow-Origin', '*');
  
  // Headers permitidos
  res.header('Access-Control-Allow-Headers', 
    'Origin, X-Requested-With, Content-Type, Accept, Authorization, X-User-Id, X-Master, X-Farm-Id'
  );
  
  // Métodos permitidos
  res.header('Access-Control-Allow-Methods', 
    'GET, POST, PUT, DELETE, OPTIONS, PATCH'
  );
  
  // Permite envio de credenciais
  res.header('Access-Control-Allow-Credentials', 'true');
  
  // Responde imediatamente às requisições OPTIONS (preflight)
  if (req.method === 'OPTIONS') {
    return res.sendStatus(200);
  }
  
  next();
};