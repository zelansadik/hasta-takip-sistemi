/* ============================================================================
   HASTA TAKİP SİSTEMİ - 02 - STORED PROCEDURE'LAR
   - Uygulamanın kullandığı CRUD / giriş / doldurma prosedürleri
   - İstatistik formunun kullandığı prosedürler
   - Özel (analitik) sorgu prosedürleri
   Not: Otomasyon tüm veritabanı işlemlerini CommandType.StoredProcedure ile
        bu prosedürleri çağırarak yapar; C# içinde gömülü SQL yoktur.
   ============================================================================ */
USE db_HastaneYonetim;
GO

/* ---------------------------- Doldurma / giriş ---------------------------- */
CREATE OR ALTER PROCEDURE dbo.bolumDoldur
AS
BEGIN
    SET NOCOUNT ON;
    SELECT bolumID, bolumAd FROM dbo.tbl_Bolum ORDER BY bolumID;
END;
GO

CREATE OR ALTER PROCEDURE dbo.durumDoldur
AS
BEGIN
    SET NOCOUNT ON;
    SELECT durumID, durumAd FROM dbo.tbl_Durum ORDER BY durumID;
END;
GO

CREATE OR ALTER PROCEDURE dbo.girisYap
    @kulAdi VARCHAR(50),
    @sifre  NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.tbl_Login WHERE kulAdi = @kulAdi AND sifre = @sifre;
END;
GO

CREATE OR ALTER PROCEDURE dbo.KayitOl
    @kulAdi VARCHAR(50),
    @sifre  NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tbl_Login (kulAdi, sifre) VALUES (@kulAdi, @sifre);
END;
GO

/* ------------------------------- CRUD ------------------------------------- */
CREATE OR ALTER PROCEDURE dbo.listele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.tbl_HastaBilgi ORDER BY hExMi ASC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.Kaydet
    @ad      VARCHAR(50),
    @soyad   VARCHAR(50),
    @tc      NVARCHAR(22),
    @tel     NVARCHAR(30),
    @yas     SMALLINT,
    @cins    NVARCHAR(100),
    @sikayet VARCHAR(200),
    @tarih   DATE,
    @durum   INT,
    @bolum   INT,
    @ex      BIT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tbl_HastaBilgi
        (hAd, hSoyad, hTc, hTel, hYas, hCinsiyet, hSikayet, hTarih, hDurum, hBolum, hExMi)
    VALUES
        (@ad, @soyad, @tc, @tel, @yas, @cins, @sikayet, @tarih, @durum, @bolum, @ex);
END;
GO

CREATE OR ALTER PROCEDURE dbo.guncelle
    @id      INT,
    @ad      VARCHAR(50),
    @soyad   VARCHAR(50),
    @tc      NVARCHAR(22),
    @tel     NVARCHAR(30),
    @yas     SMALLINT,
    @cins    NVARCHAR(100),
    @sikayet VARCHAR(200),
    @tarih   DATE,
    @durum   INT,
    @bolum   INT,
    @ex      BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tbl_HastaBilgi
    SET hAd = @ad, hSoyad = @soyad, hTc = @tc, hTel = @tel, hYas = @yas,
        hCinsiyet = @cins, hSikayet = @sikayet, hTarih = @tarih,
        hDurum = @durum, hBolum = @bolum, hExMi = @ex
    WHERE ID = @id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sil
    @id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.tbl_HastaBilgi WHERE ID = @id;
END;
GO

