
import { Body, Controller, Post , HttpCode } from '@nestjs/common';
import { DataService } from './data.service';

function score(user: any, job: any) {
  let s = 0;
  s += job.skillReq.filter((sk:string)=>user.skills.includes(sk)).length * 3;
  if (job.durationMin <= user.maxContinuousMinutes) s += 2; else s -= 2;
  if (user.healthToday === 'high' && job.durationMin <= 90) s += 1;
  if (user.healthToday === 'low' && job.durationMin > 60) s -= 1;
  return s;
}

@Controller('matching')
export class MatchingController {
  constructor(private data: DataService){}

  @Post('suggest')
  @HttpCode(200)
  suggest(@Body() body: any) {
    const user = this.data.users.find(u=>u.id === (body.userId || 'user-001')) || this.data.users[0];
    const hours = body.hours ?? 1;
    const shortlist = this.data.jobs
      .filter(j => j.type === 'micro' || (hours >= 1.5 && j.type === 'project'))
      .map(j => ({ job: j, score: score(user, j) }))
      .sort((a,b)=>b.score - a.score)
      .slice(0, 3)
      .map(x => ({ ...x.job, matchScore: x.score }));
    return { ok: true, user, hours, suggestions: shortlist };
  }
}
