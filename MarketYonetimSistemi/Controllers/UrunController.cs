using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using MySqlConnector;
using MarketYonetimSistemi.Models;

namespace MarketYonetimSistemi.Controllers
{
    public class UrunController : Controller
    {
        private readonly IConfiguration _configuration;

        public UrunController(IConfiguration configuration)
        {
            _configuration = configuration;
        }

        // Veritabani baglantisi
        private MySqlConnection BaglantiOlustur()
        {
            var connectionString = new MySqlConnectionStringBuilder
            {
                Server = _configuration["MySql:Server"],
                Port = 3306,
                Database = _configuration["MySql:Database"],
                UserID = _configuration["MySql:User"],
                Password = _configuration["MySql:Password"]
            };

            return new MySqlConnection(
                connectionString.ConnectionString);
        }

        // Urunleri listeleme
        public async Task<IActionResult> Index()
        {
            var urunler = new List<Urun>();

            await using var connection = BaglantiOlustur();

            await connection.OpenAsync();

            string sql = "SELECT * FROM vw_UrunBilgileri";

            await using var command =
                new MySqlCommand(sql, connection);

            await using var reader =
                await command.ExecuteReaderAsync();

            while (await reader.ReadAsync())
            {
                urunler.Add(new Urun
                {
                    UrunID = reader.GetInt32("UrunID"),
                    UrunAdi = reader.GetString("UrunAdi"),
                    Barkod = reader.GetString("Barkod"),
                    KategoriAdi = reader.GetString("KategoriAdi"),
                    FirmaAdi = reader.GetString("FirmaAdi"),
                    AlisFiyati = reader.GetDecimal("AlisFiyati"),
                    SatisFiyati = reader.GetDecimal("SatisFiyati"),
                    StokMiktari = reader.GetInt32("StokMiktari")
                });
            }

            return View(urunler);
        }

        // Kategori ve tedarikci seceneklerini getirme
        private async Task<List<SelectListItem>> SecenekleriGetir(
            string sql)
        {
            var liste = new List<SelectListItem>();

            await using var connection = BaglantiOlustur();

            await connection.OpenAsync();

            await using var command =
                new MySqlCommand(sql, connection);

            await using var reader =
                await command.ExecuteReaderAsync();

            while (await reader.ReadAsync())
            {
                liste.Add(new SelectListItem
                {
                    Value = reader.GetInt32(0).ToString(),
                    Text = reader.GetString(1)
                });
            }

            return liste;
        }

        private async Task ListeleriDoldur()
        {
            ViewBag.Kategoriler = await SecenekleriGetir(
                "SELECT KategoriID, KategoriAdi FROM Kategoriler ORDER BY KategoriAdi");

            ViewBag.Tedarikciler = await SecenekleriGetir(
                "SELECT TedarikciID, FirmaAdi FROM Tedarikciler ORDER BY FirmaAdi");
        }
        // Guncellenecek urunun bilgilerini getirme
        [HttpGet]
        public async Task<IActionResult> Guncelle(int id)
        {
            await using var connection = BaglantiOlustur();

            await connection.OpenAsync();

            string sql = "SELECT * FROM Urunler WHERE UrunID = @id";

            await using var command =
                new MySqlCommand(sql, connection);

            command.Parameters.AddWithValue("@id", id);

            await using var reader =
                await command.ExecuteReaderAsync();

            if (!await reader.ReadAsync())
            {
                return NotFound();
            }

            var model = new UrunEkleModel
            {
                UrunAdi = reader.GetString("UrunAdi"),
                Barkod = reader.GetString("Barkod"),
                KategoriID = reader.GetInt32("KategoriID"),
                TedarikciID = reader.GetInt32("TedarikciID"),
                AlisFiyati = reader.GetDecimal("AlisFiyati"),
                SatisFiyati = reader.GetDecimal("SatisFiyati"),
                StokMiktari = reader.GetInt32("StokMiktari")
            };

            ViewBag.UrunID = id;

            await ListeleriDoldur();

            return View(model);
        }

