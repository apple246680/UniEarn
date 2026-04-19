import { useState, type FormEvent } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import Icon from '../components/Icon';

export default function Login() {
  const { login } = useAuth();
  const nav = useNavigate();
  const [email, setEmail] = useState('admin@uniearn.tw');
  const [password, setPassword] = useState('admin1234');
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const onSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      await login(email, password);
      nav('/', { replace: true });
    } catch (err) {
      setError((err as Error).message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-primary-900 via-primary-700 to-primary-500 flex items-center justify-center p-4">
      <div className="w-full max-w-md bg-white rounded-2xl shadow-e3 p-8">
        <div className="flex items-center gap-3 mb-6">
          <div className="w-10 h-10 rounded-lg bg-primary-700 flex items-center justify-center">
            <Icon name="school" className="text-white" size={22} />
          </div>
          <div>
            <div className="font-bold text-lg text-neutral-900">UniEarn</div>
            <div className="text-xs text-neutral-500">Admin Console</div>
          </div>
        </div>
        <h1 className="text-2xl font-bold mb-1 text-neutral-900">後台登入</h1>
        <p className="text-sm text-neutral-500 mb-6">
          Demo 模式下,任何 email 和 8+ 字元密碼都可以進入
        </p>
        <form onSubmit={onSubmit} className="space-y-4">
          <div>
            <label className="block text-sm font-medium mb-1 text-neutral-700">
              Email
            </label>
            <input
              type="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="w-full border border-neutral-300 rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary-700"
            />
          </div>
          <div>
            <label className="block text-sm font-medium mb-1 text-neutral-700">
              密碼
            </label>
            <input
              type="password"
              required
              minLength={8}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="w-full border border-neutral-300 rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary-700"
            />
          </div>
          {error && (
            <div className="text-sm text-danger bg-danger/5 border border-danger/30 rounded-lg px-3 py-2">
              {error}
            </div>
          )}
          <button
            type="submit"
            disabled={loading}
            className="w-full bg-primary-700 hover:bg-primary-600 disabled:bg-neutral-300 text-white font-semibold py-2.5 rounded-lg transition"
          >
            {loading ? '登入中...' : '登入'}
          </button>
        </form>
        <p className="text-xs text-neutral-500 mt-6 text-center">
          切換到真實後端: 在 <code>.env</code> 設定{' '}
          <code>VITE_API_BASE_URL</code>
        </p>
      </div>
    </div>
  );
}
