function fname = selectDataFile()
% Opens a file dialog that starts in the data/raw folder.
% Returns the full path of the chosen file, or '' if cancelled.

thisFolder = fileparts(mfilename('fullpath'));
searchFolders = {thisFolder, ...
                 fileparts(thisFolder), ...
                 fileparts(fileparts(thisFolder)), ...
                 pwd};

% Start in data/raw if it can be found, otherwise in the current folder
startFolder = pwd;
for k = 1:numel(searchFolders)
    candidate = fullfile(searchFolders{k}, 'data', 'raw');
    if isfolder(candidate)
        startFolder = candidate;
        break
    end
end

[f, p] = uigetfile( ...
    {'*.lst;*.txt;*.dat;*.csv', 'Solar-wind data files'; ...
     '*.*', 'All files'}, ...
    'Select a solar-wind dataset', ...
    [startFolder filesep]);

if isequal(f, 0)
    fname = '';
else
    fname = fullfile(p, f);
end

end