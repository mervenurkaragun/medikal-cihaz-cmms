# Mini CMMS: Medikal Cihaz Envanteri ve Bakım Takip Aracı

Medikal cihaz envanterinden sonraki önleyici bakım (PM) tarihini hesaplayan,
geciken bakımları listeleyen ve arıza kayıtlarından cihaz bazlı analiz üreten
küçük bir bakım yönetim sistemi (CMMS) örneği. MATLAB ile yazılmıştır.

> Veriler tamamen kurgusaldır, gerçek hasta veya kurum verisi içermez.

## Problem
- Hangi cihazların bakımı gecikti, ne kadar?
- Hangi cihazlar en sık arızalanıyor, ne kadar duruş ve maliyet yarattı?

## Kullanım
MATLAB [R2025b] veya MATLAB Online ile çalışır.
1. Tüm dosyaları aynı klasöre koyun.
2. `cmms.m` dosyasını açıp **Run** düğmesine basın.

## Veri yapısı
- `devices.csv`: device_id, name, brand_model, serial_no, department, risk_class, pm_interval_months, install_date, last_pm_date
- `failures.csv`: device_id, failure_date, description, downtime_hours, repair_cost_try

## Hesaplama mantığı
- **Sonraki bakım** = son bakım tarihi + bakım aralığı (ay)
- **Durum:** gecikmiş (tarih geçti), yaklaşıyor (30 gün içinde), zamanında
- **PM uyum oranı** = gecikmemiş cihaz sayısı / toplam cihaz sayısı
- **MTBF (basitleştirilmiş)** = (kurulumdan bugüne 7/24 saat - toplam duruş) / arıza sayısı

## Çıktılar
- [rapor.xlsx](rapor.xlsx): iki sayfalı Excel raporu (Bakım Durumu, Arıza Analizi). Örnek çıktı, 9 Aralık 2026 tarihli.
- [rapor.csv](rapor.csv): aynı bakım durumu tablosu, GitHub'da doğrudan görüntülenebilir.

Cihaz başına arıza sayısı:

![Arıza grafiği](ariza_grafigi.png)

## Sınırlılıklar
- MTBF hesabı cihazın 7/24 çalıştığını varsayar, gerçekte kullanım saati değişir.
- Bakım aralıkları örnek amaçlıdır, gerçekte üretici önerisi ve kurum politikası belirler.
- Sadece son bakım tarihi tutuluyor, bakım geçmişi ayrı tutulmuyor.

## Geliştirme fikirleri
Kalibrasyon takibi, veritabanı (SQLite), otomatik hatırlatma, web arayüzü.