/* ----------------------- İstatistik formu prosedürleri -------------------- */
CREATE OR ALTER PROCEDURE dbo.sp_ToplamHastaSayisi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS ToplamHasta FROM dbo.tbl_HastaBilgi;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_YasOrtalamasi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ISNULL(AVG(CAST(hYas AS FLOAT)), 0) AS YasOrtalamasi FROM dbo.tbl_HastaBilgi;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ErkekHastaSayisi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS ErkekHastaSayisi
    FROM dbo.tbl_HastaBilgi
    WHERE hCinsiyet IN (N'erkek', N'E');
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_KadinHastaSayisi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS KadinHastaSayisi
    FROM dbo.tbl_HastaBilgi
    WHERE hCinsiyet IN (N'kadın', N'kız', N'K');
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ExHastaSayisi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS ExHastaSayisi
    FROM dbo.tbl_HastaBilgi
    WHERE hExMi = 1;
END;
GO

/* --------------------------- Özel (analitik) sorgular --------------------- */
/* 1) En çok yatış/kayıt yapılan ilk 3 poliklinik bölümü */
CREATE OR ALTER PROCEDURE dbo.sp_EnCokYatisYapilanBolum
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (3)
        b.bolumID,
        b.bolumAd,
        COUNT(*) AS hastaSayisi
    FROM dbo.tbl_HastaBilgi AS h
    JOIN dbo.tbl_Bolum AS b ON b.bolumID = h.hBolum
    GROUP BY b.bolumID, b.bolumAd
    ORDER BY COUNT(*) DESC, b.bolumAd ASC;
END;
GO

/* 2) En yaşlı ilk 5 hasta */
CREATE OR ALTER PROCEDURE dbo.sp_EnYasliHastalar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (5)
        ID, hAd, hSoyad, hYas, hCinsiyet, hSikayet
    FROM dbo.tbl_HastaBilgi
    ORDER BY hYas DESC, hAd ASC;
END;
GO

/* 3) Aylık yatış / kayıt sayıları */
CREATE OR ALTER PROCEDURE dbo.sp_AylikYatisSayilari
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        FORMAT(hTarih, 'yyyy-MM') AS Ay,
        COUNT(*) AS YatisSayisi
    FROM dbo.tbl_HastaBilgi
    WHERE hTarih IS NOT NULL
    GROUP BY FORMAT(hTarih, 'yyyy-MM')
    ORDER BY Ay;
END;
GO

/* 4) Hasta durumlarına göre dağılım (Muayene, Yatış, Yoğun Bakım, Acil) */
CREATE OR ALTER PROCEDURE dbo.sp_DurumDagilimi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        d.durumID,
        d.durumAd,
        COUNT(h.ID) AS hastaSayisi
    FROM dbo.tbl_Durum AS d
    LEFT JOIN dbo.tbl_HastaBilgi AS h ON h.hDurum = d.durumID
    GROUP BY d.durumID, d.durumAd
    ORDER BY hastaSayisi DESC, d.durumAd ASC;
END;
GO

/* 5) Cinsiyet dağılımı */
CREATE OR ALTER PROCEDURE dbo.sp_CinsiyetDagilimi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        hCinsiyet,
        COUNT(*) AS hastaSayisi
    FROM dbo.tbl_HastaBilgi
    GROUP BY hCinsiyet
    ORDER BY hastaSayisi DESC;
END;
GO

/* 6) Trigger'ların yazdığı son 20 işlem logu */
CREATE OR ALTER PROCEDURE dbo.sp_IslemLoglariniListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (20)
        logID, tabloAdi, islemTuru, kayitID, aciklama, kullanici, islemTarihi
    FROM dbo.tbl_IslemLog
    ORDER BY logID DESC;
END;
GO

/* ------------------- Yaratıcı özellik: Akıllı Triyaj ---------------------- */
/* Kural tabanlı önceliklendirme; tıbbi tanı/karar destek iddiası taşımaz.
   Yaş, ex durumu, hasta durumu ve şikâyet anahtar kelimeleri puanlanır. */
