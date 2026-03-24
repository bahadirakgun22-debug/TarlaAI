# TarlaAI — Yapay Zeka Destekli Tarla Takip & Danışmanlık Sistemi

> Trakya/Edirne bölgesi buğday ve ayçiçeği üreticileri için geliştirilmiş, Claude AI entegrasyonlu akıllı tarla yönetim uygulaması.

---

## Proje Özeti

TarlaAI, çiftçilerin ekim-hasat sürecini uçtan uca dijital olarak takip etmesini sağlayan bir tarım danışmanlık platformudur. Uygulama; tarladaki her işlemi (ekim, gübreleme, ilaçlama, sulama, hasat), hava koşullarını, bitki fotoğraflarını ve finansal verileri bir arada tutarak Claude AI üzerinden gerçek zamanlı analiz ve öneri sunar.

**Hedef Kullanıcı:** Trakya bölgesinde buğday ve ayçiçeği ekimi yapan çiftçiler.

**Platform:** React (Web Prototipi) → Flutter (Mobil APK) dönüşüm planı mevcut.

**AI Motoru:** Anthropic Claude API (claude-sonnet-4) + Web Search

---

## Temel Özellikler

### 1. Tarla Tanımlama (Parsel Yönetimi)

Fiziksel arazi bilgileri bir kez tanımlanır, her sezon yeni ekim kaydıyla ilişkilendirilir.

- **İl / İlçe** — Konum bilgisi (ör. Edirne / Merkez)
- **Ada No / Parsel No** — Kadastro bilgileri
- **Koordinat** — Enlem ve boylam (GPS)
- **Alan (Dekar)** — Tarla büyüklüğü
- Aynı tarlaya farklı yıllarda farklı ekim kayıtları açılabilir
- Tarla seçimi ekim kaydı oluşturulurken açılır listeden yapılır

### 2. İşlem Takibi (Dinamik Form)

Her işlem tipi kendi özel alanlarıyla kaydedilir. Tüm işlemlerde tarih ve not alanı ortaktır.

| İşlem Tipi | Özel Alanlar |
|---|---|
| **Ekim** | Tohum çeşidi (Tosunbey, Pehlivan...), kg/dekar |
| **Gübre (Üre, DAP, Sıvı, Diğer)** | Gübre adı, dozaj (kg/da), veritabanından NPK bilgisi otomatik |
| **İlaç (Yabancı Ot, Kökboğaz, Yulaf, Süne)** | İlaç adı, dozaj (cc/da), prospektüs fotoğrafı yükleme |
| **Fungisit (Mantar)** | İlaç adı, dozaj, prospektüs fotoğrafı |
| **Sulama** | Yöntem, süre/miktar, harcanan mazot (lt) |
| **Hasat** | Toplam ürün (kg), satış fiyatı (₺/kg) → otomatik gelir kaydı |
| **Diğer** | Genel açıklama ve miktar |

### 3. Ürün Prospektüs Veritabanı (Gömülü)

Uygulama içinde 20+ gübre ve ilaç ürünü tanımlıdır. Her ürün için:

**Gübreler:**
- NPK oranları (ör. DAP: 18-46-0, Üre: 46-0-0)
- Form (Granül, Pril, Sıvı)
- Toprak etkisi ve uygulama zamanlaması
- Ürünler: DAP 18-46, Üre %46, Amonyum Sülfat %21, 20-20-0, CAN %26, UAN-32, Yaprak Gübresi

**Herbisitler (Yabancı Ot İlaçları):**
- Etken madde (ör. Tribenuron-metil %75)
- Hedef zararlı türleri
- Önerilen dozaj, uygulama zamanlaması
- Yağış uyarısı ve bekleme süresi
- Ürünler: Granstar, Hussar, Attribut, Axial, Lintur, Pallas

**Fungisitler ve İnsektisitler:**
- Tilt, Prosaro, Kökboğaz ilacı, Süne ilacı (Alpha-cypermethrin), Karate Zeon

İşlem eklerken ürün adı yazıldığında eşleşen prospektüs bilgisi otomatik gösterilir. İşlem listesinde her ürünün yanında "📖 Prospektüs" butonu ile detay penceresi açılır.

