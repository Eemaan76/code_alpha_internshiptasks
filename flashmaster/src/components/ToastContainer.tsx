import { AnimatePresence, motion } from 'framer-motion'
import { HiCheckCircle, HiInformationCircle, HiXCircle } from 'react-icons/hi2'
import { useToast } from '../context/ToastContext'
import type { ToastType } from '../types/flashcard'

const icons: Record<ToastType, typeof HiCheckCircle> = {
  success: HiCheckCircle,
  error: HiXCircle,
  info: HiInformationCircle,
}

const styles: Record<ToastType, string> = {
  success: 'border-green-200 bg-green-50 text-green-800',
  error: 'border-red-200 bg-red-50 text-red-800',
  info: 'border-blue-200 bg-blue-50 text-blue-800',
}

const iconColors: Record<ToastType, string> = {
  success: 'text-[var(--color-success)]',
  error: 'text-[var(--color-danger)]',
  info: 'text-blue-500',
}

export default function ToastContainer() {
  const { toasts, dismissToast } = useToast()

  return (
    <div
      className="pointer-events-none fixed bottom-6 right-6 z-[70] flex flex-col gap-3"
      aria-live="polite"
      aria-atomic="true"
    >
      <AnimatePresence>
        {toasts.map((toast) => {
          const Icon = icons[toast.type]
          return (
            <motion.div
              key={toast.id}
              layout
              initial={{ opacity: 0, x: 60, scale: 0.9 }}
              animate={{ opacity: 1, x: 0, scale: 1 }}
              exit={{ opacity: 0, x: 60, scale: 0.9 }}
              transition={{ type: 'spring', stiffness: 400, damping: 28 }}
              className={`pointer-events-auto flex min-w-[260px] max-w-sm items-center gap-3 rounded-2xl border px-4 py-3 shadow-lg ${styles[toast.type]}`}
            >
              <Icon className={`h-5 w-5 shrink-0 ${iconColors[toast.type]}`} aria-hidden="true" />
              <p className="flex-1 text-sm font-medium">{toast.message}</p>
              <button
                type="button"
                onClick={() => dismissToast(toast.id)}
                className="rounded-lg p-1 opacity-60 transition hover:opacity-100"
                aria-label="Dismiss notification"
              >
                ×
              </button>
            </motion.div>
          )
        })}
      </AnimatePresence>
    </div>
  )
}
