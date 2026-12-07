function [highActivity, activitySummary] = ...
    detectHighActivity(data, speedThreshold, IMFThreshold, BzThreshold)

%% 1. Import dataset if no input is provided

if nargin < 1 || isempty(data)
    data = importSolarData();
end

%% 2. Set default thresholds

if nargin < 2 || isempty(speedThreshold)
    speedThreshold = 500;
end

if nargin < 3 || isempty(IMFThreshold)
    IMFThreshold = 10;
end

if nargin < 4 || isempty(BzThreshold)
    BzThreshold = -5;
end

%% 3. Validate input data

requiredVariables = {'Time', 'Flow_Speed', ...
    'IMF_Magnitude', 'Bz_GSM'};

if ~istable(data)
    error('Input must be a MATLAB table.');
end

if ~all(ismember(requiredVariables, data.Properties.VariableNames))
    error('Dataset is missing required variables.');
end

if ~isdatetime(data.Time)
    error('Time column must contain datetime values.');
end

%% 4. Detect individual activity conditions

highSpeed = data.Flow_Speed > speedThreshold;

strongIMF = data.IMF_Magnitude > IMFThreshold;

southwardBz = data.Bz_GSM < BzThreshold;

%% 5. Count valid measurements and satisfied conditions

validCount = double(~isnan(data.Flow_Speed)) + ...
             double(~isnan(data.IMF_Magnitude)) + ...
             double(~isnan(data.Bz_GSM));

conditionCount = double(highSpeed) + ...
                 double(strongIMF) + ...
                 double(southwardBz);

%% 6. Identify combined high-activity measurements

highActivity = validCount >= 2 & conditionCount >= 2;

%% 7. Identify continuous high-activity periods

timeDifferences = diff(data.Time);

% Use the dataset's own time step (1 minute, 5 minutes, ...)
step = median(timeDifferences);
if isempty(step) || isnan(step) || step <= seconds(0)
    step = minutes(1);
end

startFlags = highActivity & ...
    [true; ~highActivity(1:end-1) | ...
    timeDifferences ~= step];

endFlags = highActivity & ...
    [~highActivity(2:end) | ...
    timeDifferences ~= step; true];

startIndices = find(startFlags);
endIndices = find(endFlags);

%% 8. Extract timestamps and calculate durations

startTimes = data.Time(startIndices);
endTimes = data.Time(endIndices);

numberOfPeriods = length(startIndices);

durationMinutes = zeros(numberOfPeriods,1);

for i = 1:numberOfPeriods

    durationMinutes(i) = ...
        minutes(endTimes(i) - startTimes(i) + step);

end

%% 9. Calculate statistics for each period

maxFlowSpeed = NaN(numberOfPeriods,1);
maxIMF = NaN(numberOfPeriods,1);
minBz = NaN(numberOfPeriods,1);

for i = 1:numberOfPeriods

    periodData = data(startIndices(i):endIndices(i),:);

    maxFlowSpeed(i) = ...
        max(periodData.Flow_Speed, [], 'omitnan');

    maxIMF(i) = ...
        max(periodData.IMF_Magnitude, [], 'omitnan');

    minBz(i) = ...
        min(periodData.Bz_GSM, [], 'omitnan');

end

%% 10. Create activity summary table

activitySummary = table( ...
    startTimes, ...
    endTimes, ...
    durationMinutes, ...
    maxFlowSpeed, ...
    maxIMF, ...
    minBz, ...
    'VariableNames', { ...
    'Start_Time', ...
    'End_Time', ...
    'Duration_Minutes', ...
    'Max_Flow_Speed', ...
    'Max_IMF_Magnitude', ...
    'Min_Bz_GSM'});

%% 11. Display detection report when no outputs are requested

if nargout == 0

    fprintf('\n--- HIGH-ACTIVITY DETECTION REPORT ---\n');

    fprintf('Total detected high-activity measurements: %d\n', ...
        sum(highActivity));

    fprintf('Total continuous periods detected: %d\n', ...
        height(activitySummary));

    fprintf('\n--- DETECTED PERIODS ---\n');

    disp(activitySummary);

end

end