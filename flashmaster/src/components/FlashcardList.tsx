import type { Flashcard } from '../types/flashcard'

interface FlashcardListProps {
  cards: Flashcard[]
  currentCardId?: string | null
  onSelectCard: (card: Flashcard) => void
}

export default function FlashcardList({ cards, currentCardId, onSelectCard }: FlashcardListProps) {

  if (cards.length === 0) return null

  return (
    <ul className="flex flex-wrap gap-2" aria-label="All flashcards">
      {cards.map((card, index) => (
        <li key={card.id}>
          <button
            type="button"
            onClick={() => onSelectCard(card)}
            className={`rounded-xl px-3 py-1.5 text-xs font-medium transition ${
              card.id === currentCardId
                ? 'gradient-primary text-white shadow-[var(--shadow-soft)]'
                : 'bg-white text-[var(--color-muted)] shadow-sm hover:text-[var(--color-text)]'
            }`}
            aria-current={card.id === currentCardId ? 'true' : undefined}
            aria-label={`Go to card ${index + 1}: ${card.question}`}
          >
            {index + 1}
          </button>
        </li>
      ))}
    </ul>
  )
}
