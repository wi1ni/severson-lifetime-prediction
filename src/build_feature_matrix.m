% File: build_feature_matrix.m
% Build feature matrix X and target vector y from all cells in one batch.

clear; clc; close all;

%% 1) Load Severson batch file
dataPath = fullfile('..', 'raw_data', ...
    '2017-05-12_batchdata_updated_struct_errorcorrect.mat');

S        = load(dataPath);
varNames = fieldnames(S);
batch    = S.(varNames{1});   % first variable (usually 'batch')

numCells = numel(batch);
fprintf('Loaded %d cells from %s\n', numCells, dataPath);

%% 2) Early-cycle window
N_early = 30;   % use first 30 cycles for features

X_list = {};
y_list = [];

%% 3) Loop over cells and extract features
for c = 1:numCells
    cellData = batch(c);

    try
        [featVec, targetLife] = extract_cell_features(cellData, N_early);

        X_list{end+1, 1} = featVec;
        y_list(end+1, 1) = targetLife;

    catch ME
        fprintf('Error in cell %d: %s\n', c, ME.message);
    end
end

%% 4) Convert to numeric arrays
X = cell2mat(X_list);
y = y_list;

fprintf('Feature matrix size: %d cells x %d features\n', size(X,1), size(X,2));
fprintf('Target vector size:  %d x 1\n', length(y));

%% 5) Save to processed_data
outDir = fullfile('..', 'processed_data');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

save(fullfile(outDir, 'features_N30.mat'), 'X', 'y', 'N_early');

fprintf('Saved features_N30.mat in processed_data folder.\n');