### 4. NPK Hesaplama Motoru

Verilen gübrelerden otomatik olarak dekara toplam saf besin maddesi hesaplanır:

- **Azot (N)** kg/da
- **Fosfor (P₂O₅)** kg/da
- **Potasyum (K₂O)** kg/da

Bu değerler tarla başlığında ve ana ekranda görünür. AI analiz yaparken bu verileri kullanarak "dekara 11.4 kg saf azot verilmiş, buğday için ideal 14-18 kg/da — azot eksik" gibi somut nedensellik kurar.

### 5. Fotoğraf Yönetimi & Kümülatif AI Analizi

- **Fotoğraf tipleri:** Genel Tarla, Detay/Yaprak, Hastalık, Zararlı, Yabancı Ot
- **Kamera entegrasyonu:** Telefondan doğrudan çekim veya galeriden seçim
- **Kronolojik analiz:** AI, yüklenen tüm fotoğrafları (son 8 adete kadar) eskiden yeniye sıralayarak gönderir
- **Karşılaştırmalı değerlendirme:** "Önceki fotoğrafa göre kardeşlenme ilerlememiş..." gibi değişim tespiti
- **Prospektüs fotoğrafları:** İlaç etiketleri ayrıca AI'ya gönderilir, etken madde ve dozaj okunur

### 6. Otomatik Hava Durumu Takibi

Manuel giriş yoktur. Claude API + Web Search ile otomatik çekilir:

- **Son 7 gün:** Gerçekleşen sıcaklık (min/max), yağış (mm), nem (%), hava durumu
- **Önümüzdeki 7 gün:** Tahmin sıcaklık, yağış tahmini (mm ve olasılık %), rüzgar (km/h)
- **Don uyarısı:** Min sıcaklık ≤0°C olan günler kırmızı işaretlenir
- **Yenileme:** ↻ butonu ile istediğiniz zaman güncellenir
- Tarla detayına her girişte otomatik güncellenir (günlük)

### 7. Enflasyon Düzeltmeli Maliyet Takibi

#### 7.1 Gider Kategorileri

Tohum, Gübre, İlaç, Yakıt (Mazot), İşçilik, Arazi Kirası, Makine/Ekipman, Nakliye, Su/Sulama, Sigorta (TARSİM), Diğer

Her gidere: miktar × birim fiyat otomatik hesaplama (birim seçenekleri: lt, kg, gr, adt)

#### 7.2 Ay-Ay Gerçek TÜFE Bileşik Hesaplama

Sistem, TÜİK'ten son 12 ayın gerçekleşmiş aylık TÜFE oranlarını web search ile çeker. Her gider kalemi, harcandığı aydan hasat tarihine kadar **o ayların kendi gerçek TÜFE oranıyla** bileşik olarak güncellenir.

Örnek: Ekim ayında ₺42.000'ye alınan tohum:
```
Eki %2.3 → Kas %2.0 → Ara %1.9 → Oca %2.3 → Şub %2.0 → Mar %1.5 → ...
₺42.000 × 1.023 × 1.020 × 1.019 × 1.023 × 1.020 × 1.015 × ... = ₺52.180
Paranın erimesi: +₺10.180
```

#### 7.3 Üç Katmanlı Maliyet Görünümü

| Katman | Açıklama |
|---|---|
| **Nominal** | Kasadan çıkan gerçek para |
| **Reel (TÜFE)** | Enflasyona göre güncellenmiş değer (paranın erimesi) |
| **Fırsat Maliyeti** | Parayı bankada mevduata koysaydınız kazanacağınız faiz |

Her katman hem toplam hem dekar başı gösterilir.

#### 7.4 Gelir ve Kârlılık

