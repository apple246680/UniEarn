import { useEffect, useState } from 'react';
import { listTickets, markInProgress, replyTicket } from '../api/reports';
import DataCard from '../components/DataCard';
import StatusPill from '../components/StatusPill';
import type { ReportStatus, SupportTicket } from '../types';
import { formatDateTime } from '../components/format';

const statusMap: Record<
  ReportStatus,
  { label: string; tone: 'warning' | 'info' | 'success' }
> = {
  open: { label: '新建', tone: 'warning' },
  in_progress: { label: '處理中', tone: 'info' },
  resolved: { label: '已結案', tone: 'success' },
};

export default function Reports() {
  const [items, setItems] = useState<SupportTicket[]>([]);
  const [activeId, setActiveId] = useState<string | null>(null);
  const [reply, setReply] = useState('');

  useEffect(() => {
    void listTickets().then((list) => {
      setItems(list);
      if (list[0] && !activeId) setActiveId(list[0].id);
    });
  }, [activeId]);

  const active = items.find((x) => x.id === activeId) ?? null;

  const onOpen = (t: SupportTicket) => {
    setActiveId(t.id);
    setReply(t.reply ?? '');
  };

  const onMarkInProgress = async () => {
    if (!active || active.status !== 'open') return;
    const updated = await markInProgress(active.id);
    setItems((prev) => prev.map((x) => (x.id === active.id ? updated : x)));
  };

  const onReply = async () => {
    if (!active || !reply.trim()) return;
    const updated = await replyTicket(active.id, reply.trim());
    setItems((prev) => prev.map((x) => (x.id === active.id ? updated : x)));
    alert('已回覆並結案');
  };

  return (
    <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 min-h-[70vh]">
      <DataCard title={`客服單 (${items.length})`} className="lg:col-span-1">
        <ul className="divide-y divide-neutral-300">
          {items.map((t) => {
            const isActive = t.id === activeId;
            return (
              <li key={t.id}>
                <button
                  onClick={() => onOpen(t)}
                  className={`w-full text-left px-5 py-3 hover:bg-neutral-100 ${
                    isActive ? 'bg-accent-200' : ''
                  }`}
                >
                  <div className="flex items-center gap-2 mb-1">
                    <StatusPill
                      label={statusMap[t.status].label}
                      tone={statusMap[t.status].tone}
                    />
                    <span className="text-xs text-neutral-500 font-mono ml-auto">
                      {t.id}
                    </span>
                  </div>
                  <div className="font-medium text-neutral-900 text-sm">
                    {t.subject}
                  </div>
                  <div className="text-xs text-neutral-500 truncate">
                    {t.body}
                  </div>
                </button>
              </li>
            );
          })}
        </ul>
      </DataCard>

      <DataCard
        title={active ? active.subject : '請選擇客服單'}
        className="lg:col-span-2"
        action={
          active && (
            <StatusPill
              label={statusMap[active.status].label}
              tone={statusMap[active.status].tone}
            />
          )
        }
      >
        {active ? (
          <div className="p-5 space-y-5">
            <div>
              <div className="text-xs text-neutral-500 mb-1">
                {active.userId} · {formatDateTime(active.createdAt)}
              </div>
              <div className="bg-neutral-100 rounded-lg p-4 text-sm text-neutral-900 whitespace-pre-wrap">
                {active.body}
              </div>
            </div>

            {active.reply && (
              <div>
                <div className="text-xs text-neutral-500 mb-1">
                  客服回覆 · {active.repliedAt && formatDateTime(active.repliedAt)}
                </div>
                <div className="bg-accent-200 rounded-lg p-4 text-sm text-primary-900 whitespace-pre-wrap">
                  {active.reply}
                </div>
              </div>
            )}

            {active.status !== 'resolved' && (
              <div className="space-y-2 border-t border-neutral-300 pt-4">
                <div className="flex items-center justify-between">
                  <label className="text-sm font-medium text-neutral-700">
                    回覆內容
                  </label>
                  {active.status === 'open' && (
                    <button
                      onClick={onMarkInProgress}
                      className="text-xs px-2 py-1 rounded border border-info/40 text-info hover:bg-info/5"
                    >
                      標為處理中
                    </button>
                  )}
                </div>
                <textarea
                  value={reply}
                  onChange={(e) => setReply(e.target.value)}
                  rows={5}
                  placeholder="輸入給用戶的回覆..."
                  className="w-full border border-neutral-300 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-primary-700"
                />
                <div className="flex justify-end">
                  <button
                    onClick={onReply}
                    disabled={!reply.trim()}
                    className="px-4 py-2 bg-primary-700 hover:bg-primary-600 disabled:bg-neutral-300 text-white text-sm font-semibold rounded-lg"
                  >
                    送出回覆並結案
                  </button>
                </div>
              </div>
            )}
          </div>
        ) : (
          <div className="p-10 text-center text-neutral-500">
            左側選擇一則客服單
          </div>
        )}
      </DataCard>
    </div>
  );
}
