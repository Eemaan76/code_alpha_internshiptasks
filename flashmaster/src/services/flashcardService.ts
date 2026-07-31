import {
  collection,
  deleteDoc,
  doc,
  getDocs,
  onSnapshot,
  orderBy,
  query,
  setDoc,
  writeBatch,
} from 'firebase/firestore'
import { db } from '../lib/firebase'
import type { Flashcard, FlashcardFormData } from '../types/flashcard'

const FLASHCARDS_COLLECTION = 'flashcards'
const LEGACY_USER_COLLECTION = 'users'

function getFlashcardCollection() {
  if (!db) {
    throw new Error('Firebase is not configured')
  }

  return collection(db, FLASHCARDS_COLLECTION)
}

function getLegacyFlashcardCollection(uid: string) {
  if (!db) {
    throw new Error('Firebase is not configured')
  }

  return collection(db, LEGACY_USER_COLLECTION, uid, FLASHCARDS_COLLECTION)
}

function normalizeFlashcard(card: Flashcard): Flashcard {
  return {
    ...card,
    question: card.question.trim(),
    answer: card.answer.trim(),
  }
}

function toFlashcard(documentData: Record<string, unknown>, id: string): Flashcard | null {
  const { question, answer, createdAt, updatedAt } = documentData

  if (
    typeof question !== 'string' ||
    typeof answer !== 'string' ||
    typeof createdAt !== 'number' ||
    typeof updatedAt !== 'number'
  ) {
    return null
  }

  return {
    id,
    question: question.trim(),
    answer: answer.trim(),
    createdAt,
    updatedAt,
  }
}

export function subscribeToFlashcards(onChange: (cards: Flashcard[]) => void, onError?: (error: Error) => void) {
  if (!db) {
    throw new Error('Firebase is not configured')
  }

  const cardsQuery = query(getFlashcardCollection(), orderBy('createdAt', 'asc'))

  return onSnapshot(cardsQuery, (snapshot) => {
    const nextCards = snapshot.docs
      .map((documentSnapshot) => toFlashcard(documentSnapshot.data() as Record<string, unknown>, documentSnapshot.id))
      .filter((card): card is Flashcard => card !== null)

    onChange(nextCards)
  }, (error) => {
    onError?.(error)
  })
}

export async function fetchFlashcards() {
  if (!db) {
    throw new Error('Firebase is not configured')
  }

  const cardsQuery = query(getFlashcardCollection(), orderBy('createdAt', 'asc'))
  const snapshot = await getDocs(cardsQuery)

  return snapshot.docs
    .map((documentSnapshot) => toFlashcard(documentSnapshot.data() as Record<string, unknown>, documentSnapshot.id))
    .filter((card): card is Flashcard => card !== null)
}

export async function fetchLegacyFlashcards(uid: string) {
  if (!db) {
    throw new Error('Firebase is not configured')
  }

  const cardsQuery = query(getLegacyFlashcardCollection(uid), orderBy('createdAt', 'asc'))
  const snapshot = await getDocs(cardsQuery)

  return snapshot.docs
    .map((documentSnapshot) => toFlashcard(documentSnapshot.data() as Record<string, unknown>, documentSnapshot.id))
    .filter((card): card is Flashcard => card !== null)
}

export async function createFlashcard(data: FlashcardFormData, id: string, createdAt: number) {
  if (!db) {
    throw new Error('Firebase is not configured')
  }

  const card = normalizeFlashcard({
    id,
    question: data.question,
    answer: data.answer,
    createdAt,
    updatedAt: createdAt,
  })

  await setDoc(doc(getFlashcardCollection(), id), card)
}

export async function updateFlashcard(id: string, data: FlashcardFormData) {
  if (!db) {
    throw new Error('Firebase is not configured')
  }

  await setDoc(
    doc(getFlashcardCollection(), id),
    {
      question: data.question.trim(),
      answer: data.answer.trim(),
      updatedAt: Date.now(),
    },
    { merge: true },
  )
}

export async function deleteFlashcard(id: string) {
  if (!db) {
    throw new Error('Firebase is not configured')
  }

  await deleteDoc(doc(getFlashcardCollection(), id))
}

export async function replaceFlashcards(cards: Flashcard[]) {
  if (!db) {
    throw new Error('Firebase is not configured')
  }

  const batch = writeBatch(db)
  const collectionRef = getFlashcardCollection()

  for (const card of cards) {
    batch.set(doc(collectionRef, card.id), normalizeFlashcard(card))
  }

  await batch.commit()
}