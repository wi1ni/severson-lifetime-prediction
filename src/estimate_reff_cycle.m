function Reff = estimate_reff_cycle(V, I)
    % Estimate an effective internal resistance proxy for one cycle
    % Using: V = a + b*I  --> b is the ohmic-like resistance

    % Make sure V and I are column vectors
    V = V(:);
    I = I(:);

    % 1) Use only "active" region where current is not tiny
    Ith = 0.5;              % current threshold for active points
    idx = abs(I) > Ith;

    % 2) If almost no active points, fall back to 0 (neutral)
    if sum(idx) < 20
        Reff = 0;
        return;
    end

    % 3) Take only active points
    V_active = V(idx);
    I_active = I(idx);

    % 4) Fit V = a + b*I  (simple linear regression)
    X = [ones(size(I_active)), I_active];
    theta = X \ V_active;      % least-squares solve
    b = theta(2);              % slope = effective resistance

    % 5) Safety: if b is NaN/Inf, force it to 0
    if isnan(b) || isinf(b)
        Reff = 0;
    else
        Reff = b;
    end
end
