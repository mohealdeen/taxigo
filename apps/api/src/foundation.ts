import {
  Controller, DynamicModule, Get, Inject, Injectable, Module,
  NotFoundException, OnApplicationShutdown, ServiceUnavailableException,
} from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Pool } from 'pg';
import { createClient } from 'redis';
import overview from '@taxigo/demo-data';

import type { ApiConfig } from './config';

const CONFIG = Symbol('taxigo.config');
type DependencyState = 'not_configured' | 'up' | 'down';

@Injectable()
class Dependencies implements OnApplicationShutdown {
  private readonly postgres: Pool | undefined;

  constructor(@Inject(CONFIG) private readonly config: ApiConfig) {
    if (config.databaseUrl) {
      this.postgres = new Pool({
        connectionString: config.databaseUrl,
        connectionTimeoutMillis: 1200,
        query_timeout: 1200,
        max: 3,
      });
      this.postgres.on('error', () => undefined);
    }
  }

  async readiness() {
    const [postgres, redis] = await Promise.all([
      this.checkDatabase(), this.checkRedis(),
    ]);
    return { postgres, redis };
  }

  async onApplicationShutdown() {
    await this.postgres?.end();
  }

  private async checkDatabase(): Promise<DependencyState> {
    if (!this.postgres) return 'not_configured';
    try {
      await this.postgres.query('SELECT id FROM taxigo.users LIMIT 0');
      return 'up';
    } catch {
      return 'down';
    }
  }

  private async checkRedis(): Promise<DependencyState> {
    if (!this.config.redisUrl) return 'not_configured';
    const client = createClient({
      url: this.config.redisUrl,
      socket: { connectTimeout: 1200, reconnectStrategy: false },
      disableOfflineQueue: true,
    });
    client.on('error', () => undefined);
    const timeout = setTimeout(() => {
      if (client.isOpen) client.destroy();
    }, 1500);
    try {
      await client.connect();
      return await client.ping() === 'PONG' ? 'up' : 'down';
    } catch {
      return 'down';
    } finally {
      clearTimeout(timeout);
      if (client.isOpen) client.destroy();
    }
  }
}

@ApiTags('foundation')
@Controller()
class FoundationController {
  constructor(
    private readonly dependencies: Dependencies,
    @Inject(CONFIG) private readonly config: ApiConfig,
  ) {}

  @Get('health')
  @ApiOperation({ summary: 'Process liveness' })
  health() {
    return { status: 'ok', service: 'taxigo-api' };
  }

  @Get('ready')
  @ApiOperation({ summary: 'Readiness of configured dependencies' })
  async ready() {
    const dependencies = await this.dependencies.readiness();
    if (Object.values(dependencies).includes('down')) {
      throw new ServiceUnavailableException({ status: 'degraded', dependencies });
    }
    return { status: 'ready', dependencies };
  }

  @Get('demo/overview')
  @ApiOperation({ summary: 'Synthetic, read-only operations data for local development' })
  demoOverview() {
    if (!this.config.demoEnabled) throw new NotFoundException();
    return overview;
  }
}

@Module({})
export class FoundationModule {
  static configure(config: ApiConfig): DynamicModule {
    return {
      module: FoundationModule,
      controllers: [FoundationController],
      providers: [Dependencies, { provide: CONFIG, useValue: config }],
    };
  }
}
