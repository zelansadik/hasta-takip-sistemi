/* ============================================================================
   HASTA TAKİP SİSTEMİ - 01 - TABLOLAR, ANAHTARLAR VE İLİŞKİLER (FK)
   Tablolar:
     1) tbl_Bolum       : Poliklinik bölümleri
     2) tbl_Durum       : Hasta durumları (Muayene, Yatış, Yoğun Bakım, Acil)
     3) tbl_Login       : Otomasyon kullanıcı girişi
     4) tbl_HastaBilgi  : Hasta kayıtları (bölüm ve durum ile FK'lı)
     5) tbl_IslemLog    : Trigger'ların yazdığı işlem (denetim) kayıtları
   ============================================================================ */
USE db_HastaneYonetim;
GO

IF OBJECT_ID(N'dbo.tbl_Bolum', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_Bolum
    (
        bolumID INT IDENTITY(1,1) NOT NULL,
        bolumAd VARCHAR(50) NULL,
        CONSTRAINT PK_tbl_Bolum PRIMARY KEY CLUSTERED (bolumID)
    );
    PRINT N'tbl_Bolum oluşturuldu.';
END
GO

IF OBJECT_ID(N'dbo.tbl_Durum', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_Durum
    (
        durumID INT IDENTITY(1,1) NOT NULL,
        durumAd VARCHAR(50) NULL,
        CONSTRAINT PK_tbl_Durum PRIMARY KEY CLUSTERED (durumID)
    );
    PRINT N'tbl_Durum oluşturuldu.';
END
GO

IF OBJECT_ID(N'dbo.tbl_Login', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_Login
    (
        kulID  INT IDENTITY(1,1) NOT NULL,
        kulAdi VARCHAR(50) NULL,
        sifre  NVARCHAR(100) NULL,
        CONSTRAINT PK_tbl_Login PRIMARY KEY CLUSTERED (kulID)
    );
    PRINT N'tbl_Login oluşturuldu.';
END
GO

IF OBJECT_ID(N'dbo.tbl_HastaBilgi', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_HastaBilgi
    (
        ID        INT IDENTITY(1,1) NOT NULL,
        hAd       VARCHAR(50) NULL,
        hSoyad    VARCHAR(50) NULL,
        hTc       NVARCHAR(22) NULL,
        hTel      NVARCHAR(30) NULL,
        hYas      SMALLINT NULL,
        hCinsiyet NVARCHAR(100) NULL,
        hSikayet  VARCHAR(200) NULL,
        hTarih    DATE NULL CONSTRAINT DF_tbl_HastaBilgi_hTarih DEFAULT (GETDATE()),
        hDurum    INT NULL,
        hBolum    INT NULL,
        hExMi     BIT NULL,
        CONSTRAINT PK_tbl_HastaBilgi PRIMARY KEY CLUSTERED (ID)
    );
    PRINT N'tbl_HastaBilgi oluşturuldu.';
END
GO

/* İlişkiler (Foreign Key): tbl_HastaBilgi -> tbl_Durum ve tbl_Bolum */
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_tbl_HastaBilgi_tbl_Durum')
BEGIN
    ALTER TABLE dbo.tbl_HastaBilgi
        ADD CONSTRAINT FK_tbl_HastaBilgi_tbl_Durum
        FOREIGN KEY (hDurum) REFERENCES dbo.tbl_Durum (durumID);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_tbl_HastaBilgi_tbl_Bolum')
BEGIN
    ALTER TABLE dbo.tbl_HastaBilgi
        ADD CONSTRAINT FK_tbl_HastaBilgi_tbl_Bolum
        FOREIGN KEY (hBolum) REFERENCES dbo.tbl_Bolum (bolumID);
END
GO

IF OBJECT_ID(N'dbo.tbl_IslemLog', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_IslemLog
    (
        logID       INT IDENTITY(1,1) NOT NULL,
        tabloAdi    NVARCHAR(100) NOT NULL,
        islemTuru   NVARCHAR(10) NOT NULL,
        kayitID     INT NULL,
        aciklama    NVARCHAR(500) NULL,
        kullanici   NVARCHAR(128) NOT NULL CONSTRAINT DF_tbl_IslemLog_kullanici DEFAULT (SUSER_SNAME()),
        islemTarihi DATETIME2(0) NOT NULL CONSTRAINT DF_tbl_IslemLog_islemTarihi DEFAULT (SYSDATETIME()),
        CONSTRAINT PK_tbl_IslemLog PRIMARY KEY CLUSTERED (logID),
        CONSTRAINT CK_tbl_IslemLog_islemTuru CHECK (islemTuru IN (N'INSERT', N'UPDATE', N'DELETE'))
    );
    PRINT N'tbl_IslemLog oluşturuldu.';
END
GO

/* Özet */
SELECT t.name AS Tablo, COUNT(c.column_id) AS SutunSayisi
FROM sys.tables t
JOIN sys.columns c ON c.object_id = t.object_id
WHERE t.name IN (N'tbl_Bolum', N'tbl_Durum', N'tbl_Login', N'tbl_HastaBilgi', N'tbl_IslemLog')
GROUP BY t.name
ORDER BY t.name;
GO
