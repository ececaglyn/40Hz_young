function conn_matrix = compute_connectivity(data, method)
% compute_connectivity - Computes functional connectivity between EEG channels.
%
% Syntax: conn_matrix = compute_connectivity(data, method)
%
% Inputs:
%   data   - EEG data [channels x samples]
%   method - Connectivity measure: 'PLI', 'PLV', or 'PCC'
%
% Output:
%   conn_matrix - Connectivity matrix [channels x channels]

    % Check inputs
    if nargin < 2
        error('Two arguments required: data and method name.');
    end

    [n_channels, n_samples] = size(data);
    conn_matrix = zeros(n_channels, n_channels);

    switch upper(method)
        case 'PLI'
            % Phase Lag Index
            phases = angle(hilbert(data')'); % Hilbert transform for phase
            for i = 1:n_channels
                for j = i+1:n_channels
                    dphi = phases(i,:) - phases(j,:);
                    pli_val = abs(mean(sign(sin(dphi))));
                    conn_matrix(i,j) = pli_val;
                    conn_matrix(j,i) = pli_val;
                end
            end

        case 'PLV'
            % Phase Locking Value
            phases = angle(hilbert(data')'); % Hilbert transform for phase
            for i = 1:n_channels
                for j = i+1:n_channels
                    dphi = phases(i,:) - phases(j,:);
                    plv_val = abs(mean(exp(1i * dphi)));
                    conn_matrix(i,j) = plv_val;
                    conn_matrix(j,i) = plv_val;
                end
            end

        case 'PCC'
            % Pearson Correlation Coefficient
            for i = 1:n_channels
                for j = i+1:n_channels
                    r = corrcoef(data(i,:), data(j,:));
                    conn_matrix(i,j) = r(1,2);
                    conn_matrix(j,i) = r(1,2);
                end
            end

        otherwise
            error('Unsupported method. Use "PLI", "PLV", or "PCC".');
    end
end
