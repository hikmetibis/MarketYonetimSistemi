namespace MarketYonetimSistemi.Models
{
    public class Urun
    {
        public int UrunID { get; set; }

        public string UrunAdi { get; set; } = "";

        public string Barkod { get; set; } = "";

        public string KategoriAdi { get; set; } = "";

        public string FirmaAdi { get; set; } = "";

        public decimal AlisFiyati { get; set; }

        public decimal SatisFiyati { get; set; }

        public int StokMiktari { get; set; }
    }
}
