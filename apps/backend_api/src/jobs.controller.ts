
import { Body, Controller, Get, Param, Post, Query , HttpCode } from '@nestjs/common';
import { DataService } from './data.service';

@Controller('jobs')
export class JobsController {
  constructor(private data: DataService){}

  @Get()
  list(@Query('type') type?: string) {
    const all = this.data.jobs;
    return type ? all.filter(j => j.type === type) : all;
  }

  @Post('post')
  @HttpCode(200)
  postJob(@Body() body: any) {
    const id = 'job-' + Math.floor(Math.random()*100000);
    const job = { id, type: body.type ?? 'micro', title: body.title ?? 'งานใหม่', skillReq: body.skillReq ?? [], durationMin: body.durationMin ?? 30, pay: body.pay ?? 50 };
    this.data.jobs.push(job);
    return { ok: true, job };
  }

  @Post('submit')
  @HttpCode(200)
  submit(@Body() body: any) {
    const quality = Math.round(80 + Math.random()*20) / 20; // 4.0 - 5.0
    const passed = quality >= 4.0;
    const rec = { jobId: body.jobId, userId: body.userId, ts: new Date().toISOString(), quality, passed };
    this.data.submissions.push(rec);
    return { ok: true, ...rec };
  }

  @Get('submissions')
  subs() { return this.data.submissions.slice(-100); }
}
