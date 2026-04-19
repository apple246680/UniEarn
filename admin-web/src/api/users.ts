import { apiGet, apiPatch } from './client';
import { mockUsers } from '../mock/seed';
import type { User, UserStatus } from '../types';

const store: User[] = [...mockUsers];

export const listUsers = () =>
  apiGet<User[]>('/admin/users', () => [...store]);

export const getUser = (id: string) =>
  apiGet<User>(`/admin/users/${id}`, () => {
    const u = store.find((x) => x.id === id);
    if (!u) throw new Error('user not found');
    return u;
  });

export const updateUserStatus = (id: string, status: UserStatus) =>
  apiPatch<User, { status: UserStatus }>(
    `/admin/users/${id}/status`,
    { status },
    () => {
      const i = store.findIndex((x) => x.id === id);
      if (i < 0) throw new Error('user not found');
      store[i] = { ...store[i], status };
      return store[i];
    },
  );

export const adjustBalance = (id: string, delta: number) =>
  apiPatch<User, { delta: number }>(
    `/admin/users/${id}/balance`,
    { delta },
    () => {
      const i = store.findIndex((x) => x.id === id);
      if (i < 0) throw new Error('user not found');
      store[i] = {
        ...store[i],
        walletBalance: Math.max(0, store[i].walletBalance + delta),
      };
      return store[i];
    },
  );
