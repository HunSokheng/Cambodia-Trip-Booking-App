import { api } from './server.mjs';
api().listen(Number(process.env.PORT || 10000), '0.0.0.0');
