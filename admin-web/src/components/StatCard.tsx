import Icon from './Icon';

interface Props {
  label: string;
  value: string;
  icon: string;
  tone?: 'primary' | 'accent' | 'success' | 'warning' | 'danger';
  hint?: string;
}

const toneMap: Record<
  NonNullable<Props['tone']>,
  { bg: string; fg: string; ring: string }
> = {
  primary: {
    bg: 'bg-primary-700',
    fg: 'text-white',
    ring: 'bg-primary-500/30',
  },
  accent: {
    bg: 'bg-accent-500',
    fg: 'text-primary-900',
    ring: 'bg-accent-300/60',
  },
  success: {
    bg: 'bg-success',
    fg: 'text-white',
    ring: 'bg-white/20',
  },
  warning: {
    bg: 'bg-warning',
    fg: 'text-neutral-900',
    ring: 'bg-white/30',
  },
  danger: {
    bg: 'bg-danger',
    fg: 'text-white',
    ring: 'bg-white/20',
  },
};

export default function StatCard({
  label,
  value,
  icon,
  tone = 'primary',
  hint,
}: Props) {
  const c = toneMap[tone];
  return (
    <div
      className={`${c.bg} ${c.fg} rounded-2xl p-5 shadow-e1 relative overflow-hidden`}
    >
      <div
        className={`absolute -right-4 -top-4 w-24 h-24 rounded-full ${c.ring}`}
      />
      <div className="relative flex items-start justify-between">
        <div>
          <div className="text-sm opacity-80">{label}</div>
          <div className="text-3xl font-bold mt-1">{value}</div>
          {hint && <div className="text-xs opacity-70 mt-1">{hint}</div>}
        </div>
        <Icon name={icon} size={28} />
      </div>
    </div>
  );
}
