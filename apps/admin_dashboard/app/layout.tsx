
import './globals.css'
import Link from 'next/link'

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="th">
      <body>
        <header className="border-b border-gray-200 dark:border-gray-800">
          <div className="container flex items-center gap-6 py-4">
            <h1 className="text-xl font-bold">Inclusive Job — Admin</h1>
            <nav className="flex gap-4">
              <Link href="/">Dashboard</Link>
              <Link href="/jobs">Jobs</Link>
              <Link href="/quality">Quality</Link>
              <Link href="/csr">CSR</Link>
            </nav>
          </div>
        </header>
        <main className="container py-6">{children}</main>
      </body>
    </html>
  )
}
