clc
clear all
close all

%% Read sql data
data250 = zeros(5,4000);
uncal = zeros(5,4000);

for i = 1:5
    dbfile = "sql_soubory/IMU_data_calibration250_";
    dbfile = dbfile + num2str(i) +".db";
    conn = sqlite(dbfile);
    
    tablename = "IMU_logs";
    cal1 = sqlread(conn,tablename);
    uncal(i,:) = table2array(cal1(501:4500,"uncalGyro"));
    cal1 = cal1(501:4500,"calGyro");

    data250(i,:) = table2array(cal1);
end

data500 = zeros(5,4000);
for i = 1:5
    dbfile = "sql_soubory/IMU_data_calibration500_";
    dbfile = dbfile + num2str(i) +".db";
    conn = sqlite(dbfile);
    
    tablename = "IMU_logs";
    cal1 = sqlread(conn,tablename);
    cal1 = cal1(501:4500,"calGyro");
    data500(i,:) = table2array(cal1);
end

data1000 = zeros(5,4000);
for i = 1:5
    dbfile = "sql_soubory/IMU_data_calibration1000_";
    dbfile = dbfile + num2str(i) +".db";
    conn = sqlite(dbfile);
    
    tablename = "IMU_logs";
    cal1 = sqlread(conn,tablename);
    cal1 = cal1(501:4500,"calGyro");
    data1000(i,:) = table2array(cal1);
end

data2000 = zeros(5,4000);
for i = 1:5
    dbfile = "sql_soubory/IMU_data_calibration2000_";
    dbfile = dbfile + num2str(i) +".db";
    conn = sqlite(dbfile);
    
    tablename = "IMU_logs";
    cal1 = sqlread(conn,tablename);
    cal1 = cal1(501:4500,"calGyro");
    data2000(i,:) = table2array(cal1);
end

data = [data250; data500; data1000; data2000];

%% Compare the measured data

calibratedGyro = zeros(4000,1);
correct = zeros(1,4000);

RMSE = zeros(4,5);

tmp = 0;

for i = 1:20
    for k = 1:length(calibratedGyro)
        tmp = tmp + data(i,k);
        calibratedGyro(k) = tmp;
    end
    data(i,:)=calibratedGyro;
    tmp = 0;

    index = double(idivide(int32(i-1),5) + 1);
    index2 = mod(i-1,5)+1;
    RMSE(index, index2) = rmse(correct,calibratedGyro,"all");
    figure(index)
    hold on
    plot(data(i,:))
end

tmp = 0;
uncalRMSE = zeros(1,5);

for i = 1:5
    for k = 1:length(calibratedGyro)
            tmp = tmp + uncal(i,k);
            calibratedGyro(k) = tmp;
    end
    tmp = 0;
    uncal(i,:) = calibratedGyro;
    uncalRMSE(i) = rmse(correct,calibratedGyro,"all");
end
figure(5)
for i = 1:5
    plot(uncal(i,:))
    hold on
end

avgRMSE = mean(RMSE,2);
avgUncalRMSE = mean(uncalRMSE,"all");

figure(6)
plot([ avgUncalRMSE,avgRMSE']);

%% Test
testRMSE = zeros(1,5);
tmp = 0;

for i = 1:5
    for k = 1:length(calibratedGyro)
            tmp = tmp + data2000(i,k);
            calibratedGyro(k) = tmp;
    end
    data2000(i,:)=calibratedGyro;
    tmp = 0;
    testRMSE(1,i) = rmse(correct,calibratedGyro,"all");
end

