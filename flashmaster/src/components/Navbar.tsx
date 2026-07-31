import { motion } from 'framer-motion'
import { HiOutlineSparkles } from 'react-icons/hi2'

export default function Navbar() {
  return (
    <motion.header
      initial={{ y: -20, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      transition={{ duration: 0.5, ease: 'easeOut' }}
      className="sticky top-0 z-40 glass border-b border-white/40"
    >
      <div className="mx-auto flex max-w-5xl items-center justify-between px-4 py-4 sm:px-6">
        <div className="flex items-center gap-3">
          <div
            className="gradient-primary flex h-10 w-10 items-center justify-center rounded-2xl shadow-[var(--shadow-soft)]"
            aria-hidden="true"
          >
            <HiOutlineSparkles className="text-lg text-white" />
          </div>
          <div>
            <h1 className="text-xl font-bold tracking-tight sm:text-2xl">
              <span className="gradient-text">FlashMaster</span>
            </h1>
            <p className="hidden text-xs text-[var(--color-muted)] sm:block">
              Study smarter, remember longer
            </p>
          </div>
        </div>

        <div className="hidden items-center gap-2 rounded-full bg-white/60 px-4 py-1.5 text-xs font-medium text-[var(--color-muted)] shadow-sm sm:flex">
          <span className="h-2 w-2 rounded-full bg-[var(--color-success)]" aria-hidden="true" />
          Firebase sync enabled
        </div>
      </div>
    </motion.header>
  )
}
