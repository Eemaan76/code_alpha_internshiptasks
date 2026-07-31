import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useRef,
  useMemo,
  useState,
  type ReactNode,
} from 'react'
import type { Flashcard, FlashcardFormData } from '../types/flashcard'
import { generateId, loadFlashcards, saveFlashcards } from '../utils/storage'
import { firebaseReady, ensureAnonymousUser } from '../lib/firebase'
import {
  createFlashcard,
  deleteFlashcard,
  fetchFlashcards,
  fetchLegacyFlashcards,
  replaceFlashcards,
  subscribeToFlashcards,
  updateFlashcard,
} from '../services/flashcardService'

interface FlashcardContextValue {
  cards: Flashcard[]
  currentIndex: number
  currentCard: Flashcard | null
  totalCards: number
  isFirst: boolean
  isLast: boolean
  addCard: (data: FlashcardFormData) => void
  updateCard: (id: string, data: FlashcardFormData) => void
  deleteCard: (id: string) => void
  importCards: (cards: Flashcard[]) => void
  goNext: () => void
  goPrevious: () => void
  setCurrentIndex: (index: number) => void
  isLoading: boolean
}

const FlashcardContext = createContext<FlashcardContextValue | null>(null)

export function FlashcardProvider({ children }: { children: ReactNode }) {
  const [cards, setCards] = useState<Flashcard[]>([])
  const [currentIndex, setCurrentIndex] = useState(0)
  const [isLoading, setIsLoading] = useState(true)
  const uidRef = useRef<string | null>(null)

  const persistCards = useCallback((nextCards: Flashcard[]) => {
    saveFlashcards(nextCards)
  }, [])

  useEffect(() => {
    let unsubscribe = () => {}
    let isMounted = true

    const withTimeout = async <T,>(promise: Promise<T>, label: string, timeoutMs = 4000) => {
      return await Promise.race([
        promise,
        new Promise<T>((_, reject) => {
          setTimeout(() => reject(new Error(`${label} timed out`)), timeoutMs)
        }),
      ])
    }

    async function initialize() {
      const cachedCards = loadFlashcards()

      setCards(cachedCards)
      setIsLoading(false)

      if (!firebaseReady) {
        return
      }

      try {
        const user = await withTimeout(ensureAnonymousUser(), 'Firebase auth')
        if (!isMounted || !user) return

        uidRef.current = user.uid

        const cloudCards = await withTimeout(fetchFlashcards(), 'Firestore read')

        if (!isMounted) return

        if (cloudCards.length > 0) {
          setCards(cloudCards)
          persistCards(cloudCards)
        } else {
          const legacyCards = await withTimeout(fetchLegacyFlashcards(user.uid), 'Legacy Firestore read')

          if (!isMounted) return

          if (legacyCards.length > 0) {
            setCards(legacyCards)
            persistCards(legacyCards)
            void replaceFlashcards(legacyCards).catch((error) => {
              console.error('Failed to migrate legacy flashcards into shared Firestore collection', error)
            })
          } else if (cachedCards.length > 0) {
            setCards(cachedCards)
            persistCards(cachedCards)
            void replaceFlashcards(cachedCards).catch((error) => {
              console.error('Failed to seed shared Firestore collection from cache', error)
            })
          } else {
            setCards([])
            persistCards([])
          }
        }

        unsubscribe = subscribeToFlashcards((nextCards) => {
          if (!isMounted) return
          setCards(nextCards)
          persistCards(nextCards)
          setIsLoading(false)
        }, (error) => {
          console.error('Cloud sync failed', error)
          if (!isMounted) return
          setIsLoading(false)
        })

        setIsLoading(false)
      } catch (error) {
        console.error('Failed to initialize cloud sync', error)
        if (isMounted && cachedCards.length > 0) {
          setCards(cachedCards)
          persistCards(cachedCards)
        }
        if (isMounted) {
          setIsLoading(false)
        }
      }
    }

    void initialize()

    return () => {
      isMounted = false
      unsubscribe()
    }
  }, [])

  useEffect(() => {
    if (cards.length === 0) {
      setCurrentIndex(0)
    } else if (currentIndex >= cards.length) {
      setCurrentIndex(cards.length - 1)
    }
  }, [cards.length, currentIndex])

  useEffect(() => {
    if (!isLoading) {
      persistCards(cards)
    }
  }, [cards, isLoading, persistCards])

  const addCard = useCallback((data: FlashcardFormData) => {
    const now = Date.now()
    const newCard: Flashcard = {
      id: generateId(),
      question: data.question.trim(),
      answer: data.answer.trim(),
      createdAt: now,
      updatedAt: now,
    }
    setCards((prev) => {
      const next = [...prev, newCard]
      persistCards(next)
      setCurrentIndex(next.length - 1)
      return next
    })

    if (firebaseReady) {
      void createFlashcard(data, newCard.id, now).catch((error) => {
        console.error('Failed to create flashcard in Firestore', error)
      })
    }
  }, [])

  const updateCard = useCallback((id: string, data: FlashcardFormData) => {
    setCards((prev) =>
      {
        const next = prev.map((card) =>
          card.id === id
            ? {
                ...card,
                question: data.question.trim(),
                answer: data.answer.trim(),
                updatedAt: Date.now(),
              }
            : card,
        )

        persistCards(next)
        return next
      },
    )

    if (firebaseReady) {
      void updateFlashcard(id, data).catch((error) => {
        console.error('Failed to update flashcard in Firestore', error)
      })
    }
  }, [])

  const importCards = useCallback((incomingCards: Flashcard[]) => {
    const normalizedCards = incomingCards.map((card) => ({
      ...card,
      question: card.question.trim(),
      answer: card.answer.trim(),
    }))

    setCards((prev) => {
      const next = new Map<string, Flashcard>()

      for (const card of prev) {
        next.set(card.id, card)
      }

      for (const card of normalizedCards) {
        next.set(card.id, card)
      }

      const mergedCards = Array.from(next.values())
      persistCards(mergedCards)
      return mergedCards
    })

    if (firebaseReady) {
      void replaceFlashcards(normalizedCards).catch((error) => {
        console.error('Failed to import flashcards into Firestore', error)
      })
    }
  }, [])

  const deleteCard = useCallback(
    (id: string) => {
      setCards((prev) => {
        const index = prev.findIndex((c) => c.id === id)
        const next = prev.filter((c) => c.id !== id)
        persistCards(next)
        if (next.length === 0) {
          setCurrentIndex(0)
        } else if (index <= currentIndex) {
          setCurrentIndex((i) => Math.max(0, Math.min(i, next.length - 1)))
        }
        return next
      })

      if (firebaseReady) {
        void deleteFlashcard(id).catch((error) => {
          console.error('Failed to delete flashcard from Firestore', error)
        })
      }
    },
    [currentIndex],
  )

  const goNext = useCallback(() => {
    setCurrentIndex((i) => Math.min(i + 1, cards.length - 1))
  }, [cards.length])

  const goPrevious = useCallback(() => {
    setCurrentIndex((i) => Math.max(i - 1, 0))
  }, [])

  const value = useMemo<FlashcardContextValue>(
    () => ({
      cards,
      currentIndex,
      currentCard: cards[currentIndex] ?? null,
      totalCards: cards.length,
      isFirst: currentIndex === 0,
      isLast: currentIndex === cards.length - 1,
      addCard,
      updateCard,
      deleteCard,
      importCards,
      goNext,
      goPrevious,
      setCurrentIndex,
      isLoading,
    }),
    [cards, currentIndex, addCard, updateCard, deleteCard, importCards, goNext, goPrevious, isLoading],
  )

  return <FlashcardContext.Provider value={value}>{children}</FlashcardContext.Provider>
}

export function useFlashcards() {
  const ctx = useContext(FlashcardContext)
  if (!ctx) throw new Error('useFlashcards must be used within FlashcardProvider')
  return ctx
}
