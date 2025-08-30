'use client';
import { useEffect, useState } from 'react';

export default function AdminPage() {
  const [a11y, setA11y] = useState<any>(null);
  const [contrast, setContrast] = useState('0');

  useEffect(() => {
    try {
      // อ่านจาก cookie ผ่าน document.cookie (เดโม่)
      const m = document.cookie.match(/(?:^|; )a11y_contrast=([^;]+)/);
      if (m) setContrast(decodeURIComponent(m[1]));
      const raw = localStorage.getItem('a11y'); 
      if (raw) setA11y(JSON.parse(raw));
    } catch {}
  }, []);

  return (
    <main style={{ padding: 24 }}>
      <h1>Inclusive Job — Admin</h1>
      <p>แดชบอร์ดสำหรับโพสต์งาน / ตรวจคุณภาพ / CSR Report</p>

      <div style={{ marginTop: 12 }}>
        <strong>Contrast (from cookie): </strong>{contrast}
      </div>

      {a11y && (
        <div style={{ marginTop: 12 }}>
          <strong>Accessibility prefs (จากแอป via localStorage):</strong>
          <pre style={{ background:'#f5f5f5', padding:12 }}>{JSON.stringify(a11y, null, 2)}</pre>
        </div>
      )}
    </main>
  );
}
