using System.ComponentModel.DataAnnotations;

namespace MarketYonetimSistemi.Models
{
    public class Satis
    {
        public int SatisID { get; set; }

        [Range(1, int.MaxValue)]
        public int MusteriID { get; set; }

        [Range(1, int.MaxValue)]
        public int PersonelID { get; set; }

        [Range(1, int.MaxValue)]
        public int UrunID { get; set; }

        [Range(1, int.MaxValue)]
        public int Miktar { get; set; } = 1;

        [Required]
        public string OdemeTuru { get; set; } = "Nakit";

        public DateTime SatisTarihi { get; set; }

        public decimal ToplamTutar { get; set; }
    }
}

