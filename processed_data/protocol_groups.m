% protocol_groups.m
% Build per-cell protocol labels and (optionally) protocol-wise stats

clear; clc; close all;

%% 1) Load raw Severson batch to get charging policies
dataPath = fullfile('..','raw_data', ...
    '2017-05-12_batchdata_updated_struct_errorcorrect.mat');
S        = load(dataPath);
varNames = fieldnames(S);
batch    = S.(varNames{1});
numCells = numel(batch);

%% 2) Extract protocol string for each cell (46x1 string array)
protocol = strings(numCells,1);

for i = 1:numCells
    if isfield(batch(i),'policy')
        protocol(i) = string(batch(i).policy);
    else
        protocol(i) = "UNKNOWN";
    end
end

%% 3) Save per-cell protocol labels for other scripts (Step 14 etc.)
save('protocol_groups.mat','protocol');


