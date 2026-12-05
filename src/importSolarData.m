function data = importSolarData(fname)

%% 1. Locate and import dataset

% Use the default dataset path if no file is provided
if nargin < 1 || isempty(fname)
    fname = fullfile('data','raw','may2024_solar_storm.lst');
end

% Check whether the file exists
if ~isfile(fname)
    error('Dataset not found. Check the file path.');
end

% Import numerical data
D = readmatrix(fname, 'FileType', 'text');

%% 2. Validate imported data

if isempty(D)
    error('The imported dataset is empty.');
end

if size(D,2) ~= 11
    error('Incorrect dataset format. Expected 11 columns.');
end

fprintf('\nDataset successfully imported!\n');
fprintf('Rows: %d | Columns: %d\n', size(D,1), size(D,2));

%% 3. Construct timestamps

Year   = D(:,1);
DOY    = D(:,2);
Hour   = D(:,3);
Minute = D(:,4);

t = datetime(Year,1,1) + days(DOY-1) ...
    + hours(Hour) + minutes(Minute);

%% 4. Extract physical parameters

IMF_Magnitude      = D(:,5);
By_GSM             = D(:,6);
Bz_GSM             = D(:,7);
Flow_Speed         = D(:,8);
Proton_Density     = D(:,9);
Proton_Temperature = D(:,10);
Plasma_Beta        = D(:,11);

%% 5. Replace missing-data indicators

IMF_Magnitude(IMF_Magnitude == 9999.99) = NaN;
By_GSM(By_GSM == 9999.99) = NaN;
Bz_GSM(Bz_GSM == 9999.99) = NaN;

Flow_Speed(Flow_Speed == 99999.9) = NaN;
Proton_Density(Proton_Density == 999.99) = NaN;

Proton_Temperature(Proton_Temperature == 9999999) = NaN;
Plasma_Beta(Plasma_Beta == 999.99) = NaN;

%% 6. Create MATLAB table

data = table(t, IMF_Magnitude, By_GSM, Bz_GSM, ...
    Flow_Speed, Proton_Density, Proton_Temperature, Plasma_Beta, ...
    'VariableNames', {'Time', 'IMF_Magnitude', 'By_GSM', ...
    'Bz_GSM', 'Flow_Speed', 'Proton_Density', ...
    'Proton_Temperature', 'Plasma_Beta'});

%% 7. Sort data chronologically

data = sortrows(data, 'Time');

%% 8. Check duplicate timestamps

timeDifferences = diff(data.Time);

duplicateRows = [false; timeDifferences == minutes(0)];
numberOfDuplicates = sum(duplicateRows);

fprintf('\n--- DUPLICATE TIMESTAMP CHECK ---\n');

if numberOfDuplicates > 0
    disp(data(duplicateRows,:));
    fprintf('Duplicate records: %d\n', numberOfDuplicates);
else
    fprintf('No duplicate timestamps found.\n');
end

%% 9. Check missing timestamps

gapRows = find(timeDifferences > minutes(1));

missingMinutes = sum(minutes(timeDifferences(gapRows)) - 1);

fprintf('\n--- MISSING TIMESTAMP CHECK ---\n');
fprintf('Number of gaps: %d\n', numel(gapRows));
fprintf('Missing minutes: %.0f\n', missingMinutes);

%% 10. Display dataset information

fprintf('\n--- DATASET INFORMATION ---\n');

fprintf('First timestamp: %s\n', string(data.Time(1)));
fprintf('Last timestamp:  %s\n', string(data.Time(end)));
fprintf('Total records: %d\n', height(data));

%% 11. Analyse missing measurements

parameters = {'IMF_Magnitude', 'By_GSM', 'Bz_GSM', ...
              'Flow_Speed', 'Proton_Density', ...
              'Proton_Temperature', 'Plasma_Beta'};

validMeasurements = zeros(7,1);
missingMeasurements = zeros(7,1);
missingPercentage = zeros(7,1);

for i = 1:7

    values = data.(parameters{i});

    validMeasurements(i) = sum(~isnan(values));

    missingMeasurements(i) = sum(isnan(values));

    missingPercentage(i) = ...
        (missingMeasurements(i) / height(data)) * 100;

end

%% 12. Display missing-data summary

missingDataSummary = table(parameters', ...
    validMeasurements, missingMeasurements, missingPercentage, ...
    'VariableNames', {'Parameter', 'Valid', ...
    'Missing', 'Missing_Percentage'});

fprintf('\n--- MISSING DATA SUMMARY ---\n');
disp(missingDataSummary);

end