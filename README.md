# 40Hz_young
CleanData: This folder contains the data with bad blocks removed. I used the script code\autoEEG_loop.m to obtain it. (If you want to run this code, you should place the raw data in the Data (old) and newData folders.)
ICAData: This folder contains the data after ICA was applied. I used the script code\autoEEG_loop_ICA.m to obtain it. (Note: bad channels were removed and may need interpolation.)
If you'd like to re-reference or interpolate the data, you can use the script code\autoEEG_loop_Filters.m.
EEG Preprocessing Workflow
Subject and Task Information

Subjects


Load subjects information (subjects_badChannel_new.mat)
The study includes the following participants:
Subjects: {'AF', 'AL', 'BW', 'EK', 'MF', 'EC', 'EM', 'QS', 'BD', 'AB', 'AA', 'AM', 'TM'}
The first five subjects (AF, AL, BW, EK, MF) are from the oldData group.
The remaining subjects are from the newData group.
Task Names
Old Tasks:
{'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Oddball_Noflicker'}
New Tasks:
{'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Noflicker_Oddball', 'RS'}
Exclusions
Specific subject-task combinations are excluded from preprocessing:
Subject BW: Excluded from Oddball_Noflicker.
Subject TM: Excluded from Regular_Notask.




%first run C:\Users\Asus\Desktop\40Hz_young\raw_code\badChannelsAssignment.m
% and C:\Users\Asus\Desktop\40Hz_young\raw_code\referencesAssignment.m
% and C:\Users\Asus\Desktop\40Hz_young\raw_code\controlEpoch.m
% C:\Users\Asus\Desktop\40Hz_young\raw_code\resetEvents.m
SubInfo - 40Hz Young
“subjects_badChannel_new.mat” Information
The subjects structure stores all relevant information for each subject and their tasks in a hierarchical manner. Here's a description of its elements:
Main Structure
Subjects: Keys for each subject, e.g., AF, AL, BW, EK, etc.
Substructure for Each Subject
Each subject contains a substructure for their tasks, such as RegularOddball, IrregularOddball, etc.
Bad Channels (badCH)


A list of channels identified as bad and removed during preprocessing.
Example: subjects.EK.RegularOddball.badCH
Reference Channels (refCH)


Channels used for re-referencing during preprocessing.
Example: subjects.EK.RegularOddball.refCH
Event Markers (event)
Flicker Onsets (flickerOnsets): Start times for flicker epochs before preprocessing.
Flicker Offsets (flickerOffsets): End times for flicker epochs before preprocessing.
Oddball Onsets (oddballOnsets): Start times for oddball stimuli before preprocessing.
Oddball Offsets (oddballOffsets): End times for oddball stimuli before preprocessing.
New Flicker Onsets (newflickerOnsets): Adjusted start times for flickering based on preprocessing.
New Flicker Offsets (newflickerOffsets): Adjusted end times for flickering based on preprocessing.
Markers (markers): Binary vector representing task-related markers.
Events (events):  Matrix with event information, including time and type.





Flicker Onset and Offset Information
 Load subjects information (subjects_badChannel_new)
The start and end points of flickering are stored in the following variables:
Onset Information: subjects.EK.RegularOddball.event.newflickerOnsets
Offset Information: subjects.EK.RegularOddball.event.newflickerOffs


Steps for CleanData Folder
The following preprocessing steps are applied using the script code\autoEEG_loop.m:
1. Channel Selection
Retained Channels: {'O1', 'OZ', 'O2', 'PO7', ..., 'FP2'}
Ignored Channels: {'hEOG', 'vEOG', 'ECG', 'TRIGGER'}
2. Filtering
High-pass Filter: Cutoff frequency locutoff = 0.5 Hz.
Line Noise Removal:
Method: pop_cleanline
Frequency: 50 Hz
Bandwidth: 2 Hz
3. Artifact Removal
Flatline and Noisy Channels:
Method: pop_clean_rawdata
Flatline Criterion: 5 seconds
Burst Artifacts:
BurstCriterion = 20
WindowCriterion = 0.25
Output
Cleaned EEG data are saved to the directory: ../CleanData/<subject>/<taskIdentifier>

Steps for ICAData Folder
The following preprocessing steps are applied using the script code\autoEEG_loop_ICA.m:
General Task Names
The tasks included are: RegularNoTask, RegularOddball, Counting, IrregularNoTask, IrregularOddball, Oddball, and RestingState.
1. Removing Bad Channels
Procedure: Load subjects information (subjects_badChannel_new).
Bad channels are identified from the subjects structure under badCH.
Example: subjects.('EK').('RegularOddball').badCH or subjects.EK.RegularOddball.badCH.
Identified bad channels are removed using the pop_select function.
2. Independent Component Analysis (ICA) and Component Selection
ICA Performance:
Method: pop_runica
Parameters:
icatype: runica
extended: 1
rndreset: yes
interrupt: off
Component Labeling:
Performed using pop_iclabel.
Component Removal:
Components flagged by pop_icflag are removed.
Output
Cleaned EEG data are saved to the directory: ../ICAData/<Participant>/<Task>.mat

Steps for Re-referencing and Interpolation
The following preprocessing steps are applied using the script code\autoEEG_loop_Filters.m
1. Re-referencing Data
Procedure: Load subjects information (subjects_badChannel_new)
Performed using the pop_reref function.
Reference channels (refCH) are specified for each subject and task.
Example: subjects.('EK').('RegularOddball').refCH or subjects.EK.RegularOddball.refCH.
Original reference is kept in the dataset (keepref = 'on').
2. Interpolating Missing Channels
Procedure:
Load channel locations (chanlocs).
Missing channels are restored using the pop_interp function with the loaded chanlocs.
