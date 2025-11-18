% run_cv_fullmodel.m
% 10-fold cross-validation for the FULL Random Forest model
% (N_early = 20, features_N20.mat)

clear; clc; close all;
rng(0);   % fix seed for reproducibility

%% 1) Load feature matrix (N_early = 20)
data = load('features_N20.mat');
X    = data.X;          % 46 x 62
y    = data.y;          % 46 x 1

% Clean any stray NaN / Inf
X(~isfinite(X)) = 0;

[nCells, nFeat] = size(X);
fprintf('Loaded X: %d cells x %d features, y: %d x 1\n', ...
        nCells, nFeat, numel(y));

%% 2) Define 10-fold splits
K = 10;
indices = crossvalind('Kfold', nCells, K);   % requires Stats/ML toolbox

%% Helper for R^2
compute_R2 = @(yt, yp) 1 - sum((yt - yp).^2) / sum((yt - mean(yt)).^2);

numTrees = 200;

MAE_full_all = zeros(K,1);
R2_full_all  = zeros(K,1);

% This will store one prediction per cell across all folds
y_pred_cv = nan(nCells,1);

%% 3) Loop over folds
for k = 1:K
    testIdx  = (indices == k);
    trainIdx = ~testIdx;

    Xtrain = X(trainIdx, :);   % FULL feature set
    ytrain = y(trainIdx);
    Xtest  = X(testIdx,  :);
    ytest  = y(testIdx);

    % Train RF on training fold
    mdl = TreeBagger(numTrees, Xtrain, ytrain, ...
                     'Method','regression', ...
                     'MinLeafSize', 2);

    % Predict on test fold
    ypred = predict(mdl, Xtest);
    ypred = double(ypred);

    % Store per-fold metrics
    MAE_full_all(k) = mean(abs(ypred - ytest));
    R2_full_all(k)  = compute_R2(ytest, ypred);

    % Store per-cell predictions at the correct positions
    y_pred_cv(testIdx) = ypred;

    fprintf('Fold %2d:  MAE = %7.2f,  R^2 = %6.3f  (nTest = %d)\n', ...
            k, MAE_full_all(k), R2_full_all(k), sum(testIdx));
end

%% 4) Aggregate statistics
MAE_mean = mean(MAE_full_all);
MAE_std  = std(MAE_full_all);
R2_mean  = mean(R2_full_all);
R2_std   = std(R2_full_all);

fprintf('=============================================\n');
fprintf('10-fold CV (FULL model, N_early = 20)\n');
fprintf('MAE  mean = %.2f,  std = %.2f\n', MAE_mean, MAE_std);
fprintf('R^2  mean = %.3f,  std = %.3f\n', R2_mean,  R2_std);
fprintf('=============================================\n');

%% 5) Visualize distribution of CV results
figure;
subplot(1,2,1);
histogram(MAE_full_all, 8);
xlabel('MAE (cycles)');
ylabel('Count');
title('Distribution of MAE across 10 folds');
grid on;

subplot(1,2,2);
histogram(R2_full_all, 8);
xlabel('R^2');
ylabel('Count');
title('Distribution of R^2 across 10 folds');
grid on;

sgtitle('10-Fold CV Performance: Full Model (N_{early}=20)');

%% 6) Error analysis: identify worst fold
[~, worstFold] = min(R2_full_all);

fprintf('\n=============================================\n');
fprintf('Worst Fold = %d  (R^2 = %.3f, MAE = %.2f)\n', ...
        worstFold, R2_full_all(worstFold), MAE_full_all(worstFold));
fprintf('Cells in worst fold (test set indices):\n');

bad_cells = find(indices == worstFold);
disp(bad_cells');
fprintf('=============================================\n');

%% 7) Per-cell residual analysis (across all CV predictions)
residuals = y_pred_cv - y;
abs_err   = abs(residuals);

[abs_err_sorted, idx_sorted] = sort(abs_err, 'descend');

fprintf('\nWorst-predicted cells (by absolute error):\n');
fprintf('Rank  CellIdx  TrueLife  PredLife  AbsError\n');

maxRanks = min(5, nCells);  % in case nCells < 5
for i = 1:maxRanks
    c = idx_sorted(i);
    fprintf('%4d  %7d  %8.1f  %8.1f  %8.1f\n', ...
            i, c, y(c), y_pred_cv(c), abs_err_sorted(i));
end
fprintf('=============================================\n');
