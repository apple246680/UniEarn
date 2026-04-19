import { Outlet, useLocation } from 'react-router-dom';
import Sidebar from './Sidebar';
import Topbar from './Topbar';

const titles: Record<string, string> = {
  '/': 'Dashboard',
  '/verifications': '身份審核',
  '/users': '用戶管理',
  '/tasks': '任務管理',
  '/transactions': '交易紀錄',
  '/withdraws': '出金審核',
  '/reports': '客服單',
  '/settings': '設定',
};

export default function Layout() {
  const { pathname } = useLocation();
  const title = titles[pathname] ?? 'UniEarn Admin';

  return (
    <div className="min-h-screen bg-neutral-100">
      <Sidebar />
      <div className="pl-60">
        <Topbar title={title} />
        <main className="p-6">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
