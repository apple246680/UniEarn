import { apiGet } from './client';
import { mockTransactions } from '../mock/seed';
import type { Transaction } from '../types';

export const listTransactions = () =>
  apiGet<Transaction[]>('/admin/transactions', () => [...mockTransactions]);
