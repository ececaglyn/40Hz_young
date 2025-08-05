subNames = {'AF','AL','BW','EK','MF', 'EC','EM','QS','BD', 'AB', 'AA', 'AM','TM'};
% Define the list of task names
taskNames_old = {'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Oddball_Noflicker'};
taskNames_new = {'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Noflicker_Oddball','RS'};

numSubjects = length(subNames);


for i = 1:numSubjects
        % Get the current subject name
subject = subNames{i}

% You may select your own file and conditions below
% clear
% subject = 'TM';
% taskIdentifier = 'Regular_Notask';
   if(i<6)
        numTasks = length(taskNames_old);
        taskNames = taskNames_old;
   else
        numTasks = length(taskNames_new);
        taskNames = taskNames_new;
   end

for j = 1:numTasks
   clear EEG
   taskIdentifier = taskNames{j};
   if (strcmp(subject,'BW') && strcmp(taskIdentifier,'Oddball_Noflicker')) or (strcmp(subject,'TM') && strcmp(taskIdentifier,'Regular_Notask'))
       continue;
   end
   if(i<6)
        fileName = sprintf('../Data/%s/%s.dat', subject, taskIdentifier);
   else
        fileName = sprintf('../newData/%s/%s_40Hz%s.dat', subject, subject, taskIdentifier);
   end
   removeChans = {'hEOG', 'vEOG', 'ECG','TRIGGER'};

% fileName    = fullfile('..', 'data', 'sub-001_task-P300_run-2_eeg.set'); % data file
% conditions  = { 'oddball_with_reponse' 'standard' }; % conditions to extract
% removeChans = {'EXG1','EXG2','EXG3','EXG4','EXG5','EXG6','EXG7','EXG8','GSR1','GSR2','Erg1','Erg2','Resp','Plet','Temp' }; % channels to ignore
% List of channels to keep (as strings in cell array)
holdChans = {'O1', 'OZ', 'O2', 'PO7', 'PO3', 'POZ', 'PO4', 'PO8', 'P7', 'P5', ...
             'P3', 'P1', 'PZ', 'P2', 'P4', 'P6', 'P8', 'TP9', 'TP7', 'CP5', ...
             'CP3', 'CP1', 'CPZ', 'CP2', 'CP4', 'CP6', 'TP8', 'TP10', 'T7', ...
             'C5', 'C3', 'C1', 'CZ', 'C2', 'C4', 'C6', 'T8', 'FT7', 'FC5', ...
             'FC3', 'FC1', 'FC2', 'FC4', 'FC6', 'FT8', 'FT10', 'F7', 'F5', ...
             'F3', 'F1', 'FZ', 'F2', 'F4', 'F6', 'F8', 'AF7', 'AF3', 'AF4', ...
             'AF8', 'FP1', 'FPZ', 'FP2'};

% load data
if ~exist('pop_loadset','file'), eeglab; end
EEG = loadcurry(fileName);

% Select only these channels
EEG = pop_select(EEG, 'channel', holdChans);
% EEG = pop_select( EEG, 'nochannel',removeChans); % list here channels to ignore
chanlocs = EEG.chanlocs;

% filter data
EEG = pop_eegfiltnew(EEG, 'locutoff',0.5);
% EEG = pop_eegfiltnew(EEG, 'locutoff', 49, 'hicutoff', 51,'revfilt',1);
EEG = pop_cleanline(EEG, 'bandwidth',2,'chanlist',1:62 ,'computepower',1,'linefreqs',50,'newversion',0,'normSpectrum',0,'p',0.01,'pad',2,'plotfigures',0,'scanforlines',0,'sigtype','Channels','taperbandwidth',2,'tau',100,'verb',0,'winsize',4,'winstep',1);



% remove bad channels and bad portions of data
% https://github.com/sccn/clean_rawdata/blob/master/clean_rawdata.m
EEG = pop_clean_rawdata(EEG, 'FlatlineCriterion',5,'ChannelCriterion','off','LineNoiseCriterion','off','Highpass','off',...
    'BurstCriterion',20,'WindowCriterion',0.25,'BurstRejection','on','Distance','Euclidian','WindowCriterionTolerances',[-Inf 7] );

removedchans.(subject).(taskIdentifier).chans = {EEG.chaninfo.removedchans.labels};
% 
% % Run ICA and IC Label
% % EEG = pop_runica(EEG, 'icatype', 'runica', 'maxiter', 500); % Use mode standard for Infomax
% EEG = pop_runica(EEG, 'icatype', 'runica', 'extended',1,'rndreset','yes','interrupt','on');
% EEG = pop_iclabel(EEG, 'default');
% EEG = pop_icflag(EEG, [NaN NaN;0.9 1;0.9 1;NaN NaN;0.9 1;NaN NaN;NaN NaN]);
% EEG = pop_subcomp( EEG, [], 0);


folderName = sprintf('../CleanData/%s', subject);
fileName = sprintf('%s/%s', folderName, taskIdentifier);

% Check if the folder exists
if ~exist(folderName, 'dir')
    mkdir(folderName); % Create the folder if it does not exist
    fprintf('Folder created: %s\n', folderName);
end
save(fileName,"EEG")

end
end


clear Chans
for i = 1:numSubjects
    % Get the current subject name
    subject = subNames{i};
    for j = 1:numTasks
       taskIdentifier = taskNames_old{j}; 
       if (strcmp(subject,'BW') && strcmp(taskIdentifier,'Oddball_Noflicker'))
       continue;
       end
       rCHs = removedchans.(subject).(taskIdentifier).chans;
       commonValues = rCHs(ismember(rCHs,holdChans));
       if ~isempty(commonValues)
        Chans{i,j} = strjoin(commonValues, ',');
       else
        Chans{i,j} = '';
       end
    end
end


ChansTable = cell2table(Chans, 'VariableNames', taskNames_old);
ChansTable.Properties.RowNames = subNames;