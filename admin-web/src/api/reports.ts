import { apiGet, apiPatch } from './client';
import { mockTickets } from '../mock/seed';
import type { SupportTicket, ReportStatus } from '../types';

const store: SupportTicket[] = [...mockTickets];

export const listTickets = () =>
  apiGet<SupportTicket[]>('/admin/support/tickets', () => [...store]);

export const replyTicket = (id: string, reply: string) =>
  apiPatch<SupportTicket, { reply: string }>(
    `/admin/support/tickets/${id}/reply`,
    { reply },
    () => {
      const i = store.findIndex((x) => x.id === id);
      if (i < 0) throw new Error('ticket not found');
      store[i] = {
        ...store[i],
        reply,
        status: 'resolved' as ReportStatus,
        repliedAt: new Date().toISOString(),
      };
      return store[i];
    },
  );

export const markInProgress = (id: string) =>
  apiPatch<SupportTicket, Record<string, never>>(
    `/admin/support/tickets/${id}/in-progress`,
    {},
    () => {
      const i = store.findIndex((x) => x.id === id);
      if (i < 0) throw new Error('ticket not found');
      store[i] = { ...store[i], status: 'in_progress' as ReportStatus };
      return store[i];
    },
  );
