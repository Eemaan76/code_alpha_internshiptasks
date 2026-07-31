# FlashMaster Backend Design

This document describes a NestJS + MongoDB backend design for FlashMaster.

## Stack

- NestJS for API structure and modular code.
- MongoDB as the primary database.
- Mongoose or `@nestjs/mongoose` for schemas and models.
- JWT authentication with refresh tokens.
- Optional Redis for rate limiting, caching, and session/token support.

## NestJS Modules

- `AuthModule` for register/login/logout/refresh.
- `UsersModule` for profile and account management.
- `DecksModule` for deck CRUD.
- `CardsModule` for flashcard CRUD and ordering.
- `ReviewsModule` for study attempts and spaced repetition events.
- `TagsModule` for card tagging.
- `AnalyticsModule` for study stats and progress summaries.

## MongoDB Collections

### users

Recommended fields:

- `_id`
- `name`
- `email`
- `passwordHash`
- `avatarUrl`
- `role`
- `createdAt`
- `updatedAt`

Indexes:

- Unique index on `email`

### decks

Recommended fields:

- `_id`
- `userId`
- `title`
- `description`
- `visibility` with values like `private` or `public`
- `isArchived`
- `createdAt`
- `updatedAt`

Indexes:

- Compound index on `userId` and `updatedAt`

### cards

Recommended fields:

- `_id`
- `deckId`
- `userId`
- `question`
- `answer`
- `hint`
- `difficulty`
- `tags` as an array of tag ids or slugs
- `reviewCount`
- `correctCount`
- `wrongCount`
- `lastReviewedAt`
- `nextReviewAt`
- `createdAt`
- `updatedAt`

Indexes:

- Compound index on `deckId` and `updatedAt`
- Text index on `question` and `answer`
- Index on `nextReviewAt` for study queues

### reviewSessions

Recommended fields:

- `_id`
- `userId`
- `deckId`
- `startedAt`
- `endedAt`
- `totalCards`
- `correctAnswers`
- `durationMs`

### reviewEvents

Recommended fields:

- `_id`
- `userId`
- `deckId`
- `cardId`
- `reviewedAt`
- `result` with values like `again`, `hard`, `good`, `easy`
- `responseTimeMs`
- `scheduledFor`

### tags

Recommended fields:

- `_id`
- `userId`
- `name`
- `color`
- `createdAt`

## API Shape

Base routes:

- `POST /auth/register`
- `POST /auth/login`
- `POST /auth/refresh`
- `POST /auth/logout`
- `GET /me`
- `GET /decks`
- `POST /decks`
- `PATCH /decks/:id`
- `DELETE /decks/:id`
- `GET /decks/:id/cards`
- `POST /cards`
- `PATCH /cards/:id`
- `DELETE /cards/:id`
- `POST /reviews`
- `GET /analytics/overview`

## Notes For Spaced Repetition

- Keep `nextReviewAt` on each card.
- Update review counters after every attempt.
- Calculate due cards with a simple query on `nextReviewAt <= now`.
- Store full review history in `reviewEvents` so the algorithm can evolve later without losing data.

## Recommended NestJS Folder Structure

```text
src/
  auth/
  users/
  decks/
  cards/
  reviews/
  tags/
  analytics/
  common/
  database/
```

## Suggested Next Step

If you want, the next implementation step should be creating the NestJS backend scaffold and wiring the MongoDB schemas, DTOs, and controllers to match this design.