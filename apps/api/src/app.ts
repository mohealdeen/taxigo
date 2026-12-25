import 'reflect-metadata';

import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';

import type { ApiConfig } from './config';
import { FoundationModule } from './foundation';

export async function createApp(config: ApiConfig, quiet = false) {
  const app = await NestFactory.create(FoundationModule.configure(config), {
    logger: quiet ? false : ['log', 'error', 'warn'],
  });
  const server = app.getHttpAdapter().getInstance();
  server.disable('x-powered-by');
  app.setGlobalPrefix('v1');
  if (config.demoEnabled) {
    const api = new DocumentBuilder()
      .setTitle('TaxiGo foundation API')
      .setDescription('Health endpoints and labeled development fixtures.')
      .setVersion('0.1.0')
      .build();
    SwaggerModule.setup('docs', app, () => SwaggerModule.createDocument(app, api));
  }
  return app;
}
