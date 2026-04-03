# Codebase Summary — Pok-API

38 Swift files organized by Clean Architecture layers.

## Application Layer (3 files)

| File | Purpose |
|------|---------|
| **AppDelegate.swift** | App lifecycle entry point, no-op handlers |
| **SceneDelegate.swift** | Window setup, UINavigationController root creation |
| **DIContainer.swift** | Lazy-loaded singleton DI container: APIClient, Repositories, UseCases |

## Domain Layer (10 files)

### Entities (5 files)
| File | Purpose |
|------|---------|
| **Pokemon.swift** | Lightweight list item: id, name, imageURL, types array |
| **PokemonDetail.swift** | Full detail: Pokemon + stats, abilities, height/weight, description, genus, evolutionChainID + computed formatted height/weight |
| **PokemonStat.swift** | Single stat: name, baseStat, effort |
| **PokemonType.swift** | Enum 18 types (normal → fairy) + color (UIColor hex) + usesDarkText bool |
| **EvolutionChain.swift** | Tree-like chain: id, name, imageURL, types, evolvesTo (recursive) |

### Use Cases (4 files)
| File | Purpose |
|------|---------|
| **FetchPokemonListUseCase.swift** | Query: offset, limit → [Pokemon] via repository |
| **FetchPokemonDetailUseCase.swift** | Query: id → PokemonDetail via repository |
| **FetchEvolutionChainUseCase.swift** | Query: id → EvolutionChain via repository |
| **SearchPokemonUseCase.swift** | Query: name/id string → [Pokemon] single match via repository |

### Protocols (2 files)
| File | Purpose |
|------|---------|
| **PokemonRepositoryProtocol.swift** | Contract: fetchPokemonList, fetchPokemonDetail, fetchEvolutionChain, searchPokemon |
| **FavoritesRepositoryProtocol.swift** | Contract: addFavorite, removeFavorite, isFavorite, getAllFavorites |

## Data Layer (12 files)

### Network (3 files)
| File | Purpose |
|------|---------|
| **APIClient.swift** | Generic Combine HTTP client: `request<T>(endpoint/url)` → AnyPublisher<T, APIError> with JSON decoding (snake_case conversion) |
| **APIEndpoint.swift** | Enum: pokemonList, pokemonDetail, pokemonSpecies, evolutionChain, type + baseURL + computed url property |
| **APIError.swift** | Enum: invalidURL, networkError, decodingError, notFound, serverError with localizedDescription |

### Repositories (2 files)
| File | Purpose |
|------|---------|
| **PokemonRepository.swift** | Implements PokemonRepositoryProtocol: maps DTOs to Entities, chains requests (detail + species), constructs imageURLs from sprites |
| **FavoritesRepository.swift** | Implements FavoritesRepositoryProtocol: UserDefaults persistence with key "pokemon_favorites" |

### DTOs (4 files)
| File | Purpose |
|------|---------|
| **PokemonListResponseDTO.swift** | API /pokemon response: results array of minimal NamedAPIResourceDTO (id, name, url) |
| **PokemonDetailDTO.swift** | API /pokemon/{id}: id, name, height, weight, types, stats, abilities, sprites, species ref |
| **PokemonSpeciesDTO.swift** | API /pokemon-species/{id}: description, genus, evolutionChainId ref |
| **EvolutionChainDTO.swift** | API /evolution-chain/{id}: chain node tree (species, evolvesTo recursive, details) |

### Codable Helpers (3 files)
| File | Purpose |
|------|---------|
| **NamedAPIResourceDTO.swift** | Common: name, url, decodes id from url |
| **PokemonSpritesDTO.swift** | Nested in detail: frontDefault, other.officialArtwork.frontDefault |
| **CodableExtensions.swift** | Shared decoding helpers (CodingKeys enums for snake_case fields) |

## Presentation Layer (13 files)

### Common (5 files)
| File | Purpose |
|------|---------|
| **BaseViewController.swift** | UIViewController subclass with cancellables Set for Combine cleanup |
| **UIColorHex.swift** | Extension: init(hex:) convenience initializer |
| **EmptyStateView.swift** | UIView: "No Pokemon found" message + icon, used in list when filtered to zero |
| **ErrorStateView.swift** | UIView: error message + retry button with closure callback |
| **TypeBadgeView.swift** | UIView: pill-shaped type label (color bg, centered text, 22pt height) |

### Pokemon List (4 files)
| File | Purpose |
|------|---------|
| **PokemonListViewController.swift** | Root screen: UICollectionView (2-col grid via SnapKit), search bar, type filter, refresh control |
| **PokemonListViewModel.swift** | State: pokemon[], filteredPokemon[], isLoading, searchText, selectedType + CombineLatest3 filter pipeline (debounce 300ms) + pagination (offset, pageSize=20, canLoadMore) |
| **PokemonCell.swift** | CollectionViewCell: image (top), name + ID (bottom), type badges row |
| **TypeFilterView.swift** | UIView: horizontal scroll of 18 type buttons, selection callback |

### Pokemon Detail (5 files)
| File | Purpose |
|------|---------|
| **PokemonDetailViewController.swift** | ScrollView container: header image, name/ID, tabs (About, Stats, Evolution), heart favorite button |
| **PokemonDetailViewModel.swift** | State: detail, evolutionChain, isLoading, isFavorite, error + loads both detail + evolution in parallel |
| **DetailHeaderView.swift** | UIView: 200x200 image (centered, official artwork), name title, ID subtitle, type color tint bg |
| **AboutView.swift** | UIView: height/weight/genus/description fields with labels + dividers |
| **StatsView.swift** | UIView: stat bars (label, value, bar with color, max=255) for 6 stats |
| **EvolutionChainView.swift** | UIView: horizontal scroll of evolution stages (80x100 cards, 60x60 image, arrows between) |

## File Naming Conventions

- **ViewController** suffix for UIViewController subclasses
- **ViewModel** suffix for MVVM state/logic holders
- **Cell** suffix for UICollectionViewCell/UITableViewCell
- **View** suffix for custom UIView components
- **DTO** suffix for Data Transfer Objects
- **UseCase** suffix for Domain use cases
- **Protocol** suffix for interfaces (explicit but optional)
- **Extension** files group category methods (rare, prefer inline)

## Import Organization

Each file imports only needed frameworks in this order:
1. UIKit (if Presentation)
2. Foundation/Combine
3. SnapKit (if layout)
4. Local modules

## Memory Management Patterns

- Use `[weak self]` in all Combine closures
- `.store(in: &cancellables)` for subscription lifetime
- DIContainer singleton holds strong refs to singletons (APIClient, Repositories)
- ViewModels captured weakly from ViewController init injection

## State Flow

User interaction → ViewController → ViewModel.action() → UseCase.execute() → Repository (Network/Local) → DTO mapping → Domain Entity → @Published → UI update via Combine pipeline
