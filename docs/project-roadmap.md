# Project Roadmap — Pok-API

Development phases from initial setup to feature completeness and future enhancements.

## Phase Overview

| Phase | Title | Status | Progress |
|-------|-------|--------|----------|
| 1 | Project Setup & DI Container | Complete | 100% |
| 2 | Domain Layer (Entities, UseCases, Protocols) | Complete | 100% |
| 3 | Data Layer (APIClient, DTOs, Repositories) | Complete | 100% |
| 4 | Pokemon List Screen (Grid, Pagination) | Complete | 100% |
| 5 | Pokemon Detail Screen (Stats, Evolution Chain) | Complete | 100% |
| 6 | Search & Type Filter | Complete | 100% |
| 7 | Favorites & Polish (Error States, Retry) | Complete | 100% |
| 8 | Unit Tests & Integration Tests | Planned | 0% |
| 9 | Performance Optimization & Caching | Planned | 0% |
| 10 | SwiftUI Migration (Future) | Backlog | 0% |

## Completed Phases

### Phase 1: Project Setup & DI Container ✓
- Xcode project structure (MVVM + Clean Architecture)
- Swift Package Manager dependencies (SnapKit, Kingfisher)
- DIContainer for dependency injection
- App lifecycle (AppDelegate, SceneDelegate)

### Phase 2: Domain Layer ✓
- Entities: Pokemon, PokemonDetail, PokemonType, PokemonStat, EvolutionChain
- UseCases: FetchPokemonListUseCase, FetchPokemonDetailUseCase, FetchEvolutionChainUseCase, SearchPokemonUseCase
- Repository Protocols: PokemonRepositoryProtocol, FavoritesRepositoryProtocol

### Phase 3: Data Layer ✓
- APIClient with Combine publishers (dataTaskPublisher)
- APIEndpoint enum (.pokemonList, .pokemonDetail, .species, .evolutionChain)
- APIError enum with user-friendly messages
- DTOs: PokemonListResponseDTO, PokemonDetailDTO, PokemonSpeciesDTO, EvolutionChainDTO
- PokemonRepository (PokeAPI integration)
- FavoritesRepository (UserDefaults backend)

### Phase 4: Pokemon List Screen ✓
- PokemonListViewController (UICollectionViewController, 2-column grid)
- PokemonListViewModel with @Published properties
- PokemonCell (image, name, ID, type badges)
- Pagination: infinite scroll with offset/limit
- Loading indicator during fetch

### Phase 5: Pokemon Detail Screen ✓
- PokemonDetailViewController
- PokemonDetailViewModel
- DetailHeaderView (artwork, name, ID, type badge)
- StatsView (stat bars with type-colored fills)
- AbilitiesView (list of abilities)
- EvolutionChainView (horizontal scroll of evolution stages)

### Phase 6: Search & Type Filter ✓
- Search bar (UISearchBar, debounced with Combine)
- Type filter chips (horizontal scroll, client-side filtering)
- Combined pipeline: search + filter = filtered list
- No server-side search; all local filtering in ViewModel

### Phase 7: Favorites & Polish ✓
- Heart button on detail screen
- UserDefaults persistence (favorites list)
- Error state UI with retry button
- Empty state (no Pokemon found after filter)
- Loading skeleton (optional spinner)

## Planned Phases (Future)

### Phase 8: Unit Tests & Integration Tests
- Domain layer unit tests (UseCase logic)
- Mocked repository for testing
- Network error simulation tests
- ViewModel binding tests
- Integration tests for APIClient + Repository flow

### Phase 9: Performance Optimization & Caching
- NSCache for Pokemon details (avoid refetch on navigation back)
- Image caching strategy (Kingfisher already handles HTTP cache)
- List response caching (fetch once per session)
- Memory profiling & leak detection
- Prefetch hints on collection view scroll

### Phase 10: SwiftUI Migration (Backlog)
- Rewrite list and detail screens in SwiftUI
- Leverage @State, @EnvironmentObject, @ObservedObject
- Share ViewModel logic (no Combine changes needed)
- Gradual migration (keep older UIKit screens during transition)

## Milestones

| Date | Milestone | Phases |
|------|-----------|--------|
| Week 1 | Foundation ready | 1–3 |
| Week 2 | Core features ship | 4–7 |
| Week 3 | Test suite & optimization | 8–9 |
| Future | Modern UI (SwiftUI) | 10 |

## Key Metrics (Current State)

- **Files:** 38 Swift files
- **Lines of Code:** ~2,054 LOC (excluding tests)
- **Feature Completeness:** 7/10 (core app done, tests & optimization pending)
- **Architecture Score:** Clean Architecture fully implemented
- **Combine Patterns:** 8+ demonstrated (dataTaskPublisher, map, debounce, CombineLatest, sink, etc.)
