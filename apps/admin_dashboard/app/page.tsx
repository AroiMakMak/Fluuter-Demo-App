
'use client'
import useSWR from 'swr'
const API = process.env.NEXT_PUBLIC_API_BASE || 'http://localhost:3001'
const fetcher = (url:string)=>fetch(url).then(r=>r.json())

export default function Dashboard() {
  const { data: health } = useSWR(`${API}/health`, fetcher)
  const { data: jobs } = useSWR(`${API}/jobs`, fetcher)
  const { data: subs } = useSWR(`${API}/jobs/submissions`, fetcher)

  const micro = jobs?.filter((j:any)=>j.type==='micro').length ?? 0
  const project = jobs?.filter((j:any)=>j.type==='project').length ?? 0

  return (
    <div className="grid md:grid-cols-3 gap-4">
      <div className="card"><div className="text-sm">API</div><div className="text-3xl font-bold">{health?.ok?'Online':'Offline'}</div></div>
      <div className="card"><div className="text-sm">Micro Jobs</div><div className="text-3xl font-bold">{micro}</div></div>
      <div className="card"><div className="text-sm">Projects</div><div className="text-3xl font-bold">{project}</div></div>
      <div className="card md:col-span-3">
        <h2 className="font-bold mb-2">งานที่ส่งล่าสุด (Mock)</h2>
        <ul className="space-y-2">
          {subs?.slice()?.reverse()?.map((s:any,i:number)=>(
            <li key={i} className="flex justify-between border-b border-gray-200 dark:border-gray-800 pb-2">
              <span>Job: {s.jobId} • User: {s.userId}</span>
              <span>Quality: {s.quality?.toFixed?.(2)} • {s.passed?'ผ่าน':'แก้ไข'}</span>
            </li>
          )) || <li>—</li>}
        </ul>
      </div>
    </div>
  )
}
