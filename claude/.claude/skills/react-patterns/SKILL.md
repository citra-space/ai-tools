---
name: react-patterns
description: React frontend patterns. Use when creating components, hooks, pages, or feature modules. Keywords: react, component, hook, page, mui, tanstack, query.
allowed-tools: Bash, Read, Edit, Write, Glob, Grep, WebFetch, WebSearch, TodoWrite, NotebookEdit
---

# React Patterns

<!-- TODO: Replace all example paths, component names, and API calls with your
     project's actual structure. The patterns below assume React with TypeScript,
     MUI, and TanStack Query, but adapt to your UI library and data layer. -->

## When to Use
- Creating new React components
- Adding feature modules
- Working with TanStack Query
- Building pages

## Feature Module Structure

<!-- TODO: Replace `frontend/src/features/` with your actual feature directory. -->

Create in `frontend/src/features/<name>/`:

```
features/items/
├── components/
│   ├── ItemCard.tsx
│   └── ItemList.tsx
├── hooks/
│   ├── useItems.ts
│   └── useItemDetail.ts
├── api/
│   └── itemsApi.ts
├── types.ts
```

## Component Pattern

```tsx
import { Card, CardContent, Typography } from '@mui/material';

interface ItemCardProps {
  item: Item;
  onSelect: (id: string) => void;
}

export function ItemCard({ item, onSelect }: ItemCardProps) {
  return (
    <Card onClick={() => onSelect(item.id)}>
      <CardContent>
        <Typography variant="h6">{item.name}</Typography>
        <Typography color="text.secondary">{item.description}</Typography>
      </CardContent>
    </Card>
  );
}
```

## Query Hook Pattern

```tsx
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { itemsApi } from '../api/itemsApi';

export function useItems(params: ItemParams) {
  return useQuery({
    queryKey: ['items', params],
    queryFn: () => itemsApi.getAll(params),
  });
}

export function useCreateItem() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: itemsApi.create,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['items'] });
    },
  });
}
```

## API Client Pattern

```tsx
import axios from 'axios';

const api = axios.create({ baseURL: '/api' });

export const itemsApi = {
  getAll: (params: ItemParams) =>
    api.get<PaginatedResponse<Item>>('/items', { params })
      .then(res => res.data),

  getById: (id: string) =>
    api.get<Item>(`/items/${id}`)
      .then(res => res.data),

  create: (data: CreateItemRequest) =>
    api.post<Item>('/items', data)
      .then(res => res.data),
};
```

## Page Pattern

```tsx
import { useParams } from 'react-router-dom';
import { CircularProgress, Alert } from '@mui/material';
import { useItemDetail } from '../features/items/hooks/useItemDetail';

export function ItemDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { data, isLoading, error } = useItemDetail(id!);

  if (isLoading) return <CircularProgress />;
  if (error) return <Alert severity="error">{error.message}</Alert>;
  if (!data) return <Alert severity="warning">Not found</Alert>;

  return <ItemDetail item={data} />;
}
```

## useEffect Guidelines

Avoid `useEffect` unless it falls into one of these categories:
- **Syncing with external systems** (subscriptions, WebSocket connections, third-party library init)
- **Initial data loading** that genuinely needs to run once on mount (prefer TanStack Query for API calls)

When `useEffect` is necessary, extract it into a **custom hook** with a descriptive name (e.g., `useWebSocketConnection`, `useWindowResize`).

Do NOT use `useEffect` for:
- Fetching API data (use TanStack Query)
- Deriving/computing state from props or other state (compute inline or use `useMemo`)
- Responding to user events (use event handlers)
- Transforming data for rendering (compute during render)

## Anti-Patterns

- ❌ Storing API data in useState (use TanStack Query)
- ❌ Missing loading/error states
- ❌ Using `any` type
- ❌ Index as key in dynamic lists
- ❌ Giant monolithic components (split at ~150 lines)
- ❌ Using raw `useEffect` for data fetching, derived state, or event handling
- ❌ Inline `useEffect` that should be extracted to a custom hook
- ❌ Creating barrel `index.ts` files that re-export from other files (defeats code-splitting and lazy loading; import directly from source files)
