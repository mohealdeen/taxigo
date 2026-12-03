import { createApp } from './app';
import { readConfig } from './config';

async function main() {
  const config = readConfig(process.env);
  const app = await createApp(config);
  app.enableShutdownHooks();
  await app.listen(config.port, config.host);
}

void main().catch(() => {
  console.error('TaxiGo API could not start. Check the API configuration and listener.');
  process.exitCode = 1;
});
