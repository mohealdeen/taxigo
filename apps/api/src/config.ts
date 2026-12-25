export interface ApiConfig {
  host: string;
  port: number;
  demoEnabled: boolean;
  databaseUrl?: string;
  redisUrl?: string;
}

export function readConfig(env: NodeJS.ProcessEnv): ApiConfig {
  const port = Number(env.API_PORT ?? 4000);
  if (!Number.isInteger(port) || port < 1 || port > 65_535) {
    throw new Error('API_PORT must be an integer between 1 and 65535');
  }
  if (env.TAXIGO_DEMO_ENABLED !== undefined &&
      !['true', 'false'].includes(env.TAXIGO_DEMO_ENABLED)) {
    throw new Error('TAXIGO_DEMO_ENABLED must be true or false');
  }
  const production = env.NODE_ENV === 'production';
  return {
    host: env.API_HOST ?? '127.0.0.1',
    port,
    demoEnabled: !production && env.TAXIGO_DEMO_ENABLED !== 'false',
    databaseUrl: env.DATABASE_URL || undefined,
    redisUrl: env.REDIS_URL || undefined,
  };
}
