import { useEffect, useMemo, useState } from 'react';
import { listTasks, forceCancelTask } from '../api/tasks';
import { listUsers } from '../api/users';
import DataCard from '../components/DataCard';
import Icon from '../components/Icon';
import StatusPill from '../components/StatusPill';
import type { Task, TaskCategory, TaskStatus, User } from '../types';
import { formatUc, relativeTime } from '../components/format';
import { downloadCsv, tsStamp } from '../utils/csv';

const statusLabel: Record<TaskStatus, { label: string; tone: 'neutral' | 'primary' | 'success' | 'warning' | 'danger' }> = {
  pending: { label: '待接單', tone: 'warning' },
  inProgress: { label: '進行中', tone: 'primary' },
  completed: { label: '已完成', tone: 'success' },
  cancelled: { label: '已取消', tone: 'neutral' },
};

const categoryLabel: Record<TaskCategory, string> = {
  errand: '代買跑腿',
  tutoring: '課業輔導',
  lifehack: '生活互助',
  other: '其他',
};

export default function Tasks() {
  const [tasks, setTasks] = useState<Task[]>([]);
  const [users, setUsers] = useState<User[]>([]);
  const [filter, setFilter] = useState<'all' | TaskStatus>('all');

  useEffect(() => {
    void Promise.all([listTasks().then(setTasks), listUsers().then(setUsers)]);
  }, []);

  const userName = (id?: string) =>
    id ? users.find((u) => u.id === id)?.displayName ?? id : '—';

  const filtered = useMemo(
    () =>
      filter === 'all' ? tasks : tasks.filter((t) => t.status === filter),
    [tasks, filter],
  );

  const onForceCancel = async (t: Task) => {
    const reason = prompt(`強制取消任務 "${t.title}"?\n請輸入原因:`);
    if (!reason) return;
    const updated = await forceCancelTask(t.id, reason);
    setTasks((prev) => prev.map((x) => (x.id === t.id ? updated : x)));
  };

  const onExport = () => {
    downloadCsv(
      `uniearn_tasks_${tsStamp()}.csv`,
      filtered.map((t) => ({
        id: t.id,
        title: t.title,
        category: categoryLabel[t.category],
        status: statusLabel[t.status].label,
        publisher: userName(t.publisherId),
        hunter: userName(t.hunterId),
        reward: t.reward,
        location: t.location,
        verificationCode: t.verificationCode,
        isUrgent: t.isUrgent,
        createdAt: t.createdAt,
      })),
    );
  };

  return (
    <DataCard
      title={`任務列表 (${filtered.length}/${tasks.length})`}
      action={
        <div className="flex items-center gap-2">
          <select
            value={filter}
            onChange={(e) => setFilter(e.target.value as 'all' | TaskStatus)}
            className="border border-neutral-300 rounded-lg text-sm px-2 py-1.5"
          >
            <option value="all">全部狀態</option>
            <option value="pending">待接單</option>
            <option value="inProgress">進行中</option>
            <option value="completed">已完成</option>
            <option value="cancelled">已取消</option>
          </select>
          <button
            onClick={onExport}
            className="inline-flex items-center gap-1 text-sm px-3 py-1.5 border border-primary-700 text-primary-700 rounded-lg hover:bg-primary-700/5"
          >
            <Icon name="download" size={16} />
            匯出 CSV
          </button>
        </div>
      }
    >
      <div className="overflow-x-auto">
        <table className="w-full text-sm">
          <thead className="bg-neutral-100 text-neutral-700">
            <tr>
              <th className="text-left px-5 py-3 font-medium">任務</th>
              <th className="text-left px-5 py-3 font-medium">分類</th>
              <th className="text-left px-5 py-3 font-medium">發布</th>
              <th className="text-left px-5 py-3 font-medium">獵人</th>
              <th className="text-right px-5 py-3 font-medium">懸賞</th>
              <th className="text-left px-5 py-3 font-medium">狀態</th>
              <th className="text-left px-5 py-3 font-medium">發布時間</th>
              <th className="text-right px-5 py-3 font-medium">操作</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-neutral-300">
            {filtered.map((t) => (
              <tr key={t.id} className="hover:bg-neutral-100/60">
                <td className="px-5 py-3">
                  <div className="font-medium text-neutral-900">{t.title}</div>
                  <div className="text-xs text-neutral-500">
                    {t.location} · 暗號 {t.verificationCode}
                  </div>
                </td>
                <td className="px-5 py-3">{categoryLabel[t.category]}</td>
                <td className="px-5 py-3">{userName(t.publisherId)}</td>
                <td className="px-5 py-3">{userName(t.hunterId)}</td>
                <td className="px-5 py-3 text-right text-primary-700 font-semibold">
                  {formatUc(t.reward)}
                </td>
                <td className="px-5 py-3">
                  <StatusPill
                    label={statusLabel[t.status].label}
                    tone={statusLabel[t.status].tone}
                  />
                </td>
                <td className="px-5 py-3 text-xs text-neutral-500">
                  {relativeTime(t.createdAt)}
                </td>
                <td className="px-5 py-3 text-right">
                  <button
                    onClick={() => onForceCancel(t)}
                    disabled={
                      t.status === 'completed' || t.status === 'cancelled'
                    }
                    className="text-xs px-2 py-1 rounded border border-danger/40 text-danger hover:bg-danger/5 disabled:opacity-40"
                  >
                    強制取消
                  </button>
                </td>
              </tr>
            ))}
            {filtered.length === 0 && (
              <tr>
                <td colSpan={8} className="py-10 text-center text-neutral-500">
                  沒有符合狀態的任務
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </DataCard>
  );
}
