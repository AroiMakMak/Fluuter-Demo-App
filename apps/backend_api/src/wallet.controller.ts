
import { Body, Controller, Get, Post, Query , HttpCode } from '@nestjs/common';
import { DataService } from './data.service';

@Controller('wallet')
export class WalletController {
  constructor(private data: DataService){}

  @Get('balance')
  balance(@Query('userId') userId='user-001') {
    const user = this.data.users.find(u=>u.id===userId) || this.data.users[0];
    return { userId: user.id, balance: user.walletBalance };
  }

  @Post('payout')
  @HttpCode(200)
  payout(@Body() body: any) {
    // mock payout success
    return { ok: true, ref: 'AIS-EW-' + Math.floor(Math.random()*999999), amount: body.amount ?? 0 };
  }
}
