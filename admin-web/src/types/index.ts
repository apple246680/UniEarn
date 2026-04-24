// Mirrors the Flutter models in FlutterProject/UniEarn/lib/models/*.dart.
// When the real backend is ready, align DTOs to these types.

export type TaskStatus = 'pending' | 'inProgress' | 'completed' | 'cancelled';
export type TaskCategory = 'errand' | 'tutoring' | 'lifehack' | 'other';
export type Grade =
  | 'freshman'
  | 'sophomore'
  | 'junior'
  | 'senior'
  | 'master'
  | 'phd';
export type Gender = 'male' | 'female' | 'other';
export type UserStatus = 'active' | 'suspended' | 'banned';
export type VerificationStatus =
  | 'notSubmitted'
  | 'pending'
  | 'approved'
  | 'rejected';
export type TransactionType =
  | 'welcomeBonus'
  | 'escrowLock'
  | 'payout'
  | 'refund'
  | 'deposit'
  | 'withdraw'
  | 'platformFee';
export type NotificationType =
  | 'taskAccepted'
  | 'taskCompleted'
  | 'rating'
  | 'chat'
  | 'cancelled'
  | 'system';
export type ReportStatus = 'open' | 'in_progress' | 'resolved';
export type WithdrawStatus = 'pending' | 'approved' | 'rejected';

export interface User {
  id: string;
  username: string;
  displayName: string;
  realName?: string;
  phone: string;
  email: string;
  university: string;
  department?: string;
  grade?: Grade;
  gender?: Gender;
  bio?: string;
  rating: number;
  ratingCount: number;
  walletBalance: number;
  completedCount: number;
  publishedCount: number;
  totalEarned: number;
  status: UserStatus;
  createdAt: string;
  verificationStatus: VerificationStatus;
  studentIdUrl?: string;
  studentIdSubmittedAt?: string;
  verificationNote?: string;
}

export interface Task {
  id: string;
  publisherId: string;
  hunterId?: string;
  title: string;
  category: TaskCategory;
  location: string;
  description?: string;
  reward: number;
  status: TaskStatus;
  isUrgent: boolean;
  verificationCode: string;
  deadline?: string;
  createdAt: string;
}

export interface Transaction {
  id: string;
  taskId?: string;
  fromUserId: string;
  toUserId?: string;
  amount: number;
  type: TransactionType;
  description: string;
  createdAt: string;
}

export interface WithdrawRequest {
  id: string;
  userId: string;
  amount: number;
  fee: number;
  net: number;
  bank: string;
  account: string;
  holder: string;
  status: WithdrawStatus;
  createdAt: string;
  processedAt?: string;
  note?: string;
}

export interface SupportTicket {
  id: string;
  userId: string;
  subject: string;
  body: string;
  status: ReportStatus;
  reply?: string;
  createdAt: string;
  repliedAt?: string;
}

export interface AdminUser {
  id: string;
  email: string;
  name: string;
  role: 'superadmin' | 'operator';
}

export interface Rating {
  id: string;
  taskId: string;
  fromUserId: string;
  toUserId: string;
  score: number; // 1-5
  comment?: string;
  tags: string[];
  createdAt: string;
  flagged?: boolean;
}
