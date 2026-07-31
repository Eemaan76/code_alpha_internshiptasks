export interface Flashcard {
  id: string
  question: string
  answer: string
  createdAt: number
  updatedAt: number
}

export interface FlashcardFormData {
  question: string
  answer: string
}

export interface FlashcardDeckExport {
  version: 1
  exportedAt: number
  cards: Flashcard[]
}

export type ToastType = 'success' | 'error' | 'info'

export interface Toast {
  id: string
  message: string
  type: ToastType
}