- **Hasat kaydı:** İşlemlerden hasat girildiğinde otomatik gelir kaydı oluşur
- **Çoklu satış:** Aynı ürün farklı tarihlerde farklı fiyatlarla satılabilir (Finans → Gelirler'den ek kayıt)
- **3 katmanlı kâr hesabı:** Nominal Kâr / Reel Kâr / Fırsat Dahil Kâr
- **Reel kâr marjı (%)** hesaplanır

### 8. AI Danışmanlık Sistemi (Claude API)

#### 8.1 Analiz Modları

| Mod | İçerik |
|---|---|
| **Tam Analiz** | Fotoğraf + Hava + İşlem + NPK + Prospektüs + Maliyet — hepsi birlikte |
| **Fotoğraf Analizi** | Kronolojik karşılaştırmalı bitki sağlığı, hastalık/zararlı tespiti |
| **Hava Analizi** | Son/tahmin etkileri, ilaçlama/gübreleme uygun pencereler, don uyarıları |
| **Maliyet Analizi** | Kalem bazlı enflasyon, 3 senaryo kârlılık, optimizasyon önerileri |

#### 8.2 AI'ya Gönderilen Veriler

Her analiz çağrısında AI'ya şunlar gönderilir:

1. **Tarla bilgileri:** Ad, konum (il/ilçe/ada/parsel), alan, ekim tarihi, gün sayısı
2. **İşlem geçmişi:** Kronolojik, ürün detaylı (NPK, etken madde dahil)
3. **Ekim bilgisi:** Tohum çeşidi ve kg/dekar
4. **NPK toplamı:** Dekara verilen saf N, P₂O₅, K₂O + ideal aralık karşılaştırması
5. **Ürün prospektüsleri:** DB'den eşleşen tüm gübre/ilaç bilgileri
6. **Fotoğraflar:** Son 8 fotoğraf kronolojik sırayla (her biri tarih ve tip etiketli)
7. **Prospektüs fotoğrafları:** İlaç kutu/etiket görselleri (AI okur ve analiz eder)
8. **Hava durumu:** Son 7 gün gerçekleşen + 7 gün tahmin
9. **Maliyet detayı:** Kalem bazlı ay-ay TÜFE yolu, kategori kırılımı, gelir, 3 katmanlı kâr
10. **Piyasa verileri:** Güncel TÜFE, mevduat faizi, mazot/gübre/ürün fiyatları

#### 8.3 AI System Prompt (Danışman Profili)

Claude'a 30+ yıl deneyimli Trakya bölgesi tarım danışmanı rolü verilmiştir:

- **Bitki Bilimi:** Zadoks/BBCH skalası, fizyoloji, besin eksikliği teşhisi
- **Bitki Koruma:** Hastalık/zararlı/yabancı ot teşhisi, ilaç prospektüsleri
- **Gübre Yönetimi:** NPK dengesi, toprak besleme, yaprak analizi
- **Tarım Ekonomisi:** Enflasyon düzeltmeli maliyet, paranın zaman değeri, 3 senaryo kârlılık
- **Fotoğraf Analizi:** Gelişim aşaması, hastalık belirtileri, besin eksikliği tespiti

**Zorunlu kurallar:**
- Fotoğraflara bakarken verilen gübre/ilaç NPK/etken madde bilgisini dikkate al
- "Azot eksik çünkü..." gibi somut nedensellik kur
- İlaçlama zamanlamasını hava verileriyle karşılaştır
- Geçmiş fotoğraflarla yeni fotoğrafı mutlaka karşılaştır
- Maliyet hesaplarında gerçekleşen ay-ay TÜFE oranlarını kullan
- Her öneri somut olsun: ürün adı, dozaj, tarih

#### 8.4 Kârlılık Analizi — 3 Senaryo

AI "Maliyet Analizi" modunda her senaryo için nominal, reel ve fırsat dahil kâr hesaplar:

| Senaryo | Verim | Fiyat |
|---|---|---|
| **İyimser** | Bölge ortalaması + %20 | Güncel piyasa + %10 |
| **Normal** | Bölge ortalaması (buğday ~450 kg/da, ayçiçeği ~250 kg/da) | Güncel piyasa |
| **Kötümser** | Bölge ortalaması - %20 | Güncel piyasa - %10 |

Ek olarak: erken alım vs geç alım stratejisi, mevduat getiri karşılaştırması, devlet destekleri (IPARD, mazot/gübre desteği), finansal risk analizi.

#### 8.5 Örnek AI Çıktısı

```
📊 BİTKİ GELİŞİMİ
FOTO 1 (Kasım): Çıkış normal, 2-3 yaprak aşaması (Zadoks 13).
FOTO 2 (Şubat): Kardeşlenme zayıf, yaprak rengi soluk yeşil.
  → Dekara 11.4 kg saf azot verilmiş, buğday için ideal 14-18 kg/da.
  → AZOT EKSİK — kardeşlenme yetersiz kalmış olabilir.
FOTO 3 (Mart): Yabancı ot ilacı sonrası geniş yapraklılar kontrol altında,
  ancak yulaf baskısı devam ediyor.

✅ ÖNERİ:
- 3 gün içinde: 5-7 kg/da CAN %26 üst gübresi atın
- Bu hafta: Yulaf için Axial 60 cc/da uygulayın (Perşembe yağışsız — uygun)
- 2 hafta içinde: Kontrol fotoğrafı çekin

💰 MALİYET:
Tohum (Ekim): ₺42.000 → 9 ayda ₺52.180 reel (+₺10.180 eridi)
Normal senaryo: 450 kg/da × ₺10.5 = ₺567.000 gelir
Reel kâr: ₺567.000 - ₺425.000 = ₺142.000 (%25 marj)
```

---

## Teknik Mimari

### Frontend (Web Prototipi)

- **Framework:** React (JSX, Hooks)
- **Styling:** Inline styles, CSS animations, custom design system
- **Fontlar:** DM Sans (UI), IBM Plex Mono (sayılar), Playfair Display (başlıklar)
- **Tema:** Koyu yeşil tarımsal tema, responsive 480px mobil görünüm
- **State:** React useState (tüm veriler client-side bellekte)

### AI Entegrasyonu

- **Model:** claude-sonnet-4-20250514
- **API:** Anthropic Messages API (/v1/messages)
- **Araçlar:** Web Search (hava durumu + enflasyon verileri için)
- **Görsel Analiz:** Fotoğraflar base64 olarak API'ye gönderilir (multimodal)
- **max_tokens:** 1000 (her analiz çağrısı)

### Veri Yapısı

```
Parcel (Tarla Tanımı)
├── id, name, il, ilce, ada, parsel, lat, lng, area
│
Field (Ekim/Sezon Kaydı) → parcelId ile bağlı
├── id, parcelId, crop, sowingDate, harvestDate
├── operations[] → Her biri:
│   ├── type, date, product, amount, notes
│   ├── seedVariety, seedKgDa (ekim)
│   ├── fuelLt (sulama)
│   ├── harvestKg, salePrice (hasat)
│   └── prospectusImg (ilaç prospektüs fotoğrafı)
├── photos[] → dataUrl, base64, typeLabel, notes, date
├── expenses[] → cat, date, desc, amount, unit, qty, unitPrice
├── revenue[] → date, desc, amount, kg, pricePerKg
├── weather → { past[], forecast[] } (otomatik)
└── analyses[] → date, text, mode, photoCount
```

### Enflasyon Hesaplama Motoru

```javascript
// Her gider kalemi, harcama ayından hasat ayına kadar
// o ayların GERÇEK TÜFE oranıyla bileşik güncellenir
adjCost(amount, fromDate, toDate, inflationData)
// → { nom, real, opp, iDiff, oDiff, mo, appliedRates[] }

// Gerçekleşen aylık TÜFE (web search ile çekilir):
// Eki25: %2.3, Kas25: %2.0, Ara25: %1.9, Oca26: %2.3, ...
// Bileşik: ₺42.000 × 1.023 × 1.020 × 1.019 × ... = ₺52.180
```

---

## Ekran Akışı

```
Ana Ekran (Home)
├── Enflasyon banner (TÜFE %, Mevduat %, Mazot ₺)
├── Tarla Tanımları butonu → Parsel listesi
│   ├── Parsel detayları (il/ilçe/ada/parsel/koordinat/alan)
│   └── Yeni Tarla Tanımla formu
├── Yeni Ekim butonu → Tarla seç + ürün + tarihler
└── Ekim kartları (tarla adı, ürün, konum, NPK, maliyet)
    │
    └── Tarla Detay (Field Detail)
        ├── Başlık (ürün, alan, konum, ekim günü, reel maliyet/da)
        ├── NPK özeti (N/P/K kg/da)
        ├── Hava kartı (son 7 + tahmin 7 gün)
        ├── Hızlı butonlar: İşlem / Foto / Gider
        ├── AI Danışman paneli (Tam / Foto / Hava / Maliyet)
        │
        └── Sekmeler:
            ├── İşlemler — kronolojik, prospektüs butonları
            ├── Fotoğraflar — grid, büyütme, silme
            ├── Finans — 3 alt sekme:
            │   ├── Özet: 3 kart (Nominal/Reel/Fırsat) + kârlılık + dağılım grafiği
            │   ├── Giderler: kalem listesi + enflasyon farkı
            │   └── Gelirler: satış kayıtları
            └── AI Analizler — geçmiş raporlar listesi
```

---

## Gelecek Geliştirmeler (Yol Haritası)

### Faz 1 — Flutter Dönüşümü
- React prototipinin Flutter/Dart'a çevrilmesi
- APK olarak Android telefona yükleme
- SQLite ile yerel veri saklama (offline çalışma)
- Kamera entegrasyonu (native)

### Faz 2 — Gelişmiş Özellikler
- Video yükleme ve analizi
- GPS ile otomatik tarla konumu
- Toprak analizi raporu yükleme ve AI yorumlama
- Çoklu sezon karşılaştırması (yıllar arası)
- Grafik/chart ile verim ve maliyet trendleri

### Faz 3 — Platform
- Bulut senkronizasyon (Firebase / Supabase)
- Çoklu kullanıcı (aile/ortaklık)
- PDF rapor çıktısı (banka/kredi için)
- Bildirim sistemi (ilaçlama zamanı, don uyarısı)
- Bölgesel veri paylaşımı (anonim verim karşılaştırma)

---

## Kurulum & Çalıştırma

### Web Prototipi (React)
```bash
# Claude.ai artifact olarak çalıştırılır
# veya React projesi içinde:
# 1. tarla-ai-v5.jsx dosyasını src/ altına kopyalayın
# 2. App.jsx'te import edin
# 3. npm start
```

### Flutter Dönüşümü (Planlanan)
```bash
flutter create tarla_ai
# lib/main.dart → React kodundan dönüştürülecek
flutter build apk --release
# APK dosyasını telefona yükleyin
```

### API Gereksinimleri
- **Anthropic API Key** — Claude API erişimi için
- Web search özelliği aktif olmalı (hava durumu + enflasyon verileri için)
- İnternet bağlantısı gerekli (AI analiz ve hava verisi için)

---

## Dosya Yapısı

```
tarla-ai/
├── tarla-ai-v5.jsx      # Ana uygulama (React)
├── TarlaAI-README.md     # Bu dokümantasyon
│
├── Gömülü Modüller:
│   ├── PRODUCTS{}        # 20+ gübre/ilaç prospektüs veritabanı
│   ├── adjCost()         # Ay-ay TÜFE bileşik hesaplama motoru
│   ├── computeNPK()      # NPK toplam hesaplama
│   ├── buildProductSpecs()# AI için prospektüs metni oluşturma
│   └── findProduct()     # Ürün adından veritabanı eşleştirme
│
└── Dış Bağımlılıklar:
    ├── Claude API         # AI analiz + web search
    ├── Google Fonts       # DM Sans, IBM Plex Mono, Playfair Display
    └── (İnternet)         # Hava durumu + enflasyon verileri
```

---

## Lisans & İletişim

Bu proje kişisel tarım yönetimi amacıyla geliştirilmiştir.

**Geliştirici:** Bahadır  
**Bölge:** Edirne / Trakya, Türkiye  
**Ürünler:** Buğday, Ayçiçeği  
**AI:** Anthropic Claude API
