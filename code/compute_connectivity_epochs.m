function [conn_matrices, conn_avg] = compute_connectivity_epochs(data, Fs, epoch_length_sec, method)
% compute_connectivity_epochs - Computes functional connectivity per epoch.
%
% Inputs:
%   data              - EEG data [channels x samples]
%   Fs                - Sampling rate (Hz)
%   epoch_length_sec  - Epoch length in seconds
%   method            - 'PLI', 'PLV', or 'PCC'
%
% Outputs:
%   conn_matrices     - Connectivity matrices [channels x channels x n_epochs]
%   conn_avg          - Mean connectivity matrix [channels x channels] (optional)

    if nargin < 4
        error('Usage: compute_connectivity_epochs(data, Fs, epoch_length_sec, method)');
    end

    [n_channels, n_samples] = size(data);
    epoch_len = epoch_length_sec * Fs;
    n_epochs = floor(n_samples / epoch_len);

    conn_matrices = zeros(n_channels, n_channels, n_epochs);

    for ep = 1:n_epochs
        start_idx = (ep-1)*epoch_len + 1;
        end_idx = ep*epoch_len;
        epoch_data = data(:, start_idx:end_idx);

        conn_matrices(:,:,ep) = compute_connectivity(epoch_data, method);
    end

    if nargout > 1
        conn_avg = mean(conn_matrices, 3);
    end
end
