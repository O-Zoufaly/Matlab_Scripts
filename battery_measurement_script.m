clc
clear all
close all

%%  Measurement with power saving ON and OFF display

dbfile = "battery_data_running_fullbright.db";
conn = sqlite(dbfile);

tablename = "battery_logs";
batteryData = sqlread(conn,tablename);
batteryData = batteryData(1:215,:);


time = zeros(length(batteryData.timestamp),1);

for i = 1:length(batteryData.timestamp)
    parts = sscanf(batteryData.timestamp(i), '%d:%d:%d:%d');

time(i) = parts(1)*3600000 + ...
     parts(2)*60000 + ...
     parts(3)*1000 + ...
     parts(4);
end

time = time - time(1);
% to seconds
time = time /(1000*60);

figure(1)
plot(time, batteryData.battery0)
xlabel("t [min]")
ylabel("Stav baterie [%]")

hold on
plot(time, batteryData.battery1)

%Power saving on

dbfile = "battery_data_running_lowpowdisp.db";
conn = sqlite(dbfile);

tablename = "battery_logs";
batteryData = sqlread(conn,tablename);


time = zeros(length(batteryData.timestamp),1);

for i = 1:length(batteryData.timestamp)
    parts = sscanf(batteryData.timestamp(i), '%d:%d:%d:%d');

time(i) = parts(1)*3600000 + ...
     parts(2)*60000 + ...
     parts(3)*1000 + ...
     parts(4);
end

time = time - time(1);
% to seconds
time = time /(1000*60);

plot(time, batteryData.battery0)
xlabel("t [min]")
ylabel("Stav baterie [%]")

hold on
plot(time, batteryData.battery1)
legend("Periférní modul - normální režim","Uzlový modul - normální režim", ...
    "Periférní modul - úsporný režim","Uzlový modul - úsporný režim")

%%  Charging time

dbfile = "battery_data_charging.db";
conn = sqlite(dbfile);

tablename = "battery_logs";
batteryData = sqlread(conn,tablename);
%batteryData = batteryData(1:215,:);


time = zeros(length(batteryData.timestamp),1);

for i = 1:length(batteryData.timestamp)
    parts = sscanf(batteryData.timestamp(i), '%d:%d:%d:%d');

time(i) = parts(1)*3600000 + ...
     parts(2)*60000 + ...
     parts(3)*1000 + ...
     parts(4);
end

time = time - time(1);
% to seconds
time = time /(1000*60);

figure(2)
plot(time, batteryData.battery0)
xlabel("t [min]")
ylabel("Stav baterie [%]")
xlim([0 42])
hold on
plot(time, batteryData.battery1)
legend("Periférní modul","Uzlový modul",Location="southeast")
