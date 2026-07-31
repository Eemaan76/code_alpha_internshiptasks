import { motion } from 'framer-motion'
import { useEffect, useState } from 'react'
import type { FlashcardFormData } from '../types/flashcard'

interface FlashcardFormProps {
  initialData?: FlashcardFormData
  onSubmit: (data: FlashcardFormData) => void
  onCancel: () => void
  submitLabel?: string
}

export default function FlashcardForm({
  initialData,
  onSubmit,
  onCancel,
  submitLabel = 'Save',
}: FlashcardFormProps) {
  const [question, setQuestion] = useState(initialData?.question ?? '')
  const [answer, setAnswer] = useState(initialData?.answer ?? '')
  const [errors, setErrors] = useState<{ question?: string; answer?: string }>({})

  useEffect(() => {
    setQuestion(initialData?.question ?? '')
    setAnswer(initialData?.answer ?? '')
    setErrors({})
  }, [initialData])

  const validate = () => {
    const nextErrors: { question?: string; answer?: string } = {}
    if (!question.trim()) nextErrors.question = 'Question cannot be empty'
    if (!answer.trim()) nextErrors.answer = 'Answer cannot be empty'
    setErrors(nextErrors)
    return Object.keys(nextErrors).length === 0
  }

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    if (!validate()) return
    onSubmit({ question: question.trim(), answer: answer.trim() })
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-5" noValidate>
      <div>
        <label htmlFor="question" className="mb-2 block text-sm font-semibold text-[var(--color-text)]">
          Question
        </label>
        <textarea
          id="question"
          value={question}
          onChange={(e) => setQuestion(e.target.value)}
          rows={3}
          placeholder="Enter your question..."
          aria-invalid={!!errors.question}
          aria-describedby={errors.question ? 'question-error' : undefined}
          className="w-full resize-none rounded-2xl border border-slate-200 bg-slate-50/50 px-4 py-3 text-[var(--color-text)] transition placeholder:text-slate-400 focus:border-[var(--color-primary-start)] focus:bg-white focus:outline-none focus:ring-2 focus:ring-[var(--color-primary-start)]/20"
        />
        {errors.question && (
          <p id="question-error" className="mt-1.5 text-sm text-[var(--color-danger)]" role="alert">
            {errors.question}
          </p>
        )}
      </div>

      <div>
        <label htmlFor="answer" className="mb-2 block text-sm font-semibold text-[var(--color-text)]">
          Answer
        </label>
        <textarea
          id="answer"
          value={answer}
          onChange={(e) => setAnswer(e.target.value)}
          rows={3}
          placeholder="Enter the answer..."
          aria-invalid={!!errors.answer}
          aria-describedby={errors.answer ? 'answer-error' : undefined}
          className="w-full resize-none rounded-2xl border border-slate-200 bg-slate-50/50 px-4 py-3 text-[var(--color-text)] transition placeholder:text-slate-400 focus:border-[var(--color-primary-start)] focus:bg-white focus:outline-none focus:ring-2 focus:ring-[var(--color-primary-start)]/20"
        />
        {errors.answer && (
          <p id="answer-error" className="mt-1.5 text-sm text-[var(--color-danger)]" role="alert">
            {errors.answer}
          </p>
        )}
      </div>

      <div className="flex gap-3 pt-1">
        <button
          type="button"
          onClick={onCancel}
          className="flex-1 rounded-2xl border border-slate-200 bg-white px-4 py-3 text-sm font-semibold text-[var(--color-text)] transition hover:bg-slate-50 active:scale-[0.98]"
        >
          Cancel
        </button>
        <motion.button
          type="submit"
          whileTap={{ scale: 0.97 }}
          className="gradient-primary flex-1 rounded-2xl px-4 py-3 text-sm font-semibold text-white shadow-[var(--shadow-soft)] transition hover:brightness-105"
        >
          {submitLabel}
        </motion.button>
      </div>
    </form>
  )
}
