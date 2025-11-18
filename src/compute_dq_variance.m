function logvar_dQ = compute_dq_variance(cellData, cycLow, cycHigh)
% compute_dq_variance
%   Approximate Severson-style log variance of ΔQ(V) between two cycles.
%   logvar_dQ = log( var( Q_high(V) - Q_low(V) ) ) on a common V grid.
%
%   cellData : one element of the 'batch' struct
%   cycLow   : lower cycle index (e.g. 10)
%   cycHigh  : higher cycle index (e.g. 100)

    % Default cycle indices if not provided
    if nargin < 2
        cycLow = 10;
    end
    if nargin < 3
        cycHigh = 100;
    end

    cycles = cellData.cycles;
    nCyc   = numel(cycles);

    % If the cell does not have enough cycles → neutral feature
    if nCyc < cycLow || nCyc < cycHigh
        logvar_dQ = 0;
        return;
    end

    cycA = cycles(cycLow);
    cycB = cycles(cycHigh);

    % Discharge capacity versus voltage
    V1  = cycA.V(:);
    Q1  = cycA.Qd(:);
    V2  = cycB.V(:);
    Q2  = cycB.Qd(:);

    % Remove NaN / Inf values
    valid1 = isfinite(V1) & isfinite(Q1);
    valid2 = isfinite(V2) & isfinite(Q2);
    V1 = V1(valid1);  Q1 = Q1(valid1);
    V2 = V2(valid2);  Q2 = Q2(valid2);

    % If there are too few points, return neutral feature
    if numel(V1) < 10 || numel(V2) < 10
        logvar_dQ = 0;
        return;
    end

    % Sort by voltage
    [V1s, idx1] = sort(V1);
    Q1s         = Q1(idx1);
    [V2s, idx2] = sort(V2);
    Q2s         = Q2(idx2);

    % IMPORTANT: remove duplicate voltages (interp1 requires unique x)
    [V1u, ia1] = unique(V1s);
    Q1u        = Q1s(ia1);
    [V2u, ia2] = unique(V2s);
    Q2u        = Q2s(ia2);

    % Define common voltage window
    Vmin = max(min(V1u), min(V2u));
    Vmax = min(max(V1u), max(V2u));

    if Vmax <= Vmin
        logvar_dQ = 0;
        return;
    end

    % Fixed grid over the common window
    nGrid = 200;
    Vgrid = linspace(Vmin, Vmax, nGrid);

    % Interpolate Q(V) onto the grid
    Q1g = interp1(V1u, Q1u, Vgrid, 'linear', 'extrap');
    Q2g = interp1(V2u, Q2u, Vgrid, 'linear', 'extrap');

    % ΔQ(V) and its variance
    dQ = Q2g - Q1g;       % ΔQ_high-low(V)
    v  = var(dQ);         % variance over voltage grid

    % Convert to log-variance feature
    if ~isfinite(v) || v <= 0
        logvar_dQ = 0;
    else
        logvar_dQ = log(v);
    end

    % Final safety check
    if ~isfinite(logvar_dQ)
        logvar_dQ = 0;
    end
end
