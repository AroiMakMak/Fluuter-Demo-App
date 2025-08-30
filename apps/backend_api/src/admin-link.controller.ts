import { Controller, Get, Query } from '@nestjs/common';

const ADMIN_PUBLIC_BASE = process.env.ADMIN_PUBLIC_BASE ?? 'http://10.0.2.2:3000';

@Controller('auth')
export class AdminLinkController {
  @Get('admin-link')
  getAdminLink(
    @Query('userId') userId: string,
    @Query('contrast') contrast = '0',
    @Query('voice') voice = '1',
    @Query('rate') rate = '0.50',
    @Query('pitch') pitch = '1.00',
  ) {
    const token = Buffer.from(`${userId}:${Date.now()}`).toString('base64');
    const url = `${ADMIN_PUBLIC_BASE}/auth/callback` +
      `?token=${encodeURIComponent(token)}&contrast=${encodeURIComponent(contrast)}` +
      `&voice=${encodeURIComponent(voice)}&rate=${encodeURIComponent(rate)}` +
      `&pitch=${encodeURIComponent(pitch)}`;
    return { url };
  }
}
