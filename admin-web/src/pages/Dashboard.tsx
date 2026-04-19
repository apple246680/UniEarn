import { useEffect, useState } from 'react';
import StatCard from '../components/StatCard';
import DataCard from '../components/DataCard';
import StatusPill from '../components/StatusPill';
import { listUsers } from '../api/users';
import { listTasks } from '../api/tasks';
import { listTransactions } from '../api/transactions';
import { listWithdraws } from '../api/withdraws';
import { listTickets } from '../api/reports';
import { listVerifications } from '../api/verifications';
import {
  UserGrowthChart,
  TxVolumeChart,
  TaskStatusChart,
  TxTypeChart,
} from '../components/Charts';
import type {
  User,
  Task,
  Transaction,
  WithdrawRequest,
  SupportTicket,
} from '../types';
import { formatUc, relativeTime } from '../components/format';

export default function Dashboard() {
  const [users, setUsers] = useState<User[]>([]);
  const [tasks, setTasks] = useState<Task[]>([]);
  const [txs, setTxs] = useState<Transaction[]>([]);
  const [withdraws, setWithdraws] = useState<WithdrawRequest[]>([]);
  const [tickets, setTickets] = useState<SupportTicket[]>([]);
  const [verifications, setVerifications] = useState<User[]>([]);

  useEffect(() => {
    void Promise.all([
      listUsers().then(setUsers),
      listTasks().then(setTasks),
      listTransactions().then(setTxs),
      listWithdraws().then(setWithdraws),
      listTickets().then(setTickets),
      listVerifications().then(setVerifications),
    ]);
  }, []);

  const totalUsers = users.length;
  const activeTasks = tasks.filter(
    (t) => t.status === 'pending' || t.status === 'inProgress',
  ).length;
  const feeIncome = txs
    .filter((t) => t.type === 'withdraw')
    .reduce((sum, t) => {
      const match = t.description.match(/手續費\s*(\d+)\s*UC/);
      return sum + (match ? parseInt(match[1], 10) : 0);
    }, 0);
  const pendingWithdraws = withdraws.filter(
    (w) => w.status === 'pending',
  ).length;
  const openTickets = tickets.filter((t) => t.status !== 'resolved').length;
  const pendingVerifications = verifications.filter(
    (u) => u.verificationStatus === 'pending',
  ).length;

  return (
    <div className="space-y-6">
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <StatCard
          label="註冊用戶"
          value={totalUsers.toLocaleString()}
          icon="group"
          tone="primary"
          hint={`${users.filter((u) => u.status === 'active').length} 人啟用中`}
        />
        <StatCard
          label="待審身份"
          value={pendingVerifications.toLocaleString()}
          icon="badge"
          tone={pendingVerifications > 0 ? 'danger' : 'accent'}
          hint={`累計 ${verifications.length} 筆待處理`}
        />
        <StatCard
          label="進行中任務"
          value={activeTasks.toLocaleString()}
          icon="assignment"
          tone="accent"
          hint={`今日新發布 ${
            tasks.filter((t) => {
              const diffH =
                (Date.now() - new Date(t.createdAt).getTime()) / 3600_000;
              return diffH < 24;
            }).length
          } 筆`}
        />
        <StatCard
          label="手續費收入"
          value={formatUc(feeIncome)}
          icon="savings"
          tone="success"
          hint="全期累計"
        />
        <StatCard
          label="待審出金"
          value={pendingWithdraws.toLocaleString()}
          icon="upload"
          tone="warning"
          hint={`客服單 ${openTickets} 則未結案`}
        />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <DataCard title="用戶增長 (近 7 日)">
          <div className="p-4">
            <UserGrowthChart users={users} />
          </div>
        </DataCard>
        <DataCard title="交易金額 (近 7 日)">
          <div className="p-4">
            <TxVolumeChart txs={txs} />
          </div>
        </DataCard>
        <DataCard title="任務狀態分佈">
          <div className="p-4">
            <TaskStatusChart tasks={tasks} />
          </div>
        </DataCard>
        <DataCard title="交易類型金額佔比">
          <div className="p-4">
            <TxTypeChart txs={txs} />
          </div>
        </DataCard>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <DataCard title="最近交易">
          <div className="divide-y divide-neutral-300">
            {txs.slice(0, 6).map((t) => (
              <div key={t.id} className="flex items-center px-5 py-3">
                <div className="flex-1">
                  <div className="text-sm font-medium text-neutral-900">
                    {t.description}
                  </div>
                  <div className="text-xs text-neutral-500 mt-0.5">
                    {relativeTime(t.createdAt)}
                  </div>
                </div>
                <div
                  className={`text-sm font-semibold ${
                    t.type === 'escrowLock' || t.type === 'withdraw'
                      ? 'text-danger'
                      : 'text-success'
                  }`}
                >
                  {t.type === 'escrowLock' || t.type === 'withdraw' ? '-' : '+'}
                  {formatUc(t.amount)}
                </div>
              </div>
            ))}
          </div>
        </DataCard>

        <DataCard title="待處理事項">
          <ul className="divide-y divide-neutral-300">
            {verifications
              .filter((u) => u.verificationStatus === 'pending')
              .map((u) => (
                <li key={u.id} className="px-5 py-3 flex items-center gap-3">
                  <StatusPill label="身份審核" tone="danger" />
                  <div className="flex-1 text-sm truncate">
                    {u.displayName} · {u.university}
                  </div>
                  <div className="text-xs text-neutral-500">
                    {u.studentIdSubmittedAt
                      ? relativeTime(u.studentIdSubmittedAt)
                      : '—'}
                  </div>
                </li>
              ))}
            {withdraws
              .filter((w) => w.status === 'pending')
              .map((w) => (
                <li key={w.id} className="px-5 py-3 flex items-center gap-3">
                  <StatusPill label="待審出金" tone="warning" />
                  <div className="flex-1 text-sm">
                    {w.bank} · {formatUc(w.amount)}
                  </div>
                  <div className="text-xs text-neutral-500">
                    {relativeTime(w.createdAt)}
                  </div>
                </li>
              ))}
            {tickets
              .filter((t) => t.status !== 'resolved')
              .map((t) => (
                <li key={t.id} className="px-5 py-3 flex items-center gap-3">
                  <StatusPill
                    label={t.status === 'open' ? '新客服單' : '處理中'}
                    tone={t.status === 'open' ? 'danger' : 'info'}
                  />
                  <div className="flex-1 text-sm truncate">
                    {t.subject} · {t.body}
                  </div>
                  <div className="text-xs text-neutral-500">
                    {relativeTime(t.createdAt)}
                  </div>
                </li>
              ))}
            {pendingWithdraws === 0 &&
              openTickets === 0 &&
              pendingVerifications === 0 && (
                <li className="px-5 py-6 text-center text-sm text-neutral-500">
                  目前沒有待處理事項
                </li>
              )}
          </ul>
        </DataCard>
      </div>
    </div>
  );
}
