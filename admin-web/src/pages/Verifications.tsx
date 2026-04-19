import { useEffect, useState } from 'react';
import {
  listVerifications,
  reviewVerification,
} from '../api/verifications';
import DataCard from '../components/DataCard';
import StatusPill from '../components/StatusPill';
import Icon from '../components/Icon';
import type { User, VerificationStatus } from '../types';
import { formatDateTime } from '../components/format';

const statusMap: Record<
  VerificationStatus,
  { label: string; tone: 'warning' | 'success' | 'danger' | 'neutral' }
> = {
  notSubmitted: { label: '未上傳', tone: 'neutral' },
  pending: { label: '審核中', tone: 'warning' },
  approved: { label: '已通過', tone: 'success' },
  rejected: { label: '未通過', tone: 'danger' },
};

export default function Verifications() {
  const [items, setItems] = useState<User[]>([]);
  const [activeId, setActiveId] = useState<string | null>(null);

  useEffect(() => {
    void listVerifications().then((list) => {
      setItems(list);
      if (list[0] && !activeId) setActiveId(list[0].id);
    });
  }, [activeId]);

  const active = items.find((x) => x.id === activeId) ?? null;

  const onApprove = async () => {
    if (!active) return;
    const updated = await reviewVerification(active.id, {
      status: 'approved',
    });
    setItems((prev) =>
      prev.map((x) => (x.id === updated.id ? updated : x)),
    );
    alert(`${updated.displayName} 已通過審核`);
  };

  const onReject = async () => {
    if (!active) return;
    const note = prompt('拒絕原因:', '照片模糊,請重新上傳清晰正面照');
    if (!note) return;
    const updated = await reviewVerification(active.id, {
      status: 'rejected',
      note,
    });
    setItems((prev) =>
      prev.map((x) => (x.id === updated.id ? updated : x)),
    );
  };

  const pendingCount = items.filter(
    (x) => x.verificationStatus === 'pending',
  ).length;

  return (
    <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 min-h-[75vh]">
      <DataCard
        title={`待審清單 (${pendingCount} / ${items.length})`}
        className="lg:col-span-1"
      >
        <ul className="divide-y divide-neutral-300 max-h-[70vh] overflow-y-auto">
          {items.map((u) => {
            const isActive = u.id === activeId;
            return (
              <li key={u.id}>
                <button
                  onClick={() => setActiveId(u.id)}
                  className={`w-full text-left px-5 py-3 hover:bg-neutral-100 ${
                    isActive ? 'bg-accent-200' : ''
                  }`}
                >
                  <div className="flex items-center gap-3">
                    <div className="w-10 h-10 rounded-full bg-accent-200 text-primary-700 font-semibold flex items-center justify-center">
                      {u.displayName.charAt(0)}
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center gap-2">
                        <span className="font-medium text-neutral-900 truncate">
                          {u.displayName}
                        </span>
                        <StatusPill
                          label={statusMap[u.verificationStatus].label}
                          tone={statusMap[u.verificationStatus].tone}
                        />
                      </div>
                      <div className="text-xs text-neutral-500 truncate">
                        {u.university} · {u.realName ?? u.displayName}
                      </div>
                    </div>
                  </div>
                </button>
              </li>
            );
          })}
          {items.length === 0 && (
            <li className="px-5 py-10 text-center text-sm text-neutral-500">
              目前沒有待審核的身份申請
            </li>
          )}
        </ul>
      </DataCard>

      <DataCard
        title={active ? `身份審核 · ${active.displayName}` : '請選擇申請'}
        className="lg:col-span-2"
        action={
          active && (
            <StatusPill
              label={statusMap[active.verificationStatus].label}
              tone={statusMap[active.verificationStatus].tone}
            />
          )
        }
      >
        {active ? (
          <div className="p-5 space-y-5">
            {/* Student ID preview (mock) */}
            <div>
              <div className="text-sm font-medium text-neutral-700 mb-2">
                學生證照片
              </div>
              <div className="relative aspect-[16/10] bg-gradient-to-br from-primary-700 to-primary-500 rounded-xl overflow-hidden flex items-center justify-center">
                <div className="absolute inset-0 flex items-center justify-center opacity-10">
                  <Icon name="badge" size={180} className="text-white" />
                </div>
                <div className="relative text-white p-6 w-full h-full flex flex-col">
                  <div className="text-xs uppercase tracking-widest opacity-70 mb-1">
                    Student ID (Mock preview)
                  </div>
                  <div className="text-2xl font-bold">{active.university}</div>
                  <div className="mt-auto grid grid-cols-2 gap-4 text-sm">
                    <div>
                      <div className="opacity-70 text-xs">姓名</div>
                      <div className="font-medium">
                        {active.realName ?? active.displayName}
                      </div>
                    </div>
                    <div>
                      <div className="opacity-70 text-xs">學號</div>
                      <div className="font-mono">
                        {active.id.toUpperCase().replace('U_', '1100')}
                      </div>
                    </div>
                    <div>
                      <div className="opacity-70 text-xs">系所</div>
                      <div>{active.department ?? '—'}</div>
                    </div>
                    <div>
                      <div className="opacity-70 text-xs">年級</div>
                      <div>{active.grade ?? '—'}</div>
                    </div>
                  </div>
                </div>
              </div>
              <div className="text-xs text-neutral-500 mt-2 font-mono">
                {active.studentIdUrl}
              </div>
            </div>

            {/* Info table */}
            <div className="grid grid-cols-2 gap-4 text-sm">
              <Row label="帳號" value={`@${active.username}`} />
              <Row label="學校信箱" value={active.email} mono />
              <Row label="手機" value={active.phone} mono />
              <Row
                label="送審時間"
                value={
                  active.studentIdSubmittedAt
                    ? formatDateTime(active.studentIdSubmittedAt)
                    : '—'
                }
                mono
              />
            </div>

            {active.verificationNote && (
              <div className="bg-danger/5 border border-danger/30 rounded-lg p-3 text-sm text-danger flex gap-2">
                <Icon name="info" size={18} />
                <div>{active.verificationNote}</div>
              </div>
            )}

            {/* Action bar */}
            {active.verificationStatus === 'pending' && (
              <div className="flex items-center gap-2 pt-3 border-t border-neutral-300">
                <button
                  onClick={onApprove}
                  className="flex-1 py-2.5 bg-success hover:opacity-90 text-white font-semibold rounded-lg flex items-center justify-center gap-1"
                >
                  <Icon name="check_circle" size={18} />
                  核准
                </button>
                <button
                  onClick={onReject}
                  className="flex-1 py-2.5 border border-danger/40 text-danger hover:bg-danger/5 font-semibold rounded-lg flex items-center justify-center gap-1"
                >
                  <Icon name="cancel" size={18} />
                  拒絕 (需填原因)
                </button>
              </div>
            )}

            {active.verificationStatus === 'rejected' && (
              <div className="pt-3 border-t border-neutral-300 text-sm text-neutral-500 flex items-center gap-2">
                <Icon name="hourglass_empty" size={18} />
                等待用戶重新上傳學生證
                <button
                  onClick={onApprove}
                  className="ml-auto text-xs px-2 py-1 rounded border border-success/40 text-success hover:bg-success/5"
                >
                  直接核准
                </button>
              </div>
            )}
          </div>
        ) : (
          <div className="p-10 text-center text-neutral-500">
            左側選擇一則申請
          </div>
        )}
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
    <div>
      <div className="text-xs text-neutral-500">{label}</div>
      <div className={mono ? 'font-mono text-sm' : 'text-sm text-neutral-900'}>
        {value}
      </div>
    </div>
  );
}
