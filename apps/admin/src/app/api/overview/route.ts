import { NextResponse } from 'next/server';

export async function GET() {
  const base = process.env.TAXIGO_API_BASE_URL ?? 'http://127.0.0.1:4000';
  try {
    const response = await fetch(new URL('/v1/demo/overview', base), {
      cache: 'no-store',
      signal: AbortSignal.timeout(2500),
    });
    if (!response.ok) throw new Error('Overview unavailable');
    const data = await response.json();
    if (data.mode !== 'simulation' || !data.metrics ||
        !Array.isArray(data.rides) || !Array.isArray(data.activity) ||
        !Array.isArray(data.zones)) {
      throw new Error('Invalid simulation response');
    }
    return NextResponse.json(data, { headers: { 'Cache-Control': 'no-store' } });
  } catch {
    return NextResponse.json({ error: 'Simulation API unavailable' }, { status: 503 });
  }
}
