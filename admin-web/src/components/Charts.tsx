import {
  ResponsiveContainer,
  LineChart,
  Line,
  AreaChart,
  Area,
  BarChart,
  Bar,
  PieChart,
  Pie,
  Cell,
  XAxis,
  YAxis,
  Tooltip,
  CartesianGrid,
  Legend,
} from 'recharts';
import type {
  Task,
  Transaction,
  User,
} from '../types';

const COLORS = {
  primary: '#0d4f5f',
  accent: '#6ecece',
  accentDark: '#50baba',
  success: '#10b981',
  warning: '#f59e0b',
  danger: '#ef4444',
  info: '#3b82f6',
  grid: '#e5e7eb',
};

function startOfDay(d: Date) {
  const copy = new Date(d);
  copy.setHours(0, 0, 0, 0);
  return copy;
}

function last7Days(): Date[] {
  const out: Date[] = [];
  const today = startOfDay(new Date());
  for (let i = 6; i >= 0; i--) {
    out.push(new Date(today.getTime() - i * 86_400_000));
  }
  return out;
}

function fmtDay(d: Date) {
  return `${d.getMonth() + 1}/${d.getDate()}`;
}

export function UserGrowthChart({ users }: { users: User[] }) {
  const days = last7Days();
  const byDay = days.map((d) => {
    const next = new Date(d.getTime() + 86_400_000);
    return {
      day: fmtDay(d),
      新增: users.filter((u) => {
        const t = new Date(u.createdAt);
        return t >= d && t < next;
      }).length,
      累積: users.filter((u) => new Date(u.createdAt) < next).length,
    };
  });

  return (
    <ResponsiveContainer width="100%" height={220}>
      <LineChart
        data={byDay}
        margin={{ top: 10, right: 10, bottom: 0, left: -10 }}
      >
        <CartesianGrid stroke={COLORS.grid} strokeDasharray="3 3" />
        <XAxis dataKey="day" stroke="#6b7280" fontSize={12} />
        <YAxis stroke="#6b7280" fontSize={12} />
        <Tooltip
          contentStyle={{ borderRadius: 8, border: '1px solid #d1d5db' }}
        />
        <Legend iconType="circle" wrapperStyle={{ fontSize: 12 }} />
        <Line
          type="monotone"
          dataKey="累積"
          stroke={COLORS.primary}
          strokeWidth={2}
          dot={{ r: 3 }}
        />
        <Line
          type="monotone"
          dataKey="新增"
          stroke={COLORS.accentDark}
          strokeWidth={2}
          dot={{ r: 3 }}
        />
      </LineChart>
    </ResponsiveContainer>
  );
}

export function TxVolumeChart({ txs }: { txs: Transaction[] }) {
  const days = last7Days();
  const data = days.map((d) => {
    const next = new Date(d.getTime() + 86_400_000);
    const dayTxs = txs.filter((t) => {
      const ts = new Date(t.createdAt);
      return ts >= d && ts < next;
    });
    const volume = dayTxs.reduce((a, t) => a + t.amount, 0);
    return { day: fmtDay(d), 金額: volume };
  });

  return (
    <ResponsiveContainer width="100%" height={220}>
      <AreaChart
        data={data}
        margin={{ top: 10, right: 10, bottom: 0, left: -10 }}
      >
        <defs>
          <linearGradient id="txFill" x1="0" y1="0" x2="0" y2="1">
            <stop offset="5%" stopColor={COLORS.accentDark} stopOpacity={0.5} />
            <stop offset="95%" stopColor={COLORS.accentDark} stopOpacity={0} />
          </linearGradient>
        </defs>
        <CartesianGrid stroke={COLORS.grid} strokeDasharray="3 3" />
        <XAxis dataKey="day" stroke="#6b7280" fontSize={12} />
        <YAxis stroke="#6b7280" fontSize={12} />
        <Tooltip
          contentStyle={{ borderRadius: 8, border: '1px solid #d1d5db' }}
          formatter={(v: number) => `${v.toLocaleString()} UC`}
        />
        <Area
          type="monotone"
          dataKey="金額"
          stroke={COLORS.primary}
          strokeWidth={2}
          fill="url(#txFill)"
        />
      </AreaChart>
    </ResponsiveContainer>
  );
}

export function TaskStatusChart({ tasks }: { tasks: Task[] }) {
  const data = [
    {
      name: '待接單',
      value: tasks.filter((t) => t.status === 'pending').length,
      fill: COLORS.warning,
    },
    {
      name: '進行中',
      value: tasks.filter((t) => t.status === 'inProgress').length,
      fill: COLORS.primary,
    },
    {
      name: '已完成',
      value: tasks.filter((t) => t.status === 'completed').length,
      fill: COLORS.success,
    },
    {
      name: '已取消',
      value: tasks.filter((t) => t.status === 'cancelled').length,
      fill: '#9ca3af',
    },
  ].filter((d) => d.value > 0);

  return (
    <ResponsiveContainer width="100%" height={220}>
      <PieChart>
        <Pie
          data={data}
          dataKey="value"
          nameKey="name"
          innerRadius={50}
          outerRadius={80}
          paddingAngle={2}
          label={(p) => `${p.name} ${p.value}`}
        >
          {data.map((entry, i) => (
            <Cell key={i} fill={entry.fill} />
          ))}
        </Pie>
        <Tooltip />
      </PieChart>
    </ResponsiveContainer>
  );
}

export function TxTypeChart({ txs }: { txs: Transaction[] }) {
  const map: Record<string, number> = {
    入金: 0,
    接單收入: 0,
    託管扣款: 0,
    任務退款: 0,
    體驗金: 0,
    出金: 0,
    平台手續費: 0,
  };
  const labels: Record<Transaction['type'], string> = {
    deposit: '入金',
    payout: '接單收入',
    escrowLock: '託管扣款',
    refund: '任務退款',
    welcomeBonus: '體驗金',
    withdraw: '出金',
    platformFee: '平台手續費',
  };
  for (const t of txs) {
    const key = labels[t.type];
    if (key) map[key] += t.amount;
  }
  const data = Object.entries(map).map(([name, value]) => ({ name, value }));

  return (
    <ResponsiveContainer width="100%" height={220}>
      <BarChart
        data={data}
        layout="vertical"
        margin={{ top: 5, right: 20, bottom: 0, left: 20 }}
      >
        <CartesianGrid stroke={COLORS.grid} strokeDasharray="3 3" />
        <XAxis type="number" stroke="#6b7280" fontSize={12} />
        <YAxis
          type="category"
          dataKey="name"
          stroke="#6b7280"
          fontSize={12}
          width={70}
        />
        <Tooltip
          contentStyle={{ borderRadius: 8, border: '1px solid #d1d5db' }}
          formatter={(v: number) => `${v.toLocaleString()} UC`}
        />
        <Bar dataKey="value" fill={COLORS.accentDark} radius={[0, 6, 6, 0]} />
      </BarChart>
    </ResponsiveContainer>
  );
}
