import DataCard from '../components/DataCard';
import { USE_MOCK } from '../api/client';
import { useAuth } from '../context/AuthContext';

export default function Settings() {
  const { user } = useAuth();

  return (
    <div className="space-y-6 max-w-2xl">
      <DataCard title="管理員資訊">
        <div className="p-5 space-y-3 text-sm">
          <Row label="姓名" value={user?.name ?? '—'} />
          <Row label="Email" value={user?.email ?? '—'} />
          <Row label="角色" value={user?.role ?? '—'} />
          <Row label="ID" value={user?.id ?? '—'} mono />
        </div>
      </DataCard>

      <DataCard title="API 連線">
        <div className="p-5 space-y-3 text-sm">
          <Row
            label="模式"
            value={USE_MOCK ? 'Mock (前端靜態資料)' : 'Live API'}
          />
          <Row
            label="Base URL"
            value={import.meta.env.VITE_API_BASE_URL ?? '(未設定)'}
            mono
          />
          <p className="text-xs text-neutral-500 pt-2 border-t border-neutral-300">
            在 <code className="bg-neutral-100 px-1 rounded">.env</code> 設定{' '}
            <code className="bg-neutral-100 px-1 rounded">
              VITE_API_BASE_URL
            </code>{' '}
            即可切換到真實後端,API 端點路徑請參考{' '}
            <code className="bg-neutral-100 px-1 rounded">src/api/</code> 各檔案內的 path 字串。
          </p>
        </div>
      </DataCard>

      <DataCard title="資料同步">
        <div className="p-5 text-sm space-y-2">
          <p className="text-neutral-700">
            後台 mock data 目前與 Flutter App
            內的 mock 資料分開儲存。串接真實後端後,兩端會共享同一份資料。
          </p>
          <p className="text-xs text-neutral-500">
            Flutter 端 mock 位於{' '}
            <code>FlutterProject/UniEarn/lib/data/mock/</code>;後台 mock 位於{' '}
            <code>admin-web/src/mock/seed.ts</code>。型別已對齊於{' '}
            <code>admin-web/src/types/index.ts</code>。
          </p>
        </div>
      </DataCard>
    </div>
  );
}

function Row({
  label,
  value,
  mono = false,
}: {
  label: string;
  value: string;
  mono?: boolean;
}) {
  return (
    <div className="flex items-center">
      <span className="w-24 text-neutral-500">{label}</span>
      <span className={mono ? 'font-mono text-xs' : ''}>{value}</span>
    </div>
  );
}
