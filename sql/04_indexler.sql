/* ============================================================================
   HASTA TAKİP SİSTEMİ - 04 - INDEX'LER
   PK dışındaki sütunlar üzerinde arama amaçlı nonclustered index'ler.
   ============================================================================ */
USE db_HastaneYonetim;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tbl_HastaBilgi_AdSoyad' AND object_id = OBJECT_ID(N'dbo.tbl_HastaBilgi'))
    CREATE NONCLUSTERED INDEX IX_tbl_HastaBilgi_AdSoyad ON dbo.tbl_HastaBilgi (hSoyad, hAd);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tbl_HastaBilgi_Tc' AND object_id = OBJECT_ID(N'dbo.tbl_HastaBilgi'))
    CREATE NONCLUSTERED INDEX IX_tbl_HastaBilgi_Tc ON dbo.tbl_HastaBilgi (hTc);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tbl_HastaBilgi_Tel' AND object_id = OBJECT_ID(N'dbo.tbl_HastaBilgi'))
    CREATE NONCLUSTERED INDEX IX_tbl_HastaBilgi_Tel ON dbo.tbl_HastaBilgi (hTel);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tbl_HastaBilgi_Bolum' AND object_id = OBJECT_ID(N'dbo.tbl_HastaBilgi'))
    CREATE NONCLUSTERED INDEX IX_tbl_HastaBilgi_Bolum ON dbo.tbl_HastaBilgi (hBolum) INCLUDE (hAd, hSoyad);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tbl_HastaBilgi_Durum' AND object_id = OBJECT_ID(N'dbo.tbl_HastaBilgi'))
    CREATE NONCLUSTERED INDEX IX_tbl_HastaBilgi_Durum ON dbo.tbl_HastaBilgi (hDurum) INCLUDE (hAd, hSoyad);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tbl_HastaBilgi_Tarih' AND object_id = OBJECT_ID(N'dbo.tbl_HastaBilgi'))
    CREATE NONCLUSTERED INDEX IX_tbl_HastaBilgi_Tarih ON dbo.tbl_HastaBilgi (hTarih);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tbl_Bolum_Ad' AND object_id = OBJECT_ID(N'dbo.tbl_Bolum'))
    CREATE NONCLUSTERED INDEX IX_tbl_Bolum_Ad ON dbo.tbl_Bolum (bolumAd);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tbl_Durum_Ad' AND object_id = OBJECT_ID(N'dbo.tbl_Durum'))
    CREATE NONCLUSTERED INDEX IX_tbl_Durum_Ad ON dbo.tbl_Durum (durumAd);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tbl_IslemLog_TabloIslem' AND object_id = OBJECT_ID(N'dbo.tbl_IslemLog'))
    CREATE NONCLUSTERED INDEX IX_tbl_IslemLog_TabloIslem ON dbo.tbl_IslemLog (tabloAdi, islemTuru, islemTarihi);
GO

SELECT OBJECT_NAME(i.object_id) AS Tablo, i.name AS IndexAdi, i.type_desc
FROM sys.indexes AS i
JOIN sys.tables AS t ON t.object_id = i.object_id
WHERE i.name LIKE N'IX_%'
ORDER BY Tablo, IndexAdi;
GO