CREATE OR ALTER PROCEDURE dbo.sp_AkilliTriyaj
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH Triyaj AS
    (
        SELECT
            h.ID,
            h.hAd + ' ' + h.hSoyad AS AdSoyad,
            h.hYas,
            h.hSikayet,
            d.durumAd,
            b.bolumAd,
            h.hExMi,
            (
                CASE WHEN h.hYas >= 65 THEN 2 ELSE 0 END
              + CASE WHEN h.hYas <= 5 THEN 2 ELSE 0 END
              + CASE WHEN h.hExMi = 1 THEN 2 ELSE 0 END
              + CASE
                    WHEN d.durumAd = N'Acil' THEN 6
                    WHEN d.durumAd = N'Yoğun Bakım' THEN 6
                    WHEN d.durumAd = N'Yatış' THEN 2
                    ELSE 0
                END
              + CASE
                    WHEN h.hSikayet LIKE N'%göğüs%' OR h.hSikayet LIKE N'%nefes%'
                      OR h.hSikayet LIKE N'%kanama%' OR h.hSikayet LIKE N'%bilinç%'
                      OR h.hSikayet LIKE N'%felç%' THEN 4
                    WHEN h.hSikayet LIKE N'%ateş%' OR h.hSikayet LIKE N'%karın%'
                      OR h.hSikayet LIKE N'%baş%' OR h.hSikayet LIKE N'%kırık%'
                      OR h.hSikayet LIKE N'%bulantı%' THEN 1
                    ELSE 0
                END
            ) AS TriyajPuani,
            CONCAT(
                CASE WHEN h.hYas >= 65 THEN N'Yaş 65+ (+2); ' ELSE N'' END,
                CASE WHEN h.hYas <= 5 THEN N'Yaş 5 ve altı (+2); ' ELSE N'' END,
                CASE WHEN h.hExMi = 1 THEN N'Ex hasta (+2); ' ELSE N'' END,
                CASE
                    WHEN d.durumAd = N'Acil' THEN N'Acil durum (+6); '
                    WHEN d.durumAd = N'Yoğun Bakım' THEN N'Yoğun bakım (+6); '
                    WHEN d.durumAd = N'Yatış' THEN N'Yatış (+2); '
                    ELSE N''
                END,
                CASE
                    WHEN h.hSikayet LIKE N'%göğüs%' OR h.hSikayet LIKE N'%nefes%'
                      OR h.hSikayet LIKE N'%kanama%' OR h.hSikayet LIKE N'%bilinç%'
                      OR h.hSikayet LIKE N'%felç%' THEN N'Kritik şikâyet (+4); '
                    WHEN h.hSikayet LIKE N'%ateş%' OR h.hSikayet LIKE N'%karın%'
                      OR h.hSikayet LIKE N'%baş%' OR h.hSikayet LIKE N'%kırık%'
                      OR h.hSikayet LIKE N'%bulantı%' THEN N'Öncelikli şikâyet (+1); '
                    ELSE N''
                END
            ) AS Gerekce
        FROM dbo.tbl_HastaBilgi AS h
        LEFT JOIN dbo.tbl_Durum AS d ON d.durumID = h.hDurum
        LEFT JOIN dbo.tbl_Bolum AS b ON b.bolumID = h.hBolum
    )
    SELECT
        ID AS HastaID,
        AdSoyad,
        hYas AS Yas,
        hSikayet AS Sikayet,
        durumAd AS Durum,
        bolumAd AS Bolum,
        TriyajPuani,
        CASE
            WHEN TriyajPuani >= 6 THEN N'Kırmızı'
            WHEN TriyajPuani >= 3 THEN N'Sarı'
            ELSE N'Yeşil'
        END AS Seviye,
        CASE
            WHEN LTRIM(RTRIM(Gerekce)) = N'' THEN N'Belirgin risk faktörü yok'
            ELSE LTRIM(RTRIM(Gerekce))
        END AS Gerekce
    FROM Triyaj
    ORDER BY TriyajPuani DESC, hYas DESC, AdSoyad;
END;
GO

PRINT N'Stored procedure''lar oluşturuldu.';
GO
