import { motion } from 'framer-motion'

interface ProgressBarProps {
  current: number
  total: number
}

export default function ProgressBar({ current, total }: ProgressBarProps) {
  const percentage = total > 0 ? ((current + 1) / total) * 100 : 0

  return (
    <div className="w-full">
      <div className="mb-2 flex items-center justify-between text-sm">
        <span className="font-semibold text-[var(--color-text)]">
          Card {total > 0 ? current + 1 : 0} of {total}
        </span>
        <span className="text-[var(--color-muted)]">{Math.round(percentage)}%</span>
      </div>
      <div
        className="h-2 overflow-hidden rounded-full bg-slate-200/80"
        role="progressbar"
        aria-valuenow={current + 1}
        aria-valuemin={1}
        aria-valuemax={total}
        aria-label={`Progress: card ${current + 1} of ${total}`}
      >
        <motion.div
          className="gradient-primary h-full rounded-full"
          initial={false}
          animate={{ width: `${percentage}%` }}
          transition={{ type: 'spring', stiffness: 300, damping: 30 }}
        />
      </div>
    </div>
  )
}
