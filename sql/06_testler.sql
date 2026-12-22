/* ============================================================================
   HASTA TAKİP SİSTEMİ - 06 - DOĞRULAMA / TEST
   CRUD prosedürleri, trigger logları, index'ler ve özel sorguları dener.
   Test kaydı transaction içinde eklenip geri alınır; veriler bozulmaz.
   ============================================================================ */
USE db_HastaneYonetim;
GO

PRINT N'--- Nesne envanteri ---';
SELECT 'Tablo' AS Nesne, COUNT(*) AS Adet FROM sys.tables WHERE name LIKE 'tbl[_]%'
UNION ALL
SELECT 'Stored Procedure', COUNT(*) FROM sys.procedures WHERE name NOT LIKE 'sp[_]%diagram%'
UNION ALL
SELECT 'Trigger', COUNT(*) FROM sys.triggers WHERE parent_class = 1 AND is_ms_shipped = 0
UNION ALL
SELECT 'PK dışı index', COUNT(*)
FROM sys.indexes AS i
JOIN sys.tables AS t ON t.object_id = i.object_id
WHERE t.is_ms_shipped = 0 AND i.name LIKE 'IX[_]%';
GO

PRINT N'--- İstatistik prosedürleri ---';
EXEC dbo.sp_ToplamHastaSayisi;
EXEC dbo.sp_YasOrtalamasi;
EXEC dbo.sp_ErkekHastaSayisi;
EXEC dbo.sp_KadinHastaSayisi;
EXEC dbo.sp_ExHastaSayisi;
GO

PRINT N'--- Özel sorgu prosedürleri ---';
EXEC dbo.sp_EnCokYatisYapilanBolum;
EXEC dbo.sp_EnYasliHastalar;
EXEC dbo.sp_AylikYatisSayilari;
EXEC dbo.sp_DurumDagilimi;
EXEC dbo.sp_CinsiyetDagilimi;
GO

PRINT N'--- Akıllı triyaj (yaratıcı özellik) ---';
EXEC dbo.sp_AkilliTriyaj;
GO

PRINT N'--- Trigger testi (transaction geri alınır) ---';
BEGIN TRANSACTION;

    DECLARE @oncekiLog INT = (SELECT COUNT(*) FROM dbo.tbl_IslemLog);

    EXEC dbo.Kaydet
        @ad = 'Test', @soyad = 'Hasta', @tc = '10000000146', @tel = '05001112233',
        @yas = 30, @cins = 'erkek', @sikayet = 'Test şikayeti',
        @tarih = '2026-12-19', @durum = 1, @bolum = 3, @ex = 0;

    DECLARE @testID INT = (SELECT ID FROM dbo.tbl_HastaBilgi WHERE hTc = '10000000146');

    EXEC dbo.guncelle
        @id = @testID, @ad = 'Test', @soyad = 'Guncellendi', @tc = '10000000146',
        @tel = '05001112233', @yas = 31, @cins = 'erkek', @sikayet = 'Güncel şikayet',
        @tarih = '2026-12-19', @durum = 2, @bolum = 3, @ex = 0;

    EXEC dbo.sil @id = @testID;

    SELECT islemTuru, kayitID, aciklama
    FROM dbo.tbl_IslemLog
    WHERE logID > (SELECT ISNULL(MAX(logID), 0) FROM dbo.tbl_IslemLog) - 3
    ORDER BY logID;

ROLLBACK TRANSACTION;
GO

PRINT N'--- Son işlem logları ---';
EXEC dbo.sp_IslemLoglariniListele;
GO
