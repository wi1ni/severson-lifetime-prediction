% step13_feature_importance.m
% Manual permutation-based feature importance for Severson RF model

clear; clc; close all;

%% 1) Load features and final RF model
F = load('features_N20.mat');
X = F.X;          % 46 x 62 feature matrix
y = F.y;          % 46 x 1 cycle life vector

load('model_final.mat','M_final');   % TreeBagger model from Step 10

[nCells, nFeat] = size(X);

%% 2) Baseline predictions and baseline MSE
y_base = double(predict(M_final, X));
baseMSE = mean((y_base - y).^2);

%% 3) Manual permutation importance
imp = zeros(1, nFeat);

for j = 1:nFeat
    Xperm = X;
    
    % Randomly shuffle feature j
    Xperm(:, j) = X(randperm(nCells), j);

    % Predict with permuted feature
    y_perm = double(predict(M_final, Xperm));

    % Permuted MSE
    mse_perm = mean((y_perm - y).^2);

    % Increase in MSE when feature j is destroyed
    imp(j) = mse_perm - baseMSE;
end

%% 3B) Summary values for paper (new)
imp_basic = mean(imp(1:58));     % First 58 early-cycle features
imp_R     = imp(59:61);          % R_eff block (3 features)
imp_dQ    = imp(62);             % ΔQ(V) log-variance

fprintf('\n==== Feature Importance Summary ====\n');
fprintf('Basic features (1–58): mean ΔMSE = %.4f\n', imp_basic);
fprintf('R_eff features (59–61): %.4f   %.4f   %.4f\n', imp_R(1), imp_R(2), imp_R(3));
fprintf('R_eff mean: %.4f\n', mean(imp_R));
fprintf('dQ variance (62): %.4f\n', imp_dQ);
fprintf('===================================\n\n');

%% 4) Plot importance
figure;
bar(imp);
title('Permutation-based Feature Importance (manual RF)');
xlabel('Feature index');
ylabel('\Delta MSE when permuted');
grid on;

%% 5) Save for later use
save('feature_importance.mat','imp','imp_basic','imp_R','imp_dQ');
