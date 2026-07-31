import { useEffect } from 'react'
import { useFlashcards } from '../context/FlashcardContext'

export function useKeyboardShortcuts(onShowAnswer: () => void, isAnswerVisible: boolean) {
  const { goNext, goPrevious, isFirst, isLast, totalCards } = useFlashcards()

  useEffect(() => {
    if (totalCards === 0) return

    const handleKeyDown = (e: KeyboardEvent) => {
      const target = e.target as HTMLElement
      if (target.tagName === 'INPUT' || target.tagName === 'TEXTAREA') return

      switch (e.key) {
        case 'ArrowRight':
          if (!isLast) goNext()
          break
        case 'ArrowLeft':
          if (!isFirst) goPrevious()
          break
        case ' ':
        case 'Enter':
          e.preventDefault()
          if (!isAnswerVisible) onShowAnswer()
          break
      }
    }

    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [goNext, goPrevious, isFirst, isLast, totalCards, onShowAnswer, isAnswerVisible])
}
