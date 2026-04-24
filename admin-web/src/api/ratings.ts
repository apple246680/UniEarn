import { apiGet, apiPatch } from './client';
import { mockRatings } from '../mock/seed';
import type { Rating } from '../types';

const store: Rating[] = [...mockRatings];

export const listRatings = () =>
  apiGet<Rating[]>('/admin/ratings', () => [...store]);

export const setFlagged = (id: string, flagged: boolean) =>
  apiPatch<Rating, { flagged: boolean }>(
    `/admin/ratings/${id}/flag`,
    { flagged },
    ({ flagged: f }) => {
      const i = store.findIndex((x) => x.id === id);
      if (i < 0) throw new Error('rating not found');
      store[i] = { ...store[i], flagged: f };
      return store[i];
    },
  );

export const removeRating = (id: string) =>
  apiPatch<Rating, Record<string, never>>(
    `/admin/ratings/${id}/remove`,
    {},
    () => {
      const i = store.findIndex((x) => x.id === id);
      if (i < 0) throw new Error('rating not found');
      const removed = store[i];
      store.splice(i, 1);
      return removed;
    },
  );
