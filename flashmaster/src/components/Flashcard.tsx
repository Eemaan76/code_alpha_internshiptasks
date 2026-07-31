import { AnimatePresence, motion } from 'framer-motion'
import { HiOutlinePencil, HiOutlineTrash } from 'react-icons/hi2'
import type { Flashcard as FlashcardType } from '../types/flashcard'

interface FlashcardProps {
  card: FlashcardType
  isFlipped: boolean
  onFlip: () => void
  onEdit: () => void
  onDelete: () => void
  direction: number
}

export default function Flashcard({
  card,
  isFlipped,
  onFlip,
  onEdit,
  onDelete,
  direction,
}: FlashcardProps) {
  return (
    <AnimatePresence mode="wait" custom={direction}>
      <motion.div
        key={card.id}
        custom={direction}
        initial={{ opacity: 0, x: direction * 80 }}
        animate={{ opacity: 1, x: 0 }}
        exit={{ opacity: 0, x: direction * -80 }}
        transition={{ type: 'spring', stiffness: 300, damping: 30 }}
        className="relative w-full"
      >
        <div className="mb-4 flex justify-end gap-2">
          <button
            type="button"
            onClick={onEdit}
            className="group flex h-10 w-10 items-center justify-center rounded-xl bg-white text-[var(--color-muted)] shadow-[var(--shadow-card)] transition hover:-translate-y-0.5 hover:text-[var(--color-primary-start)] hover:shadow-[var(--shadow-soft)]"
            aria-label="Edit flashcard"
          >
            <HiOutlinePencil className="h-5 w-5 transition group-hover:scale-110" />
          </button>
          <button
            type="button"
            onClick={onDelete}
            className="group flex h-10 w-10 items-center justify-center rounded-xl bg-white text-[var(--color-muted)] shadow-[var(--shadow-card)] transition hover:-translate-y-0.5 hover:text-[var(--color-danger)] hover:shadow-[var(--shadow-soft)]"
            aria-label="Delete flashcard"
          >
            <HiOutlineTrash className="h-5 w-5 transition group-hover:scale-110" />
          </button>
        </div>

        <div className="perspective-[1200px] mx-auto w-full max-w-2xl">
          <motion.div
            className="relative min-h-[320px] w-full cursor-pointer sm:min-h-[380px]"
            style={{ transformStyle: 'preserve-3d' }}
            animate={{ rotateY: isFlipped ? 180 : 0 }}
            transition={{ duration: 0.6, ease: [0.4, 0, 0.2, 1] }}
            onClick={onFlip}
            role="button"
            tabIndex={0}
            aria-label={isFlipped ? 'Hide answer' : 'Show answer'}
            onKeyDown={(e) => {
              if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault()
                onFlip()
              }
            }}
          >
            {/* Front */}
            <div
              className="absolute inset-0 flex flex-col rounded-[var(--radius-card)] bg-white p-8 shadow-[var(--shadow-card)] transition hover:shadow-[var(--shadow-lift)] sm:p-10"
              style={{ backfaceVisibility: 'hidden' }}
            >
              <span className="gradient-secondary mb-4 inline-flex w-fit rounded-full px-3 py-1 text-xs font-semibold text-white">
                Question
              </span>
              <p className="flex flex-1 items-center text-xl font-semibold leading-relaxed text-[var(--color-text)] sm:text-2xl">
                {card.question}
              </p>
              <p className="mt-4 text-sm text-[var(--color-muted)]">Tap card or press Space to reveal</p>
            </div>

            {/* Back */}
            <div
              className="gradient-primary absolute inset-0 flex flex-col rounded-[var(--radius-card)] p-8 shadow-[var(--shadow-lift)] sm:p-10"
              style={{ backfaceVisibility: 'hidden', transform: 'rotateY(180deg)' }}
            >
              <span className="mb-4 inline-flex w-fit rounded-full bg-white/20 px-3 py-1 text-xs font-semibold text-white">
                Answer
              </span>
              <p className="flex flex-1 items-center text-xl font-semibold leading-relaxed text-white sm:text-2xl">
                {card.answer}
              </p>
            </div>
          </motion.div>
        </div>
      </motion.div>
    </AnimatePresence>
  )
}
