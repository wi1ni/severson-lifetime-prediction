% run_baseline_models.m
% Random Forest baselines for different feature groups:
%   - Basic early-cycle features only
%   - Basic + Severson-style ΔQ(V) log-variance
%   - Basic + R_eff statistics
%   - Basic + R_eff + ΔQ(V) (full model)

clear; clc; close all;
rng(0);   % Fix random seed so results are reproducible

%% 1) Load feature matrix

% N_early = 20 : features_N20.mat
% N_early = 10 : features_N10.mat
% N_early = 30 : features_N30.mat
data = load('features_N30.mat');   
% =======================================================

X    = data.X;                     % features: nCells x nFeat
y    = data.y;                     % target: cycle life

% Replace any remaining NaN / Inf with 0
X(~isfinite(X)) = 0;

[nCells, nFeat] = size(X);
fprintf('Loaded X: %d cells x %d features, y: %d x 1\n', ...
        nCells, nFeat, numel(y));

%% 2) Train / Test split (70/30)
fracTrain = 0.7;
idx_perm  = randperm(nCells);
nTrain    = round(fracTrain * nCells);

idxTrain = idx_perm(1:nTrain);
idxTest  = idx_perm(nTrain+1:end);

Xtrain = X(idxTrain, :);
ytrain = y(idxTrain);
Xtest  = X(idxTest, :);
ytest  = y(idxTest);

fprintf('Train cells: %d, Test cells: %d\n', numel(ytrain), numel(ytest));

%% 3) Identify feature blocks
% Layout of columns in X:
%   [  basic features  |  R_mean  R_std  R_slope  |  logvar_dQ ]
%
% So:
%   - first (nFeat - 4) columns  = basic features
%   - columns (nFeat-3) : (nFeat-1) = R_eff stats
%   - column  nFeat      = ΔQ(V) log-variance

% Basic only
Xtrain_basic = Xtrain(:, 1:(nFeat-4));
Xtest_basic  = Xtest(:,  1:(nFeat-4));

% Basic + R_eff (everything except last column, which is ΔQ)
Xtrain_basicR = Xtrain(:, 1:(nFeat-1));
Xtest_basicR  = Xtest(:,  1:(nFeat-1));

% Basic + ΔQ variance (basic block + last column)
Xtrain_basicDQ = [Xtrain(:, 1:(nFeat-4)), Xtrain(:, nFeat)];
Xtest_basicDQ  = [Xtest(:,  1:(nFeat-4)), Xtest(:,  nFeat)];

% Full model: all features
Xtrain_full = Xtrain;
Xtest_full  = Xtest;

%% 4) Helper for test-set R^2
compute_R2 = @(yt, yp) 1 - sum((yt - yp).^2) / sum((yt - mean(yt)).^2);

%% 5) Random Forest helper function
numTrees = 200;

rf_model = @(Xtr, Ytr, Xte) ...
    double(predict(TreeBagger(numTrees, Xtr, Ytr, ...
                       'Method', 'regression', ...
                       'MinLeafSize', 2), Xte));

%% 6) Train RF for each feature set

% (a) Basic only
yp_basic   = rf_model(Xtrain_basic,  ytrain, Xtest_basic);
MAE_basic  = mean(abs(yp_basic - ytest));
R2_basic   = compute_R2(ytest, yp_basic);

% (b) Basic + ΔQ variance
yp_basicDQ  = rf_model(Xtrain_basicDQ, ytrain, Xtest_basicDQ);
MAE_basicDQ = mean(abs(yp_basicDQ - ytest));
R2_basicDQ  = compute_R2(ytest, yp_basicDQ);

% (c) Basic + R_eff
yp_basicR  = rf_model(Xtrain_basicR, ytrain, Xtest_basicR);
MAE_basicR = mean(abs(yp_basicR - ytest));
R2_basicR  = compute_R2(ytest, yp_basicR);

% (d) Full model: Basic + R_eff + ΔQ variance
yp_full  = rf_model(Xtrain_full, ytrain, Xtest_full);
MAE_full = mean(abs(yp_full - ytest));
R2_full  = compute_R2(ytest, yp_full);

%% 7) Print results
fprintf('================ RF RESULTS (N_early = %d) ================\n', data.N_early);
fprintf('Basic only:           MAE = %.2f,  R^2 = %.3f\n', MAE_basic,   R2_basic);
fprintf('Basic + ΔQ var:       MAE = %.2f,  R^2 = %.3f\n', MAE_basicDQ, R2_basicDQ);
fprintf('Basic + R_eff:        MAE = %.2f,  R^2 = %.3f\n', MAE_basicR,  R2_basicR);
fprintf('Basic + R_eff + ΔQ:   MAE = %.2f,  R^2 = %.3f\n', MAE_full,    R2_full);
fprintf('==========================================================\n');

%% 8) Scatter plot of BEST model (full)
figure;
scatter(ytest, yp_full, 60, 'filled');
hold on;
minVal = min([ytest; yp_full]);
maxVal = max([ytest; yp_full]);
plot([minVal maxVal], [minVal maxVal], 'k--', 'LineWidth', 1.5);
xlabel('True cycle life (cycles)');
ylabel('Predicted cycle life (cycles)');
title('RF (basic + R_{eff} + ΔQ variance): True vs Predicted');
grid on;
hold off;

%% 9) Feature importance for FULL model
mdl = TreeBagger(numTrees, Xtrain_full, ytrain, ...
                 'Method', 'regression', ...
                 'MinLeafSize', 2, ...
                 'OOBPrediction', 'on', ...
                 'OOBPredictorImportance', 'on');

figure;
bar(mdl.OOBPermutedVarDeltaError);
xlabel('Feature index');
ylabel('Delta Error (OOB)');
title('Feature Importance (Permutation-based) - FULL Model');
grid on;

%% 10) Group-wise average importance (basic vs R_eff vs dQ)
imp = mdl.OOBPermutedVarDeltaError;

imp_basic = mean(imp(1:nFeat-4));        % basic features
imp_R     = mean(imp(nFeat-3:nFeat-1));  % [R_mean, R_std, R_slope]
imp_dQ    = imp(end);                    % last feature = dQ log-variance

fprintf('Mean importance – basic: %.4f, R_eff: %.4f, dQvar: %.4f\n', ...
        imp_basic, imp_R, imp_dQ);
