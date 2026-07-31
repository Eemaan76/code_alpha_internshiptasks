import { motion } from 'framer-motion'
import { HiPlus } from 'react-icons/hi2'

interface FloatingAddButtonProps {
  onClick: () => void
}

export default function FloatingAddButton({ onClick }: FloatingAddButtonProps) {
  return (
    <motion.button
      type="button"
      onClick={onClick}
      initial={{ scale: 0, opacity: 0 }}
      animate={{ scale: 1, opacity: 1 }}
      whileHover={{ scale: 1.08, y: -3 }}
      whileTap={{ scale: 0.92 }}
      transition={{ type: 'spring', stiffness: 400, damping: 20 }}
      className="gradient-primary fixed bottom-8 right-8 z-30 flex h-14 w-14 items-center justify-center rounded-2xl text-white shadow-[var(--shadow-lift)] sm:bottom-10 sm:right-10 sm:h-16 sm:w-16"
      aria-label="Add new flashcard"
    >
      <motion.div
        animate={{ rotate: [0, 90, 0] }}
        transition={{ duration: 4, repeat: Infinity, ease: 'easeInOut' }}
      >
        <HiPlus className="h-7 w-7 sm:h-8 sm:w-8" />
      </motion.div>

      <motion.span
        className="absolute inset-0 rounded-2xl"
        animate={{ boxShadow: ['0 0 0 0 rgba(108,99,255,0.4)', '0 0 0 12px rgba(108,99,255,0)', '0 0 0 0 rgba(108,99,255,0)'] }}
        transition={{ duration: 2, repeat: Infinity }}
        aria-hidden="true"
      />
    </motion.button>
  )
}
