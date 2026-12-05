clear;clc; close all
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
%% Import dataset
data = importSolarData();

%% Figure 1: Magnetic Field Parameters

figure('Name','Magnetic Field Parameters');
tiledlayout(3,1);

% First subplot: IMF Magnitude
nexttile;
plot(data.Time, data.IMF_Magnitude);
title('IMF Magnitude');
ylabel('Magnitude (nT)');
grid on;

% Second subplot: By GSM
nexttile;
plot(data.Time, data.By_GSM);
title('By GSM');
ylabel('By (nT)');
grid on;

% Third subplot: Bz GSM
nexttile;
plot(data.Time, data.Bz_GSM);
title('Bz GSM');
ylabel('Bz (nT)');
xlabel('Time');
grid on;


%% Figure 2: Solar-Wind Plasma
figure('Name','Solar-Wind Plasma');
tiledlayout(3,1);

% First subplot: Flow Speed
nexttile;
plot(data.Time, data.Flow_Speed);
title('Solar-Wind Flow Speed');
ylabel('Flow Speed (km/s)');
grid on;

% Second subplot: Proton Density
nexttile;
plot(data.Time, data.Proton_Density);
title('Proton Density');
ylabel('Density (n/cc)');
grid on;

% Third subplot: Proton Temperature
nexttile;
plot(data.Time, data.Proton_Temperature);
title('Proton Temperature');
ylabel('Temperature (K)');
xlabel('Time');
grid on;


%% Figure 3: Plasma Beta
figure('Name','Plasma Beta');
plot(data.Time, data.Plasma_Beta);
title('Solar-Wind Plasma Beta');
xlabel('Time');
ylabel('Plasma Beta');
grid on;

