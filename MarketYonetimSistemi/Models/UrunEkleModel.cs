using System.ComponentModel.DataAnnotations;

namespace MarketYonetimSistemi.Models
{
    public class UrunEkleModel
    {
        [Required(ErrorMessage = "Ürün adı zorunludur.")]
        [StringLength(150)]
        public string UrunAdi { get; set; } = "";

        [Required(ErrorMessage = "Barkod zorunludur.")]
        [StringLength(30)]
        public string Barkod { get; set; } = "";

        [Range(1, int.MaxValue, ErrorMessage = "Kategori seçiniz.")]
        public int KategoriID { get; set; }

        [Range(1, int.MaxValue, ErrorMessage = "Tedarikçi seçiniz.")]
        public int TedarikciID { get; set; }

        [Required]
        [Range(0, 99999999.99)]
        public decimal? AlisFiyati { get; set; }

        [Required]
        [Range(0, 99999999.99)]
        public decimal? SatisFiyati { get; set; }

        [Range(0, int.MaxValue)]
        public int StokMiktari { get; set; }
    }
}
