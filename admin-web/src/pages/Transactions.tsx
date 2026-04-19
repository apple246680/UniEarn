import { useEffect, useMemo, useState } from 'react';
import { listTransactions } from '../api/transactions';
import DataCard from '../components/DataCard';
import Icon from '../components/Icon';
import StatusPill from '../components/StatusPill';
import type { Transaction, TransactionType } from '../types';
import { formatDateTime, formatUc } from '../components/format';
import { downloadCsv, tsStamp } from '../utils/csv';

const typeMap: Record<
  TransactionType,
  { label: string; tone: 'neutral' | 'success' | 'danger' | 'primary' | 'info' | 'warning' }
> = {
  welcomeBonus: { label: '體驗金', tone: 'success' },
  escrowLock: { label: '託管扣款', tone: 'warning' },
  payout: { label: '接單收入', tone: 'success' },
  refund: { label: '任務退款', tone: 'info' },
  deposit: { label: '入金', tone: 'success' },
  withdraw: { label: '出金', tone: 'danger' },
  platformFee: { label: '平台手續費', tone: 'primary' },
};

export default function Transactions() {
  const [txs, setTxs] = useState<Transaction[]>([]);
  const [filter, setFilter] = useState<'all' | TransactionType>('all');

  useEffect(() => {
    void listTransactions().then(setTxs);
  }, []);

  const filtered = useMemo(
    () => (filter === 'all' ? txs : txs.filter((t) => t.type === filter)),
    [txs, filter],
  );

  const sum = filtered.reduce(
    (acc, t) => {
      const inflow = ['welcomeBonus', 'payout', 'refund', 'deposit'].includes(
        t.type,
      );
      if (inflow) acc.in += t.amount;
      else acc.out += t.amount;
      return acc;
    },
    { in: 0, out: 0 },
  );

  return (
    <DataCard
      title={`交易紀錄 (${filtered.length}/${txs.length})`}
      action={
        <div className="flex items-center gap-3">
          <div className="text-xs text-neutral-500">
            <span className="text-success font-semibold">
              +{formatUc(sum.in)}
            </span>{' '}
            /{' '}
            <span className="text-danger font-semibold">
              -{formatUc(sum.out)}
            </span>
          </div>
          <select
            value={filter}
            onChange={(e) =>
              setFilter(e.target.value as 'all' | TransactionType)
            }
            className="border border-neutral-300 rounded-lg text-sm px-2 py-1.5"
          >
            <option value="all">全部類型</option>
            <option value="welcomeBonus">體驗金</option>
            <option value="escrowLock">託管扣款</option>
            <option value="payout">接單收入</option>
            <option value="refund">退款</option>
            <option value="deposit">入金</option>
            <option value="withdraw">出金</option>
            <option value="platformFee">平台手續費</option>
          </select>
          <button
            onClick={() =>
              downloadCsv(
                `uniearn_transactions_${tsStamp()}.csv`,
                filtered.map((t) => ({
                  id: t.id,
                  taskId: t.taskId ?? '',
                  type: typeMap[t.type].label,
                  description: t.description,
                  fromUserId: t.fromUserId,
                  toUserId: t.toUserId ?? '',
                  amount: t.amount,
                  createdAt: t.createdAt,
                })),
              )
            }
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
              <th className="text-left px-5 py-3 font-medium">類型</th>
              <th className="text-left px-5 py-3 font-medium">說明</th>
              <th className="text-left px-5 py-3 font-medium">從</th>
              <th className="text-left px-5 py-3 font-medium">到</th>
              <th className="text-right px-5 py-3 font-medium">金額</th>
              <th className="text-left px-5 py-3 font-medium">時間</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-neutral-300">
            {filtered.map((t) => {
              const inflow = ['welcomeBonus', 'payout', 'refund', 'deposit'].includes(
                t.type,
              );
              return (
                <tr key={t.id} className="hover:bg-neutral-100/60">
                  <td className="px-5 py-3">
                    <StatusPill
                      label={typeMap[t.type].label}
                      tone={typeMap[t.type].tone}
                    />
                  </td>
                  <td className="px-5 py-3">{t.description}</td>
                  <td className="px-5 py-3 font-mono text-xs">
                    {t.fromUserId}
                  </td>
                  <td className="px-5 py-3 font-mono text-xs">
                    {t.toUserId ?? '—'}
                  </td>
                  <td
                    className={`px-5 py-3 text-right font-semibold ${
                      inflow ? 'text-success' : 'text-danger'
                    }`}
                  >
                    {inflow ? '+' : '-'}
                    {formatUc(t.amount)}
                  </td>
                  <td className="px-5 py-3 text-xs text-neutral-500 font-mono">
                    {formatDateTime(t.createdAt)}
                  </td>
                </tr>
              );
            })}
            {filtered.length === 0 && (
              <tr>
                <td colSpan={6} className="py-10 text-center text-neutral-500">
                  沒有符合類型的交易
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </DataCard>
  );
}
