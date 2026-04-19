import { useEffect, useMemo, useState } from 'react';
import type {
  Task,
  Transaction,
  User,
  UserStatus,
} from '../types';
import { listTasks } from '../api/tasks';
import { listTransactions } from '../api/transactions';
import { adjustBalance, updateUserStatus } from '../api/users';
import Icon from './Icon';
import StatusPill from './StatusPill';
import { formatDateTime, formatUc, relativeTime } from './format';

interface Props {
  user: User | null;
  onClose: () => void;
  onUpdated: (user: User) => void;
}

const statusMap: Record<
  UserStatus,
  { label: string; tone: 'success' | 'warning' | 'danger' }
> = {
  active: { label: '啟用中', tone: 'success' },
  suspended: { label: '已停權', tone: 'warning' },
  banned: { label: '已封禁', tone: 'danger' },
};

export default function UserDrawer({ user, onClose, onUpdated }: Props) {
  const [tasks, setTasks] = useState<Task[]>([]);
  const [txs, setTxs] = useState<Transaction[]>([]);

  useEffect(() => {
    if (!user) return;
    void listTasks().then(setTasks);
    void listTransactions().then(setTxs);
  }, [user]);

  const userTasks = useMemo(
    () =>
      user
        ? tasks.filter(
            (t) => t.publisherId === user.id || t.hunterId === user.id,
          )
        : [],
    [tasks, user],
  );

  const userTxs = useMemo(
    () =>
      user
        ? txs.filter(
            (t) => t.fromUserId === user.id || t.toUserId === user.id,
          )
        : [],
    [txs, user],
  );

  if (!user) return null;

  const onToggle = async () => {
    const next: UserStatus = user.status === 'active' ? 'suspended' : 'active';
    const updated = await updateUserStatus(user.id, next);
    onUpdated(updated);
  };

  const onBan = async () => {
    if (!confirm(`封禁 ${user.displayName}?`)) return;
    const updated = await updateUserStatus(user.id, 'banned');
    onUpdated(updated);
  };

  const onAdjust = async () => {
    const raw = prompt('餘額調整 (正數加值、負數扣款):', '100');
    if (raw === null) return;
    const delta = Number(raw);
    if (Number.isNaN(delta) || delta === 0) return;
    const updated = await adjustBalance(user.id, delta);
    onUpdated(updated);
  };

  return (
    <>
      {/* backdrop */}
      <div
        className="fixed inset-0 bg-black/40 z-20"
        onClick={onClose}
      />
      {/* drawer */}
      <aside className="fixed right-0 top-0 bottom-0 w-full max-w-xl bg-white shadow-e3 z-30 flex flex-col">
        {/* header */}
        <div className="h-16 px-5 flex items-center border-b border-neutral-300 shrink-0">
          <div className="w-10 h-10 rounded-full bg-accent-200 text-primary-700 font-bold flex items-center justify-center">
            {user.displayName.charAt(0)}
          </div>
          <div className="ml-3 flex-1 min-w-0">
            <div className="flex items-center gap-2">
              <span className="font-semibold text-neutral-900 truncate">
                {user.displayName}
              </span>
              <StatusPill
                label={statusMap[user.status].label}
                tone={statusMap[user.status].tone}
              />
            </div>
            <div className="text-xs text-neutral-500 truncate">
              @{user.username} · {user.university}
            </div>
          </div>
          <button
            onClick={onClose}
            className="text-neutral-500 hover:text-neutral-900 p-1"
          >
            <Icon name="close" size={22} />
          </button>
        </div>

        {/* body */}
        <div className="flex-1 overflow-y-auto p-5 space-y-5">
          {/* action bar */}
          <div className="flex gap-2 flex-wrap">
            <button
              onClick={onToggle}
              disabled={user.status === 'banned'}
              className="text-sm px-3 py-1.5 rounded-lg border border-neutral-300 hover:bg-neutral-100 disabled:opacity-40"
            >
              {user.status === 'active' ? '停權' : '解除停權'}
            </button>
            <button
              onClick={onBan}
              disabled={user.status === 'banned'}
              className="text-sm px-3 py-1.5 rounded-lg border border-danger/40 text-danger hover:bg-danger/5 disabled:opacity-40"
            >
              封禁
            </button>
            <button
              onClick={onAdjust}
              className="text-sm px-3 py-1.5 rounded-lg border border-primary-700/40 text-primary-700 hover:bg-primary-700/5"
            >
              調整餘額
            </button>
          </div>

          {/* stats */}
          <div className="grid grid-cols-4 gap-3">
            <Stat label="餘額" value={formatUc(user.walletBalance)} />
            <Stat label="完成" value={String(user.completedCount)} />
            <Stat label="發布" value={String(user.publishedCount)} />
            <Stat label="累積" value={formatUc(user.totalEarned)} />
          </div>

          {/* profile info */}
          <Section title="個人資訊">
            <InfoRow label="用戶名" value={`@${user.username}`} mono />
            <InfoRow label="真實姓名" value={user.realName ?? '—'} />
            <InfoRow label="手機" value={user.phone} mono />
            <InfoRow label="學校信箱" value={user.email} mono />
            <InfoRow label="學校" value={user.university} />
            <InfoRow label="系所" value={user.department ?? '—'} />
            <InfoRow label="年級" value={user.grade ?? '—'} />
            <InfoRow label="性別" value={user.gender ?? '—'} />
            <InfoRow
              label="評分"
              value={`${user.rating.toFixed(1)} (${user.ratingCount} 則)`}
            />
            <InfoRow
              label="註冊時間"
              value={formatDateTime(user.createdAt)}
              mono
            />
          </Section>

          {/* verification */}
          <Section title="身份審核">
            <InfoRow
              label="狀態"
              value={
                {
                  notSubmitted: '未上傳',
                  pending: '審核中',
                  approved: '已通過',
                  rejected: '未通過',
                }[user.verificationStatus]
              }
            />
            {user.studentIdSubmittedAt && (
              <InfoRow
                label="送審時間"
                value={formatDateTime(user.studentIdSubmittedAt)}
                mono
              />
            )}
            {user.verificationNote && (
              <InfoRow label="拒絕原因" value={user.verificationNote} />
            )}
          </Section>

          {/* recent tasks */}
          <Section title={`近期任務 (${userTasks.length})`}>
            {userTasks.length === 0 ? (
              <p className="text-sm text-neutral-500">無任務紀錄</p>
            ) : (
              <ul className="divide-y divide-neutral-300">
                {userTasks.slice(0, 6).map((t) => (
                  <li
                    key={t.id}
                    className="py-2 flex items-center gap-2 text-sm"
                  >
                    <span className="font-mono text-xs text-neutral-500 w-10">
                      {t.id}
                    </span>
                    <span className="flex-1 truncate">{t.title}</span>
                    <StatusPill
                      label={
                        {
                          pending: '待接單',
                          inProgress: '進行中',
                          completed: '已完成',
                          cancelled: '已取消',
                        }[t.status]
                      }
                      tone={
                        t.status === 'completed'
                          ? 'success'
                          : t.status === 'cancelled'
                            ? 'neutral'
                            : t.status === 'pending'
                              ? 'warning'
                              : 'primary'
                      }
                    />
                  </li>
                ))}
              </ul>
            )}
          </Section>

          {/* recent transactions */}
          <Section title={`近期交易 (${userTxs.length})`}>
            {userTxs.length === 0 ? (
              <p className="text-sm text-neutral-500">無交易紀錄</p>
            ) : (
              <ul className="divide-y divide-neutral-300">
                {userTxs.slice(0, 6).map((t) => (
                  <li
                    key={t.id}
                    className="py-2 flex items-center gap-2 text-sm"
                  >
                    <span className="flex-1 truncate">{t.description}</span>
                    <span className="text-xs text-neutral-500">
                      {relativeTime(t.createdAt)}
                    </span>
                    <span
                      className={`font-semibold ${
                        t.fromUserId === user.id && t.toUserId !== user.id
                          ? 'text-danger'
                          : 'text-success'
                      }`}
                    >
                      {t.fromUserId === user.id && t.toUserId !== user.id
                        ? '-'
                        : '+'}
                      {formatUc(t.amount)}
                    </span>
                  </li>
                ))}
              </ul>
            )}
          </Section>
        </div>
      </aside>
    </>
  );
}

function Section({
  title,
  children,
}: {
  title: string;
  children: React.ReactNode;
}) {
  return (
    <div>
      <h3 className="font-semibold text-neutral-900 mb-2 text-sm">{title}</h3>
      <div className="bg-neutral-100 rounded-lg p-3">{children}</div>
    </div>
  );
}

function Stat({ label, value }: { label: string; value: string }) {
  return (
    <div className="bg-neutral-100 rounded-lg p-3 text-center">
      <div className="text-sm font-semibold text-primary-700">{value}</div>
      <div className="text-xs text-neutral-500">{label}</div>
    </div>
  );
}

function InfoRow({
  label,
  value,
  mono = false,
}: {
  label: string;
  value: string;
  mono?: boolean;
}) {
  return (
    <div className="flex items-start py-1 text-sm">
      <span className="w-20 text-neutral-500 shrink-0">{label}</span>
      <span className={mono ? 'font-mono text-xs break-all' : 'break-all'}>
        {value}
      </span>
    </div>
  );
}
