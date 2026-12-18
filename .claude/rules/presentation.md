---
paths:
  - "lib/features/**/presentation/**"
  - "lib/app/**"
  - "lib/core/layouts/**"
---

# Presentation layer rules

## Legacy vs new

- Most existing pages and widgets, and everything in `lib/app/navigation/**`, are a **mock-data prototype**. Use them as visual references for layout and copy. **Don't extend or refactor them.** Build replacements fresh, following the rules below.
- The live app shell is `core/layouts/main_app_layout.dart` driven by `app/routes/app_router.dart`. `MainAppNavigator` is dead code.
- **`lib/app/themes/**` and `core/layouts/main_app_layout.dart` are read-only.** Don't edit or reformat them (exceptions: 2026-12-10, the amount colors in `AppColors` and the `AmountColors` extension in `app_themes.dart`; 2026-12-11, the app bar title weight (w700), the navigation bar and FAB colors in `AppComponents`, and the light-blue brand palette in `AppColors`: `primary` #5DBFF8, `onPrimary`, `primaryDark`, `primaryLight`, hover/focus shades, and the Net Worth card's `netWorthGradientCenter`/`netWorthGradientEdge`). Approved exceptions (2026-12-11): the layout's `drawer` param and its localized titles/FAB tooltip. Approved exceptions (2026-12-10): per-tab app bar actions go through `MainAppLayout.actionsFor` (set in `app_router.dart`), and the layout owns the shared FAB and the navigation bar label overflow (see Shell, FAB and navigation).

## Routing (`go_router`)

- Register every screen in `app_router.dart` with a `name` (kebab-case, e.g. `edit-account`) and navigate by name (`context.goNamed`/`pushNamed`) with `pathParameters` for ids.
- Top-level tabs are `StatefulShellBranch`es. Full-screen create/detail/edit routes set `parentNavigatorKey: _rootNavigatorKey` so they cover the bottom nav.
- Pass ids through the route, not whole entities. The destination screen loads the entity through a provider. When a widget takes the entity (e.g. `AccountForm(Account?)`), the route builds a small loader (`EditAccountLoader(accountId:)`) that watches `accountProvider(id)` and renders through `AsyncEntityScaffold`, which handles the loading, not-found and error screens.
- The router is `routerProvider` (a Riverpod `Provider<GoRouter>`), watched in `app.dart`. Auth redirects come from `authControllerProvider`, bridged to go_router by a `ValueNotifier` used as `refreshListenable`, so the router is never rebuilt. Signed-out paths are listed in `_authPaths`. Add new signed-out routes there. Routes open in both states (the Privacy Policy, linked from sign-up and the drawer) go in `_publicPaths`. While the session is expired the user stays signed in, and only `_reauthPaths` (`/login`, `/verify`) of the auth routes stay open.
- Screens that are shell-branch roots (`HomeScreen`, `AccountsScreen`, `PlanScreen`, `TransactionsScreen`) are **bodies only**: `MainAppLayout` supplies the app bar, the bottom nav and the FAB. Don't wrap them in a nested `Scaffold` or give them their own FAB. Full-screen routes (top-level, or with `parentNavigatorKey: _rootNavigatorKey`) bring their own `Scaffold` + `AppBar`.
- Unbuilt screens use `PlaceholderView` (tab bodies) or `PlaceholderScaffold` (full-screen routes).

## Localization (2026-12-11)

