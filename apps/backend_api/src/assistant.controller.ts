
import { Body, Controller, Post , HttpCode } from '@nestjs/common';

function parseTH(text: string) {
  const t = (text||'').toLowerCase();
  if (t.includes('ดูเงิน') || t.includes('เงินเข้า')) return { action: 'NAV_EARNINGS' };
  if (t.includes('หางาน') || t.includes('อยากทำงาน')) {
    const m = t.match(/(\d+)\s*ชั่วโมง/);
    return { action: 'SUGGEST_JOBS', payload: { hours: m ? Number(m[1]) : 1 } };
  }
  if (t.includes('โหมดฝึกหัด') || t.includes('training')) return { action: 'OPEN_TRAINING' };
  return { action: 'UNKNOWN' };
}

@Controller('assistant')
export class AssistantController {
  @Post('intent')
  @HttpCode(200)
  intent(@Body() body: any) {
    const { text } = body;
    return { ok: true, intent: parseTH(text) };
  }
}
