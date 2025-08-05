
# EEG Preprocessing Workflow

## Folder Descriptions

### `CleanData`

* Contains the data with **bad blocks removed**.
* Generated using the script: `code/autoEEG_loop.m`.
* **To re-run**: Place raw data in `Data (old)` and `newData` folders.

### `ICAData`

* Contains data **after ICA** was applied.
* Generated using the script: `code/autoEEG_loop_ICA.m`.
* Note: **Bad channels were removed** and may need interpolation.

### Re-referencing / Interpolation

* Use script: `code/autoEEG_loop_Filters.m`.

---

## Subject and Task Information

### Subjects

Loaded from `subjects_badChannel_new.mat`.

List of participants:

```
{'AF', 'AL', 'BW', 'EK', 'MF', 'EC', 'EM', 'QS', 'BD', 'AB', 'AA', 'AM', 'TM'}
```

* First five subjects (`AF`, `AL`, `BW`, `EK`, `MF`) are from the **oldData** group.
* Remaining subjects are from the **newData** group.

### Task Names

#### Old Tasks

```
{'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Oddball_Noflicker'}
```

#### New Tasks

```
{'Regular_Notask', 'Regular_Oddball', 'Regular_Counting', 'Irregular_Notask', 'Irregular_Oddball', 'Noflicker_Oddball', 'RS'}
```

### Exclusions

* `BW`: Excluded from `Oddball_Noflicker`.
* `TM`: Excluded from `Regular_Notask`.

---

## Preprocessing Setup

### Run First:

```matlab
C:\Users\Asus\Desktop\40Hz_young\raw_code\badChannelsAssignment.m
C:\Users\Asus\Desktop\40Hz_young\raw_code\referencesAssignment.m
C:\Users\Asus\Desktop\40Hz_young\raw_code\controlEpoch.m
C:\Users\Asus\Desktop\40Hz_young\raw_code\resetEvents.m
```

---

## Structure of `subjects_badChannel_new.mat`

The `subjects` structure stores preprocessing info hierarchically per subject and task.

### Per Subject (e.g., `subjects.EK.RegularOddball`)

#### `badCH`

* Bad channels removed during preprocessing.

#### `refCH`

* Channels used for re-referencing.

#### `event` Substructure:

* `flickerOnsets`, `flickerOffsets`: Raw start/end times of flicker epochs.
* `oddballOnsets`, `oddballOffsets`: Raw start/end times of oddball epochs.
* `newflickerOnsets`, `newflickerOffsets`: Preprocessing-adjusted flicker epochs.
* `markers`: Binary vector of task markers.
* `events`: Matrix with event information (time, type).

---

## CleanData Preprocessing (`autoEEG_loop.m`)

1. **Channel Selection**

   * **Retained**: `{'O1', 'OZ', 'O2', 'PO7', ..., 'FP2'}`
   * **Ignored**: `{'hEOG', 'vEOG', 'ECG', 'TRIGGER'}`

2. **Filtering**

   * High-pass filter: `locutoff = 0.5 Hz`
   * Line noise removal:

     * Method: `pop_cleanline`
     * Frequency: 50 Hz
     * Bandwidth: 2 Hz

3. **Artifact Removal** (via `pop_clean_rawdata`)

   * Flatline channels: > 5 seconds
   * Burst criterion: 20
   * Window criterion: 0.25

4. **Output**

   * Saved to: `../CleanData/<subject>/<taskIdentifier>`

---

## ICAData Preprocessing (`autoEEG_loop_ICA.m`)

**Tasks Included**:

```
{'RegularNoTask', 'RegularOddball', 'Counting', 'IrregularNoTask', 'IrregularOddball', 'Oddball', 'RestingState'}
```

1. **Remove Bad Channels**

   * Loaded from `subjects_badChannel_new.mat`
   * Applied with `pop_select`.

2. **ICA**

   * Method: `pop_runica`
   * Parameters:

     * `icatype`: `runica`
     * `extended`: 1
     * `rndreset`: yes
     * `interrupt`: off

3. **Component Labeling and Removal**

   * `pop_iclabel`: Label components
   * `pop_icflag`: Identify and remove artifactual components

4. **Output**

   * Saved to: `../ICAData/<Participant>/<Task>.mat`

---

## Re-referencing and Interpolation (`autoEEG_loop_Filters.m`)

1. **Re-referencing**

   * Uses `pop_reref` with subject-specific `refCH`
   * Original reference preserved: `keepref = 'on'`

2. **Interpolation**

   * Requires original `chanlocs`
   * Performed with `pop_interp`
