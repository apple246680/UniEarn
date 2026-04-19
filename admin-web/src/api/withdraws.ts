import { apiGet, apiPatch } from './client';
import { mockWithdraws } from '../mock/seed';
import type { WithdrawRequest, WithdrawStatus } from '../types';

const store: WithdrawRequest[] = [...mockWithdraws];

export const listWithdraws = () =>
  apiGet<WithdrawRequest[]>('/admin/withdraws', () => [...store]);

export const reviewWithdraw = (
  id: string,
  status: Extract<WithdrawStatus, 'approved' | 'rejected'>,
  note?: string,
) =>
  apiPatch<
    WithdrawRequest,
    { status: 'approved' | 'rejected'; note?: string }
  >(`/admin/withdraws/${id}/review`, { status, note }, () => {
    const i = store.findIndex((x) => x.id === id);
    if (i < 0) throw new Error('withdraw not found');
    store[i] = {
      ...store[i],
      status,
      processedAt: new Date().toISOString(),
      note,
    };
    return store[i];
  });
