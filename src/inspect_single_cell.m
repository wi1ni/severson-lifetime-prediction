% File: inspect_single_cell.m
% Simple inspection of one Severson cell
clear; clc; close all;

%% 1) Load one batch file
dataPath = fullfile('..', 'raw_data', ...
    '2017-05-12_batchdata_updated_struct_errorcorrect.mat');

% See what is inside the MAT file
whos('-file', dataPath);

% Load file
S = load(dataPath);

% In this file the main variable is called "batch"
batch = S.batch;      % 1x46 struct (each element = one cell)

%% 2) Pick one cell and inspect basic fields
cellIdx  = 1;         % choose cell index (1..46)
cellData = batch(cellIdx);

disp('--- Fields inside one cell ---');
disp(fieldnames(cellData));

% Typical fields: policy, cycle_life, cycles, summary, etc.

%% 3) Inspect one cycle structure
cycleIdx = 1;                   % choose first cycle
oneCycle = cellData.cycles(cycleIdx);

disp('--- Fields inside one cycle ---');
disp(fieldnames(oneCycle));
% Expected fields: t, Qc, I, V, T, Qd, Qdlin, Tdlin, discharge_dQdV

%% 4) Plot voltage vs time for first N cycles
cycleStruct = cellData.cycles;
numCycles   = length(cycleStruct);
N           = min(10, numCycles);   % first 10 cycles or fewer if not available

figure; hold on;
for k = 1:N
    cyc = cycleStruct(k);
    t   = cyc.t;    % time (s)
    V   = cyc.V;    % voltage (V)
    plot(t, V);
end
xlabel('Time (s)');
ylabel('Voltage (V)');
title(sprintf('Cell %d - First %d cycles: Voltage vs Time', cellIdx, N));
grid on;
hold off;

%% 5) Plot current vs time for first N cycles
figure; hold on;
for k = 1:N
    cyc = cycleStruct(k);
    t   = cyc.t;
    I   = cyc.I;    % current (A)
    plot(t, I);
end
xlabel('Time (s)');
ylabel('Current (A)');
title(sprintf('Cell %d - First %d cycles: Current vs Time', cellIdx, N));
grid on;
hold off;

%% 6) Plot capacity vs cycle index (capacity fade curve)
sumStruct = cellData.summary;

% Try to detect which capacity field exists
if isfield(sumStruct, 'Qd')
    cap = sumStruct.Qd;            % discharge capacity
elseif isfield(sumStruct, 'QDischarge')
    cap = sumStruct.QDischarge;    % alternative name
elseif isfield(sumStruct, 'Qdlin')
    cap = sumStruct.Qdlin;         % linearized capacity
else
    error('No suitable capacity field found in cellData.summary.');
end

cycIdx = 1:numel(cap);

figure;
plot(cycIdx, cap, '-o');
xlabel('Cycle index');
ylabel('Discharge capacity (Ah)');
title(sprintf('Cell %d - Capacity vs Cycle index', cellIdx));
grid on;
