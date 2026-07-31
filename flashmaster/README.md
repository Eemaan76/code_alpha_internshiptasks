# FlashMaster

A premium flashcard quiz application for efficient studying. Built with React, TypeScript, Tailwind CSS, and Framer Motion.

## Features

- Study flashcards with smooth flip animations
- Navigate between cards with Previous/Next controls
- Create, edit, and delete flashcards
- Cloud persistence via Firebase Firestore with optional local fallback when Firebase env vars are missing
- Responsive, accessible, premium UI
- Keyboard shortcuts (← → navigate, Space to reveal)

## Getting Started

```bash
npm install
npm run dev
```

Open [http://localhost:5173](http://localhost:5173) in your browser.

## Scripts

- `npm run dev` — Start development server
- `npm run build` — Build for production
- `npm run preview` — Preview production build

## Tech Stack

- React 19 + Vite
- TypeScript
- Tailwind CSS v4
- Framer Motion
- React Icons
- Firebase Auth, Firestore, and Storage

## Firebase Setup

1. Copy [.env.example](.env.example) to `.env`.
2. Paste your Firebase web app config values.
3. In Firebase Console, enable Anonymous Auth and Firestore.
4. Run `npm run dev`.

Required environment variables:

- `VITE_FIREBASE_API_KEY`
- `VITE_FIREBASE_AUTH_DOMAIN`
- `VITE_FIREBASE_PROJECT_ID`
- `VITE_FIREBASE_STORAGE_BUCKET`
- `VITE_FIREBASE_MESSAGING_SENDER_ID`
- `VITE_FIREBASE_APP_ID`

## Project Structure

```
src/
├── components/   # Reusable UI components
├── pages/        # Page components
├── context/      # React context providers
├── hooks/        # Custom hooks
├── utils/        # Utility functions
└── types/        # TypeScript types
```
