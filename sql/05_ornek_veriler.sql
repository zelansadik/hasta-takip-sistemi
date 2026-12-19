/* ============================================================================
   HASTA TAKİP SİSTEMİ - 05 - ÖRNEK VERİLER
   Var olan kayıtları bozmadan eksik olanları ekler (tekrar çalıştırılabilir).
   ============================================================================ */
USE db_HastaneYonetim;
GO

/* Bölümler */
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_Bolum)
BEGIN
    INSERT INTO dbo.tbl_Bolum (bolumAd) VALUES
        ('Kardiyoloji'),
        ('Ortapedi'),
        ('Dahiliye'),
        ('Nöroloji'),
        ('Fizik Tedavi ve Rehabilitasyon'),
        ('Deri Ve Zührevi Hastalıkları'),
        ('Genel Cerrahi'),
        ('Kadın Doğum Ve Hastalıkları'),
        ('Ağız Ve Diş sağlığı'),
        ('Kulak Burun Boğaz');
END
GO

/* Durumlar */
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_Durum)
BEGIN
    INSERT INTO dbo.tbl_Durum (durumAd) VALUES
        ('Muayene'),
        ('Yatış'),
        ('Yoğun Bakım'),
        ('Acil');
END
GO

/* Demo giriş kullanıcısı */
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_Login WHERE kulAdi = 'demo')
    INSERT INTO dbo.tbl_Login (kulAdi, sifre) VALUES ('demo', 'demo123');
GO

/* Örnek hastalar (TC'ye göre tekrar eklenmez) */
DECLARE @hastalar TABLE
(
    hAd VARCHAR(50), hSoyad VARCHAR(50), hTc NVARCHAR(22), hTel NVARCHAR(30),
    hYas SMALLINT, hCinsiyet NVARCHAR(100), hSikayet VARCHAR(200),
    hTarih DATE, durumAd VARCHAR(50), bolumAd VARCHAR(50), hExMi BIT
);

INSERT INTO @hastalar VALUES
    ('ahmet',    'yılmaz',    '45368990873', '5543126712', 35, 'erkek', 'ateş',                '2026-12-19', 'Yatış',       'Dahiliye',                   0),
    ('aleyna',   'belen',     '54638927364', '5542139767', 21, 'kadın', 'kol ağrısı',          '2026-12-19', 'Muayene',     'Fizik Tedavi ve Rehabilitasyon', 0),
    ('baran',    'kaygun',    '45623489765', '5523468798', 26, 'erkek', 'kırık ayak',          '2026-12-19', 'Acil',        'Ortapedi',                   0),
    ('abuziddin','temel',     '25387564910', '5474474747', 55, 'erkek', 'boğazdan kan gelmesi','2026-12-19', 'Yoğun Bakım', 'Kulak Burun Boğaz',          1),
    ('berfin',   'hasçelik',  '45678943238', '5447568798', 35, 'kadın', 'karın ağrı',          '2026-12-19', 'Acil',        'Dahiliye',                   0),
    ('ceren',    'ertuğrul',  '47824359876', '5443762190', 10, 'Kadın', 'öigde bulantısı',     '2026-12-19', 'Muayene',     'Dahiliye',                   0);

INSERT INTO dbo.tbl_HastaBilgi
    (hAd, hSoyad, hTc, hTel, hYas, hCinsiyet, hSikayet, hTarih, hDurum, hBolum, hExMi)
SELECT
    s.hAd, s.hSoyad, s.hTc, s.hTel, s.hYas, s.hCinsiyet, s.hSikayet, s.hTarih,
    (SELECT TOP (1) d.durumID FROM dbo.tbl_Durum AS d WHERE d.durumAd = s.durumAd),
    (SELECT TOP (1) b.bolumID FROM dbo.tbl_Bolum AS b WHERE b.bolumAd = s.bolumAd),
    s.hExMi
FROM @hastalar AS s
WHERE NOT EXISTS (SELECT 1 FROM dbo.tbl_HastaBilgi AS h WHERE h.hTc = s.hTc);
GO

SELECT 'tbl_HastaBilgi' AS Tablo, COUNT(*) AS KayitSayisi FROM dbo.tbl_HastaBilgi
UNION ALL SELECT 'tbl_Bolum', COUNT(*) FROM dbo.tbl_Bolum
UNION ALL SELECT 'tbl_Durum', COUNT(*) FROM dbo.tbl_Durum
UNION ALL SELECT 'tbl_Login', COUNT(*) FROM dbo.tbl_Login;
GO
