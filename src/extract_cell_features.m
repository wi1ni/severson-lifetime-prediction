function [featVec, targetLife] = extract_cell_features(cellData, N)

    % Prediction target = cycle_life of this cell
    targetLife = cellData.cycle_life;

    % All cycles struct
    cycleStruct = cellData.cycles;
    numCycles   = numel(cycleStruct);

    % Use at most N early cycles (e.g. N = 20)
    N = min(N, numCycles);

    basicFeatures = [];   % capacity + Vmax + Vmin features
    ReffFeatures  = [];   % per-cycle Reff values

    for k = 1:N
        cyc = cycleStruct(k);

        V  = cyc.V;
        I  = cyc.I;
        Qd = cyc.Qd;      % discharge capacity points inside this cycle

        % --- Basic features per cycle ---
        cap_k  = mean(Qd);
        Vmax_k = max(V);
        Vmin_k = min(V);

        % clean any weird values
        if ~isfinite(cap_k),  cap_k  = 0; end
        if ~isfinite(Vmax_k), Vmax_k = 0; end
        if ~isfinite(Vmin_k), Vmin_k = 0; end

        basicFeatures = [basicFeatures, cap_k, Vmax_k, Vmin_k];

        % --- Reff feature per cycle ---
        Reff_k = estimate_reff_cycle(V, I);
        if ~isfinite(Reff_k)
            Reff_k = 0;
        end

        ReffFeatures = [ReffFeatures, Reff_k];
    end

    % --- Aggregate Reff evolution over early cycles ---
    cycIdx = (1:N)';
    R      = ReffFeatures(:);

    % If everything is 0 / NaN → neutral values
    if all(~isfinite(R)) || all(R == 0)
        R_mean  = 0;
        R_std   = 0;
        R_slope = 0;
    else
        R(~isfinite(R)) = 0;  % replace NaN/Inf by 0 before polyfit
        p       = polyfit(cycIdx, R, 1);   % R ≈ p1*cycle + p2
        R_slope = p(1);
        R_mean  = mean(R);
        R_std   = std(R);
    end

    % --- NEW: Severson-style ΔQ(V) log-variance feature ---
    % yaha hum cycle 10 aur 100 ke beech ΔQ(V) ka log-variance nikal rahe hain
    logvar_dQ = compute_dq_variance(cellData, 10, 100);
    if ~isfinite(logvar_dQ)
        logvar_dQ = 0;
    end

    % Final feature vector for this cell
    featVec = [basicFeatures, R_mean, R_std, R_slope, logvar_dQ];

end
