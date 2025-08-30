
'use client'
import useSWR from 'swr'
const API = process.env.NEXT_PUBLIC_API_BASE || 'http://localhost:3001'
const fetcher = (url:string)=>fetch(url).then(r=>r.json())

export default function QualityPage(){
  const { data: subs } = useSWR(`${API}/jobs/submissions`, fetcher)
  return (
    <div className="card">
      <h2 className="font-bold mb-3">AI Quality Check Dashboard (Mock)</h2>
      <table className="w-full text-sm">
        <thead><tr className="text-left"><th>เวลา</th><th>งาน</th><th>ผู้ใช้</th><th>คุณภาพ</th><th>ผล</th></tr></thead>
        <tbody>
          {subs?.slice()?.reverse()?.map((s:any,i:number)=>(
            <tr key={i} className="border-t border-gray-200 dark:border-gray-800">
              <td>{new Date(s.ts).toLocaleString('th-TH')}</td>
              <td>{s.jobId}</td>
              <td>{s.userId}</td>
              <td>{s.quality?.toFixed?.(2)}</td>
              <td>{s.passed?'ผ่าน':'แก้ไข'}</td>
            </tr>
          )) || <tr><td colSpan={5}>—</td></tr>}
        </tbody>
      </table>
    </div>
  )
}
