import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import Icon from './Icon';

export default function Topbar({ title }: { title: string }) {
  const { user, logout } = useAuth();
  const nav = useNavigate();

  return (
    <header className="h-16 bg-white border-b border-neutral-300 flex items-center justify-between px-6 sticky top-0 z-10">
      <h1 className="text-xl font-semibold text-neutral-900">{title}</h1>
      <div className="flex items-center gap-4">
        <div className="text-right">
          <div className="text-sm font-medium text-neutral-900">
            {user?.name ?? 'Admin'}
          </div>
          <div className="text-xs text-neutral-500">{user?.email}</div>
        </div>
        <div className="w-10 h-10 rounded-full bg-accent-200 flex items-center justify-center text-primary-700 font-bold">
          {user?.name?.charAt(0) ?? 'A'}
        </div>
        <button
          onClick={() => {
            logout();
            nav('/login', { replace: true });
          }}
          className="text-sm text-neutral-500 hover:text-danger flex items-center gap-1"
        >
          <Icon name="logout" size={18} />
          登出
        </button>
      </div>
    </header>
  );
}
