function comparisonTable = compareStormPeriods(data, highActivity)
% Compares solar-wind conditions during detected high-activity
% measurements with conditions during the remaining valid intervals.

%% 1. Import dataset and detect activity if inputs are not provided

if nargin < 1 || isempty(data)
    data = importSolarData();
end

if nargin < 2 || isempty(highActivity)
    highActivity = detectHighActivity(data);
end

%% 2. Count valid detection parameters for each measurement
validCount = double(~isnan(data.Flow_Speed)) + ...
             double(~isnan(data.IMF_Magnitude)) + ...
             double(~isnan(data.Bz_GSM));

%% 3. Separate the two groups
% Group A: detected high-activity measurements
highActivityData = data(highActivity,:);

% Group B: other measurements with all three
% detection parameters available
otherData = data(~highActivity & validCount == 3,:);

%% 4. Define parameters for comparison
parameters = {'IMF_Magnitude', 'By_GSM', 'Bz_GSM', ...
              'Flow_Speed', 'Proton_Density', ...
              'Proton_Temperature', 'Plasma_Beta'}';

numberOfParameters = numel(parameters);

% Storage for Group A
highMean = zeros(numberOfParameters,1);
highMedian = zeros(numberOfParameters,1);
highMaximum = zeros(numberOfParameters,1);
highCount = zeros(numberOfParameters,1);

% Storage for Group B
otherMean = zeros(numberOfParameters,1);
otherMedian = zeros(numberOfParameters,1);
otherMaximum = zeros(numberOfParameters,1);
otherCount = zeros(numberOfParameters,1);

%% 5. Calculate statistical measurements
for i = 1:numberOfParameters

    % Extract current parameter from each group
    highValues = highActivityData.(parameters{i});
    otherValues = otherData.(parameters{i});

    % Group A statistics
    % (a NaN is appended so an empty group gives NaN instead of an error)
    highMean(i) = mean(highValues, 'omitnan');
    highMedian(i) = median(highValues, 'omitnan');
    highMaximum(i) = max([highValues; NaN], [], 'omitnan');
    highCount(i) = sum(~isnan(highValues));

    % Group B statistics
    otherMean(i) = mean(otherValues, 'omitnan');
    otherMedian(i) = median(otherValues, 'omitnan');
    otherMaximum(i) = max([otherValues; NaN], [], 'omitnan');
    otherCount(i) = sum(~isnan(otherValues));

end

%% 6. Create comparison table
comparisonTable = table( ...
    parameters, ...
    highCount, ...
    otherCount, ...
    highMean, ...
    otherMean, ...
    highMedian, ...
    otherMedian, ...
    highMaximum, ...
    otherMaximum, ...
    'VariableNames', { ...
    'Parameter', ...
    'HighActivity_Count', ...
    'Other_Count', ...
    'HighActivity_Mean', ...
    'Other_Mean', ...
    'HighActivity_Median', ...
    'Other_Median', ...
    'HighActivity_Maximum', ...
    'Other_Maximum'});

%% 7. Display comparison report when no outputs are requested

if nargout == 0

    disp(comparisonTable);

    fprintf('\n--- COMPARISON REPORT ---\n');
    fprintf('High-activity measurements: %d\n', height(highActivityData));
    fprintf('Other valid measurements: %d\n', height(otherData));

end

end