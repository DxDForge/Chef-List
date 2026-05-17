# 🍽️ Bella Ciao — Shopping Manager App

A complete Flutter shopping list app for **Bella Ciao Restaurant**, supporting two list types (R.B and S.B), a full item catalog, PDF generation, and more.

---

## ✅ Features

| Feature | Description |
|---|---|
| **R.B List** | Restaurant Bazar — food & ingredients |
| **S.B List** | Stuff Bazar — supplies & non-food items |
| **60+ Pre-loaded Items** | Onion, Garlic, Chicken, Fish, Spices, etc. |
| **Category Browsing** | Produce, Meat, Dairy, Spices, Cleaning, etc. |
| **Search** | Real-time search across all items |
| **Add Custom Items** | Name, category, emoji icon, unit |
| **Quantity Editor** | +/− or tap to type exact amount, per-unit steps |
| **Notes per Item** | Add notes like "fresh only", "from market 2" |
| **PDF Generation** | Auto-formatted PDF with logo, categories, quantities |
| **Print / Share** | Print directly or share via any app |
| **List History** | Previous lists saved and viewable |

---

## 🚀 Quick Setup

### 1. Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.0.0 or higher)
- Android Studio or VS Code with Flutter extension
- A physical device or emulator

### 2. Install dependencies
```bash
cd bella_ciao_shopping
flutter pub get
```

### 3. Run the app
```bash
flutter run
```

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── theme/
│   └── app_theme.dart           # Brand colors & theme
├── models/
│   ├── item.dart                # ShoppingItem + ItemCategory
│   ├── shopping_list.dart       # ShoppingList + ListType (RB/SB)
│   └── shopping_provider.dart   # State management (Provider)
├── data/
│   └── default_items.dart       # 60+ pre-loaded restaurant items
├── screens/
│   ├── home_screen.dart         # Dashboard & list type selection
│   ├── catalog_screen.dart      # Browse & select items
│   └── list_screen.dart         # View, edit & generate PDF
├── widgets/
│   ├── item_card.dart           # Catalog item card (select/deselect)
│   ├── quantity_editor.dart     # +/− quantity control
│   └── add_item_dialog.dart     # Add custom item form
└── utils/
    └── pdf_generator.dart       # PDF creation with pdf + printing packages
```

---

## 🎨 Screens

### 🏠 Home Screen
- Bella Ciao branding header
- Tap **R.B** or **S.B** card to start a new list
- Shows current active list with item count
- Recent list history

### 📋 Catalog Screen
- Category filter chips (All, Grocery, Meat, Dairy, Spices…)
- Search bar to instantly find items
- 2-column grid with tap-to-select
- Selected items show quantity + checkmark
- FAB to add custom items
- "View List" button when items are selected

### 🛒 List Screen
- Summary card showing list name, item count, categories
- Items grouped by category with emoji headers
- Inline quantity editor (+ / −, tap to type exact)
- Expand to add a note to any item
- Remove individual items (✕ button)
- **Generate PDF** button — opens print/share dialog

---

## 📄 PDF Output

The generated PDF includes:
- Bella Ciao header with list name, type badge, and date
- Summary stats (total items, categories)
- Items grouped by category with checkboxes
- Quantity and unit per item
- Notes section at the bottom
- Page numbers and footer

---

## 🛠️ Dependencies

```yaml
provider: ^6.1.1          # State management
pdf: ^3.10.8               # PDF generation
printing: ^5.12.0          # Print & share PDF
google_fonts: ^6.2.1       # Lato font
uuid: ^4.3.3               # Unique IDs for items
intl: ^0.19.0              # Date formatting
path_provider: ^2.1.2      # File paths
share_plus: ^7.2.2         # Share PDF
```

---

## 🧩 How to Extend

**Add more items to the catalog:**  
Edit `lib/data/default_items.dart` — just add new `ShoppingItem(...)` entries.

**Add a new category:**  
Add a value to `ItemCategory` enum in `lib/models/item.dart` and handle the `displayName` and `emoji` in the extensions.

**Customize brand colors:**  
Edit `lib/theme/app_theme.dart`.

---

## 📱 Tested On
- Android 10+ (API 29+)
- iOS 14+

---

*Made with ❤️ for Bella Ciao Restaurant*
