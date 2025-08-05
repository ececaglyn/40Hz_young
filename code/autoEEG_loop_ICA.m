load("subjects_badChannel_new.mat")
subNames = {'AF','AL','BW','EK','MF', 'EC','EM','QS','BD', 'AB', 'AA', 'AM','TM'};
taskNames_TN = {'RegularNoTask', 'RegularOddball', 'Counting', 'IrregularNoTask', 'IrregularOddball', 'Oddball','RestingState'};

% Define the list of task names
taskNames_old = {'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Oddball_Noflicker'};
taskNames_new = {'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Noflicker_Oddball','RS'};

numSubjects = length(subNames);


for i = 1:numSubjects
        % Get the current subject name
   subject = subNames{i}
   if(i<6)
        numTasks = length(taskNames_old);
        taskNames = taskNames_old;
   else
        numTasks = length(taskNames_new);
        taskNames = taskNames_new;
   end

% You may select your own file and conditions below
% clear
% subject = 'TM';
% taskIdentifier = 'Regular_Notask';
for j = 1:numTasks
   clear EEG
   taskIdentifier = taskNames{j};
   task = taskNames_TN{j};
   if (strcmp(subject,'BW') && strcmp(taskIdentifier,'Oddball_Noflicker')) or (strcmp(subject,'TM') && strcmp(taskIdentifier,'Regular_Notask'))
       continue;
   end

   fileName = sprintf('../CleanData/%s/%s.mat', subject, taskIdentifier);
    % load data
    if ~exist('pop_loadset','file'), eeglab; end
    load(fileName);
    
    if ~isempty(subjects.(subject).(task).badCH)
       removeChans = subjects.(subject).(task).badCH;
       %cellfun(@(x) find(ismember(data.channelNames, x)), subjects.(subject).(task).badCH);
       % Select only these channels
       EEG = pop_select( EEG, 'nochannel', removeChans); % list here channels to ignore
    end

    % Run ICA and IC Label
    % EEG = pop_runica(EEG, 'icatype', 'runica', 'maxiter', 500); % Use mode standard for Infomax
    EEG = pop_runica(EEG, 'icatype', 'runica', 'extended',1,'rndreset','yes','interrupt','off');
    EEG = pop_iclabel(EEG, 'default');
    EEG = pop_icflag(EEG, [NaN NaN;0.9 1;0.9 1;NaN NaN;0.9 1;NaN NaN;NaN NaN]);
    EEG = pop_subcomp( EEG, [], 0);


    folderName = sprintf('../ICAData/%s', subject);
    fileName = sprintf('%s/%s', folderName, taskIdentifier);
    
    % Check if the folder exists
    if ~exist(folderName, 'dir')
        mkdir(folderName); % Create the folder if it does not exist
        fprintf('Folder created: %s\n', folderName);
    end
    save(fileName,"EEG")

end
end