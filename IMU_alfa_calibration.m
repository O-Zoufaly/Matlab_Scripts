clc
clear all
close all

%% Load data

dbfile = "sql_soubory/IMU_data_coronal_alfa.db";
conn = sqlite(dbfile);

tablename = "IMU_logs";
coronalData = sqlread(conn,tablename);

dbfile = "sql_soubory/IMU_data_sagital_alfa.db";
conn = sqlite(dbfile);

tablename = "IMU_logs";
sagitalData = sqlread(conn,tablename);

clear("conn")

sagitalData = sagitalData(5:end,:);
coronalData = coronalData(5:end,:);

%% Complementary filter - sagital

sagitalAcc1 = sagitalData.accelerometer(1:2:end);
sagitalGyro1 = sagitalData.calGyro(1:2:end);

sagitalAcc2 = sagitalData.accelerometer(2:2:end);
sagitalGyro2 = sagitalData.calGyro(2:2:end);

timeStamp = sagitalData.timestamp(1:2:end);

time = zeros(length(timeStamp),1);
for i = 1:length(time)
    parts = sscanf(timeStamp(i), '%d:%d:%d:%d');

time(i) = parts(1)*3600000 + ...
     parts(2)*60000 + ...
     parts(3)*1000 + ...
     parts(4);
end

time = time - time(1);
time = time/1000;

tmp1 = sagitalAcc1(1);
tmp2 = sagitalAcc2(1);


for i = 1:length(time)
    tmp1 = tmp1 + sagitalGyro1(i);
    sagitalGyro1(i) = tmp1;

    tmp2 = tmp2 + sagitalGyro2(i);
    sagitalGyro2(i) = tmp2;
end

figure(1)
plot(time,sagitalAcc1)
hold on
plot(time,sagitalGyro1)

figure(2)
plot(time,sagitalAcc2)
hold on
plot(time,sagitalGyro2)

alpha = 0.6; 
filteredAngle1 = zeros(length(time), 1);
tmp = 0; 

gyro1 = sagitalData.calGyro(1:2:end); 


for i = 1:length(filteredAngle1)
    gyr = (tmp + gyro1(i))*alpha;
    acc = sagitalAcc1(i) *(1-alpha);
    tmp = gyr + acc;
    filteredAngle1(i) = tmp;
end

figure(1)
plot(time,filteredAngle1)
legend("Akcelerometr","Gyroskop","Komplementární filtr")
xlabel("t [s]")
ylabel("γ [°]")

filteredAngle2 = zeros(length(time), 1);
tmp = -90; 

gyro2 = sagitalData.calGyro(2:2:end); 

alphaV = [0.6, 0.7, 0.8, 0.9];

figure(2)

for k = 1:length(alphaV)
    for i = 1:length(filteredAngle2)
        gyr = (tmp + gyro2(i))*alphaV(k);
        acc = sagitalAcc2(i) *(1-alphaV(k));
        tmp = gyr + acc;
        filteredAngle2(i) = tmp;
        
    end
    tmp = -90;
    plot(time,filteredAngle2)
end

figure(2)

legend("Akcelerometr","Gyroskop","Komp. filt alpha=0.6","Komp. filt alpha=0.7","Komp. filt alpha=0.8","Komp. filt alpha=0.9")
xlabel("t [s]")
ylabel("γ [°]")


