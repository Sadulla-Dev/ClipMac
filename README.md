# ClipMac

**Windows 11'dagi `Win + V` kabi qulay clipboard tarixi — endi Mac uchun.**

ClipMac nusxalangan hamma narsani (matn, rasm, screenshot, fayl) eslab qoladi. `Cmd + Shift + V` bosilsa, kursor yonida ro'yxat ochiladi: kerakli elementni tanlaysiz, u darhol qo'yiladi.

[English version below ↓](#english)

---

## Imkoniyatlari

- ⌨️ **`Cmd + Shift + V`** — clipboard tarixini ochish (Windows'dagi `Win + V` kabi)
- 📋 Tanlangan element **avtomatik qo'yiladi**, qo'shimcha `Cmd + V` shart emas
- 🖼 Matn, rasm, screenshot va fayllarni saqlaydi
- 🔍 Yozish orqali tezkor qidiruv
- ❌ Har bir element ustiga sichqonchani olib borilsa, uni o'chirish uchun **×** tugmasi chiqadi
- 🗑 Tepada ixcham ikonkalar: **hammasini tozalash** (adashib bosilmasligi uchun ikki marta bosiladi) va **sozlamalar**
- 📌 Kerakli elementlarni yuqoriga mahkamlash (pin)
- 🪶 Yengil, tez, internet talab qilmaydi, ma'lumotlar faqat Mac'ingizda saqlanadi

## Kim ishlata oladi

| Talab | |
|---|---|
| Operatsion tizim | **macOS 14 Sonoma** yoki undan yangi |
| Protsessor | Apple Silicon (M1/M2/M3/M4…) va Intel |
| Homebrew | O'rnatish uchun kerak ([brew.sh](https://brew.sh)) |

## O'rnatish

### 1-qadam. Homebrew o'rnatilganini tekshiring

Terminal'ni oching (`Cmd + Space` → `Terminal`) va yozing:

```bash
brew --version
```

Agar `command not found` chiqsa, avval Homebrew'ni o'rnating:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 2-qadam. ClipMac'ni o'rnating

```bash
brew install --cask sadulla-dev/tap/clipmac
```

### 3-qadam. Ilovani ishga tushiring

```bash
open -a ClipMac
```

Menyu bar'da (ekran tepasida, o'ng tomonda) ClipMac belgisi paydo bo'ladi.

### 4-qadam. Accessibility ruxsatini bering

Tanlangan element avtomatik qo'yilishi uchun bu ruxsat kerak.

1. **System Settings** → **Privacy & Security** → **Accessibility** ni oching
2. Ro'yxatda **ClipMac** bo'lsa, yoqing. Bo'lmasa, **+** tugmasini bosing → **Applications** → **ClipMac** → **Open**
3. Mac parolingiz yoki Touch ID bilan tasdiqlang

> Ruxsatsiz ham ishlaydi, faqat tanlangan element clipboard'ga ko'chadi va `Cmd + V` ni o'zingiz bosasiz.

### 5-qadam (ixtiyoriy). Kompyuter yoqilganda avtomatik ishga tushsin

`Cmd + Shift + V` → tepadagi ⚙️ ikonka → **General** → **Launch at login** ni yoqing.

## Ishlatish

| Amal | Tugma |
|---|---|
| Tarixni ochish | `Cmd + Shift + V` |
| Element tanlash | `↑` `↓` yoki sichqoncha |
| Qo'yish | `Enter` yoki bosish |
| Qidirish | Shunchaki yozing |
| Bitta elementni o'chirish | Ustiga borib **×** ni bosing yoki `Option + Delete` |
| Hammasini tozalash | Tepadagi 🗑 ikonka (ikki marta bosiladi) |
| Pin qilish | `Option + P` |
| Yopish | `Esc` |

💡 **Maslahat:** screenshot'lar to'g'ridan-to'g'ri clipboard'ga tushishi uchun `Cmd + Ctrl + Shift + 4` dan foydalaning yoki bir marta shu buyruqni bering:

```bash
defaults write com.apple.screencapture target clipboard && killall SystemUIServer
```

## Yangilash va o'chirish

```bash
brew upgrade --cask clipmac      # yangilash
brew uninstall --cask clipmac    # o'chirish
```

## Muammolar

**"ClipMac is damaged" yoki "can't be opened" xabari chiqsa:**
ClipMac Apple tomonidan notarizatsiya qilinmagan (bu pullik Apple Developer akkaunti talab qiladi). Brew orqali o'rnatilganda bu avtomatik hal qilinadi. Agar qo'lda yuklab olgan bo'lsangiz:

```bash
xattr -dr com.apple.quarantine /Applications/ClipMac.app
```

**`Cmd + Shift + V` ishlamayapti:** boshqa dastur shu tugmani band qilgan bo'lishi mumkin. ⚙️ Sozlamalar → **General** → **Open** dan boshqa tugmani tanlang.

## Manba koddan build qilish

Xcode 16+ kerak.

```bash
git clone https://github.com/Sadulla-Dev/ClipMac.git
cd ClipMac
xcodebuild -project Maccy.xcodeproj -scheme Maccy -configuration Release \
  -derivedDataPath build CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual \
  DEVELOPMENT_TEAM="" ENABLE_HARDENED_RUNTIME=NO build
open build/Build/Products/Release/ClipMac.app
```

## Litsenziya

MIT. ClipMac ochiq kodli [Maccy](https://github.com/p0deje/Maccy) loyihasi (muallif: Alex Rodionov) asosida yaratilgan. Batafsil: [LICENSE](LICENSE).

---

<a name="english"></a>

## English

**ClipMac** is a lightweight clipboard history manager for macOS that works like `Win + V` on Windows 11.

- Press **`Cmd + Shift + V`** to open your clipboard history next to the cursor
- Selected items are **pasted automatically**
- Stores text, images, screenshots and files; type to search
- Hover an item and click **×** to delete it; compact top bar with **Clear all** (double-click to confirm) and **Settings**
- All data stays on your Mac

**Requirements:** macOS 14 Sonoma or later, Apple Silicon or Intel.

**Install:**

```bash
brew install --cask sadulla-dev/tap/clipmac
open -a ClipMac
```

Then grant **Accessibility** permission (System Settings → Privacy & Security → Accessibility → enable ClipMac) so items can be pasted automatically.

**Update / remove:** `brew upgrade --cask clipmac` / `brew uninstall --cask clipmac`

ClipMac is based on the open-source [Maccy](https://github.com/p0deje/Maccy) by Alex Rodionov. Licensed under MIT.
