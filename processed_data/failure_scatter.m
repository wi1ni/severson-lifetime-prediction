% step14_failure_scatter.m
% 10-fold CV: True vs Predicted + highlight worst cells

clear; clc; close all;

%% 1) Load true cycle life and CV predictions
F = load('features_N20.mat');    % same file as before
y = F.y;                         % 46 x 1

S = load('y_pred_cv.mat');       % saved earlier in Step 12B
y_pred_cv = S.y_pred_cv;         % 46 x 1

%% Safety check
if any(isnan(y_pred_cv))
    error('y_pred_cv has NaNs. Run run_cv_fullmodel.m again and save y_pred_cv.mat.');
end

%% 2) Residuals and worst cells
residuals = y_pred_cv - y;
abs_err   = abs(residuals);

[abs_err_sorted, idx_sorted] = sort(abs_err, 'descend');
numWorst = min(5, numel(y));     % top 5 worst cells
worstIdx = idx_sorted(1:numWorst);

%% 3) Scatter plot: all cells + worst in red
figure;

% all cells = blue
scatter(y, y_pred_cv, 60, 'filled'); hold on;

% ideal line (perfect prediction)
minVal = min([y; y_pred_cv]);
maxVal = max([y; y_pred_cv]);
plot([minVal maxVal], [minVal maxVal], 'k--', 'LineWidth', 1.5);

% worst cells = red
scatter(y(worstIdx), y_pred_cv(worstIdx), 80, 'r', 'filled');

% label worst cells with their indices
for i = 1:numWorst
    c = worstIdx(i);
    text(y(c) + 20, y_pred_cv(c), sprintf('%d', c), ...
         'Color','r','FontSize',9);
end

xlabel('True cycle life (cycles)');
ylabel('Predicted cycle life (cycles)');
title('10-fold CV: True vs Predicted (worst cells highlighted)');
grid on;
axis tight;

%% 4) Save figure for LaTeX
set(gcf, 'PaperPositionMode','auto');
print(gcf, '-depsc', 'fig14_true_vs_pred_worstcells.eps');
