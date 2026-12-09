%1)veriyi okuma
clear; clc;
bugun = datetime(2026,12,9);   % sabit tarih: çıktı hep aynı olsun
D = readtable('devices.csv', 'TextType','string', 'Encoding','UTF-8');
F = readtable('failures.csv', 'TextType','string', 'Encoding','UTF-8');
D.install_date = datetime(D.install_date);
D.last_pm_date = datetime(D.last_pm_date);
F.failure_date = datetime(F.failure_date);

%2)Sonraki bakım tarihi
D.next_pm=D.last_pm_date + calmonths(D.pm_interval_months);

%3)Durum ve Pm uyum oranı
D.days_left= days(D.next_pm - bugun);
D.status=repmat("Zamanında", height(D),1);
D.status(D.days_left <=30) ="Yaklasıyor";
D.status(D.days_left<0)="Gecikmis";

uyum=100*mean(D.days_left >=0);
fprintf('toplam cihaz: %d\n', height(D));
fprintf('gecikmis:%d\n',sum(D.status=="Gecikmiş"));
fprintf('PM uyum orani: %%%.0f\n',uyum);

%4) Gecikmiş bakım listesi
gecikmis=D(D.days_left <0, {'device_id','name','department','risk_class','next_pm','days_left'});
gecikmis=sortrows(gecikmis,'days_left');
disp(gecikmis)

%5) Arıza analizi ve MTBF
G=groupsummary(F,'device_id','sum',{'downtime_hours','repair_cost_try'});
T = innerjoin(D(:, {'device_id','name','install_date'}), G, 'Keys','device_id');
servis_saat=days(bugun- T.install_date)*24;
T.MTBF_saat=(servis_saat- T.sum_downtime_hours) ./T.GroupCount;
T=sortrows(T,'GroupCount','descend');
disp(T)

%6)Grafik ve rapor
figure;
bar(categorical(T.device_id,T.device_id), T.GroupCount);
title('Cihaz basina ariza sayisi');
ylabel('Ariza sayisi');
grid on;
saveas(gcf,'ariza_grafigi.png');
writetable(D,'rapor.csv', 'Encoding','UTF-8');

fid = fopen('README.md','w'); fclose(fid);
edit(fullfile(pwd,'README.md'))

%7) Excel Raporu
R = D(:, {'device_id','name','department','risk_class','last_pm_date','next_pm','days_left','status'});
R.Properties.VariableNames = {'Cihaz No','Cihaz','Bolum','Risk','Son Bakim','Sonraki Bakim','Kalan Gun','Durum'};
R = sortrows(R, 'Kalan Gun');          % en cok geciken en ustte

if isfile('rapor.xlsx'), delete('rapor.xlsx'); end   % eski dosyayi temizle
writetable(R, 'rapor.xlsx', 'Sheet','Bakim Durumu');
writetable(T, 'rapor.xlsx', 'Sheet','Ariza Analizi');