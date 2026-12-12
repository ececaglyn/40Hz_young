# 40 Hz Young: EEG functional connectivity during 40 Hz visual stimulation

Analysis code for a study of EEG functional connectivity during 40 Hz rhythmic visual stimulation (gamma entrainment using sensory stimulation, GENUS) under different cognitive loads.

**Research question:** How does cognitive load (no task, mental counting, visual oddball) modulate 40 Hz (38–42 Hz) functional connectivity during regular 40 Hz flicker, compared with irregular 30–50 Hz flicker and with no flicker?

Author: Ece Çağlayan (Graduate School of Informatics, Middle East Technical University). Data were recorded at KU Leuven (Laboratory for Neuro- and Psychophysiology) under ethics approval UZ/KU Leuven S62547. **No participant data are included in this repository.**

## History of this repository

| Date | Content |
|---|---|
| Jan 2025 | Repository created |
| Aug 2025 | Preprocessing scripts and connectivity functions (`compute_connectivity.m`, `compute_connectivity_epochs.m`: PLV, PLI, PCC) |
| Dec 2026 | Revised preprocessing pipeline (Stage 1 and Stage 2, below); participant codes anonymised |

## Participants and conditions

Participants are identified by anonymous codes **S01–S20**. The key linking codes to recording files is kept locally and is not part of this repository.

- **Old protocol (S01–S12):** one continuous 300 s flicker block per condition.
- **New protocol (S13–S20):** two 150 s flicker blocks per condition, separated by about 60 s, plus a resting-state recording.

| Condition | Flicker | Task |
|---|---|---|
| Regular_Notask | 40 Hz | none |
| Regular_Counting | 40 Hz | mental counting |
| Regular_Oddball | 40 Hz | visual oddball |
| Irregular_Notask | 30–50 Hz | none |
| Irregular_Oddball | 30–50 Hz | visual oddball |
| Noflicker_Oddball | none | visual oddball |
| RS | none | resting state (new protocol only) |

## Preprocessing pipeline

### Stage 1: `code/Step1_preprocessing.m` (local, EEGLAB)

1. Load raw Curry data; keep the 62 scalp channels; standard 10-5 channel locations.
2. Correct a documented cable swap in one participant.
3. High-pass filter at 0.5 Hz.
4. Line-noise removal with `cleanline` (50 Hz); an additional 47–53 Hz notch only if the residual 50 Hz peak exceeds 3 dB.
5. Crop to the flicker blocks (onsets from the recording triggers). No-flicker oddball: 60–360 s, or the last 300 s if the recording is shorter than 360 s.
6. Remove bad channels (decided per participant from automatic detection and visual review, `code/detectBadChannels.m`, `code/applyBadChannelDecisions.m`).
7. Artifact Subspace Reconstruction (`clean_rawdata`, BurstCriterion 30, channel criterion off).
8. Save to `CleanData_Final/<participant>/<condition>.mat` with the original channel locations and a log of all steps.

### Stage 2: `code/autoEEG_loop_ICA_Truba_allSub.m` (HPC cluster)

1. ICA (`runica`, extended, PCA to data rank) on a 1 Hz high-passed copy.
2. ICLabel; remove components labelled Muscle, Eye, Line Noise or Channel Noise with probability ≥ 0.9.
3. Spherical interpolation of the removed bad channels.
4. Re-reference to the common average.

### Connectivity (planned)

- Debiased weighted phase lag index (dbWPLI, Vinck et al., 2011) at 38–42 Hz; alpha (8–12 Hz) as control band.
- Non-overlapping 2 s epochs, equal number of epochs per participant and condition; 6 s epochs as sensitivity analysis.
- Common average reference for the main analysis; REST as sensitivity analysis.
- Edge-wise Wilcoxon tests with FDR correction; network-based statistic (NBS).

## Requirements

MATLAB with EEGLAB and the plugins `loadcurry`, `cleanline`, `clean_rawdata` and `ICLabel`.
