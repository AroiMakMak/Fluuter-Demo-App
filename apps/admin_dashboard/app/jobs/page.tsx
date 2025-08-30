'use client'
import { useState } from 'react'

// เดา API BASE แบบอัตโนมัติให้เข้ากับ emulator/pc
function resolveApiBase() {
  const env = (process.env.NEXT_PUBLIC_API_BASE || '').trim()
  if (env) return env
  if (typeof window !== 'undefined') {
    const h = window.location.hostname
    if (h === '10.0.2.2') return 'http://10.0.2.2:3001' // Android Emulator
    if (h === 'localhost' || h === '127.0.0.1') return 'http://localhost:3001'
  }
  // fallback ปลอดภัยสำหรับ emulator
  return 'http://10.0.2.2:3001'
}

const API = resolveApiBase()

export default function JobsPage() {
  const [form, setForm] = useState({
    title: '',
    type: 'micro' as 'micro' | 'project',
    skillReq: 'กรอกข้อมูล',
    durationMin: 30,
    pay: 50,
  })
  const [resp, setResp] = useState<any>(null)
  const [loading, setLoading] = useState(false)

  async function postJob() {
    setLoading(true)
    setResp(null)
    try {
      const skills = String(form.skillReq || '')
        .split(',')
        .map(s => s.trim())
        .filter(Boolean)

      const res = await fetch(`${API}/jobs/post`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        // credentials: 'include', // ถ้า backend ใช้ cookie ให้เปิดบรรทัดนี้
        body: JSON.stringify({ ...form, skillReq: skills }),
      })

      if (!res.ok) {
        const text = await res.text().catch(() => '')
        throw new Error(`HTTP ${res.status} ${text}`)
      }

      const data = await res.json()
      setResp({ ok: true, data, api: API })
    } catch (e: any) {
      setResp({ ok: false, error: String(e?.message || e), api: API })
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="grid md:grid-cols-2 gap-4">
      <div className="card">
        <h2 className="font-bold mb-3">โพสต์งานใหม่</h2>
        <div className="space-y-3">
          <input
            className="w-full p-2 border rounded"
            placeholder="ชื่องาน"
            value={form.title}
            onChange={e => setForm({ ...form, title: e.target.value })}
          />
          <select
            className="w-full p-2 border rounded"
            value={form.type}
            onChange={e => setForm({ ...form, type: e.target.value as 'micro' | 'project' })}
          >
            <option value="micro">Micro Job</option>
            <option value="project">Project</option>
          </select>
          <input
            className="w-full p-2 border rounded"
            placeholder="ทักษะที่ต้องการ (คั่นด้วย ,)"
            value={form.skillReq}
            onChange={e => setForm({ ...form, skillReq: e.target.value })}
          />
          <div className="grid grid-cols-2 gap-2">
            <input
              type="number"
              className="w-full p-2 border rounded"
              placeholder="ระยะเวลา(นาที)"
              value={form.durationMin}
              onChange={e => setForm({ ...form, durationMin: Number(e.target.value || 0) })}
            />
            <input
              type="number"
              className="w-full p-2 border rounded"
              placeholder="ค่าตอบแทน(฿)"
              value={form.pay}
              onChange={e => setForm({ ...form, pay: Number(e.target.value || 0) })}
            />
          </div>

          <button
            className="btn btn-primary disabled:opacity-60"
            onClick={postJob}
            disabled={loading}
          >
            {loading ? 'กำลังโพสต์…' : 'โพสต์'}
          </button>

          {resp && (
            <pre className="mt-3 text-xs bg-gray-50 dark:bg-gray-950 p-2 rounded">
{JSON.stringify(resp, null, 2)}
            </pre>
          )}

          <div className="text-xs text-gray-500">API_BASE: {API}</div>
        </div>
      </div>

      <div className="card">
        <h2 className="font-bold mb-3">คำแนะนำผู้สมัคร (demo)</h2>
        <p className="text-sm">
          ระบบ matching ฝั่ง backend จะคัดผู้สมัครจาก skill/health/availability (mock)
        </p>
        <pre className="text-xs bg-gray-50 dark:bg-gray-950 p-2 rounded">
POST /matching/suggest
        </pre>
      </div>
    </div>
  )
}
