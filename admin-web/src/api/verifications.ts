import { apiGet, apiPatch } from './client';
import { mockUsers } from '../mock/seed';
import type { User, VerificationStatus } from '../types';

// Verifications use the same User store as users.ts — in a real backend they
// would live behind a dedicated /admin/verifications endpoint that aggregates
// users with pending/rejected review. Here we filter the in-memory user store.

export const listVerifications = () =>
  apiGet<User[]>('/admin/verifications', () =>
    mockUsers
      .filter(
        (u) =>
          u.verificationStatus === 'pending' ||
          u.verificationStatus === 'rejected',
      )
      .sort(
        (a, b) =>
          new Date(b.studentIdSubmittedAt ?? 0).getTime() -
          new Date(a.studentIdSubmittedAt ?? 0).getTime(),
      ),
  );

export interface ReviewPayload {
  status: Extract<VerificationStatus, 'approved' | 'rejected'>;
  note?: string;
}

export const reviewVerification = (userId: string, payload: ReviewPayload) =>
  apiPatch<User, ReviewPayload>(
    `/admin/verifications/${userId}/review`,
    payload,
    (body) => {
      const i = mockUsers.findIndex((u) => u.id === userId);
      if (i < 0) throw new Error('user not found');
      mockUsers[i] = {
        ...mockUsers[i],
        verificationStatus: body.status,
        verificationNote:
          body.status === 'rejected' ? body.note ?? '未提供原因' : undefined,
      };
      return mockUsers[i];
    },
  );
