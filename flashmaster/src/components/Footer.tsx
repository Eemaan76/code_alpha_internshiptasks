import { motion } from 'framer-motion'

export default function Footer() {
  return (
    <motion.footer
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      transition={{ delay: 0.3, duration: 0.5 }}
      className="mt-auto border-t border-slate-200/60 bg-white/50 py-6"
    >
      <div className="mx-auto flex max-w-5xl flex-col items-center justify-between gap-2 px-4 text-center text-sm text-[var(--color-muted)] sm:flex-row sm:px-6 sm:text-left">
        <p>© {new Date().getFullYear()} FlashMaster. Built for learners everywhere.</p>
        <p className="text-xs">
          <kbd className="rounded-md bg-slate-100 px-1.5 py-0.5 font-mono text-[10px]">←</kbd>{' '}
          <kbd className="rounded-md bg-slate-100 px-1.5 py-0.5 font-mono text-[10px]">→</kbd>{' '}
          navigate ·{' '}
          <kbd className="rounded-md bg-slate-100 px-1.5 py-0.5 font-mono text-[10px]">Space</kbd>{' '}
          reveal answer
        </p>
      </div>
    </motion.footer>
  )
}