- **No hardcoded user-visible text** in new or changed screens. Add the key to `lib/l10n/app_en.arb` (with `@key` placeholders) and its Filipino to `app_fil.arb`, run `flutter gen-l10n`, then use `context.l10n.key`. Leave a Filipino translation out when unsure (English shows; it's listed in `untranslated_fil.json`) and tell the user.
- Enum labels: `x.l10nLabel(context)` from `lib/l10n/enum_labels.dart`, never the domain `.label`. Errors: `appErrorMessage(context, error)`; give new `AppException`s an `AppErrorCode`. Ordinals: `ordinal(context, n)` (`lib/l10n/formatters.dart`).
- Pass amounts and numbers that aren't plurals as `String` placeholders; plurals take `int`. Filipino plurals: only `other{…}`.
- `DateFormat` follows `Intl.defaultLocale`, set from the language preference in `app.dart`.
- Helpers that need text take a `BuildContext` (or `AppLocalizations`), and lists of labels are built in `build`, not in `static const` fields.

## Drawer

- `AppDrawer` (`lib/app/drawer/app_drawer.dart`) is passed to `MainAppLayout(drawer:)`: FUNDSY logo (Fascinate, `headlineLarge`, `context.accent`), a divider, Account (`/profile`), Preferences (`/preferences`), Security (`/security`), Privacy Policy (`/privacy-policy`), then a divider and Log out at the bottom (confirmation dialog). Items close the drawer and `pushNamed`; Log out asks over the open drawer (closing it first disposes the drawer's `ref` before the dialog returns, which silently broke logging out). The drawer has **no corner radius** (`shape: const RoundedRectangleBorder()`).

## Shell, FAB and navigation

- **Every tab shows the same FAB**, defined once in `MainAppLayout`: it always opens `/transactions/new` (`context.pushNamed('new-transaction')`) and sits **inside** the navigation bar's center slot, in line with the destinations (user request 2026-12-11; it's no longer the Scaffold's docked FAB). That slot isn't a destination, so bar slots ≠ branch indexes (`_slotOf` / `_gapSlot`). Tab lists need enough bottom padding (~64–96) to clear it.
- **Navigation destination labels end with an ellipsis** (`TextOverflow.ellipsis`) instead of wrapping. It's applied in `MainAppLayout` by overriding `NavigationBarTheme.labelTextStyle` locally, since the theme files are frozen.
- **Tablets (600 logical px wide or more, user 2026-12-13):** the router's shell builder uses `ResponsiveLayoutBuilder` to show `TabletAppLayout` instead of `MainAppLayout`: the navigation moves to a `NavigationRail` on the left (colors and label styles read from `NavigationBarTheme`, since the theme has no rail theme) with the add-transaction FAB at its top. `MainAppLayout` is unchanged and still the phone shell; keep the two in step (titles, icons, actions, FAB) when either changes.
- **Responsive content:** `core/widgets/responsive_layout.dart` has `ResponsiveLayoutBuilder` (`phone`/`tablet` builders, or `.sized(builder: (context, size) …)`; decides from the width it is given), `Breakpoints`, `context.isTablet`, and `ResponsiveCenter` (caps and centers content, no-op on phones). Wrap a full-screen route's `body` and bottom button bar in `ResponsiveCenter` (default `ContentWidth.page`, 720; auth screens `ContentWidth.auth`, 480), never the whole Scaffold, so the app bar stays full width. The Transactions tab is capped at `ContentWidth.tab` (840) in `app_router.dart`. The receipt camera stays full width.
- **Two columns from 840 wide** (`Breakpoints.twoPane`; user, 2026-12-13): use `TwoPaneLayout` (`single` / `start` / `end` builders, only the shown layout is built) or, for a page of slivers, `TwoPaneScrollView` (`start` / `end` slivers, `onRefresh`), both in `core/widgets/two_pane_layout.dart`. The summary (cards, charts, a detail's header and actions) goes on the left, the list on the right; each column scrolls on its own and keeps `AppSpacing.pagePadding`, with a thin `context.outline` divider between them, capped together at `ContentWidth.wide` (1200). They replace the screen's own `ResponsiveCenter`. Don't use two columns for forms, settings lists, chat or other single-flow screens.

## Category form type lock

- `CategoryForm` disables the other type only when `lockType` is true (`/categories/new?type=expense&lockType=true`). Nothing sets it since the Plan tab's Budgets list got "Add budget" (2026-12-18). The Categories screen's add button passes just `type` (to preselect the tab's type) and **never blocks** the other type.

## Detail screens (`:id` routes)

- Square action buttons go in a **`SquareActionBar`** (`core/widgets/square_action.dart`): actions are spread evenly when they fit and **scroll horizontally** when they don't, so small screens never overflow. Use `SquareActionButton`, or `SquareActionBody` as the child of another tappable widget (e.g. a `PopupMenuButton`). Every action has the same width and a **one-line label with an ellipsis**; the tooltip shows the full text. Don't build private square-action widgets per screen.

## Design rules (decided by the user 2026-12-10)

Apply these to every new or changed screen, not only the ones named. They're implemented in `core/widgets/app_design.dart` (`AppSpacing`, the `AppText` style getters, `SectionTitle`, `AppSection`, `AppTextButton`/`AppTextButtonLabel`, `CardTitle`, `CardLabel`, `ListItemCard` + `ListItemTrailing`, `HeroFigure`, `DetailAppBarTitle`, `TintedIcon`, `RetryMessage`), `core/widgets/track_bar.dart` (`TrackBar`, `TrackColors`) and `core/widgets/amount_text.dart` (`AmountText`). Use those widgets instead of re-deriving sizes.

- **Page padding: 24** on every page (`AppSpacing.pagePadding`; tab bodies use `AppSpacing.tabListPadding`, which adds 96 at the bottom for the FAB).
- **Lists:** 24 between sections, 16 between a section title and its list, 8 between list items. E.g. on `/accounts`, the Net Worth card, "Add account", On-budget and Excluded on budget are each a section. `AppSection` does the 16/8; put sections 24 apart (`spaced(children, AppSpacing.section)`).
- **Typography** (updated by the user 2026-12-11; the role getters are in `AppText`, `core/widgets/app_design.dart`):
  - App bar title: `titleMedium` (20), w700 (theme, `AppComponents`).
  - Navigation bar label: `labelLarge` (12), w300 (theme, `AppComponents`).
  - Text button: `bodyLarge` (16), w500 (`context.textButtonStyle`), for **every** `TextButton` (Try again, Clear filters, dialog actions, See more…).
  - Heading: `bodyLarge` (16), w700 (`context.headingStyle`): detail app bar names, empty-state titles.
  - Section title: `bodyLarge` (16), w700, ALL CAPS (`SectionTitle`).
  - Card heading / important detail (also radio cards): `bodyMedium` (14), w700 (`CardTitle`, `context.cardTitleStyle`).
  - Card label (also radio cards): `bodySmall` (12), w300, muted (`CardLabel`, `context.cardLabelStyle`).
  - Default text: 12px regular (`context.bodyText`).
- **Text buttons** (Add category, Add account, Filter, Sort…): 20px icon, 16px medium label (`AppTextButton`).
- **Section titles** (On-budget, Today, Transactions…): ALL CAPS, 16px bold (`SectionTitle`).
- **Cards:** 24 radius, 16 padding on all sides (`AppCard` defaults; use `ListItemCard` for list rows).
- **Card titles and important details** (names, descriptions, amounts, radio card titles): 14px bold, one line, ellipsis (`CardTitle`, `context.cardTitleStyle`). **12px regular is the default size** for any text without another role (`context.bodyText`).
- **Card labels / subheadings** (under card titles, and descriptions in radio cards): 12px light (w300), muted, ellipsis (`CardLabel`, `context.cardLabelStyle`).
- **Card icons:** 40×40 with a 10px radius (`CategoryIcon` default, `TintedIcon`). 8 between icon and title; 0 between title and label.
- **Transaction cards:** the amount and the date sit on the right, end-aligned, and are **never** ellipsized; the title/label take the remaining space (`ListItemTrailing`).
- **Track bars:** one design everywhere, the Plan bar (`TrackBar`: 10px rounded track in `context.outline`, filled in `TrackColors.remaining` green or `TrackColors.overspent` red). Credit cards fill up like a bottle: the bar is the **used** share of the limit in red, rising with purchases and dropping with payments (2026-12-11); loan payments and goal contributions show progress in green.
- **Date stepper:** three-letter month (`Dec 2026`), 16px text, 8 between the month and each chevron (`MonthStepper`).
- **Money amounts:** the decimal part is 75% of the amount's font size (`AmountText` does it by default; don't pass a different `fractionStyle`; the Net Worth card's only change is a gray color at the same 75%). Amounts inside sentences/labels stay plain text.
- **Amount colors** (decided 2026-12-10): credited amounts (money in, `+`) are green `context.creditColor`, debited amounts (money out, `-`) red `context.debitColor`, and a transfer shown as one amount (Transactions tab, transaction details, upcoming) the brand blue `context.transferColor` (`AppColors.primaryDark` in light mode, since the light blue is too faint on white; `AppColors.primary` in dark mode). In an account's own list a transfer leg is a credit or a debit. The colors come from the `AmountColors` theme extension; `TrackColors` reuses the same green and red.
- **Net Worth card** (top of `/accounts`; kept in its original design by the user 2026-12-11, not the light-blue brand): radial gradient `AppColors.netWorthGradientCenter` #857BD5 → `netWorthGradientEdge` #1C0F8A, white amounts, light-gray (`AppColors.onDarkSurface`) labels and decimals, Assets/Liabilities pills in 24% white with a soft 10% black shadow. "Net Worth" `bodyLarge` 16 w300, 4 gap, amount `headlineLarge` 32 w700 (decimals 75%); 32 gap; pills (amount `bodyLarge` 16 w700, label `labelLarge` 12 w300, 4 gap); padding `EdgeInsets.fromLTRB(24, 32, 24, 24)`.
- **Detail screens:** app bar = `DetailAppBarTitle` (40px icon, 16px bold heading, 12px light subheading); hero figure = `HeroFigure` (16px muted label, 4 gap, 32px bold amount); figures under it use `StatRow(large: true)` (12px label, 16px amount); sections 24 apart.
- **Money bag** (Plan): a single compact card row (money-bag `TintedIcon`, "Money Bag" label (capitalized, not all caps; `labelLarge` 12 w300) over a `bodyLarge` 16 w700 amount, compact Fund button with a chevron) so the Budgets/Goals lists keep most of the screen.
- **Brand color = light blue** (redesign by the user 2026-12-11): `AppColors.primary` is #5DBFF8 and the old navy #1C0F8A is gone everywhere. Same-hue palette (my picks, contrast-checked):
  - `primary` #5DBFF8: fills, borders, indicators, spinners, cursors, tints (`context.accent`, both themes).
  - `onPrimary` #03334E (deep blue): text and icons on a light-blue fill (`context.onAccent`); white is only 2:1 on it.
  - `primaryDark` #0769A1: the brand color as **text or icons on light surfaces** (5.6:1); `context.accentForeground` = `primaryDark` in light mode, `primary` in dark mode. Use it for links, text buttons, tab labels, outlined buttons, radio icons, tinted-icon glyphs.
  - `primaryLight` #D8F0FD: soft brand backgrounds (light-mode nav indicator).
- **Navigation bar** (theme, `AppComponents`, user-approved): light mode = `primaryLight` indicator (lighter than the icon), light-blue selected icon, `primaryDark` selected label so it's readable; dark mode = light blue at 20% indicator with light-blue icon and label.
- **Primary buttons and selected segments** (`AppButton`, the money bag's Fund, the transaction type and category type segmented buttons, the report W/M/Y selector, the transaction form's active Repeat button): `context.primaryButton` / `onPrimaryButton` (= `accent` / `onAccent`: light blue / deep blue). The FAB uses the same colors through `AppComponents`. **Disabled** filled buttons use `context.disabledButton` / `onDisabledButton` (onSurface at 12% / 38%), so they don't look tappable; `AppButton` keeps the brand colors only while loading.
- **Date, date-range and time pickers:** pass `builder: (context, child) => context.pickerTheme(child)` to every `showDatePicker` / `showDateRangePicker` / `showTimePicker`; it applies the brand blues (OK/Cancel in `accentForeground`).
- `TintedIcon` / `SquareActionBody` without a color: light-blue tint (15%) behind an `accentForeground` glyph. Category/account icons on dark custom colors use a white (`AppColors.surface`) glyph.
- **Empty states:** every empty list (accounts, categories, transactions, budgets, Home's Upcoming…) uses `PlaceholderView`: a centered icon, a heading and a muted description. No cards for empty states.
- **Detail actions:** every detail screen's actions (transactions, scheduled transactions, accounts, goals, budgets) are square buttons in a `SquareActionBar` under the content, never full-width bottom buttons.
- **Form fields:** the leading icon sits at the **top-left** of every text box, dropdown, date/picker field and radio card (beside the first line), not vertically centered. Text fields use `LeadingIconField` + `prefixIcon: leadingIconSlot` (`core/widgets/app_text_field.dart`; `fieldDecoration(icon:)` reserves the slot, so wrap the field in `LeadingIconField` with the same icon). Radio cards and similar rows use `CrossAxisAlignment.start`.
- **No borders on form widgets** (user, 2026-12-11): text fields, dropdowns, picker fields, radio cards, switch rows, segmented buttons and the icon/color pickers are filled with `context.fieldFill` (light: the scaffold gray at HSL lightness 0.93; dark: `surface`) and have no border. The **focused** outline (accent, 1.5) and the error outlines stay. Only `OutlinedButton`s keep a border (and the color swatch's small ring).
- **Radio cards have no radio indicator:** the selected card is highlighted with `context.selectedFieldFill` (accent blended over `fieldFill`). Square choices in a row (Preferences theme) use `SquareRadioCard` (`account_form_fields.dart`). Preferences language is a `LabeledDropdown`, like currency.
- **Text fields unfocus when tapping outside them:** pass `onTapOutside: unfocusOnTapOutside` to every `TextField`/`TextFormField` (`AppTextField` already does).
- **Segmented buttons:** labels are one line with an ellipsis.

## State (Riverpod)

- Use `flutter_riverpod` for all app state. Wire dependencies as providers: `AppDatabase` → `XLocalDatasource` → `XRepository` (typed as the domain interface) → use cases. Screens use `Notifier`/`AsyncNotifier` and `ConsumerWidget`/`ConsumerStatefulWidget`.
- Put providers in `features/<x>/presentation/providers/`. Widgets call use cases via providers, never datasources or repositories directly, and never SQL.
- Repository providers that need the currency are `FutureProvider<XRepository>` awaiting `currencyProvider.future` (e.g. `accountRepositoryProvider`, `transactionRepositoryProvider`). Ones that don't stay plain `Provider` (`categoryRepositoryProvider`). Single entities by id use `FutureProvider.autoDispose.family<X?, String>` calling the `GetX` use case. Screen data that spans features goes through a domain use case (e.g. `homeSummaryProvider` → `GetHomeSummary`), not ad-hoc math in a provider.
- Render `AsyncValue` with loading, error and data states. Map `AppException`/`StateError` to user-friendly messages.
- `setState` is fine for purely local, ephemeral UI state (text controllers, toggles, animations). It is not fine for domain data.

## Styling

- **No inline colors or text styles.** Use `Theme.of(context).colorScheme`, `textTheme`, and the tokens in `app/themes/` (`AppColors`, `AppTypography`, `AppComponents`). The theme files are frozen: if a token is missing, derive it from existing tokens (e.g. `HSLColor.fromColor(AppColors.primary).withLightness(0.85)`, or `withValues(alpha: …)` for tints) or ask the user. Never hardcode a hex value.
- Use the `AppStyle` extension (`core/widgets/app_style.dart`) for brightness-aware colors: `context.accent` / `onAccent` (light-blue fills / deep-blue content on them), `accentForeground` (brand-colored text and icons on surfaces), `primaryButton` / `onPrimaryButton` (primary buttons), `muted`, `outline`, `card`, plus `context.colors` / `context.textStyles`.
- Reuse the shared widgets in `core/widgets/` before writing new ones: `AppButton` (full-width primary, with a loading state), `AppTextField` (label + leading icon, `isPassword` adds the eye toggle), `AppCard` (24px-radius surface, soft 10% shadow, optional gradient and `onTap`), `PlaceholderView`/`PlaceholderScaffold`, `AsyncEntityScaffold`. Auth-only: `AuthPrompt` ("Already have an account? Log in").
- Poppins is bundled in weights 300/400/500/700 only. Don't use `FontWeight.w600`.
- Every screen must work in both light and dark themes (`themeMode: ThemeMode.system`).
- Icons: `material_symbols_icons` (`Symbols.xxx_rounded`, `fill: 1.0` for selected states) for UI chrome. Category, account and goal icons come from the `AppIcons` catalog (`assets/icons/cat_*|acc_*|goal_*.svg`, bank logos `assets/brands/*.png`) and are stored as a string `icon` key on the entity; the record's color is the icon's (`AppIcons.colorOf`). **No color pickers in forms.** Pick with `showIconPicker(context, group:)`; draw with `CategoryIcon`. Legacy `ic_*.svg` keys still render but aren't offered.
- Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.

## Money & dates in UI

- The currency is an app-wide setting in SharedPreferences, exposed through `currencyProvider` (`core/providers/core_providers.dart`). Domain values are already `Money` in that currency: format them with `money.format(pattern)` or `toString()`, which uses the app pattern `S#,##0.00;-S#,##0.00` set by `CurrencySettings` (two decimals; a negative amount reads `-₱1,234.56`). Never build `'₱' + value` strings by hand. To style the fraction separately, split the formatted string at `currency.decimalSeparator` (`AmountText` in `core/widgets/amount_text.dart` does this). For signed figures, prefix `+`/`-` on the absolute value (`money.isNegative ? -money : money`).
- Parse user input with `Money.parseWithCurrency(text, currency)` (or `Money.tryParse`), never through `double`. Owed balances (credit, liability, loan) are negative in the domain and are **shown as they are** (2026-12-11): an asset reads positive and turns negative + red (`balanceColor`, `account_display.dart`) only when overdrawn; a liability reads negative + red while owed and positive (normal color) once overpaid.
- Dates the user picks are local wall-clock values. Pass `DateTime`s to use cases as-is and let `DbCodecs` handle storage.

## Input features

- Voice entry (`speech_to_text`) and receipt OCR (ML Kit) produce raw text. Parsing that text into a draft transaction is domain or data logic, not widget code. The user must always confirm before anything is saved.
- Request runtime permissions (camera, microphone, notifications) just in time, and handle denial gracefully.
