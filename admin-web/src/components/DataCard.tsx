import type { ReactNode } from 'react';

interface Props {
  title?: string;
  action?: ReactNode;
  children: ReactNode;
  className?: string;
}

export default function DataCard({
  title,
  action,
  children,
  className = '',
}: Props) {
  return (
    <div
      className={`bg-white rounded-2xl shadow-e1 border border-neutral-300 ${className}`}
    >
      {(title || action) && (
        <div className="flex items-center justify-between px-5 py-4 border-b border-neutral-300">
          {title && (
            <h2 className="font-semibold text-neutral-900">{title}</h2>
          )}
          {action}
        </div>
      )}
      <div>{children}</div>
    </div>
  );
}