        // Urun bilgilerini guncelleme
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Guncelle(
            int id, UrunEkleModel model)
        {
            ViewBag.UrunID = id;

            if (!ModelState.IsValid)
            {
                await ListeleriDoldur();
                return View(model);
            }

            try
            {
                await using var connection = BaglantiOlustur();

                await connection.OpenAsync();

                string sql = @"
            UPDATE Urunler
            SET UrunAdi = @UrunAdi,
                Barkod = @Barkod,
                KategoriID = @KategoriID,
                TedarikciID = @TedarikciID,
                AlisFiyati = @AlisFiyati,
                SatisFiyati = @SatisFiyati
            WHERE UrunID = @id";

                await using var command =
                    new MySqlCommand(sql, connection);

                command.Parameters.AddWithValue("@id", id);
                command.Parameters.AddWithValue("@UrunAdi", model.UrunAdi.Trim());
                command.Parameters.AddWithValue("@Barkod", model.Barkod.Trim());
                command.Parameters.AddWithValue("@KategoriID", model.KategoriID);
                command.Parameters.AddWithValue("@TedarikciID", model.TedarikciID);
                command.Parameters.AddWithValue("@AlisFiyati", model.AlisFiyati);
                command.Parameters.AddWithValue("@SatisFiyati", model.SatisFiyati);

                int sonuc = await command.ExecuteNonQueryAsync();

                if (sonuc == 0)
                {
                    return NotFound();
                }

                return RedirectToAction(nameof(Index));
            }
            catch (MySqlException ex) when (ex.Number == 1062)
            {
                ModelState.AddModelError(
                    "", "Bu barkod başka bir üründe kullanılıyor.");
            }
            catch (MySqlException ex) when (ex.Number == 1452)
            {
                ModelState.AddModelError(
                    "", "Geçersiz kategori veya tedarikçi.");
            }

            await ListeleriDoldur();

            return View(model);
        }
        // Urun silme
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Sil(int id)
        {
            try
            {
                await using var connection = BaglantiOlustur();

                await connection.OpenAsync();

                string sql = "DELETE FROM Urunler WHERE UrunID = @id";

                await using var command =
                    new MySqlCommand(sql, connection);

                command.Parameters.AddWithValue("@id", id);

                int sonuc = await command.ExecuteNonQueryAsync();

                if (sonuc > 0)
                {
                    TempData["Basari"] = "Ürün başarıyla silindi.";
                }
                else
                {
                    TempData["Hata"] = "Ürün bulunamadı.";
                }
            }
            catch (MySqlException ex) when (ex.Number == 1451)
            {
                TempData["Hata"] =
                    "Bu ürünün geçmiş satış kayıtları bulunduğu için silinemez.";
            }

            return RedirectToAction(nameof(Index));
        }
        // Stok artirma sayfasini acma
        [HttpGet]
        public async Task<IActionResult> Stok()
        {
            ViewBag.Urunler = await SecenekleriGetir(
                @"SELECT UrunID,
          CONCAT(UrunAdi, ' - Mevcut stok: ', StokMiktari)
          FROM Urunler
          ORDER BY UrunAdi");

            return View();
        }

        // Stored Procedure ile stok artirma
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Stok(int urunID, int miktar)
        {
            if (!ModelState.IsValid || urunID <= 0 || miktar <= 0)
            {
                TempData["Hata"] = "Geçerli bir ürün ve miktar giriniz.";

                return RedirectToAction(nameof(Stok));
            }

            try
            {
                await using var connection = BaglantiOlustur();

                await connection.OpenAsync();

                string sql = "CALL sp_StokArtir(@UrunID, @Miktar)";

                await using var command =
                    new MySqlCommand(sql, connection);

                command.Parameters.AddWithValue("@UrunID", urunID);
                command.Parameters.AddWithValue("@Miktar", miktar);

                await command.ExecuteNonQueryAsync();

                TempData["Basari"] = "Stok başarıyla artırıldı.";

                return RedirectToAction(nameof(Index));
            }
            catch (MySqlException ex) when (ex.Number == 1644)
            {
                TempData["Hata"] = ex.Message;

                return RedirectToAction(nameof(Stok));
            }
            catch (MySqlException ex) when (ex.Number == 1264)
            {
                TempData["Hata"] = "Stok miktarı izin verilen sınırı aşıyor.";

                return RedirectToAction(nameof(Stok));
            }
        }
        // Kritik stoktaki urunleri listeleme
        public async Task<IActionResult> KritikStok()
        {
            var urunler = new List<Urun>();

            await using var connection = BaglantiOlustur();

            await connection.OpenAsync();

            string sql = "SELECT * FROM vw_KritikStok ORDER BY StokMiktari";

            await using var command =
                new MySqlCommand(sql, connection);

            await using var reader =
                await command.ExecuteReaderAsync();

            while (await reader.ReadAsync())
            {
                urunler.Add(new Urun
                {
                    UrunID = reader.GetInt32("UrunID"),
                    UrunAdi = reader.GetString("UrunAdi"),
                    StokMiktari = reader.GetInt32("StokMiktari")
                });
            }

            return View(urunler);
        }
        // Urun ekleme sayfasini acma
        [HttpGet]
        public async Task<IActionResult> Ekle()
        {
            await ListeleriDoldur();

            return View(new UrunEkleModel());
        }

        // Yeni urunu veritabanina kaydetme
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Ekle(UrunEkleModel model)
        {
            if (!ModelState.IsValid)
            {
                await ListeleriDoldur();
                return View(model);
            }

            try
            {
                await using var connection = BaglantiOlustur();

                await connection.OpenAsync();

                string sql = @"
                    INSERT INTO Urunler
                    (UrunAdi, Barkod, KategoriID, TedarikciID,
                     AlisFiyati, SatisFiyati, StokMiktari)
                    VALUES
                    (@UrunAdi, @Barkod, @KategoriID, @TedarikciID,
                     @AlisFiyati, @SatisFiyati, @StokMiktari)";

                await using var command =
                    new MySqlCommand(sql, connection);

                command.Parameters.AddWithValue(
                    "@UrunAdi", model.UrunAdi.Trim());

                command.Parameters.AddWithValue(
                    "@Barkod", model.Barkod.Trim());

                command.Parameters.AddWithValue(
                    "@KategoriID", model.KategoriID);

                command.Parameters.AddWithValue(
                    "@TedarikciID", model.TedarikciID);

                command.Parameters.AddWithValue(
                    "@AlisFiyati", model.AlisFiyati);

                command.Parameters.AddWithValue(
                    "@SatisFiyati", model.SatisFiyati);

                command.Parameters.AddWithValue(
                    "@StokMiktari", model.StokMiktari);

                await command.ExecuteNonQueryAsync();

                return RedirectToAction(nameof(Index));
            }
            catch (MySqlException ex) when (ex.Number == 1062)
            {
                ModelState.AddModelError(
                    "", "Bu barkoda sahip bir ürün zaten mevcut.");
            }
            catch (MySqlException ex) when (ex.Number == 1452)
            {
                ModelState.AddModelError(
                    "", "Geçersiz kategori veya tedarikçi.");
            }

            await ListeleriDoldur();

            return View(model);
        }
    }
}
