import { useEffect, useMemo, useState } from 'react';
import { listRatings, removeRating, setFlagged } from '../api/ratings';
import { listUsers } from '../api/users';
import { listTasks } from '../api/tasks';
import DataCard from '../components/DataCard';
import StatCard from '../components/StatCard';
import StatusPill from '../components/StatusPill';
import Icon from '../components/Icon';
import { formatDateTime, relativeTime } from '../components/format';
import type { Rating, Task, User } from '../types';

type Filter = 'all' | 'flagged' | 'low' | 'high';

export default function Ratings() {
  const [items, setItems] = useState<Rating[]>([]);
  const [users, setUsers] = useState<User[]>([]);
  const [tasks, setTasks] = useState<Task[]>([]);
  const [activeId, setActiveId] = useState<string | null>(null);
  const [filter, setFilter] = useState<Filter>('all');

  useEffect(() => {
    void Promise.all([
      listRatings().then(setItems),
      listUsers().then(setUsers),
      listTasks().then(setTasks),
    ]);
  }, []);

  const usersById = useMemo(
    () => Object.fromEntries(users.map((u) => [u.id, u])),
    [users],
  );
  const tasksById = useMemo(
    () => Object.fromEntries(tasks.map((t) => [t.id, t])),
    [tasks],
  );

  const filtered = useMemo(() => {
    switch (filter) {
      case 'flagged':
        return items.filter((r) => r.flagged);
      case 'low':
        return items.filter((r) => r.score <= 2);
      case 'high':
        return items.filter((r) => r.score >= 4);
      default:
        return items;
    }
  }, [items, filter]);

  const sorted = useMemo(
    () =>
      [...filtered].sort(
        (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime(),
      ),
    [filtered],
  );

  useEffect(() => {
    if (sorted.length > 0 && !sorted.find((x) => x.id === activeId)) {
      setActiveId(sorted[0].id);
    }
  }, [sorted, activeId]);

  const active = items.find((x) => x.id === activeId) ?? null;

  // Build the double-blind pair for the active rating
  const pair = useMemo(() => {
    if (!active) return null;
    const other = items.find(
      (r) =>
        r.taskId === active.taskId &&
        r.fromUserId === active.toUserId &&
        r.toUserId === active.fromUserId,
    );
    return other ?? null;
  }, [active, items]);

  // KPI numbers
  const totalCount = items.length;
  const flaggedCount = items.filter((r) => r.flagged).length;
  const avgScore =
    totalCount === 0
      ? 0
      : items.reduce((s, r) => s + r.score, 0) / totalCount;
  const weekCount = items.filter(
    (r) => Date.now() - new Date(r.createdAt).getTime() < 7 * 86400_000,
  ).length;

  // Score distribution
  const dist = [1, 2, 3, 4, 5].map(
    (s) => items.filter((r) => r.score === s).length,
  );
  const distMax = Math.max(1, ...dist);

  const onToggleFlag = async () => {
    if (!active) return;
    const updated = await setFlagged(active.id, !active.flagged);
    setItems((prev) =>
      prev.map((x) => (x.id === updated.id ? updated : x)),
    );
  };

  const onRemove = async () => {
    if (!active) return;
    if (!confirm(`確定要下架評價 ${active.id} 嗎?此動作無法復原 (demo)`)) return;
    await removeRating(active.id);
    setItems((prev) => prev.filter((x) => x.id !== active.id));
    setActiveId(null);
  };

  return (
    <div className="space-y-6">
      {/* KPI row */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <StatCard
          label="累計評價"
          value={totalCount.toLocaleString()}
          icon="reviews"
          tone="primary"
          hint={`${weekCount} 筆於近 7 天`}
        />
        <StatCard
          label="平均星等"
          value={avgScore.toFixed(2)}
          icon="star"
          tone="accent"
          hint="滿分 5.00"
        />
        <StatCard
          label="待處理檢舉"
          value={flaggedCount.toLocaleString()}
          icon="flag"
          tone={flaggedCount > 0 ? 'danger' : 'success'}
          hint="低星 + 用戶檢舉"
        />
        <StatCard
          label="雙盲完成率"
          value={`${Math.round(
            (pairedCount(items) / Math.max(1, uniqueTaskCount(items))) * 100,
          )}%`}
          icon="check_circle"
          tone="success"
          hint="雙方都已送出評價的比例"
        />
      </div>

      {/* Score distribution */}
      <DataCard title="星等分佈">
        <div className="p-5 space-y-3">
          {[5, 4, 3, 2, 1].map((s) => {
            const count = dist[s - 1];
            const pct = (count / distMax) * 100;
            const barColor =
              s >= 4
                ? 'bg-success'
                : s === 3
                ? 'bg-warning'
                : 'bg-danger';
            return (
              <div key={s} className="flex items-center gap-3 text-sm">
                <div className="w-16 flex items-center gap-1 text-neutral-700">
                  <span className="font-semibold">{s}</span>
                  <Icon name="star" size={14} className="text-accent-500" />
                </div>
                <div className="flex-1 h-6 bg-neutral-100 rounded overflow-hidden">
                  <div
                    className={`h-full ${barColor} transition-all`}
                    style={{ width: `${pct}%` }}
                  />
                </div>
                <div className="w-14 text-right font-mono text-neutral-700">
                  {count}
                </div>
                <div className="w-14 text-right font-mono text-xs text-neutral-500">
                  {totalCount === 0
                    ? '0%'
                    : `${Math.round((count / totalCount) * 100)}%`}
                </div>
              </div>
            );
          })}
        </div>
      </DataCard>

      {/* List + detail */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 min-h-[60vh]">
        <DataCard
          title={`評價清單 (${sorted.length})`}
          className="lg:col-span-1"
          action={
            <div className="flex gap-1">
              {(['all', 'flagged', 'low', 'high'] as Filter[]).map((f) => (
                <button
                  key={f}
                  onClick={() => setFilter(f)}
                  className={`text-xs px-2 py-1 rounded border ${
                    filter === f
                      ? 'bg-primary-700 text-white border-primary-700'
                      : 'border-neutral-300 text-neutral-700 hover:bg-neutral-100'
                  }`}
                >
                  {
                    { all: '全部', flagged: '檢舉', low: '低星', high: '高星' }[f]
                  }
                </button>
              ))}
            </div>
          }
        >
          <ul className="divide-y divide-neutral-300 max-h-[65vh] overflow-y-auto">
            {sorted.map((r) => {
              const isActive = r.id === activeId;
              const from = usersById[r.fromUserId];
              const to = usersById[r.toUserId];
              return (
                <li key={r.id}>
                  <button
                    onClick={() => setActiveId(r.id)}
                    className={`w-full text-left px-5 py-3 hover:bg-neutral-100 ${
                      isActive ? 'bg-accent-200' : ''
                    }`}
                  >
                    <div className="flex items-center gap-2 mb-1">
                      <StarRow score={r.score} />
                      {r.flagged && (
                        <StatusPill label="檢舉" tone="danger" />
                      )}
                      <span className="text-xs text-neutral-500 font-mono ml-auto">
                        {r.id}
                      </span>
                    </div>
                    <div className="text-sm text-neutral-900 truncate">
                      {from?.displayName ?? r.fromUserId}
                      <span className="mx-1 text-neutral-500">→</span>
                      {to?.displayName ?? r.toUserId}
                    </div>
                    <div className="text-xs text-neutral-500 truncate">
                      {tasksById[r.taskId]?.title ?? r.taskId} ·{' '}
                      {relativeTime(r.createdAt)}
                    </div>
                  </button>
                </li>
              );
            })}
            {sorted.length === 0 && (
              <li className="px-5 py-10 text-center text-sm text-neutral-500">
                沒有符合篩選條件的評價
              </li>
            )}
          </ul>
        </DataCard>

        <DataCard
          title={active ? `評價詳情 · ${active.id}` : '請選擇評價'}
          className="lg:col-span-2"
          action={
            active && (
              <StatusPill
                label={active.flagged ? '已標記' : '正常'}
                tone={active.flagged ? 'danger' : 'success'}
              />
            )
          }
        >
          {active ? (
            <div className="p-5 space-y-5">
              {/* Task summary */}
              <div className="bg-accent-200/50 border border-primary-700/20 rounded-xl p-4">
                <div className="text-xs text-neutral-500 mb-1">關聯任務</div>
                <div className="font-semibold text-primary-700">
                  {tasksById[active.taskId]?.title ?? active.taskId}
                </div>
                <div className="text-xs text-neutral-500 mt-1 font-mono">
                  {active.taskId} ·{' '}
                  {tasksById[active.taskId]?.status ?? 'unknown'} ·{' '}
                  {tasksById[active.taskId]?.reward ?? 0} UC
                </div>
              </div>

              {/* Double-blind pair */}
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <RatingSide
                  title="本筆評價"
                  rating={active}
                  users={usersById}
                  highlight
                />
                {pair ? (
                  <RatingSide
                    title="對方評價 (雙盲配對)"
                    rating={pair}
                    users={usersById}
                  />
                ) : (
                  <div className="rounded-xl border border-dashed border-neutral-300 p-4 text-sm text-neutral-500 flex items-center justify-center min-h-[180px]">
                    對方尚未送出評價
                  </div>
                )}
              </div>

              {/* Meta */}
              <div className="grid grid-cols-2 gap-4 text-sm pt-2 border-t border-neutral-300">
                <Row
                  label="提交時間"
                  value={formatDateTime(active.createdAt)}
                  mono
                />
                <Row label="評價 ID" value={active.id} mono />
                <Row label="來源" value={active.fromUserId} mono />
                <Row label="對象" value={active.toUserId} mono />
              </div>

              {/* Actions */}
              <div className="flex items-center gap-2 pt-3 border-t border-neutral-300">
                <button
                  onClick={onToggleFlag}
                  className={`flex-1 py-2.5 font-semibold rounded-lg flex items-center justify-center gap-1 ${
                    active.flagged
                      ? 'bg-neutral-100 hover:bg-neutral-200 text-neutral-700 border border-neutral-300'
                      : 'bg-warning/10 hover:bg-warning/20 text-[#a26208] border border-warning/40'
                  }`}
                >
                  <Icon name={active.flagged ? 'flag_off' : 'flag'} size={18} />
                  {active.flagged ? '解除標記' : '標記為檢舉'}
                </button>
                <button
                  onClick={onRemove}
                  className="flex-1 py-2.5 border border-danger/40 text-danger hover:bg-danger/5 font-semibold rounded-lg flex items-center justify-center gap-1"
                >
                  <Icon name="delete" size={18} />
                  下架評價
                </button>
              </div>
            </div>
          ) : (
            <div className="p-10 text-center text-neutral-500">
              左側選擇一則評價查看雙盲內容
            </div>
          )}
        </DataCard>
      </div>
    </div>
  );
}

function pairedCount(items: Rating[]) {
  const byTask = new Map<string, Set<string>>();
  for (const r of items) {
    if (!byTask.has(r.taskId)) byTask.set(r.taskId, new Set());
    byTask.get(r.taskId)!.add(r.fromUserId);
  }
  let c = 0;
  for (const froms of byTask.values()) if (froms.size >= 2) c++;
  return c;
}

function uniqueTaskCount(items: Rating[]) {
  return new Set(items.map((r) => r.taskId)).size;
}

function StarRow({ score }: { score: number }) {
  return (
    <div className="flex items-center">
      {[1, 2, 3, 4, 5].map((i) => (
        <Icon
          key={i}
          name={i <= score ? 'star' : 'star_border'}
          size={14}
          className={i <= score ? 'text-accent-500' : 'text-neutral-300'}
        />
      ))}
    </div>
  );
}

function RatingSide({
  title,
  rating,
  users,
  highlight = false,
}: {
  title: string;
  rating: Rating;
  users: Record<string, User>;
  highlight?: boolean;
}) {
  const from = users[rating.fromUserId];
  const to = users[rating.toUserId];
  return (
    <div
      className={`rounded-xl p-4 border ${
        highlight
          ? 'border-primary-700/40 bg-white shadow-sm'
          : 'border-neutral-300 bg-neutral-100'
      }`}
    >
      <div className="flex items-center justify-between mb-2">
        <div className="text-xs font-semibold text-neutral-500">{title}</div>
        <div className="flex items-center gap-1">
          <StarRow score={rating.score} />
          <span className="ml-1 text-sm font-semibold text-primary-700">
            {rating.score}.0
          </span>
        </div>
      </div>
      <div className="text-sm text-neutral-900">
        <span className="font-medium">
          {from?.displayName ?? rating.fromUserId}
        </span>
        <span className="mx-1 text-neutral-500">→</span>
        <span className="font-medium">{to?.displayName ?? rating.toUserId}</span>
      </div>
      {rating.tags.length > 0 && (
        <div className="flex flex-wrap gap-1 mt-3">
          {rating.tags.map((t) => (
            <span
              key={t}
              className="text-xs px-2 py-0.5 rounded-full bg-accent-500 text-primary-900 font-semibold"
            >
              {t}
            </span>
          ))}
        </div>
      )}
      {rating.comment && (
        <div className="mt-3 text-sm text-neutral-700 italic bg-neutral-100 rounded p-2">
          「{rating.comment}」
        </div>
      )}
      {!rating.comment && rating.tags.length === 0 && (
        <div className="mt-3 text-xs text-neutral-500">(未填寫文字與標籤)</div>
      )}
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
