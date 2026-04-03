# Project Overview & PDR — Pok-API

## Project Summary

**Pok-API** is an iOS Pokedex application designed as a learning vehicle for modern reactive programming patterns. Built with UIKit, Combine, and Clean Architecture, it demonstrates production-grade practices for async/reactive data binding in Swift without external networking libraries.

**Target Audience:** iOS developers learning Combine framework, reactive patterns, and Clean Architecture principles.

## Functional Requirements

| Feature | Description | Status |
|---------|-------------|--------|
| **Pokemon List** | Paginated grid display (20 per page) with infinite scroll | Complete |
| **Pokemon Detail** | Full stats, abilities, evolution chain, official artwork | Complete |
| **Search** | Debounced, client-side filtering by Pokemon name (Combine pipeline) | Complete |
| **Type Filter** | Horizontal chip bar to filter by type (Fire, Water, etc.) | Complete |
| **Favorites** | Heart toggle to save/unsave favorites (UserDefaults persistence) | Complete |
| **Error & Empty States** | Network error handling with retry button, empty state fallbacks | Complete |

## Non-Functional Requirements

| Requirement | Specification |
|-------------|---|
| **Platform** | iOS 15.0+ (UIKit, no SwiftUI) |
| **Swift Version** | Swift 5.9+ / Xcode 15+ |
| **Dependencies** | Minimal: SnapKit (layout), Kingfisher (image caching) via SPM |
| **Networking** | Native URLSession + Combine, zero third-party networking libs |
| **Authentication** | None — PokeAPI is public, GET-only |
| **Offline Support** | Favorites persist locally; list requires network |
| **Performance** | Sub-200ms list load, smooth 60fps scrolling with pagination |
| **Code Coverage** | Domain layer unit tested; integration tests for UseCases |

## Architecture Layers

### Domain (Pure Swift, Testable)
- **Entities:** Pokemon, PokemonDetail, PokemonType, Stat, EvolutionChain
- **UseCases:** FetchPokemonListUseCase, FetchPokemonDetailUseCase, FetchEvolutionChainUseCase, SearchPokemonUseCase
- **Repositories (Protocols):** PokemonRepositoryProtocol, FavoritesRepositoryProtocol

### Data (Implementation)
- **APIClient:** URLSession wrapper with Combine publishers
- **DTOs:** PokemonListResponseDTO, PokemonDetailDTO, PokemonSpeciesDTO, EvolutionChainDTO
- **Repositories:** PokemonRepository (API), FavoritesRepository (UserDefaults)

### Presentation (UIKit)
- **ViewControllers:** PokemonListViewController, PokemonDetailViewController
- **ViewModels:** PokemonListViewModel, PokemonDetailViewModel (@Published bindings)
- **Views:** PokemonCell, DetailHeaderView, StatBarView, TypeBadgeView, ErrorStateView

### Application
- **DIContainer:** Dependency injection setup
- **AppDelegate, SceneDelegate:** Lifecycle management

## Success Criteria

- All 6 features working end-to-end
- No memory leaks (Combine retain cycles properly managed)
- Clean Architecture maintained (dependencies point inward only)
- Demonstrates key Combine patterns: dataTaskPublisher, map, tryMap, filter, debounce, CombineLatest, sink
- Codebase easily extensible for unit tests and new features

## Key Design Decisions

1. **URLSession + Combine** — Native, zero dependencies, ideal for learning reactive networking
2. **Kingfisher** — Only image library, supports Combine natively
3. **SnapKit** — Lightweight Auto Layout alternative, pure programmatic approach
4. **No heavy DI** — Simple constructor injection, YAGNI principle
5. **Feature-folder structure** — Each screen (List, Detail) self-contained

## Known Limitations & Future Work

- **No unit tests** — Domain layer architecture supports testing; implementation deferred for Phase 2
- **No UI tests** — Can be added with XCUITest framework
- **No offline caching** — Could add CoreData or NSCache for persistence
- **No SwiftUI** — Pure UIKit; migration possible as learning exercise
- **No dark mode** — Color scheme fixed to light; can add appearance API

## Metrics

- **Files:** 38 Swift files
- **Lines of Code:** ~2,054 LOC (excluding tests)
- **Commits:** ~20 milestones across 7 phases
- **App Size:** ~5MB (including frameworks)
- **Build Time:** ~15-20 seconds clean build
