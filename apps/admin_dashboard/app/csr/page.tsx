
'use client'
import { useState } from 'react'
const API = process.env.NEXT_PUBLIC_API_BASE || 'http://localhost:3001'

export default function CSRPage(){
  const [json, setJson] = useState<any>(null)
  async function gen(){
    const r = await fetch(`${API}/jobs/submissions`)
    const data = await r.json()
    const summary = {
      generatedAt: new Date().toISOString(),
      totalSubmissions: data.length,
      passRate: data.length? (data.filter((x:any)=>x.passed).length / data.length) : 0,
      impactNote: 'Mock CSR/ESG report for inclusive hiring (prototype)'
    }
    setJson(summary)
  }
  return (
    <div className="card space-y-3">
      <h2 className="font-bold">CSR Report Generator (Mock)</h2>
      <button className="btn btn-primary" onClick={gen}>สร้างรายงาน</button>
      {json && <pre className="text-xs bg-gray-50 dark:bg-gray-950 p-2 rounded">{JSON.stringify(json, null, 2)}</pre>}
    </div>
  )
}
