CREATE DATABASE IF NOT EXISTS marketDB
CHARACTER SET utf8mb4
COLLATE utf8mb4_turkish_ci;

USE marketDB;

-- 1. Kategoriler tablosu
CREATE TABLE IF NOT EXISTS Kategoriler (
    KategoriID INT AUTO_INCREMENT PRIMARY KEY,
    KategoriAdi VARCHAR(100) NOT NULL UNIQUE,
    Aciklama VARCHAR(255)
);

-- 2. Tedarikciler tablosu
CREATE TABLE IF NOT EXISTS Tedarikciler (
    TedarikciID INT AUTO_INCREMENT PRIMARY KEY,
    FirmaAdi VARCHAR(150) NOT NULL,
    Telefon VARCHAR(20) UNIQUE,
    Email VARCHAR(100),
    Adres VARCHAR(255)
);

-- 3. Urunler tablosu
CREATE TABLE IF NOT EXISTS Urunler (
    UrunID INT AUTO_INCREMENT PRIMARY KEY,
    UrunAdi VARCHAR(150) NOT NULL,
    Barkod VARCHAR(30) NOT NULL UNIQUE,
    KategoriID INT NOT NULL,
    TedarikciID INT NOT NULL,
    AlisFiyati DECIMAL(10,2) NOT NULL,
    SatisFiyati DECIMAL(10,2) NOT NULL,
    StokMiktari INT NOT NULL DEFAULT 0,

    CHECK (AlisFiyati >= 0),
    CHECK (SatisFiyati >= 0),
    CHECK (StokMiktari >= 0),

    FOREIGN KEY (KategoriID)
        REFERENCES Kategoriler(KategoriID),

    FOREIGN KEY (TedarikciID)
        REFERENCES Tedarikciler(TedarikciID)
);

