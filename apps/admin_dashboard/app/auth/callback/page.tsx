'use client';
import { useSearchParams, useRouter } from 'next/navigation';
import { useEffect } from 'react';

export default function AuthCallbackPage() {
  const router = useRouter();
  const sp = useSearchParams();

  useEffect(() => {
    const token = sp.get('token') ?? '';
    const contrast = sp.get('contrast') ?? '0';
    const voice = sp.get('voice') ?? '1';
    const rate = sp.get('rate') ?? '0.50';
    const pitch = sp.get('pitch') ?? '1.00';

    if (typeof window !== 'undefined') {
      localStorage.setItem('admin_token', token);
      localStorage.setItem('a11y', JSON.stringify({ contrast, voice, rate, pitch }));
      router.replace('/admin'); 
    }
  }, [router, sp]);

  return <p>กำลังตรวจสอบสิทธิ์…</p>;
}
