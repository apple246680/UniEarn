import { apiPost } from './client';
import type { AdminUser } from '../types';

export interface LoginResponse {
  token: string;
  user: AdminUser;
}

export const login = (email: string, password: string) =>
  apiPost<LoginResponse, { email: string; password: string }>(
    '/admin/auth/login',
    { email, password },
    (b) => ({
      token: `demo-token-${Date.now()}`,
      user: {
        id: 'admin_1',
        email: b.email,
        name: 'Demo Admin',
        role: 'superadmin',
      },
    }),
  );
