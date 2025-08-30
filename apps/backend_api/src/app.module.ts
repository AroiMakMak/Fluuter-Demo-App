
import { Module } from '@nestjs/common';
import { HealthController } from './health.controller';
import { JobsController } from './jobs.controller';
import { MatchingController } from './matching.controller';
import { WalletController } from './wallet.controller';
import { AssistantController } from './assistant.controller';
import { DataService } from './data.service';
import { AdminLinkController } from './admin-link.controller';

@Module({
  imports: [],
  controllers: [HealthController, JobsController, MatchingController, WalletController, AssistantController, AdminLinkController],
  providers: [DataService],
})
export class AppModule {}
