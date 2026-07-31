import type { Flashcard, FlashcardDeckExport } from '../types/flashcard'

const STORAGE_KEY = 'flashmaster-cards'

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null
}

function isFlashcard(value: unknown): value is Flashcard {
  return (
    isRecord(value) &&
    typeof value.id === 'string' &&
    typeof value.question === 'string' &&
    typeof value.answer === 'string' &&
    typeof value.createdAt === 'number' &&
    typeof value.updatedAt === 'number'
  )
}

function normalizeFlashcards(value: unknown): Flashcard[] {
  if (!Array.isArray(value)) return []

  return value.filter(isFlashcard).map((card) => ({
    ...card,
    question: card.question.trim(),
    answer: card.answer.trim(),
  }))
}

export function loadFlashcards(): Flashcard[] {
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    if (!raw) return []
    const parsed = JSON.parse(raw) as unknown
    return normalizeFlashcards(parsed)
  } catch {
    return []
  }
}

export function saveFlashcards(cards: Flashcard[]): void {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(cards))
}

export function parseImportedFlashcards(rawValue: unknown): Flashcard[] {
  if (Array.isArray(rawValue)) {
    return normalizeFlashcards(rawValue)
  }

  if (!isRecord(rawValue)) return []

  const exportPayload = rawValue as Partial<FlashcardDeckExport> & { cards?: unknown }
  return normalizeFlashcards(exportPayload.cards)
}

export function generateId(): string {
  return crypto.randomUUID()
}
