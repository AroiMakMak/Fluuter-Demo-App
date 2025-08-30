import { NextResponse } from 'next/server';

export async function GET(req: Request) {
  const url = new URL(req.url);
  const token    = url.searchParams.get('token')    ?? '';
  const contrast = url.searchParams.get('contrast') ?? '0';
  const voice    = url.searchParams.get('voice')    ?? '1';
  const rate     = url.searchParams.get('rate')     ?? '0.50';
  const pitch    = url.searchParams.get('pitch')    ?? '1.00';

  const res = NextResponse.redirect(new URL('/admin', url.origin), 302);

  // ตั้ง cookie (โปรโตไทป์ อายุ 1 วัน)
  res.cookies.set('admin_token', token, { httpOnly: false, sameSite: 'lax', path: '/', maxAge: 60*60*24 });
  res.cookies.set('a11y_contrast', contrast, { sameSite: 'lax', path: '/', maxAge: 60*60*24 });
  res.cookies.set('a11y_voice', voice, { sameSite: 'lax', path: '/', maxAge: 60*60*24 });
  res.cookies.set('a11y_rate', rate, { sameSite: 'lax', path: '/', maxAge: 60*60*24 });
  res.cookies.set('a11y_pitch', pitch, { sameSite: 'lax', path: '/', maxAge: 60*60*24 });

  return res;
}
