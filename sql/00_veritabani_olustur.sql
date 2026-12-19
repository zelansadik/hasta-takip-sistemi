/* ============================================================================
   HASTA TAKİP SİSTEMİ - VTYS Final Projesi
   00 - Veritabanını oluşturur (yoksa).
   Çalıştırma: sqlcmd -S localhost -E -C -f 65001 -b -i sql\00_veritabani_olustur.sql
   ============================================================================ */
IF DB_ID(N'db_HastaneYonetim') IS NULL
BEGIN
    CREATE DATABASE db_HastaneYonetim;
    PRINT N'db_HastaneYonetim veritabanı oluşturuldu.';
END
ELSE
    PRINT N'db_HastaneYonetim veritabanı zaten mevcut.';
GO

USE db_HastaneYonetim;
GO
