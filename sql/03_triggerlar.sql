/* ============================================================================
   HASTA TAKİP SİSTEMİ - 03 - TRIGGER'LAR
   tbl_HastaBilgi üzerindeki INSERT / UPDATE / DELETE işlemlerini otomatik
   olarak tbl_IslemLog tablosuna kaydeder (denetim / log).
   ============================================================================ */
USE db_HastaneYonetim;
GO

CREATE OR ALTER TRIGGER dbo.trg_tbl_HastaBilgi_Insert
ON dbo.tbl_HastaBilgi
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tbl_IslemLog (tabloAdi, islemTuru, kayitID, aciklama)
    SELECT
        N'tbl_HastaBilgi',
        N'INSERT',
        i.ID,
        CONCAT(N'Yeni hasta eklendi: ', i.hAd, N' ', i.hSoyad)
    FROM inserted AS i;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_tbl_HastaBilgi_Update
ON dbo.tbl_HastaBilgi
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tbl_IslemLog (tabloAdi, islemTuru, kayitID, aciklama)
    SELECT
        N'tbl_HastaBilgi',
        N'UPDATE',
        i.ID,
        CONCAT(N'Hasta güncellendi: ', i.hAd, N' ', i.hSoyad)
    FROM inserted AS i;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_tbl_HastaBilgi_Delete
ON dbo.tbl_HastaBilgi
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tbl_IslemLog (tabloAdi, islemTuru, kayitID, aciklama)
    SELECT
        N'tbl_HastaBilgi',
        N'DELETE',
        d.ID,
        CONCAT(N'Hasta silindi: ', d.hAd, N' ', d.hSoyad)
    FROM deleted AS d;
END;
GO

SELECT name AS TriggerAdi, OBJECT_NAME(parent_id) AS Tablo
FROM sys.triggers
WHERE parent_class = 1 AND is_ms_shipped = 0
ORDER BY name;
GO
