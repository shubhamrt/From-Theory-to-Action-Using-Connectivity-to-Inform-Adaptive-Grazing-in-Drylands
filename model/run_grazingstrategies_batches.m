function run_grazingstrategies_batches()
% RUN_CONNECTIVITY_BATCHES
% Batch runs for grazing × climate combos.
% This version avoids hard-coded C:\ paths and writes outputs inside the repo.
%
% Repo layout it expects:
%   data/climate/climraindata.mat
%   data/climate/Climate Division palmer_index.mat
%   model/MAIN1.m ... MAIN6.m  (your model functions)
% Outputs will be written to:
%   outputs/pair_outputs/*.mat and outputs/*.mat

clc; close all;

% --- Paths (relative to this file) ---
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
repo = fileparts(here);  % one level up from /model
dataDir = fullfile(repo,'data','climate');
outRoot = fullfile(repo,'outputs');
pairDir = fullfile(outRoot,'pair_outputs');

if ~exist(outRoot,'dir'), mkdir(outRoot); end
if ~exist(pairDir,'dir'), mkdir(pairDir); end

% Put model functions on the path (MAIN1..MAIN6 should be in /model)
addpath(here);

% --- Load inputs ---
% These files/variables should match your originals.
load(fullfile(dataDir,'climraindata.mat'),'Data');
load(fullfile(dataDir,'Climate Division palmer_index.mat'),'palmer_timeseries_yr');

% --- Settings ---
grazingrate = 0.20:0.05:0.60;

climatelabel = cellstr([str2mat(Data{1,1}), str2mat(upper(Data{1,2}))]); %#ok<DSTRMT>
meanrain = Data{1,3};
timeseriesrain = Data{1,4};

% Filter to mean rain ≤ 300
filter_idx = meanrain <= 300;
meanrain       = meanrain(filter_idx);
climatelabel   = climatelabel(filter_idx);
timeseriesrain = timeseriesrain(filter_idx,:);
palmer_input   = palmer_timeseries_yr(filter_idx,:);

nG = numel(grazingrate);
nR = numel(meanrain);

% Helpful utilities
softGL(); useOneThread();

% ========= Runs =========
% 1) Base
data_rain_graze = cell(nG,nR);
for i = 1:nG
  for j = 1:nR
    data_rain_graze{i,j} = MAIN1([repelem(meanrain(j),45) timeseriesrain(j,:)], grazingrate(i), 1);
    fprintf('MAIN1  i=%d j=%d\n',i,j);
  end
end
save(fullfile(outRoot,'data_rain_graze.mat'),'data_rain_graze','-v7.3');

% 2) Shrub>Grass (1 g m^-2) scenario
data_rain_graze_shrubmoregrass_1gm = cell(nG,nR);
for i = 1:nG
  for j = 1:nR
    data_rain_graze_shrubmoregrass_1gm{i,j} = MAIN2([repelem(meanrain(j),45) timeseriesrain(j,:)], grazingrate(i), 1);
    fprintf('MAIN2  i=%d j=%d\n',i,j);
  end
end
save(fullfile(outRoot,'data_rain_graze_shrubmoregrass_1gm.mat'), ...
     'data_rain_graze_shrubmoregrass_1gm','-v7.3');

% 3) Alternate 1
data_rain_graze_alternate1 = cell(nG,nR);
for i = 1:nG
  for j = 1:nR
    data_rain_graze_alternate1{i,j} = MAIN3([repelem(meanrain(j),45) timeseriesrain(j,:)], grazingrate(i), 1);
    fprintf('MAIN3  i=%d j=%d\n',i,j);
  end
end
save(fullfile(outRoot,'data_rain_graze_alternate1.mat'), ...
     'data_rain_graze_alternate1','-v7.3');

% 4) Climate-indexed (Palmer)
data_rain_graze_palmer = cell(nG,nR);
for i = 1:nG
  for j = 1:nR
    data_rain_graze_palmer{i,j} = MAIN4([repelem(meanrain(j),45) timeseriesrain(j,:)], grazingrate(i), 1, palmer_input(j,:));
    fprintf('MAIN4  i=%d j=%d\n',i,j);
  end
end
save(fullfile(outRoot,'data_rain_graze_palmer.mat'), ...
     'data_rain_graze_palmer','-v7.3');

% 5) Structural Connectivity (SC) — save pair files then gather
for i = 1:nG
  for j = 1:nR
    data1 = MAIN5([repelem(meanrain(j),45) timeseriesrain(j,:)], grazingrate(i), 1);
    fprintf('MAIN5  i=%d j=%d\n',i,j);
    softGL(); useOneThread();
    save(fullfile(pairDir, sprintf('data_rain_graze_SCconnect_i%d_j%d.mat', i, j)), 'data1','-v7.3');
    close all force;
  end
end
data_rain_graze_SCconnect = cell(nG,nR);
for i = 1:nG
  for j = 1:nR
    tmp = load(fullfile(pairDir, sprintf('data_rain_graze_SCconnect_i%d_j%d.mat', i, j)),'data1');
    data_rain_graze_SCconnect{i,j} = tmp.data1;
  end
end
save(fullfile(outRoot,'data_rain_graze_SCconnect.mat'),'data_rain_graze_SCconnect','-v7.3');

% 6) Functional Connectivity (FC) — save pair files then gather
for i = 1:nG
  for j = 1:nR
    data1 = MAIN6([repelem(meanrain(j),45) timeseriesrain(j,:)], grazingrate(i), 1);
    fprintf('MAIN6  i=%d j=%d\n',i,j);
    softGL(); useOneThread();
    save(fullfile(pairDir, sprintf('data_rain_graze_FCconnect_i%d_j%d.mat', i, j)), 'data1','-v7.3');
    close all force;
  end
end
data_rain_graze_FCconnect = cell(nG,nR);
for i = 1:nG
  for j = 1:nR
    tmp = load(fullfile(pairDir, sprintf('data_rain_graze_FCconnect_i%d_j%d.mat', i, j)),'data1');
    data_rain_graze_FCconnect{i,j} = tmp.data1;
  end
end
save(fullfile(outRoot,'data_rain_graze_FCconnect.mat'),'data_rain_graze_FCconnect','-v7.3');

fprintf('\nAll runs finished. Outputs in: %s\n', outRoot);

end

% --- Helpers (keep it simple/explicit) ---
function softGL()
try,  opengl software; catch, end
end
function useOneThread()
try,  maxNumCompThreads(1); catch, end
end
