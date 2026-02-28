# Daraz-Style Product Listing — Flutter

A Flutter app that mimics a Daraz-style product listing screen with a collapsible header, sticky tab bar, and smooth scroll architecture.

**API:** [fakestoreapi.com](https://fakestoreapi.com) | **State:** flutter_bloc + freezed

---

## Run Instructions

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate freezed files
dart run build_runner build --delete-conflicting-outputs

# 3. Run
flutter run
```

**Login credentials** (Fakestore):
- Username: `mor_2314`
- Password: `83r5^_`

---

## Project Structure

```
lib/
├── core/
│   └── api_client.dart               # Dio singleton, base URL
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── models/user_model.dart
│   │   │   └── repositories/auth_repository.dart
│   │   └── presentation/
│   │       ├── bloc/                 # auth_bloc, auth_event, auth_state
│   │       └── screens/             # login_screen, profile_screen
│   └── product/
│       ├── data/
│       │   ├── models/product_model.dart
│       │   └── repositories/product_repository.dart
│       └── presentation/
│           ├── bloc/                 # product_bloc, product_event, product_state
│           ├── screens/home_page.dart
│           └── widgets/
│               ├── product_tab.dart
│               ├── product_card.dart
│               └── product_skeleton.dart
├── app.dart
└── main.dart
```

---

## 1. How Horizontal Swipe Was Implemented

`TabBarView` is used as the tab body. Flutter implements `TabBarView` internally using a `PageView`, which handles horizontal paging between tabs.

**No custom `GestureDetector` or `GestureRecognizer` was added.**

Flutter's gesture arena handles the disambiguation automatically:

- Drag classified as horizontal → handled by PageView → tab switches
- Drag classified as horizontal → handled by PageView → tab switches

This is resolved at the framework level before any widget sees the gesture, so there is no jitter or conflict. Manual gesture handling would be fragile and is not needed.

---

## 2. Who Owns the Vertical Scroll and Why

**Owner: `NestedScrollView`**

`NestedScrollView` is the single vertical scroll owner. It coordinates two scroll phases through a shared `NestedScrollController`:

- **Phase 1 — Header collapse:** The `SliverAppBar` (banner + search bar) scrolls away.
- **Phase 2 — List scroll:** Once the header is fully collapsed, the inner `CustomScrollView` inside each `ProductTab` takes over via `NestedScrollController` delegation.

The sticky `TabBar` sits between the two phases inside `SliverPersistentHeader(pinned: true)`, which keeps it anchored at the top once the `AppBar` scrolls past.

**Why not one `ScrollController` per tab?**
That would create three independent scroll surfaces. Pull-to-refresh would only work on one, the header collapse would not coordinate with list scrolling, and gestures could conflict. `NestedScrollView` was designed specifically for this coordination.

**Why `SliverList` inside `CustomScrollView` instead of `shrinkWrap: true`?**
`shrinkWrap: true` forces Flutter to measure the full list height on every build — O(n) cost. `SliverList` is lazy and only builds items near the viewport — O(visible items). Using `CustomScrollView(primary: true)` connects the inner list to `NestedScrollView`'s coordination chain automatically, with no need for `NeverScrollableScrollPhysics`.

---

## 3. Trade-offs and Limitations

| Area | Limitation | Production Fix |
|---|---|---|
| **Shared outer scroll** | Header collapse offset is global across all tabs — by design in `NestedScrollView` | Per-tab independent headers require replacing `NestedScrollView` with independent `CustomScrollView`s — significantly more complex |
| **Memory** | `wantKeepAlive: true` keeps all 3 tab subtrees in memory simultaneously | Negligible for 3 tabs. For 10+ tabs, use on-demand disposal |
| **Client-side filtering** | Fakestore has no server-side category filter — all tabs share one `ProductBloc` fetch | Fetch per-category with separate `ProductBloc` instances or query params |
| **Refresh error UX** | Pull-to-refresh failure shows a `SnackBar`; stale list stays visible | A banner pinned at the top of the list would be more prominent |

---

## ProductBloc States

| State | When | UI |
|---|---|---|
| `initial` | App launched | Empty screen |
| `loading` | First load or retry | Skeleton list |
| `loaded(products)` | Fetch succeeded | Product list |
| `error(message)` | First load failed | Error screen + Retry |
| `refreshError(products, message)` | Pull-to-refresh failed | Stale list + SnackBar |