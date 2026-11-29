# Action Items

## 1. EmptyState Component Refactor (`empty_state.dart`)

**Target File:** [`app/lib/core/presentation/feedback/empty_state.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/core/presentation/feedback/empty_state.dart)  
**Context:** The component is intended as a leaf presentation widget for "nothing here yet" states, but currently couples content with rigid layout constraints and exposes an ambiguous parameter API.

### Issues Identified

1. **Extreme Vertical Spacing & Layout Entanglement (`UIConstants.xxl = 48dp`)**:
   - `EmptyState` wraps its content in a `Center` widget with `vertical: UIConstants.xxl` (48dp) hardcoded padding.
   - When embedded inside parent containers (such as [`ProjectsEmptyState`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/dashboard/ui/widgets/projects_empty_state.dart), which already applies its own responsive page insets and layout alignment like upper-third on compact screens), this causes double-padding, fights with parent alignment, and increases risk of vertical `RenderFlex` overflows on small or landscape screens.
2. **Polymorphic Parameter Anti-pattern & Runtime Assertion**:
   - The constructor accepts both `icon` (`IconData?`) and `illustration` (`Widget?`) simultaneously, relying on a runtime check:
     ```dart
     assert(icon != null || illustration != null, 'EmptyState needs an icon or an illustration');
     ```
   - This leads to parameter bloat without compile-time safety.
3. **Hardcoded Sizing & Reduced Reusability**:
   - Hardcoded `BoxConstraints(maxWidth: 360)` on message text.
   - The rigidity and forced centering led other features (such as [`ProjectsNoResults`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/dashboard/ui/widgets/projects_no_results.dart)) to bypass `EmptyState` entirely and duplicate layout code.

### Action Items

- [ ] **Decouple layout positioning from component content**:
  - Remove the internal `Center` widget and hardcoded `vertical: UIConstants.xxl` padding from `EmptyState`.
  - Let parent containers control layout alignment and outer margins, or make `padding` an optional parameter with a sensible default (`EdgeInsets.zero` or minimal spacing).
- [ ] **Refactor constructor into type-safe variants**:
  - Replace the dual nullable parameters and runtime assert with explicit named constructors:
    - `EmptyState.icon({required IconData icon, required String title, required String message, Widget? action, Key? key})`
    - `EmptyState.illustration({required Widget illustration, required String title, required String message, Widget? action, Key? key})`
  - Alternatively, provide a single generic `Widget? visual` / `leading` slot.
- [ ] **Make constraints configurable**:
  - Allow `maxWidth` on the text block to be passed in or default sensibly without forcing strict bounds.
- [ ] **Update existing consumers**:
  - Migrate [`ProjectsEmptyState`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/dashboard/ui/widgets/projects_empty_state.dart) to the updated constructor and verify alignment behavior on compact vs. wide viewports.
  - Evaluate consolidating [`ProjectsNoResults`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/features/dashboard/ui/widgets/projects_no_results.dart) onto the refactored `EmptyState`.

---

## 2. UserMenu Sizing & Density (`user_menu.dart`)

**Target File:** [`app/lib/core/presentation/identity/user_menu.dart`](file:///home/niyi/Projects/NOK LABS/studio/app/lib/core/presentation/identity/user_menu.dart)  
**Context:** The popover menu attached to the user avatar in the header chrome. While cleanly decoupled via callbacks and properly managing overlay dismissal, its dimensions and row padding are overly loose for a compact desktop/web dropdown.

### Issues Identified

1. **Excessive Vertical Padding in Menu Rows (`UIConstants.md = 16dp`)**:
   - `_MenuRow` applies `vertical: UIConstants.md` (16dp top and 16dp bottom), resulting in 32dp of padding alone per row.
   - Together with the 18px icon and text line-height, each row exceeds 52dp in height—significantly taller than standard popover/dropdown items (which typically range between 32–36dp, using `vertical: UIConstants.sm` / 8dp).
2. **Tight Segment Width for Appearance Options**:
   - Popover width is fixed to `240px`. After accounting for container and row insets, the 3-way segmented appearance toggle (`Light`, `System`, `Dark`) leaves only ~70px per segment.
   - With an icon, spacing, and label, the "System" segment is prone to truncation or text wrapping if system accessibility font scaling is increased.

### Action Items

- [ ] **Tune `_MenuRow` padding for standard menu density**:
  - Reduce `vertical` padding in `_MenuRow` from `UIConstants.md` (16dp) to `UIConstants.sm` (8dp) or `6dp` to align with standard popover menu density.
- [ ] **Review popover width / appearance segment responsiveness**:
  - Consider increasing the menu width slightly (e.g. from `240px` to `260px`–`280px`) or ensuring the segmented control labels handle larger text scaling gracefully.
