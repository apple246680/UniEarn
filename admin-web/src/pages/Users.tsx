import { useEffect, useMemo, useState } from 'react';
import { listUsers } from '../api/users';
import DataCard from '../components/DataCard';
import StatusPill from '../components/StatusPill';
import Icon from '../components/Icon';
import UserDrawer from '../components/UserDrawer';
import type { User, UserStatus } from '../types';
import { formatUc } from '../components/format';
import { downloadCsv, tsStamp } from '../utils/csv';

const statusMap: Record<UserStatus, { label: string; tone: 'success' | 'warning' | 'danger' }> = {
  active: { label: '啟用中', tone: 'success' },
  suspended: { label: '已停權', tone: 'warning' },
  banned: { label: '已封禁', tone: 'danger' },
};

export default function Users() {
  const [users, setUsers] = useState<User[]>([]);
  const [query, setQuery] = useState('');
  const [filter, setFilter] = useState<'all' | UserStatus>('all');
  const [openUser, setOpenUser] = useState<User | null>(null);

  useEffect(() => {
    void listUsers().then(setUsers);
  }, []);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return users.filter((u) => {
      if (filter !== 'all' && u.status !== filter) return false;
      if (!q) return true;
      return [u.username, u.displayName, u.email, u.university, u.phone]
        .join(' ')
        .toLowerCase()
        .includes(q);
    });
  }, [users, query, filter]);

  const onExport = () => {
    downloadCsv(
      `uniearn_users_${tsStamp()}.csv`,
      filtered.map((u) => ({
        id: u.id,
        username: u.username,
        displayName: u.displayName,
        realName: u.realName ?? '',
        university: u.university,
        email: u.email,
        phone: u.phone,
        rating: u.rating,
        ratingCount: u.ratingCount,
        walletBalance: u.walletBalance,
        completedCount: u.completedCount,
        publishedCount: u.publishedCount,
        status: u.status,
        verificationStatus: u.verificationStatus,
        createdAt: u.createdAt,
      })),
    );
  };

  return (
    <>
      <DataCard
        title={`用戶列表 (${filtered.length}/${users.length})`}
        action={
          <div className="flex items-center gap-2">
            <div className="relative">
              <Icon
                name="search"
                className="absolute left-2 top-1/2 -translate-y-1/2 text-neutral-500"
                size={18}
              />
              <input
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="搜尋用戶名/學校/信箱"
                className="pl-8 pr-3 py-1.5 border border-neutral-300 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-primary-700"
              />
            </div>
            <select
              value={filter}
              onChange={(e) => setFilter(e.target.value as 'all' | UserStatus)}
              className="border border-neutral-300 rounded-lg text-sm px-2 py-1.5"
            >
              <option value="all">全部狀態</option>
              <option value="active">啟用中</option>
              <option value="suspended">已停權</option>
              <option value="banned">已封禁</option>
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
              <th className="text-left px-5 py-3 font-medium">用戶</th>
              <th className="text-left px-5 py-3 font-medium">學校</th>
              <th className="text-left px-5 py-3 font-medium">手機</th>
              <th className="text-right px-5 py-3 font-medium">評分</th>
              <th className="text-right px-5 py-3 font-medium">餘額</th>
              <th className="text-right px-5 py-3 font-medium">完成</th>
              <th className="text-left px-5 py-3 font-medium">狀態</th>
              <th className="text-right px-5 py-3 font-medium">操作</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-neutral-300">
            {filtered.map((u) => (
              <tr key={u.id} className="hover:bg-neutral-100/60">
                <td className="px-5 py-3">
                  <div className="flex items-center gap-3">
                    <div className="w-9 h-9 rounded-full bg-accent-200 text-primary-700 font-semibold flex items-center justify-center">
                      {u.displayName.charAt(0)}
                    </div>
                    <div>
                      <div className="font-medium text-neutral-900">
                        {u.displayName}
                      </div>
                      <div className="text-xs text-neutral-500">
                        @{u.username}
                      </div>
                    </div>
                  </div>
                </td>
                <td className="px-5 py-3 text-neutral-700">{u.university}</td>
                <td className="px-5 py-3 text-neutral-700 font-mono text-xs">
                  {u.phone}
                </td>
                <td className="px-5 py-3 text-right">
                  <div className="flex items-center justify-end gap-1">
                    <Icon name="star" size={14} className="text-warning" />
                    <span>{u.rating.toFixed(1)}</span>
                    <span className="text-xs text-neutral-500">
                      ({u.ratingCount})
                    </span>
                  </div>
                </td>
                <td className="px-5 py-3 text-right">
                  {formatUc(u.walletBalance)}
                </td>
                <td className="px-5 py-3 text-right">{u.completedCount}</td>
                <td className="px-5 py-3">
                  <StatusPill
                    label={statusMap[u.status].label}
                    tone={statusMap[u.status].tone}
                  />
                </td>
                <td className="px-5 py-3 text-right">
                  <button
                    onClick={() => setOpenUser(u)}
                    className="text-xs px-2 py-1 rounded border border-primary-700/40 text-primary-700 hover:bg-primary-700/5"
                  >
                    查看
                  </button>
                </td>
              </tr>
            ))}
            {filtered.length === 0 && (
              <tr>
                <td colSpan={8} className="py-10 text-center text-neutral-500">
                  沒有符合條件的用戶
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </DataCard>
    <UserDrawer
      user={openUser}
      onClose={() => setOpenUser(null)}
      onUpdated={(updated) => {
        setUsers((prev) =>
          prev.map((x) => (x.id === updated.id ? updated : x)),
        );
        setOpenUser(updated);
      }}
    />
    </>
  );
}
