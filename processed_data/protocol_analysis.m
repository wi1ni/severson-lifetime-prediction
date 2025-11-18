% step12_protocol_analysis.m
% Step 12A: Inspect protocols and metadata for the worst-predicted cells
% Dataset: Severson 2017-05-12 batch

clear; clc; close all;

%% 1) Load raw Severson batch file
dataPath = fullfile('..', 'raw_data', ...
    '2017-05-12_batchdata_updated_struct_errorcorrect.mat');

S        = load(dataPath);
varNames = fieldnames(S);
batch    = S.(varNames{1});   % first variable is usually 'batch'

numCells = numel(batch);
fprintf('Loaded %d cells from %s\n\n', numCells, dataPath);

%% 2) Load the cycle-life targets (N_early = 20 features)
F = load('features_N20.mat');
y = F.y;           % 46 x 1, cycle life used in all models

%% 3) Indices of worst-predicted cells from Step 11
% (taken from the CV residual analysis)
bad_idx = [7 21 4 42 5];

fprintf('Worst-predicted cells (index and true life):\n');
fprintf(' CellIdx   TrueLife (cycles)\n');
for k = 1:numel(bad_idx)
    c = bad_idx(k);
    fprintf('  %5d   %8.1f\n', c, y(c));
end

%% 4) Inspect protocol / metadata for these cells
fprintf('\n=============================================\n');
fprintf('Protocol / metadata for worst-predicted cells:\n');

for k = 1:numel(bad_idx)
    c = bad_idx(k);
    fprintf('\n----- Cell %d -----\n', c);

    % Try to print basic fields that usually exist in the Severson batch
    if isfield(batch(c), 'cycle_life')
        fprintf('cycle_life (from raw batch) = %.1f\n', batch(c).cycle_life);
    end

    % Policy information (often a struct describing the charging protocol)
    if isfield(batch(c), 'policy')
        fprintf('policy field:\n');
        disp(batch(c).policy);
    end

    % Sometimes there is a "channel" or "chargetype" / similar identifier
  if isfield(batch(c), 'channel_id')
    cid = batch(c).channel_id;
    if isnumeric(cid)
        fprintf('channel_id = %d\n', cid);
    else
        fprintf('channel_id = %s\n', string(cid));
    end
end

    if isfield(batch(c), 'barcode')
        fprintf('barcode = %s\n', batch(c).barcode);
    end

    % Summary struct (we only print the field names to avoid spamming)
    if isfield(batch(c), 'summary')
        fprintf('summary fields: ');
        disp(fieldnames(batch(c).summary)');
    end
end

fprintf('=============================================\n');
