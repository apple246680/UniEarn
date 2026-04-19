// Central API client. When VITE_API_BASE_URL is set, calls go to the real
// backend; otherwise an in-memory mock is used.

const BASE_URL = (import.meta.env.VITE_API_BASE_URL ?? '').replace(/\/$/, '');
export const USE_MOCK = BASE_URL.length === 0;

async function simulateLatency() {
  await new Promise((r) => setTimeout(r, 180));
}

export async function apiGet<T>(path: string, mock: () => T): Promise<T> {
  if (USE_MOCK) {
    await simulateLatency();
    return mock();
  }
  const res = await fetch(`${BASE_URL}${path}`, {
    headers: authHeaders(),
  });
  if (!res.ok) throw new Error(`GET ${path} -> ${res.status}`);
  return (await res.json()) as T;
}

export async function apiPost<T, B>(
  path: string,
  body: B,
  mock: (b: B) => T,
): Promise<T> {
  if (USE_MOCK) {
    await simulateLatency();
    return mock(body);
  }
  const res = await fetch(`${BASE_URL}${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', ...authHeaders() },
    body: JSON.stringify(body),
  });
  if (!res.ok) throw new Error(`POST ${path} -> ${res.status}`);
  return (await res.json()) as T;
}

export async function apiPatch<T, B>(
  path: string,
  body: B,
  mock: (b: B) => T,
): Promise<T> {
  if (USE_MOCK) {
    await simulateLatency();
    return mock(body);
  }
  const res = await fetch(`${BASE_URL}${path}`, {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json', ...authHeaders() },
    body: JSON.stringify(body),
  });
  if (!res.ok) throw new Error(`PATCH ${path} -> ${res.status}`);
  return (await res.json()) as T;
}

function authHeaders(): Record<string, string> {
  const token = sessionStorage.getItem('ue_admin_token');
  return token ? { Authorization: `Bearer ${token}` } : {};
}
