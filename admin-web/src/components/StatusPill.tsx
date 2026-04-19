interface Props {
  label: string;
  tone: 'neutral' | 'primary' | 'success' | 'warning' | 'danger' | 'info';
}

const map: Record<Props['tone'], string> = {
  neutral: 'bg-neutral-100 text-neutral-700 border-neutral-300',
  primary: 'bg-primary-700/10 text-primary-700 border-primary-700/30',
  success: 'bg-success/10 text-success border-success/30',
  warning: 'bg-warning/15 text-[#a26208] border-warning/40',
  danger: 'bg-danger/10 text-danger border-danger/30',
  info: 'bg-info/10 text-info border-info/30',
};

export default function StatusPill({ label, tone }: Props) {
  return (
    <span
      className={`inline-flex items-center px-2 py-0.5 text-xs font-semibold rounded-full border ${map[tone]}`}
    >
      {label}
    </span>
  );
}
