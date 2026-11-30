# Action Items

## 1. EmptyState Component Refactor (`empty_state.dart`)

**Target File:** [`app/lib/core/presentation/feedback/empty_state.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/core/presentation/feedback/empty_state.dart)  
**Status:** ✅ Complete

- [x] **Decouple layout positioning from component content**:
  - Removed internal `Center` and hardcoded `vertical: UIConstants.xxl` padding.
  - Made `padding` default to `EdgeInsets.zero` so parent layouts dictate spacing.
- [x] **Refactor constructor into type-safe variants**:
  - Replaced ambiguous nullable parameters with `EmptyState.icon` and `EmptyState.illustration`.
- [x] **Update existing consumers**:
  - Updated in `ProjectsEmptyState`.

---

## 2. UserMenu Sizing & Density (`user_menu.dart`)

**Target File:** [`app/lib/core/presentation/identity/user_menu.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/core/presentation/identity/user_menu.dart)  
**Status:** ✅ Complete

- [x] **Tune `_MenuRow` padding for standard menu density**:
  - Reduced `vertical` padding in `_MenuRow` from `16dp` to `8dp` to achieve standard 36dp row height.
- [x] **Fix Appearance alignment & widen popover**:
  - Increased popover width from `240px` to `280px`.
  - Aligned the "Appearance" header row with `_MenuRow` (16dp horizontal padding, 18px icon, 16dp gap).
  - Increased toggle height to 36dp with 15px icons and proper text scaling room.

---

## 3. Responsive Layout & Dashboard Insets (`responsive.dart`)

**Target File:** [`app/lib/core/presentation/layout/responsive.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/core/presentation/layout/responsive.dart)  
**Status:** ✅ Complete

- [x] **Tighten oversized gutters on wide screens**:
  - Capped horizontal gutters at 24dp (down from 40dp).
  - Reduced section gaps from 48dp to 24–32dp to eliminate excessive empty space.

---

## 4. Settings Screen Redesign & Inspiration Integration

**Target Files:**
- [`app/lib/features/settings/ui/settings_screen.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/settings/ui/settings_screen.dart)
- [`app/lib/features/settings/ui/sections/general_section.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/settings/ui/sections/general_section.dart)
- [`app/lib/features/settings/ui/widgets/set_display_name_dialog.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/settings/ui/widgets/set_display_name_dialog.dart)
- [`app/lib/features/settings/ui/sections/notifications_section.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/settings/ui/sections/notifications_section.dart)
- [`app/lib/features/settings/ui/sections/authentication_section.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/settings/ui/sections/authentication_section.dart)
- [`app/lib/features/settings/ui/sections/active_sessions_section.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/settings/ui/sections/active_sessions_section.dart)

**Status:** ✅ Complete

- [x] **Redesigned Navigation Rail**:
  - Implemented 260px wide sidebar on desktop with `User settings` category header and user display name / email.
  - Rail items: General (`LucideIcons.slidersHorizontal`), Notifications (`LucideIcons.bell`), Authentication (`LucideIcons.shieldCheck`), Active sessions (`LucideIcons.laptop`).
- [x] **Implemented General View (Preferences + Account)**:
  - Header with email and membership tag.
  - Preferences table card: "Set display name" / "Edit" button, "Verified" email badge, Appearance selector (`themeModeProvider`), Language, Timezone.
  - Features card: "Keyboard shortcuts" toggle.
  - Danger zone card: "Delete your profile" with destructive confirmation dialog.
- [x] **Created "Set display name" Modal Dialog**:
  - `SetDisplayNameDialog` using `ShadDialog`, `ShadInput` for first and last name, and `profileProvider.notifier.updateProfile`.
- [x] **Added Supporting Inspiration Sections from `scratch/`**:
  - Notifications: Marketing and workspace alert toggles.
  - Authentication: 2FA status, password update button, social logins table (Google, Apple, GitHub).
  - Active sessions: Current session card with device OS, client, IP address, and logout action.
