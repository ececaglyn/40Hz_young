load("subjects_badChannel_new.mat")
subNames = {'AF','AL','BW','EK','MF', 'EC','EM','QS','BD', 'AB', 'AA', 'AM','TM'};
taskNames_TN = {'RegularNoTask', 'RegularOddball', 'Counting', 'IrregularNoTask', 'IrregularOddball', 'Oddball','RestingState'};

% Define the list of task names
taskNames_old = {'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Oddball_Noflicker'};
taskNames_new = {'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Noflicker_Oddball','RS'};

numSubjects = length(subNames);

load chanlocs
 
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
clear EEG
for j = 1:numTasks
   taskIdentifier = taskNames{j}
   task = taskNames_TN{j};
   if (strcmp(subject,'BW') && strcmp(taskIdentifier,'Oddball_Noflicker')) || (strcmp(subject,'TM') && strcmp(taskIdentifier,'Regular_Notask'))
       continue;
   end

   fileName = sprintf('../ICAData/%s/%s.mat', subject, taskIdentifier);
   % load data
%    if ~exist('pop_loadset','file'), eeglab; end
   load(fileName);
  
   refChans = subjects.(subject).(task).refCH;
%  refCH = cellfun(@(x) find(ismember({EEG.chanlocs.labels}, x)),refChans); % find channel IDS

   % Re-reference 
   [ALLEEG, EEG, CURRENTSET] = eeg_store([], EEG);
   EEG = pop_reref( EEG, refChans, 'keepref', 'on'); % Note that because of small numerical innacuracies
   % inherent to digital signal processing, we recommend people compute ICA,
   % then compute average reference after ICA (https://eeglab.org/tutorials/06_RejectArtifacts/RunICA.html).

%    EEG_r = pop_reref( EEG, []); % to average referenced

   % Interpolate removed channels 
   EEG = pop_interp(EEG, chanlocs);

%   onset = [EEG.event.latency];
%   duration = [EEG.event.duration];
%   offset = onset + duration + 0.5;
%    pop_eegplot( EEG, 1, 1, 1);


    folderName = sprintf('../FilteredData/%s', subject);
    fileName = sprintf('%s/%s', folderName, taskIdentifier);
    
    % Check if the folder exists
    if ~exist(folderName, 'dir')
        mkdir(folderName); % Create the folder if it does not exist
        fprintf('Folder created: %s\n', folderName);
    end
    save(fileName,"EEG")

end
end