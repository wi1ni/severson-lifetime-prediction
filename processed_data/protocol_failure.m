% protocol_failure.m
% Step 14.2 – Protocol-wise error analysis using 10-fold CV residuals

clear; clc; close all;

%% 1) Load protocol labels + CV predictions + true life
P = load('protocol_groups.mat');      % created by protocol_groups.m
protocol = P.protocol;                % 46x1 string array (one per cell)

F = load('features_N20.mat');
y = F.y;                              % true cycle life (46x1)

load('y_pred_cv.mat','y_pred_cv');    % CV predictions from run_cv_fullmodel.m

%% 2) Per-cell residuals
residuals = y_pred_cv - y;
abs_err   = abs(residuals);

%% 3) Group cells by protocol string
[uniqueProt, ~, idxProt] = unique(protocol);
numProt = numel(uniqueProt);

MAE_proto = zeros(numProt,1);
N_proto   = zeros(numProt,1);

for g = 1:numProt
    mask = (idxProt == g);
    N_proto(g)    = sum(mask);
    MAE_proto(g)  = mean(abs_err(mask));
end

%% 4) Sort protocols by MAE (worst first)
[MAE_sorted, order] = sort(MAE_proto, 'descend');

fprintf('=============================================\n');
fprintf('Protocol-wise MAE based on 10-fold CV residuals\n');
fprintf('Rank  ProtIdx  Ncells   MAE    Protocol\n');
fprintf('---------------------------------------------\n');

for r = 1:numProt
    g = order(r);
    fprintf('%4d  %7d  %6d  %7.1f   %s\n', ...
        r, g, N_proto(g), MAE_sorted(r), uniqueProt(g));
end

fprintf('=============================================\n');

%% 5) Bar plot of worst protocols (top 10)
maxShow = min(10, numProt);

figure;
bar(1:maxShow, MAE_sorted(1:maxShow));
xticks(1:maxShow);
xticklabels(uniqueProt(order(1:maxShow)));
xtickangle(45);

ylabel('Mean |error| (cycles)');
xlabel('Protocol (worst to better)');
title('Protocol-wise Prediction Error (top 10 worst protocols)');
grid on;
