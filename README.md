# 🏥 Hasta Takip Sistemi

**Veritabanı Yönetim Sistemleri (VTYS) Dönem Sonu Projesi**

C# Windows Forms ile geliştirilmiş, tüm veritabanı işlemlerini **Stored Procedure**'ler üzerinden yapan hastane hasta takip otomasyonu. SQL Server üzerinde `db_HastaneYonetim` veritabanı ile çalışır.

![.NET Framework](https://img.shields.io/badge/.NET%20Framework-4.7.2-512BD4?style=flat-square)
![C#](https://img.shields.io/badge/C%23-WinForms-239120?style=flat-square)
![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?style=flat-square)
![Stored Procedure](https://img.shields.io/badge/CRUD-Stored%20Procedure-0f766e?style=flat-square)

---

## 📌 Proje Hakkında

Hasta kayıtlarının eklenmesi, listelenmesi, güncellenmesi, silinmesi; poliklinik ve hasta durumu bilgilerinin yönetilmesi; kullanıcı girişi ve istatistiksel raporlamaların yapılmasını sağlayan bir masaüstü otomasyonudur.

- **Otomasyon:** C# Windows Forms (.NET Framework 4.7.2)
- **Veritabanı:** Microsoft SQL Server — `db_HastaneYonetim`
- **Veri erişimi:** %100 Stored Procedure (`CommandType.StoredProcedure`) — C# içinde gömülü SQL **yoktur**
- **Denetim:** Trigger'lar ile otomatik işlem logu (`tbl_IslemLog`)
- **Raporlama:** İstatistik ve özel analitik sorgu prosedürleri

---

## 🖼️ Ekran Görüntüleri

| Giriş Ekranı | Kayıt Ol Ekranı |
| :---: | :---: |
| ![Giriş](docs/ekranlar/giris.png) | ![Kayıt Ol](docs/ekranlar/kayit.png) |

| Ana Sayfa — Hasta Kayıt Yönetimi (CRUD) ve Akıllı Triyaj Butonu | İstatistikler |
| :---: | :---: |
| ![Ana Sayfa](docs/ekranlar/anasayfa.png) | ![İstatistikler](docs/ekranlar/istatistik.png) |

| Akıllı Triyaj — Hasta Öncelik Sırası (Yaratıcı Özellik) |
| :---: |
| ![Akıllı Triyaj](docs/ekranlar/triyaj.png) |

---

## ✨ Özellikler

- 🔐 Kullanıcı girişi (`girisYap`) ve yeni kullanıcı kaydı (`KayitOl`)
- 🧾 Hasta ekleme, listeleme, güncelleme ve silme — tamamı stored procedure ile
- 🏥 Poliklinik bölümleri ve hasta durumlarının (Muayene, Yatış, Yoğun Bakım, Acil) combo box'lara doldurulması
- 📊 İstatistik formu: toplam hasta, yaş ortalaması, erkek/kadın hasta sayısı, ex hasta sayısı
- 🚦 **Akıllı Triyaj (yaratıcı özellik):** `sp_AkilliTriyaj` ile kural tabanlı puanlama — hastalar Kırmızı / Sarı / Yeşil öncelik sırasına dizilir, her satır renklendirilir ve puan gerekçesi gösterilir
- 🔎 Özel analitik sorgu prosedürleri: en çok kayıt olan bölümler, en yaşlı hastalar, aylık kayıt sayıları, durum ve cinsiyet dağılımı
- 🪵 Trigger tabanlı denetim: her INSERT / UPDATE / DELETE işlemi `tbl_IslemLog` tablosuna otomatik yazılır
- ⚡ Sorgu performansı için PK dışında 9 adet nonclustered index

---

## 🛠️ Kullanılan Teknolojiler

| Katman | Teknoloji |
| --- | --- |
| Arayüz | C# Windows Forms, .NET Framework 4.7.2 |
| Veritabanı | Microsoft SQL Server (T-SQL) |
| Veri erişimi | `System.Data.SqlClient`, `SqlConnection` / `SqlCommand` / `SqlDataAdapter` |
| Güvenlik | Windows Authentication (`Integrated Security=True`), parametreli prosedür çağrıları |
| Sürüm kontrolü | Git + GitHub |

---

## 🗂️ Veritabanı Tasarımı

### ER Diyagramı

![ER Diyagramı](docs/er_diyagrami.png)

> Diyagramın vektörel hali: [`docs/er_diyagrami.svg`](docs/er_diyagrami.svg) — SQL Server Management Studio üzerinde de bir veritabanı diyagramı (`Diagram_0`) bulunmaktadır.

### Mermaid ER Diyagramı

```mermaid
erDiagram
    tbl_Bolum ||--o{ tbl_HastaBilgi : "bolumID = hBolum"
    tbl_Durum ||--o{ tbl_HastaBilgi : "durumID = hDurum"
    tbl_HastaBilgi ||..o{ tbl_IslemLog : "trigger ile log"

    tbl_Bolum {
        int bolumID PK
        varchar bolumAd
    }

    tbl_Durum {
        int durumID PK
        varchar durumAd
    }

    tbl_HastaBilgi {
        int ID PK
        varchar hAd
        varchar hSoyad
        nvarchar hTc
        nvarchar hTel
        smallint hYas
        nvarchar hCinsiyet
        varchar hSikayet
        date hTarih
        int hDurum FK
        int hBolum FK
        bit hExMi
    }

    tbl_IslemLog {
        int logID PK
        nvarchar tabloAdi
        nvarchar islemTuru
        int kayitID
        nvarchar aciklama
        nvarchar kullanici
        datetime2 islemTarihi
    }

    tbl_Login {
        int kulID PK
        varchar kulAdi
        nvarchar sifre
    }
```

### Tablolar

| Tablo | Açıklama | Anahtar / İlişkiler |
| --- | --- | --- |
| `tbl_Bolum` | Poliklinik bölümleri (Kardiyoloji, Dahiliye, Ortapedi, ...) | PK: `bolumID` |
| `tbl_Durum` | Hasta durumları (Muayene, Yatış, Yoğun Bakım, Acil) | PK: `durumID` |
| `tbl_HastaBilgi` | Hasta kayıtları | PK: `ID`; FK: `hBolum → tbl_Bolum(bolumID)`, `hDurum → tbl_Durum(durumID)` |
| `tbl_IslemLog` | Trigger'ların yazdığı işlem (denetim) kayıtları | PK: `logID`; `kayitID` → `tbl_HastaBilgi.ID` (mantıksal bağ) |
| `tbl_Login` | Otomasyon kullanıcı girişi | PK: `kulID` |

**İlişkiler**

- `tbl_Bolum` **1 — N** `tbl_HastaBilgi`: Bir bölümde çok hasta kaydı olabilir; her hastanın bir bölümü vardır (`hBolum`).
- `tbl_Durum` **1 — N** `tbl_HastaBilgi`: Bir durumda çok hasta olabilir; her hastanın bir durumu vardır (`hDurum`).
- `tbl_HastaBilgi` **—** `tbl_IslemLog`: Foreign key değildir; `tbl_HastaBilgi` üzerindeki trigger'lar ekleme/güncelleme/silme işlemlerini otomatik olarak log tablosuna yazar.
- `tbl_Login`: Yalnızca otomasyona kullanıcı girişi için kullanılan, iş kuralı gereği hasta verilerinden bağımsız kimlik doğrulama tablosudur.

---

## ⚙️ Stored Procedure'lar

Veritabanında toplam **20** stored procedure bulunur. Tamamı [`sql/02_stored_procedures.sql`](sql/02_stored_procedures.sql) içinde tanımlıdır.

### CRUD ve Uygulama Prosedürleri

| İşlem | Prosedür | Açıklama | Kullanan Form |
| --- | --- | --- | --- |
| **Create** | `Kaydet` | Yeni hasta kaydı ekler | `frmAnaSayfa` |
| **Read** | `listele` | Tüm hasta kayıtlarını listeler | `frmAnaSayfa` |
| **Update** | `guncelle` | Hasta kaydını günceller | `frmAnaSayfa` |
| **Delete** | `sil` | Hasta kaydını siler | `frmAnaSayfa` |
| Giriş | `girisYap` | Kullanıcı adı ve şifre ile giriş kontrolü | `Form1` |
| Kayıt | `KayitOl` | Yeni otomasyon kullanıcısı oluşturur | `frmKayit` |
| Doldurma | `bolumDoldur` | Bölümleri combo box'a doldurur | `frmAnaSayfa` |
| Doldurma | `durumDoldur` | Durumları combo box'a doldurur | `frmAnaSayfa` |
| **Akıllı Triyaj** | `sp_AkilliTriyaj` | Kural tabanlı puanlama ile öncelik sırası ve gerekçe üretir | `frmTriyaj` |

### İstatistik Prosedürleri (`frmistatistik`)

| Prosedür | Döndürdüğü Değer | Örnek Sonuç |
| --- | --- | --- |
| `sp_ToplamHastaSayisi` | Toplam hasta sayısı | `6` |
| `sp_YasOrtalamasi` | Hastaların yaş ortalaması | `30,3` |
| `sp_ErkekHastaSayisi` | Erkek hasta sayısı | `3` |
| `sp_KadinHastaSayisi` | Kadın hasta sayısı | `3` |
| `sp_ExHastaSayisi` | Ex hasta sayısı | `1` |

> C# tarafında tüm bu çağrılar `CommandType = CommandType.StoredProcedure` ile yapılır. Projede **hiçbir formda gömülü SQL sorgusu yoktur** (14 `SqlCommand` çağrısının 14'ü de Stored Procedure'dür).

---

## 🧠 Özel (Analitik) Sorgular

| Prosedür | Ne Hesaplar? | Örnek Çıktı |
| --- | --- | --- |
| `sp_EnCokYatisYapilanBolum` | En çok kayıt/yatış yapılan ilk 3 poliklinik (`JOIN`, `GROUP BY`, `TOP 3`) | Dahiliye (3), Fizik Tedavi ve Rehabilitasyon (1), Kulak Burun Boğaz (1) |
| `sp_EnYasliHastalar` | En yaşlı ilk 5 hasta | abuziddin temel (55), ahmet yılmaz (35), berfin hasçelik (35), baran kaygun (26), aleyna belen (21) |
| `sp_AylikYatisSayilari` | Aylara göre hasta kayıt/yatış sayısı | `2026-12` → 6 |
| `sp_DurumDagilimi` | Hasta durumlarına göre dağılım (`LEFT JOIN`) | Acil (2), Muayene (2), Yatış (1), Yoğun Bakım (1) |
| `sp_CinsiyetDagilimi` | Cinsiyetlere göre hasta sayısı | erkek (3), kadın (3) |
| `sp_IslemLoglariniListele` | Trigger'ların yazdığı son 20 işlem logu | — |

Örnek çağrı:

```sql
EXEC dbo.sp_EnCokYatisYapilanBolum;
EXEC dbo.sp_EnYasliHastalar;
EXEC dbo.sp_AylikYatisSayilari;
EXEC dbo.sp_DurumDagilimi;
EXEC dbo.sp_CinsiyetDagilimi;
```

---

## 🚦 Akıllı Triyaj (Yaratıcı Özellik)

`sp_AkilliTriyaj` stored procedure'ü hastaları **kural tabanlı** bir puanlamayla öncelik sırasına dizer; ana sayfadaki **AKILLI TRİYAJ** butonu `frmTriyaj` formunu açar. Amaç eğitim amaçlı bir önceliklendirme gösterimidir; **tıbbi tanı veya klinik karar değildir**.

| Kriter | Koşul | Puan |
| --- | --- | --- |
| Yaş | 65 ve üzeri | +2 |
| Yaş | 5 ve altı | +2 |
| Ex hasta | `hExMi = 1` | +2 |
| Durum | Acil | +6 |
| Durum | Yoğun Bakım | +6 |
| Durum | Yatış | +2 |
| Kritik şikâyet | göğüs ağrısı, nefes darlığı, kanama, bilinç, felç | +4 |
| Öncelikli şikâyet | ateş, karın ağrısı, baş ağrısı, kırık, bulantı | +1 |

| Toplam Puan | Öncelik | Anlamı |
| --- | --- | --- |
| 6 – 14 | 🔴 Kırmızı | Acil öncelik |
| 3 – 5 | 🟡 Sarı | Öncelikli |
| 0 – 2 | 🟢 Yeşil | Normal sıra |

`sp_AkilliTriyaj`; hasta bilgileriyle birlikte `TriyajPuani`, `Seviye` ve **hangi kuralın kaç puan getirdiğini** gösteren `Gerekce` kolonunu döndürür. Sonuçlar puana göre azalan sırada listelenir; `frmTriyaj` satırları seviyeye göre renklendirir ve Kırmızı / Sarı / Yeşil hasta sayılarını özet kutularında gösterir.

```sql
EXEC dbo.sp_AkilliTriyaj;
```

Örnek çıktı (7 hasta):

| Hasta | Yaş | Şikâyet | Durum | Puan | Seviye | Gerekçe |
| --- | --- | --- | --- | --- | --- | --- |
| berfin hasçelik | 35 | karın ağrı | Acil | 7 | 🔴 Kırmızı | Acil durum (+6); Öncelikli şikâyet (+1); |
| baran kaygun | 26 | kırık ayak | Acil | 7 | 🔴 Kırmızı | Acil durum (+6); Öncelikli şikâyet (+1); |
| fikriye bozkuş | 20 | baş dönemsi | Acil | 7 | 🔴 Kırmızı | Acil durum (+6); Öncelikli şikâyet (+1); |
| ahmet yılmaz | 35 | ateş | Yatış | 5 | 🟡 Sarı | Ex hasta (+2); Yatış (+2); Öncelikli şikâyet (+1); |
| ceren ertuğrul | 10 | öigde bulantısı | Muayene | 1 | 🟢 Yeşil | Öncelikli şikâyet (+1); |
| ela ünlü | 46 | göz bulanıklığı | Muayene | 0 | 🟢 Yeşil | Belirgin risk faktörü yok |
| aleyna belen | 22 | kol ağrısı | Muayene | 0 | 🟢 Yeşil | Belirgin risk faktörü yok |

---

## 🪵 Trigger'lar ve Denetim Logu

`tbl_HastaBilgi` üzerindeki her ekleme, güncelleme ve silme işlemi [`sql/03_triggerlar.sql`](sql/03_triggerlar.sql) içindeki trigger'lar tarafından `tbl_IslemLog` tablosuna kaydedilir.

| Trigger | Olay | Loglanan İşlem |
| --- | --- | --- |
| `trg_tbl_HastaBilgi_Insert` | `AFTER INSERT` | `INSERT` — "Yeni hasta eklendi: Ad Soyad" |
| `trg_tbl_HastaBilgi_Update` | `AFTER UPDATE` | `UPDATE` — "Hasta güncellendi: Ad Soyad" |
| `trg_tbl_HastaBilgi_Delete` | `AFTER DELETE` | `DELETE` — "Hasta silindi: Ad Soyad" |

`tbl_IslemLog` kolonları: `logID`, `tabloAdi`, `islemTuru` (CHECK: INSERT/UPDATE/DELETE), `kayitID`, `aciklama`, `kullanici` (varsayılan `SUSER_SNAME()`), `islemTarihi` (varsayılan `SYSDATETIME()`).

Test çıktısı (`sql/06_testler.sql`, transaction geri alınır):

| islemTuru | kayitID | aciklama |
| --- | --- | --- |
| INSERT | 16 | Yeni hasta eklendi: Test Hasta |
| UPDATE | 16 | Hasta güncellendi: Test Guncellendi |
| DELETE | 16 | Hasta silindi: Test Guncellendi |

---

## ⚡ Index'ler

PK clustered index'lerine ek olarak sorgu performansı için tanımlanan **9 nonclustered index** ([`sql/04_indexler.sql`](sql/04_indexler.sql)):

| Tablo | Index | Sütun(lar) |
| --- | --- | --- |
| `tbl_HastaBilgi` | `IX_tbl_HastaBilgi_AdSoyad` | `hSoyad, hAd` |
| `tbl_HastaBilgi` | `IX_tbl_HastaBilgi_Tc` | `hTc` |
| `tbl_HastaBilgi` | `IX_tbl_HastaBilgi_Tel` | `hTel` |
| `tbl_HastaBilgi` | `IX_tbl_HastaBilgi_Bolum` | `hBolum` INCLUDE (`hAd, hSoyad`) |
| `tbl_HastaBilgi` | `IX_tbl_HastaBilgi_Durum` | `hDurum` INCLUDE (`hAd, hSoyad`) |
| `tbl_HastaBilgi` | `IX_tbl_HastaBilgi_Tarih` | `hTarih` |
| `tbl_Bolum` | `IX_tbl_Bolum_Ad` | `bolumAd` |
| `tbl_Durum` | `IX_tbl_Durum_Ad` | `durumAd` |
| `tbl_IslemLog` | `IX_tbl_IslemLog_TabloIslem` | `tabloAdi, islemTuru, islemTarihi` |

---

## 📏 Proje Gereksinimlerine Uygunluk

| # | Gereksinim | Durum | Nerede? |
| --- | --- | --- | --- |
| 1 | En az 3 tablo | ✅ 5 tablo | `tbl_HastaBilgi`, `tbl_Bolum`, `tbl_Durum`, `tbl_IslemLog`, `tbl_Login` |
| 2 | Tabloların birbiriyle ilişkili olması | ✅ | `hBolum → tbl_Bolum`, `hDurum → tbl_Durum` FK'leri; `tbl_IslemLog` trigger'larla `tbl_HastaBilgi`'ye bağlı; `tbl_Login` kimlik doğrulama tablosu |
| 3 | İlişkiler için diyagram | ✅ | `docs/er_diyagrami.png`, `docs/er_diyagrami.svg`, Mermaid diyagramı, SSMS `Diagram_0` |
| 4 | Tüm CRUD işlemlerinin Stored Procedure ile yapılması | ✅ | `Kaydet`, `listele`, `guncelle`, `sil` — C#'ta 14/14 `SqlCommand` `CommandType.StoredProcedure` |
| 5 | Trigger ve index kullanımı | ✅ | 3 trigger (`sql/03_triggerlar.sql`), 9 nonclustered index (`sql/04_indexler.sql`) |
| 6 | Özel sorgular | ✅ | 6 analitik prosedür + `sp_AkilliTriyaj` (`sql/02_stored_procedures.sql`) |
| 7 | Görsel programlama ile otomasyon | ✅ | C# WinForms: giriş, kayıt ol, ana sayfa (CRUD), istatistikler, akıllı triyaj |
| 8 | GitHub'a yükleme, farklı günlerde ≥3 commit, görsel README | ✅ | Bu depo (4 farklı günde commit), commit geçmişi ve bu `README.md` |
| ★ | Yaratıcı özellik (öğretmen talebi) | ✅ | **Akıllı Triyaj:** kural tabanlı önceliklendirme, renk kodlu liste, puan gerekçesi (`frmTriyaj` + `sp_AkilliTriyaj`) |

---

## 🚀 Kurulum

### 1. Gereksinimler

- Windows 10/11
- Microsoft SQL Server (Express / Developer / Standard) + SQL Server Management Studio (SSMS)
- Visual Studio 2022 (".NET masaüstü geliştirme" iş yükü) veya MSBuild

### 2. Veritabanının Oluşturulması

`sql` klasöründeki script'leri sırasıyla çalıştırın (SSMS'te açıp çalıştırmak yeterlidir veya `sqlcmd` kullanın):

```powershell
cd sql
sqlcmd -S localhost -E -C -f 65001 -b -i 00_veritabani_olustur.sql
sqlcmd -S localhost -E -C -f 65001 -b -i 01_tablolar.sql
sqlcmd -S localhost -E -C -f 65001 -b -i 02_stored_procedures.sql
sqlcmd -S localhost -E -C -f 65001 -b -i 03_triggerlar.sql
sqlcmd -S localhost -E -C -f 65001 -b -i 04_indexler.sql
sqlcmd -S localhost -E -C -f 65001 -b -i 05_ornek_veriler.sql
```

| Script | Görevi |
| --- | --- |
| `00_veritabani_olustur.sql` | `db_HastaneYonetim` veritabanını oluşturur |
| `01_tablolar.sql` | Tabloları, PK ve FK ilişkilerini oluşturur |
| `02_stored_procedures.sql` | Tüm stored procedure'ları oluşturur |
| `03_triggerlar.sql` | Trigger'ları oluşturur |
| `04_indexler.sql` | Nonclustered index'leri oluşturur |
| `05_ornek_veriler.sql` | Örnek bölüm, durum, kullanıcı ve hasta verilerini ekler |
| `06_testler.sql` | Prosedür, trigger ve özel sorguları test eder (veriyi bozmaz) |

> Script'ler tekrar çalıştırılabilir niteliktedir; mevcut kayıtları silmez, yalnızca eksik nesne/verileri ekler.

### 3. Bağlantı Ayarı

Bağlantı dizesi [`HastaTakipSistemi/frmSqlBaglanti.cs`](HastaTakipSistemi/frmSqlBaglanti.cs) içindedir:

```csharp
Data Source=localhost;Initial Catalog=db_HastaneYonetim;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;
```

SQL Server örnek adınız farklıysa `Data Source` kısmını güncelleyin (ör. `localhost\SQLEXPRESS`).

### 4. Uygulamayı Çalıştırma

- Visual Studio'da `HastaTakipSistemi/HastaTakipSistemi.slnx` (veya `HastaTakipSistemi.csproj`) dosyasını açıp **F5** ile çalıştırın.
- Komut satırından:

```powershell
msbuild HastaTakipSistemi\HastaTakipSistemi.csproj /p:Configuration=Debug /p:Platform=AnyCPU
HastaTakipSistemi\bin\Debug\HastaTakipSistemi.exe
```

### 5. Demo Giriş Bilgileri

| Kullanıcı Adı | Şifre |
| --- | --- |
| `demo` | `demo123` |

---

## 📁 Klasör Yapısı

```text
HASTA TAKİP SİSTEMİ/
├── README.md                        # Bu dosya
├── .gitignore                       # Derleme/IDE dosyalarını dışlar
├── docs/
│   ├── er_diyagrami.png             # ER diyagramı (görsel)
│   ├── er_diyagrami.svg             # ER diyagramı (vektörel)
│   └── ekranlar/                    # Uygulama ekran görüntüleri
│       ├── giris.png
│       ├── kayit.png
│       ├── anasayfa.png
│       ├── istatistik.png
│       └── triyaj.png
├── sql/
│   ├── 00_veritabani_olustur.sql
│   ├── 01_tablolar.sql
│   ├── 02_stored_procedures.sql
│   ├── 03_triggerlar.sql
│   ├── 04_indexler.sql
│   ├── 05_ornek_veriler.sql
│   └── 06_testler.sql
└── HastaTakipSistemi/
    ├── HastaTakipSistemi.slnx
    ├── HastaTakipSistemi.csproj
    ├── Program.cs
    ├── frmSqlBaglanti.cs            # SQL Server bağlantısı
    ├── Form1.cs                     # Giriş ekranı (girisYap)
    ├── frmKayit.cs                  # Kayıt ol ekranı (KayitOl)
    ├── frmAnaSayfa.cs               # Hasta CRUD + listeleme
    ├── frmTriyaj.cs                 # Akıllı triyaj (sp_AkilliTriyaj)
    ├── frmistatistik.cs             # İstatistikler
    └── Resources/                   # Logo vb. kaynaklar
```

---

## 🧪 Test

Veritabanı nesnelerini ve akışı doğrulamak için:

```powershell
sqlcmd -S localhost -E -C -f 65001 -b -i sql\06_testler.sql
```

Bu script sırasıyla envanter sayımını, istatistik prosedürlerini, özel sorguları, akıllı triyaj çıktısını ve bir ekleme → güncelleme → silme döngüsünün trigger'lar tarafından loglanmasını gösterir; test kaydı transaction geri alınarak temizlenir.

---

## 📝 Sürüm Notları

| Tarih | Sürüm | Değişiklik |
| --- | --- | --- |
| 18.12.2026 | v0.1 | WinForms hasta takip otomasyonu ve SQL prosedürleri oluşturuldu |
| 19.12.2026 | v0.9 | Trigger, index ve özel sorgu prosedürleri eklendi; ekran görüntüleri, ER diyagramı ve README hazırlandı |
| 20.12.2026 | v1.0 | Proje dokümantasyonu ve sürüm notları güncellendi |
| 22.12.2026 | v1.1 | 🚦 Yaratıcı özellik eklendi: `sp_AkilliTriyaj` stored procedure'ü, `frmTriyaj` formu, ana sayfa TRİYAJ butonu, renk kodlu öncelik listesi ve puan gerekçeleri |
| 22.12.2026 | v1.2 | 📸 Ana sayfa ekran görüntüsü güncellendi: `AKILLI TRİYAJ` butonu ve güncel hasta listesi görünür |
