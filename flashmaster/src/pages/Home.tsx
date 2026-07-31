import { motion } from 'framer-motion'
import {
  HiChevronLeft,
  HiChevronRight,
  HiOutlineArrowDownTray,
  HiOutlineArrowUpTray,
  HiOutlineEye,
  HiOutlineMagnifyingGlass,
  HiOutlineXMark,
} from 'react-icons/hi2'
import { useCallback, useEffect, useMemo, useRef, useState, type ChangeEvent } from 'react'
import ConfirmDialog from '../components/ConfirmDialog'
import EmptyState from '../components/EmptyState'
import Flashcard from '../components/Flashcard'
import FlashcardForm from '../components/FlashcardForm'
import FloatingAddButton from '../components/FloatingAddButton'
import Modal from '../components/Modal'
import ProgressBar from '../components/ProgressBar'
import FlashcardList from '../components/FlashcardList'
import { useFlashcards } from '../context/FlashcardContext'
import { useToast } from '../context/ToastContext'
import { useKeyboardShortcuts } from '../hooks/useKeyboardShortcuts'
import type { Flashcard as FlashcardType } from '../types/flashcard'
import { parseImportedFlashcards } from '../utils/storage'

type ModalMode = 'add' | 'edit' | null

export default function Home() {
  const {
    cards,
    currentIndex,
    currentCard,
    totalCards,
    isLoading,
    isFirst,
    isLast,
    addCard,
    updateCard,
    deleteCard,
    importCards,
    goNext,
    goPrevious,
    setCurrentIndex,
  } = useFlashcards()

  const { showToast } = useToast()
  const fileInputRef = useRef<HTMLInputElement>(null)
  const searchInputRef = useRef<HTMLInputElement>(null)

  const [isFlipped, setIsFlipped] = useState(false)
  const [direction, setDirection] = useState(0)
  const [modalMode, setModalMode] = useState<ModalMode>(null)
  const [editingCard, setEditingCard] = useState<FlashcardType | null>(null)
  const [deleteTarget, setDeleteTarget] = useState<FlashcardType | null>(null)
  const [searchQuery, setSearchQuery] = useState('')

  const resetFlip = useCallback(() => setIsFlipped(false), [])

  const filteredCards = useMemo(() => {
    const query = searchQuery.trim().toLowerCase()
    if (!query) return cards

    return cards.filter((card) => {
      const haystack = `${card.question} ${card.answer}`.toLowerCase()
      return haystack.includes(query)
    })
  }, [cards, searchQuery])

  const latestUpdatedLabel = useMemo(() => {
    if (cards.length === 0) return 'No cards yet'

    const latestUpdatedAt = cards.reduce((latest, card) => Math.max(latest, card.updatedAt), 0)
    return new Date(latestUpdatedAt).toLocaleDateString(undefined, {
      month: 'short',
      day: 'numeric',
      year: 'numeric',
    })
  }, [cards])

  useEffect(() => {
    const query = searchQuery.trim().toLowerCase()

    if (!query) return

    const matchIndex = cards.findIndex((card) => {
      const haystack = `${card.question} ${card.answer}`.toLowerCase()
      return haystack.includes(query)
    })

    if (matchIndex !== -1 && matchIndex !== currentIndex) {
      setCurrentIndex(matchIndex)
      setIsFlipped(false)
    }
  }, [cards, currentIndex, searchQuery, setCurrentIndex])

  const handleShowAnswer = useCallback(() => {
    setIsFlipped(true)
  }, [])

  useKeyboardShortcuts(handleShowAnswer, isFlipped)

  const handleNext = () => {
    if (isLast) return
    setDirection(1)
    resetFlip()
    goNext()
  }

  const handlePrevious = () => {
    if (isFirst) return
    setDirection(-1)
    resetFlip()
    goPrevious()
  }

  const openAddModal = () => {
    setEditingCard(null)
    setModalMode('add')
  }

  const openEditModal = (card: FlashcardType) => {
    setEditingCard(card)
    setModalMode('edit')
  }

  const openImportDialog = () => {
    fileInputRef.current?.click()
  }

  const focusSearch = () => {
    searchInputRef.current?.focus()
  }

  const handleImportClick = async (event: ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0]
    if (!file) return

    try {
      const rawText = await file.text()
      const parsed = JSON.parse(rawText) as unknown
      const imported = parseImportedFlashcards(parsed)

      if (imported.length === 0) {
        throw new Error('No valid flashcards found')
      }

      importCards(imported)
      resetFlip()
      showToast(`Imported ${imported.length} flashcards successfully!`)
    } catch {
      showToast('Import failed. Please select a valid JSON export.', 'error')
    } finally {
      event.target.value = ''
    }
  }

  const handleExport = () => {
    if (cards.length === 0) {
      showToast('Nothing to export yet.', 'info')
      return
    }

    const payload = {
      version: 1 as const,
      exportedAt: Date.now(),
      cards,
    }

    const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' })
    const url = URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url
    link.download = `flashmaster-export-${new Date().toISOString().slice(0, 10)}.json`
    document.body.appendChild(link)
    link.click()
    link.remove()
    URL.revokeObjectURL(url)
    showToast('Flashcards exported as JSON.')
  }

  const handleSelectCard = useCallback(
    (card: FlashcardType) => {
      const nextIndex = cards.findIndex((item) => item.id === card.id)
      if (nextIndex === -1) return
      setCurrentIndex(nextIndex)
      resetFlip()
    },
    [cards, resetFlip, setCurrentIndex],
  )

  const closeModal = () => {
    setModalMode(null)
    setEditingCard(null)
  }

  const handleFormSubmit = (data: { question: string; answer: string }) => {
    if (modalMode === 'add') {
      addCard(data)
      resetFlip()
      showToast('Flashcard created successfully!')
    } else if (modalMode === 'edit' && editingCard) {
      updateCard(editingCard.id, data)
      showToast('Flashcard updated successfully!')
    }
    closeModal()
  }

  const handleConfirmDelete = () => {
    if (!deleteTarget) return
    deleteCard(deleteTarget.id)
    resetFlip()
    showToast('Flashcard deleted.', 'info')
    setDeleteTarget(null)
  }

  if (totalCards === 0) {
    if (isLoading) {
      return (
        <div className="mx-auto flex w-full max-w-3xl flex-1 items-center justify-center px-4 py-16 sm:px-6">
          <div className="rounded-[var(--radius-card)] border border-white/70 bg-white/80 px-8 py-10 text-center shadow-[var(--shadow-card)] backdrop-blur-sm">
            <div className="mx-auto mb-4 h-12 w-12 animate-pulse rounded-2xl bg-[var(--color-primary-start)]/20" />
            <h2 className="text-2xl font-bold text-[var(--color-text)]">Connecting to Firebase</h2>
            <p className="mt-2 text-sm text-[var(--color-muted)]">Loading your cloud-synced flashcards...</p>
          </div>
        </div>
      )
    }

    return (
      <>
        <EmptyState onCreateFirst={openAddModal} onImportDeck={openImportDialog} />
        <Modal isOpen={modalMode === 'add'} onClose={closeModal} title="Add Flashcard">
          <FlashcardForm onSubmit={handleFormSubmit} onCancel={closeModal} submitLabel="Save" />
        </Modal>
        <input ref={fileInputRef} type="file" accept="application/json" className="hidden" onChange={handleImportClick} />
      </>
    )
  }

  return (
    <div className="mx-auto w-full max-w-3xl px-4 py-8 sm:px-6 sm:py-12">
      <div className="mb-6 space-y-4">
        <div className="rounded-[var(--radius-card)] border border-white/70 bg-white/80 p-4 shadow-[var(--shadow-card)] backdrop-blur-sm">
          <div className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
            <div className="flex-1">
              <label htmlFor="flashcard-search" className="mb-2 block text-sm font-semibold text-[var(--color-text)]">
                Search flashcards
              </label>
              <div className="relative">
                <button
                  type="button"
                  onClick={focusSearch}
                  className="absolute left-2 top-1/2 -translate-y-1/2 rounded-full p-2 text-[var(--color-muted)] transition hover:bg-slate-100 hover:text-[var(--color-text)]"
                  aria-label="Focus search"
                >
                  <HiOutlineMagnifyingGlass className="h-5 w-5" aria-hidden="true" />
                </button>
                <input
                  ref={searchInputRef}
                  id="flashcard-search"
                  value={searchQuery}
                  onChange={(e) => {
                    setSearchQuery(e.target.value)
                    setIsFlipped(false)
                  }}
                  placeholder="Search by question or answer"
                  className="w-full rounded-2xl border border-slate-200 bg-slate-50/70 py-3 pl-14 pr-10 text-[var(--color-text)] outline-none transition placeholder:text-slate-400 focus:border-[var(--color-primary-start)] focus:bg-white focus:ring-2 focus:ring-[var(--color-primary-start)]/20"
                />
                {searchQuery && (
                  <button
                    type="button"
                    onClick={() => {
                      setSearchQuery('')
                      setIsFlipped(false)
                    }}
                    className="absolute right-3 top-1/2 -translate-y-1/2 rounded-full p-1 text-[var(--color-muted)] transition hover:bg-slate-100 hover:text-[var(--color-text)]"
                    aria-label="Clear search"
                  >
                    <HiOutlineXMark className="h-4 w-4" aria-hidden="true" />
                  </button>
                )}
              </div>
            </div>

            <div className="flex gap-2">
              <button
                type="button"
                onClick={openImportDialog}
                className="inline-flex items-center gap-2 rounded-2xl border border-slate-200 bg-white px-4 py-3 text-sm font-semibold text-[var(--color-text)] shadow-sm transition hover:-translate-y-0.5 hover:shadow-[var(--shadow-soft)]"
              >
                <HiOutlineArrowUpTray className="h-4 w-4" aria-hidden="true" />
                Import
              </button>
              <button
                type="button"
                onClick={handleExport}
                className="inline-flex items-center gap-2 rounded-2xl border border-slate-200 bg-white px-4 py-3 text-sm font-semibold text-[var(--color-text)] shadow-sm transition hover:-translate-y-0.5 hover:shadow-[var(--shadow-soft)]"
              >
                <HiOutlineArrowDownTray className="h-4 w-4" aria-hidden="true" />
                Export
              </button>
            </div>
          </div>
        </div>

        <div className="grid gap-3 sm:grid-cols-3">
          <div className="rounded-2xl border border-white/70 bg-white/80 p-4 shadow-[var(--shadow-card)] backdrop-blur-sm">
            <p className="text-xs font-semibold uppercase tracking-wide text-[var(--color-muted)]">Total cards</p>
            <p className="mt-1 text-2xl font-bold text-[var(--color-text)]">{totalCards}</p>
          </div>
          <div className="rounded-2xl border border-white/70 bg-white/80 p-4 shadow-[var(--shadow-card)] backdrop-blur-sm">
            <p className="text-xs font-semibold uppercase tracking-wide text-[var(--color-muted)]">Matches</p>
            <p className="mt-1 text-2xl font-bold text-[var(--color-text)]">{filteredCards.length}</p>
            <p className="text-sm text-[var(--color-muted)]">
              {searchQuery.trim() ? `for "${searchQuery.trim()}"` : 'All flashcards visible'}
            </p>
          </div>
          <div className="rounded-2xl border border-white/70 bg-white/80 p-4 shadow-[var(--shadow-card)] backdrop-blur-sm">
            <p className="text-xs font-semibold uppercase tracking-wide text-[var(--color-muted)]">Last updated</p>
            <p className="mt-1 text-2xl font-bold text-[var(--color-text)]">{latestUpdatedLabel}</p>
          </div>
        </div>

        <ProgressBar current={currentIndex} total={totalCards} />
        <FlashcardList cards={filteredCards} currentCardId={currentCard?.id ?? null} onSelectCard={handleSelectCard} />
        {searchQuery.trim() && filteredCards.length === 0 && (
          <div className="rounded-2xl border border-dashed border-slate-200 bg-white/70 px-4 py-5 text-sm text-[var(--color-muted)]">
            No flashcards matched your search. Clear the filter to view the full deck.
          </div>
        )}
      </div>

      {currentCard && (
        <Flashcard
          card={currentCard}
          isFlipped={isFlipped}
          onFlip={() => setIsFlipped((f) => !f)}
          onEdit={() => openEditModal(currentCard)}
          onDelete={() => setDeleteTarget(currentCard)}
          direction={direction}
        />
      )}

      <div className="mt-8 flex flex-col items-center gap-4 sm:mt-10">
        {!isFlipped && (
          <motion.button
            type="button"
            onClick={handleShowAnswer}
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            whileHover={{ scale: 1.02, y: -2 }}
            whileTap={{ scale: 0.97 }}
            className="gradient-primary inline-flex items-center gap-2 rounded-2xl px-8 py-4 text-base font-semibold text-white shadow-[var(--shadow-soft)] transition hover:brightness-105"
            aria-label="Show answer"
          >
            <HiOutlineEye className="h-5 w-5" aria-hidden="true" />
            Show Answer
          </motion.button>
        )}

        <div className="flex w-full max-w-md items-center gap-3">
          <motion.button
            type="button"
            onClick={handlePrevious}
            disabled={isFirst}
            whileTap={!isFirst ? { scale: 0.97 } : undefined}
            className="flex flex-1 items-center justify-center gap-1 rounded-2xl border border-slate-200 bg-white px-4 py-3.5 text-sm font-semibold text-[var(--color-text)] shadow-[var(--shadow-card)] transition hover:-translate-y-0.5 hover:shadow-[var(--shadow-soft)] disabled:cursor-not-allowed disabled:opacity-40 disabled:hover:translate-y-0 disabled:hover:shadow-[var(--shadow-card)]"
            aria-label="Previous card"
          >
            <HiChevronLeft className="h-5 w-5" aria-hidden="true" />
            Previous
          </motion.button>

          <motion.button
            type="button"
            onClick={handleNext}
            disabled={isLast}
            whileTap={!isLast ? { scale: 0.97 } : undefined}
            className="gradient-secondary flex flex-1 items-center justify-center gap-1 rounded-2xl px-4 py-3.5 text-sm font-semibold text-white shadow-[var(--shadow-soft)] transition hover:-translate-y-0.5 hover:brightness-105 disabled:cursor-not-allowed disabled:opacity-40 disabled:hover:translate-y-0"
            aria-label="Next card"
          >
            Next
            <HiChevronRight className="h-5 w-5" aria-hidden="true" />
          </motion.button>
        </div>
      </div>

      <FloatingAddButton onClick={openAddModal} />
      <input ref={fileInputRef} type="file" accept="application/json" className="hidden" onChange={handleImportClick} />

      <Modal
        isOpen={modalMode !== null}
        onClose={closeModal}
        title={modalMode === 'edit' ? 'Edit Flashcard' : 'Add Flashcard'}
      >
        <FlashcardForm
          key={editingCard?.id ?? 'new'}
          initialData={
            editingCard
              ? { question: editingCard.question, answer: editingCard.answer }
              : undefined
          }
          onSubmit={handleFormSubmit}
          onCancel={closeModal}
          submitLabel="Save"
        />
      </Modal>

      <ConfirmDialog
        isOpen={deleteTarget !== null}
        title="Delete this flashcard?"
        message="This action cannot be undone. The flashcard will be permanently removed from your deck."
        confirmLabel="Delete"
        onConfirm={handleConfirmDelete}
        onCancel={() => setDeleteTarget(null)}
      />
    </div>
  )
}
