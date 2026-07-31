import { motion } from 'framer-motion'
import { HiOutlineBookOpen, HiPlus } from 'react-icons/hi2'

interface EmptyStateProps {
  onCreateFirst: () => void
  onImportDeck?: () => void
}

export default function EmptyState({ onCreateFirst, onImportDeck }: EmptyStateProps) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 24 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.5, ease: 'easeOut' }}
      className="flex flex-col items-center justify-center px-4 py-16 text-center"
    >
      <motion.div
        animate={{ y: [0, -8, 0] }}
        transition={{ duration: 3, repeat: Infinity, ease: 'easeInOut' }}
        className="relative mb-8"
      >
        <div className="gradient-primary flex h-32 w-32 items-center justify-center rounded-[var(--radius-card)] shadow-[var(--shadow-lift)]">
          <HiOutlineBookOpen className="h-16 w-16 text-white/90" aria-hidden="true" />
        </div>
        <div className="gradient-secondary absolute -right-3 -top-3 h-10 w-10 rounded-2xl opacity-80 blur-sm" aria-hidden="true" />
        <div className="gradient-primary absolute -bottom-2 -left-4 h-8 w-8 rounded-xl opacity-60 blur-sm" aria-hidden="true" />
      </motion.div>

      <h2 className="text-2xl font-bold text-[var(--color-text)] sm:text-[32px]">No Flashcards Yet</h2>
      <p className="mt-3 max-w-md text-base leading-relaxed text-[var(--color-muted)]">
        Start building your study deck. Create your first flashcard and begin mastering new concepts today.
      </p>

      <motion.button
        type="button"
        onClick={onCreateFirst}
        whileHover={{ scale: 1.03, y: -2 }}
        whileTap={{ scale: 0.97 }}
        className="gradient-primary mt-8 inline-flex items-center gap-2 rounded-2xl px-8 py-4 text-base font-semibold text-white shadow-[var(--shadow-lift)] transition hover:brightness-105"
      >
        <HiPlus className="h-5 w-5" aria-hidden="true" />
        Create First Flashcard
      </motion.button>

      {onImportDeck && (
        <button
          type="button"
          onClick={onImportDeck}
          className="mt-3 inline-flex items-center gap-2 rounded-2xl border border-slate-200 bg-white px-6 py-3 text-sm font-semibold text-[var(--color-text)] shadow-sm transition hover:-translate-y-0.5 hover:shadow-[var(--shadow-soft)]"
        >
          Import Deck
        </button>
      )}
    </motion.div>
  )
}
