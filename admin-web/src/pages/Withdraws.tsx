import { useEffect, useState } from 'react';
import { listWithdraws, reviewWithdraw } from '../api/withdraws';
import DataCard from '../components/DataCard';
import Icon from '../components/Icon';
import StatusPill from '../components/StatusPill';
import type { WithdrawRequest, WithdrawStatus } from '../types';
import { formatDateTime, formatUc } from '../components/format';
import { downloadCsv, tsStamp } from '../utils/csv';

const statusMap: Record<
  WithdrawStatus,
  { label: string; tone: 'warning' | 'success' | 'danger' }
> = {
  pending: { label: '待審核', tone: 'warning' },
  approved: { label: '已核准', tone: 'success' },
  rejected: { label: '已拒絕', tone: 'danger' },
};

export default function Withdraws() {
  const [items, setItems] = useState<WithdrawRequest[]>([]);

  useEffect(() => {
    void listWithdraws().then(setItems);
  }, []);

  const onReview = async (
    w: WithdrawRequest,
    status: 'approved' | 'rejected',
  ) => {
    const note =
      status === 'approved'
        ? '已匯款'
        : prompt('拒絕原因:') ?? '未提供原因';
    if (status === 'rejected' && !note) return;
    const updated = await reviewWithdraw(w.id, status, note);
    setItems((prev) => prev.map((x) => (x.id === w.id ? updated : x)));
  };

  const pending = items.filter((w) => w.status === 'pending');
  const processed = items.filter((w) => w.status !== 'pending');

  const onExport = () => {
    downloadCsv(
      `uniearn_withdraws_${tsStamp()}.csv`,
      items.map((w) => ({
        id: w.id,
        userId: w.userId,
        bank: w.bank,
        account: w.account,
        holder: w.holder,
        amount: w.amount,
        fee: w.fee,
        net: w.net,
        status: statusMap[w.status].label,
        createdAt: w.createdAt,
        processedAt: w.processedAt ?? '',
        note: w.note ?? '',
      })),
    );
  };

  return (
    <div className="space-y-6">
      <DataCard
        title={`待審核 (${pending.length})`}
        action={
          <button
            onClick={onExport}
            className="inline-flex items-center gap-1 text-sm px-3 py-1.5 border border-primary-700 text-primary-700 rounded-lg hover:bg-primary-700/5"
          >
            <Icon name="download" size={16} />
            匯出全部 CSV
          </button>
        }
      >
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead className="bg-neutral-100 text-neutral-700">
              <tr>
                <th className="text-left px-5 py-3 font-medium">申請人</th>
                <th className="text-left px-5 py-3 font-medium">銀行</th>
                <th className="text-left px-5 py-3 font-medium">帳號</th>
                <th className="text-left px-5 py-3 font-medium">戶名</th>
                <th className="text-right px-5 py-3 font-medium">金額</th>
                <th className="text-right px-5 py-3 font-medium">手續費</th>
                <th className="text-right px-5 py-3 font-medium">實匯</th>
                <th className="text-left px-5 py-3 font-medium">申請時間</th>
                <th className="text-right px-5 py-3 font-medium">操作</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-neutral-300">
              {pending.map((w) => (
                <tr key={w.id} className="hover:bg-neutral-100/60">
                  <td className="px-5 py-3 font-mono text-xs">{w.userId}</td>
                  <td className="px-5 py-3">{w.bank}</td>
                  <td className="px-5 py-3 font-mono text-xs">{w.account}</td>
                  <td className="px-5 py-3">{w.holder}</td>
                  <td className="px-5 py-3 text-right">
                    {formatUc(w.amount)}
                  </td>
                  <td className="px-5 py-3 text-right text-danger">
                    -{formatUc(w.fee)}
                  </td>
                  <td className="px-5 py-3 text-right font-semibold text-success">
                    {formatUc(w.net)}
                  </td>
                  <td className="px-5 py-3 text-xs text-neutral-500 font-mono">
                    {formatDateTime(w.createdAt)}
                  </td>
                  <td className="px-5 py-3 text-right">
                    <div className="inline-flex gap-1">
                      <button
                        onClick={() => onReview(w, 'approved')}
                        className="text-xs px-2 py-1 rounded bg-success text-white hover:opacity-90"
                      >
                        核准
                      </button>
                      <button
                        onClick={() => onReview(w, 'rejected')}
                        className="text-xs px-2 py-1 rounded border border-danger/40 text-danger hover:bg-danger/5"
                      >
                        拒絕
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
              {pending.length === 0 && (
                <tr>
                  <td
                    colSpan={9}
                    className="py-10 text-center text-neutral-500"
                  >
                    目前沒有待審核的出金申請
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </DataCard>

      <DataCard title={`歷史紀錄 (${processed.length})`}>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead className="bg-neutral-100 text-neutral-700">
              <tr>
                <th className="text-left px-5 py-3 font-medium">申請人</th>
                <th className="text-left px-5 py-3 font-medium">銀行/帳號</th>
                <th className="text-right px-5 py-3 font-medium">金額</th>
                <th className="text-left px-5 py-3 font-medium">狀態</th>
                <th className="text-left px-5 py-3 font-medium">處理時間</th>
                <th className="text-left px-5 py-3 font-medium">備註</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-neutral-300">
              {processed.map((w) => (
                <tr key={w.id}>
                  <td className="px-5 py-3 font-mono text-xs">{w.userId}</td>
                  <td className="px-5 py-3">
                    {w.bank}{' '}
                    <span className="font-mono text-xs text-neutral-500">
                      {w.account}
                    </span>
                  </td>
                  <td className="px-5 py-3 text-right">
                    {formatUc(w.amount)}
                  </td>
                  <td className="px-5 py-3">
                    <StatusPill
                      label={statusMap[w.status].label}
                      tone={statusMap[w.status].tone}
                    />
                  </td>
                  <td className="px-5 py-3 text-xs text-neutral-500 font-mono">
                    {w.processedAt ? formatDateTime(w.processedAt) : '—'}
                  </td>
                  <td className="px-5 py-3 text-xs text-neutral-500">
                    {w.note ?? '—'}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </DataCard>
    </div>
  );
}
