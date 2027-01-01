![Al ve Götür — Flutter mobil mağaza](docs/gorseller/kapak-a9cad58d.png)

<p align="center">
  <a href="#ekranlar">Ekranlar</a> &nbsp; · &nbsp;
  <a href="#kurulum">Kurulum</a> &nbsp; · &nbsp;
  <a href="#mimari">Mimari</a> &nbsp; · &nbsp;
  <a href="#testler">Testler</a> &nbsp; · &nbsp;
  <a href="LICENSE">MIT Lisansı</a>
</p>

**Al ve Götür**, Flutter ile geliştirdiğim Türkçe bir alışveriş uygulaması. Ürün kataloğunu [Fake Store API](https://fakestoreapi.com/products) üzerinden alıyor. Kullanıcılar ürünleri karşılaştırabiliyor, favorilerine ekleyebiliyor ve kupon kullanarak örnek bir sipariş oluşturabiliyor.

## Ekranlar

### Keşfet · Ürün detayı · Favoriler

<p align="center">
  <a href="docs/gorseller/kesfet-e210c8cd.png"><img width="31%" src="docs/gorseller/kesfet-e210c8cd.png" alt="Ürün arama, kategori filtreleri ve günün seçimi"></a>
  <a href="docs/gorseller/urun-detayi-a889a302.png"><img width="31%" src="docs/gorseller/urun-detayi-a889a302.png" alt="Ürün açıklaması, puanı ve adet seçimi"></a>
  <a href="docs/gorseller/favoriler-85820e6a.png"><img width="31%" src="docs/gorseller/favoriler-85820e6a.png" alt="Kullanıcının favorilerine eklediği ürünler"></a>
</p>

Ürünleri isme veya açıklamaya göre ara, kategoriyle filtrele ve fiyat ya da puana göre sırala. Ürün kartındaki **+** ile sepete tek ürün ekleyebilir, detay ekranından adedi seçebilirsin.

### Sepet · Ödeme · Profil

<p align="center">
  <a href="docs/gorseller/sepet-da8097f0.png"><img width="31%" src="docs/gorseller/sepet-da8097f0.png" alt="Üç ürün içeren sepet ve ara toplam"></a>
  <a href="docs/gorseller/odeme-c1260ed9.png"><img width="31%" src="docs/gorseller/odeme-c1260ed9.png" alt="KUPON10 indirimi uygulanan örnek ödeme"></a>
  <a href="docs/gorseller/profil-897c4039.png"><img width="31%" src="docs/gorseller/profil-897c4039.png" alt="Profil ve son siparişin kayıtlı tutarı"></a>
</p>

Bu örnekte üç ürünün toplamı **143,24 USD**. `KUPON10` ile **14,32 USD** indirim uygulanıyor. Sipariş tamamlandığında sepet boşalıyor ve **128,92 USD** tutarındaki sipariş profilde görünüyor.

<sub>Görseller, Flutter arayüzünden 824 × 1784 piksel olarak alındı. Ürünler Fake Store API’den, kullanıcı bilgileri örnek bir hesaptan geliyor. Görselleri büyütmek için üzerlerine tıklayabilirsin.</sub>

## Kurulum

Flutter SDK, Dart 3.7 veya uyumlu bir Dart 3 sürümü ve bir Android cihaz ya da emülatör gerekiyor. Katalog ve ürün görselleri için internet bağlantısı yeterli. API anahtarı gerekmiyor.

```bash
git clone https://github.com/BerkeKeklicek/e-ticaret-uygulamasi.git
cd e-ticaret-uygulamasi
flutter pub get
flutter run
```

**İlk deneme için** misafir olarak devam et veya cihazında bir hesap oluştur. Sepete ürün ekleyip **Ödemeye geç** seçeneğine dokun. En az 20 USD tutarındaki sepetlerde `KUPON10` ile %10, en az 100 USD tutarındaki sepetlerde `KUPON50` ile %50 indirim uygulanır.

> [!NOTE]
> Ödeme ekranı bir simülasyondur. Kart bilgisi istenmez, para çekilmez ve satıcıya sipariş gönderilmez. Deneme sırasında örnek kişisel bilgiler ve başka yerde kullanmadığın bir parola kullan.

## Mimari

Uygulamada **MVVM** yaklaşımını kullandım. Ekranlar, kullanıcı etkileşimlerini ilgili ViewModel’e iletiyor. **Provider** ve **ChangeNotifier**, değişen verileri ilgili bileşenlere aktarıyor.

| Bileşen | Sorumluluk |
| --- | --- |
| [Oturum yönetimi](lib/main.dart) | Uygulama açıldığında oturumu geri yükler. Hesap değiştiğinde önceki ekranları ve hesaba bağlı durumu yeniler. |
| [Ürün servisi](lib/services/product_service.dart) | Dio ile ürünleri API’den alır ve ağ hatalarını işler. |
| [Katalog](lib/viewmodels/product_viewmodel.dart) | Arama metnini ve kategori seçimini birlikte uygular. |
| [Sepet ve siparişler](lib/services/shop_store.dart) | Kayıt işlemlerini sıraya alır. Sepeti ve sipariş geçmişini aynı kayıtta günceller. |
| [Hesaplar](lib/services/user_service.dart) | Yerel profilleri yönetir. Eski parola kayıtlarını kullanıcıya özgü rastgele tuzla PBKDF2-HMAC-SHA256 biçimine taşır. |
| [Ortak arayüz](lib/views/store_ui.dart) | Renkleri, yazı stillerini, adet seçiciyi ve ödeme çubuğunu ortak bileşenlerde toplar. |

### Sipariş kaydedilemezse ne olur?

Kullanıcı siparişi onayladığında uygulama önce sepetin değişmediğini kontrol eder. Ardından yeni siparişle boş sepeti tek kayıtta saklar. Kayıt başarılı olursa ekran güncellenir. İşlem başarısız olursa kullanıcı sepetini kaybetmeden yeniden deneyebilir.

### Yerel verilerin sınırları

Hesaplar, favoriler, sepet ve siparişler **SharedPreferences** ile cihazda tutulur. Her hesabın verileri ayrıdır. Aynı cihazdaki misafir oturumları ortak alışveriş geçmişini kullanır. Cihazlar arasında eşitleme ve sunucu üzerinden kimlik doğrulama yoktur. Bu depolama yaklaşımı gerçek ödeme işlemleri için tasarlanmamıştır.

## Testler

```bash
flutter analyze
flutter test
```

[Dokuz otomatik test](test/widget_test.dart), canlı API bağlantısı gerektirmeden aşağıdaki davranışları kontrol eder.

- **Katalog ve sepet** — Ürün puanlarının okunması, art arda ekleme, adet değişiklikleri ve toplamın ekrana yansıması.
- **Hesaplar** — Favorilerin ve alışveriş verilerinin kullanıcıya göre ayrılması, eski parolaların taşınması ve oturumun geri yüklenmesi.
- **Siparişler** — Başarısız kayıtta sepetin korunması, yinelenen siparişlerin önlenmesi ve sipariş içeriğinin saklanması.

---

[Şükrü Berke Keklicek](https://github.com/BerkeKeklicek) · [MIT Lisansı](LICENSE)
