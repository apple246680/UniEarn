import { NavLink } from 'react-router-dom';
import Icon from './Icon';

const items = [
  { to: '/', label: 'Dashboard', icon: 'dashboard' },
  { to: '/verifications', label: '身份審核', icon: 'badge' },
  { to: '/users', label: '用戶管理', icon: 'group' },
  { to: '/tasks', label: '任務管理', icon: 'assignment' },
  { to: '/ratings', label: '評價管理', icon: 'reviews' },
  { to: '/transactions', label: '交易紀錄', icon: 'receipt_long' },
  { to: '/withdraws', label: '出金審核', icon: 'upload' },
  { to: '/reports', label: '客服單', icon: 'support_agent' },
  { to: '/settings', label: '設定', icon: 'settings' },
];

export default function Sidebar() {
  return (
    <aside className="fixed inset-y-0 left-0 w-60 bg-primary-900 text-white flex flex-col">
      <div className="h-16 flex items-center px-6 gap-3 border-b border-primary-700/50">
        <div className="w-8 h-8 rounded-lg bg-accent-500 flex items-center justify-center">
          <Icon name="school" className="text-primary-900" size={20} />
        </div>
        <div>
          <div className="font-bold text-lg leading-none">UniEarn</div>
          <div className="text-xs text-accent-300 leading-none mt-1">
            Admin Console
          </div>
        </div>
      </div>
      <nav className="flex-1 py-4 px-3 space-y-1">
        {items.map((item) => (
          <NavLink
            key={item.to}
            to={item.to}
            end={item.to === '/'}
            className={({ isActive }) =>
              [
                'flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors',
                isActive
                  ? 'bg-accent-500 text-primary-900 font-semibold'
                  : 'text-accent-300 hover:bg-primary-700/40',
              ].join(' ')
            }
          >
            <Icon name={item.icon} size={20} />
            <span>{item.label}</span>
          </NavLink>
        ))}
      </nav>
      <div className="p-4 text-xs text-accent-300/60 border-t border-primary-700/50">
        v0.1.0 · Demo mock
      </div>
    </aside>
  );
}
