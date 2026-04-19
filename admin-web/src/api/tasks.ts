import { apiGet, apiPatch } from './client';
import { mockTasks } from '../mock/seed';
import type { Task } from '../types';

const store: Task[] = [...mockTasks];

export const listTasks = () =>
  apiGet<Task[]>('/admin/tasks', () => [...store]);

export const forceCancelTask = (id: string, reason: string) =>
  apiPatch<Task, { reason: string }>(
    `/admin/tasks/${id}/force-cancel`,
    { reason },
    () => {
      const i = store.findIndex((x) => x.id === id);
      if (i < 0) throw new Error('task not found');
      store[i] = { ...store[i], status: 'cancelled' };
      return store[i];
    },
  );