-- 4. Musteriler tablosu
CREATE TABLE IF NOT EXISTS Musteriler (
    MusteriID INT AUTO_INCREMENT PRIMARY KEY,
    Ad VARCHAR(50) NOT NULL,
    Soyad VARCHAR(50) NOT NULL,
    Telefon VARCHAR(20) UNIQUE,
    Email VARCHAR(100) UNIQUE,
    KayitTarihi DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 5. Personeller tablosu
CREATE TABLE IF NOT EXISTS Personeller (
    PersonelID INT AUTO_INCREMENT PRIMARY KEY,
    Ad VARCHAR(50) NOT NULL,
    Soyad VARCHAR(50) NOT NULL,
    Telefon VARCHAR(20) UNIQUE,
    Gorev VARCHAR(50) NOT NULL,
    Maas DECIMAL(10,2) NOT NULL,
    IseGirisTarihi DATE NOT NULL,

    CHECK (Maas >= 0)
);

-- 6. Satislar tablosu
CREATE TABLE IF NOT EXISTS Satislar (
    SatisID INT AUTO_INCREMENT PRIMARY KEY,
    MusteriID INT,
    PersonelID INT NOT NULL,
    SatisTarihi DATETIME DEFAULT CURRENT_TIMESTAMP,
    OdemeTuru VARCHAR(20) NOT NULL,

    CHECK (OdemeTuru IN ('Nakit', 'Kart')),

    FOREIGN KEY (MusteriID)
        REFERENCES Musteriler(MusteriID),

    FOREIGN KEY (PersonelID)
        REFERENCES Personeller(PersonelID)
);

-- 7. SatisDetaylari tablosu
CREATE TABLE IF NOT EXISTS SatisDetaylari (
    DetayID INT AUTO_INCREMENT PRIMARY KEY,
    SatisID INT NOT NULL,
    UrunID INT NOT NULL,
    Miktar INT NOT NULL,
    BirimFiyat DECIMAL(10,2) NOT NULL,

    CHECK (Miktar > 0),
    CHECK (BirimFiyat >= 0),

    UNIQUE (SatisID, UrunID),

    FOREIGN KEY (SatisID)
        REFERENCES Satislar(SatisID),

    FOREIGN KEY (UrunID)
        REFERENCES Urunler(UrunID)
);

-- Kategorilere ekleme
INSERT INTO Kategoriler
(KategoriID, KategoriAdi, Aciklama)
VALUES
(1, 'Gida', 'Temel gida urunleri'),
(2, 'Icecek', 'Sicak ve soguk icecekler'),
(3, 'Temizlik', 'Ev temizlik urunleri'),
(4, 'Kisisel Bakim', 'Kisisel bakim urunleri'),
(5, 'Atistirmalik', 'Paketli atistirmaliklar')
ON DUPLICATE KEY UPDATE KategoriID = KategoriID;

-- Tedarikcilere ekleme
INSERT INTO Tedarikciler
(TedarikciID, FirmaAdi, Telefon, Email, Adres)
VALUES
(1, 'Akdeniz Gida', '00000000001', 'test01@example.com', 'Mersin'),
(2, 'Toros Icecek', '00000000002', 'test02@example.com', 'Adana'),
(3, 'Temiz Ev', '00000000003', 'test03@example.com', 'Ankara'),
(4, 'Bakim Market', '00000000004', 'test04@example.com', 'Istanbul')
ON DUPLICATE KEY UPDATE TedarikciID = TedarikciID;

-- Urun ekleme
INSERT INTO Urunler
(UrunID, UrunAdi, Barkod, KategoriID, TedarikciID,
 AlisFiyati, SatisFiyati, StokMiktari)
VALUES
(1, 'Ekmek', '100001', 1, 1, 8, 12, 50),
(2, 'Sut', '100002', 1, 1, 25, 35, 30),
(3, 'Makarna', '100003', 1, 1, 15, 25, 40),
(4, 'Su', '100004', 2, 2, 3, 8, 100),
(5, 'Meyve Suyu', '100005', 2, 2, 15, 25, 25),
(6, 'Deterjan', '100006', 3, 3, 80, 120, 15),
(7, 'Sabun', '100007', 3, 3, 12, 20, 4),
(8, 'Sampuan', '100008', 4, 4, 60, 95, 3),
(9, 'Cikolata', '100009', 5, 1, 15, 25, 45),
(10, 'Cips', '100010', 5, 1, 20, 35, 5)
ON DUPLICATE KEY UPDATE UrunID = UrunID;

-- Musteri ekleme
INSERT INTO Musteriler
(MusteriID, Ad, Soyad, Telefon, Email)
VALUES
(1, 'Ahmet', 'Yilmaz', '00000000005', 'test05@example.com'),
(2, 'Ayse', 'Demir', '00000000006', 'test06@example.com'),
(3, 'Mehmet', 'Kaya', '00000000007', 'test07@example.com'),
(4, 'Zeynep', 'Celik', '00000000008', 'test08@example.com'),
(5, 'Ali', 'Sahin', '00000000009', 'test09@example.com')
ON DUPLICATE KEY UPDATE MusteriID = MusteriID;

-- Personel ekleme
INSERT INTO Personeller
(PersonelID, Ad, Soyad, Telefon, Gorev, Maas, IseGirisTarihi)
VALUES
(1, 'Burak', 'Kaya', '00000000010', 'Mudur', 45000, '2025-01-01'),
(2, 'Elif', 'Demir', '00000000011', 'Kasiyer', 30000, '2025-03-15'),
(3, 'Mert', 'Celik', '00000000012', 'Depo Gorevlisi', 32000, '2025-06-01')
ON DUPLICATE KEY UPDATE PersonelID = PersonelID;

-- Satis ekleme
INSERT INTO Satislar
(SatisID, MusteriID, PersonelID, SatisTarihi, OdemeTuru)
VALUES
(1, 1, 2, '2026-11-25 10:30:00', 'Nakit'),
(2, 2, 2, '2026-11-25 12:15:00', 'Kart'),
(3, 3, 1, '2026-11-26 14:20:00', 'Kart'),
(4, 4, 2, '2026-11-26 16:45:00', 'Nakit'),
(5, 5, 2, '2026-11-27 09:10:00', 'Kart')
ON DUPLICATE KEY UPDATE SatisID = SatisID;

-- Satis detaylari ekleme
INSERT INTO SatisDetaylari
(DetayID, SatisID, UrunID, Miktar, BirimFiyat)
VALUES
(1, 1, 1, 2, 12),
(2, 1, 2, 1, 35),
(3, 2, 4, 3, 8),
(4, 2, 10, 1, 35),
(5, 3, 6, 1, 120),
(6, 3, 7, 2, 20),
(7, 4, 8, 1, 95),
(8, 4, 9, 2, 25),
(9, 5, 3, 2, 25),
(10, 5, 5, 2, 25)
ON DUPLICATE KEY UPDATE DetayID = DetayID;

/*
SELECT
    SatisID,
    SUM(Miktar * BirimFiyat) AS ToplamTutar
FROM SatisDetaylari
GROUP BY SatisID;
*/

-- 1. Urun bilgileri view
CREATE OR REPLACE VIEW vw_UrunBilgileri AS
SELECT
    u.UrunID,
    u.UrunAdi,
    u.Barkod,
    k.KategoriAdi,
    t.FirmaAdi,
    u.AlisFiyati,
    u.SatisFiyati,
    u.StokMiktari
FROM Urunler u
JOIN Kategoriler k ON u.KategoriID = k.KategoriID
JOIN Tedarikciler t ON u.TedarikciID = t.TedarikciID;

-- 2. Kritik stok view
CREATE OR REPLACE VIEW vw_KritikStok AS
SELECT
    UrunID,
    UrunAdi,
    StokMiktari
FROM Urunler
WHERE StokMiktari <= 5;

-- 3. Satis ozeti view
CREATE OR REPLACE VIEW vw_SatisOzeti AS
SELECT
    s.SatisID,
    CONCAT(m.Ad, ' ', m.Soyad) AS Musteri,
    CONCAT(p.Ad, ' ', p.Soyad) AS Personel,
    s.SatisTarihi,
    s.OdemeTuru,
    SUM(sd.Miktar * sd.BirimFiyat) AS ToplamTutar
FROM Satislar s
LEFT JOIN Musteriler m ON s.MusteriID = m.MusteriID
JOIN Personeller p ON s.PersonelID = p.PersonelID
JOIN SatisDetaylari sd ON s.SatisID = sd.SatisID
GROUP BY
    s.SatisID, m.Ad, m.Soyad,
    p.Ad, p.Soyad, s.SatisTarihi, s.OdemeTuru;

-- 4. Musteri harcamalari view
CREATE OR REPLACE VIEW vw_MusteriHarcamalari AS
SELECT
    m.MusteriID,
    m.Ad,
    m.Soyad,
    COUNT(DISTINCT s.SatisID) AS SatisSayisi,
    COALESCE(SUM(sd.Miktar * sd.BirimFiyat), 0)
        AS ToplamHarcama
FROM Musteriler m
LEFT JOIN Satislar s ON m.MusteriID = s.MusteriID
LEFT JOIN SatisDetaylari sd ON s.SatisID = sd.SatisID
GROUP BY m.MusteriID, m.Ad, m.Soyad;

-- 5. Gunluk gelir view
CREATE OR REPLACE VIEW vw_GunlukGelir AS
SELECT
    DATE(s.SatisTarihi) AS Tarih,
    COUNT(DISTINCT s.SatisID) AS SatisSayisi,
    SUM(sd.Miktar * sd.BirimFiyat) AS ToplamGelir
FROM Satislar s
JOIN SatisDetaylari sd ON s.SatisID = sd.SatisID
GROUP BY DATE(s.SatisTarihi);

-- 1. Stok artirma procedure
DROP PROCEDURE IF EXISTS sp_StokArtir;

DELIMITER $$

CREATE PROCEDURE sp_StokArtir(
    IN p_UrunID INT,
    IN p_Miktar INT
)
BEGIN
    IF p_Miktar IS NULL OR p_Miktar <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Miktar pozitif olmalidir';
    END IF;

    UPDATE Urunler
    SET StokMiktari = StokMiktari + p_Miktar
    WHERE UrunID = p_UrunID;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Urun bulunamadi';
    END IF;
END $$

DELIMITER ;

-- 2. Satis yapma procedure
DROP PROCEDURE IF EXISTS sp_SatisYap;

DELIMITER $$

CREATE PROCEDURE sp_SatisYap(
    IN p_MusteriID INT,
    IN p_PersonelID INT,
    IN p_UrunID INT,
    IN p_Miktar INT,
    IN p_OdemeTuru VARCHAR(20)
)
BEGIN
    DECLARE v_Fiyat DECIMAL(10,2);
    DECLARE v_SatisID INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_Miktar IS NULL OR p_Miktar <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gecersiz satis miktari';
    END IF;

    UPDATE Urunler
    SET StokMiktari = StokMiktari - p_Miktar
    WHERE UrunID = p_UrunID
    AND StokMiktari >= p_Miktar;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Yetersiz stok veya urun bulunamadi';
    END IF;

    SELECT SatisFiyati INTO v_Fiyat
    FROM Urunler
    WHERE UrunID = p_UrunID;

    INSERT INTO Satislar
    (MusteriID, PersonelID, OdemeTuru)
    VALUES
    (p_MusteriID, p_PersonelID, p_OdemeTuru);

    SET v_SatisID = LAST_INSERT_ID();

    INSERT INTO SatisDetaylari
    (SatisID, UrunID, Miktar, BirimFiyat)
    VALUES
    (v_SatisID, p_UrunID, p_Miktar, v_Fiyat);

    COMMIT;
END $$

DELIMITER ;

-- 1. Satis toplami fonksiyonu
DROP FUNCTION IF EXISTS fn_SatisToplami;

DELIMITER $$

CREATE FUNCTION fn_SatisToplami(p_SatisID INT)
RETURNS DECIMAL(14,2)
READS SQL DATA
BEGIN
    DECLARE v_Toplam DECIMAL(14,2);

    SELECT COALESCE(SUM(Miktar * BirimFiyat), 0)
    INTO v_Toplam
    FROM SatisDetaylari
    WHERE SatisID = p_SatisID;

    RETURN v_Toplam;
END $$

DELIMITER ;

-- 2. Musteri harcamasi fonksiyonu
DROP FUNCTION IF EXISTS fn_MusteriHarcamasi;

DELIMITER $$

CREATE FUNCTION fn_MusteriHarcamasi(p_MusteriID INT)
RETURNS DECIMAL(14,2)
READS SQL DATA
BEGIN
    DECLARE v_Toplam DECIMAL(14,2);

    SELECT COALESCE(SUM(sd.Miktar * sd.BirimFiyat), 0)
    INTO v_Toplam
    FROM Satislar s
    JOIN SatisDetaylari sd
        ON s.SatisID = sd.SatisID
    WHERE s.MusteriID = p_MusteriID;

    RETURN v_Toplam;
END $$

DELIMITER ;

/*
USE marketDB;

SHOW INDEX FROM Urunler;
SHOW INDEX FROM Satislar;
*/

/*
USE marketDB;

-- INDEX ONCESI PERFORMANS TESTI

EXPLAIN SELECT * FROM Urunler
WHERE UrunAdi = 'Ekmek';

EXPLAIN SELECT * FROM Urunler
WHERE StokMiktari <= 5;

EXPLAIN SELECT * FROM Satislar
WHERE SatisTarihi >= '2026-11-26';
*/

USE marketDB;

-- Urun adi indeksi
CREATE INDEX idx_UrunAdi
ON Urunler(UrunAdi);

-- Stok miktari indeksi
CREATE INDEX idx_StokMiktari
ON Urunler(StokMiktari);

-- Satis tarihi indeksi
CREATE INDEX idx_SatisTarihi
ON Satislar(SatisTarihi);

/*
USE marketDB;

SHOW INDEX FROM Urunler;
SHOW INDEX FROM Satislar;
*/

/*
USE marketDB;

-- INDEX SONRASI PERFORMANS TESTI

EXPLAIN SELECT * FROM Urunler
WHERE UrunAdi = 'Ekmek';

EXPLAIN SELECT * FROM Urunler
WHERE StokMiktari <= 5;

EXPLAIN SELECT * FROM Satislar
WHERE SatisTarihi >= '2026-11-26';
*/

USE marketDB;

-- Musteri bilgilerini maskeleme
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_MusteriMaskeleme AS
SELECT
    MusteriID,
    Ad,
    Soyad,
    CASE
        WHEN CHAR_LENGTH(Telefon) > 6 THEN
            CONCAT(
                LEFT(Telefon, 4),
                REPEAT('*', CHAR_LENGTH(Telefon) - 6),
                RIGHT(Telefon, 2)
            )
        ELSE REPEAT('*', CHAR_LENGTH(Telefon))
    END AS Telefon,
    CONCAT('***@', SUBSTRING_INDEX(Email, '@', -1)) AS Email
FROM Musteriler;

/*
USE marketDB;
SELECT * FROM vw_MusteriMaskeleme;
*/

USE marketDB;

-- Kullanici rolleri
CREATE ROLE IF NOT EXISTS 'market_yonetici';
CREATE ROLE IF NOT EXISTS 'market_kasiyer';

-- Yonetici yetkileri
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE
ON marketDB.*
TO 'market_yonetici';

-- Kasiyer urun goruntuleme yetkisi
GRANT SELECT (UrunID, UrunAdi, Barkod, SatisFiyati, StokMiktari)
ON marketDB.Urunler
TO 'market_kasiyer';

-- Kasiyer maskelenmis musteri bilgileri
GRANT SELECT
ON marketDB.vw_MusteriMaskeleme
TO 'market_kasiyer';

-- Kasiyer satis yapma yetkisi
GRANT EXECUTE
ON PROCEDURE marketDB.sp_SatisYap
TO 'market_kasiyer';

/*
SHOW GRANTS FOR 'market_yonetici';
SHOW GRANTS FOR 'market_kasiyer';
*/

USE marketDB;

-- Yonetici kullanicisi
CREATE USER IF NOT EXISTS 'market_admin'@'localhost'
IDENTIFIED BY RANDOM PASSWORD;

-- Kasiyer kullanicisi
CREATE USER IF NOT EXISTS 'market_calisan'@'localhost'
IDENTIFIED BY RANDOM PASSWORD;

-- Rollerinin atanmasi
GRANT 'market_yonetici'
TO 'market_admin'@'localhost';

GRANT 'market_kasiyer'
TO 'market_calisan'@'localhost';

-- Varsayilan rollerin belirlenmesi
SET DEFAULT ROLE 'market_yonetici'
TO 'market_admin'@'localhost';

SET DEFAULT ROLE 'market_kasiyer'
TO 'market_calisan'@'localhost';

/*
SHOW GRANTS FOR 'market_admin'@'localhost';
SHOW GRANTS FOR 'market_calisan'@'localhost';
*/