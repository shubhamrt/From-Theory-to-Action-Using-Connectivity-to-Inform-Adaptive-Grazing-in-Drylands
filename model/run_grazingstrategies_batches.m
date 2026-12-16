function run_grazingstrategies_batches(outRoot, nWorkers)
% RUN_GRAZINGSTRATEGIES_BATCHES
% All model runs of the paper: 6 strategies x 9 grazing levels x 7 climate divisions,
% plus the tolerance-band runs for Table S2 (SC and FC, band +-5% and +-20%,
% 30% and 60% grazing, dry and wet endmembers).
% Each run is saved as its own file in <outRoot>/pair_outputs (variable data1):
%   data_rain_graze_i<i>_j<j>.mat                    MAIN1 fixed
%   data_rain_graze_shrubmoregrass_1gm_i<i>_j<j>.mat MAIN2 reactive destocking
%   data_rain_graze_alternate1_i<i>_j<j>.mat         MAIN3 rest-rotation
%   data_rain_graze_palmer_i<i>_j<j>.mat             MAIN4 PDSI-indexed
%   data_rain_graze_SCconnect_i<i>_j<j>.mat          MAIN5 SC-informed
%   data_rain_graze_FCconnect_i<i>_j<j>.mat          MAIN6 FC-informed
%   ..._SCconnect_tol5_i<i>_j<j>.mat etc.            tolerance-band runs
% i = grazing level (1..9 = 20..60%), j = climate division (1..7, see README).
% Runs already in pair_outputs are skipped, so this can be stopped and restarted.
% A full set is ~60 GB and takes ~16 h on 8 workers (FC runs ~1 h each).

clc; close all;
if nargin < 1, outRoot = fullfile(fileparts(fileparts(mfilename('fullpath'))),'outputs'); end
if nargin < 2, nWorkers = 8; end

% --- Paths (relative to this file) ---
here = fileparts(mfilename('fullpath'));
repo = fileparts(here);  % one level up from /model
dataDir = fullfile(repo,'data','climate');
pairDir = fullfile(outRoot,'pair_outputs');
if ~exist(pairDir,'dir'), mkdir(pairDir); end
addpath(here);
cd(here);   % the model reads random100.dat from this folder

% --- Load inputs ---
load(fullfile(dataDir,'climraindata.mat'),'Data');
load(fullfile(dataDir,'Climate Division palmer_index.mat'),'palmer_timeseries_yr');

% --- Settings ---
grazingrate = 0.20:0.05:0.60;
meanrain = Data{1,3};
timeseriesrain = Data{1,4};

% Filter to mean rain <= 300
filter_idx = meanrain <= 300;
meanrain       = meanrain(filter_idx);
timeseriesrain = timeseriesrain(filter_idx,:);
palmer_input   = palmer_timeseries_yr(filter_idx,:);
[~,dry] = min(meanrain); [~,wet] = max(meanrain);

tags = {'','_shrubmoregrass_1gm','_alternate1','_palmer','_SCconnect','_FCconnect'};

% ========= Run list =========
% slow FC and SC runs first, dry and wet endmembers first
jorder = [dry wet setdiff(1:numel(meanrain),[dry wet])];
runs = [];   % [strategy i j tol]
for j = jorder
    for s = [6 5 1 2 3 4]
        for i = 1:numel(grazingrate)
            runs = [runs; s i j 0.10]; %#ok<AGROW>
        end
    end
end
for s = [6 5]
    for tol = [0.05 0.20]
        for i = [3 9]
            for j = [dry wet]
                runs = [runs; s i j tol]; %#ok<AGROW>
            end
        end
    end
end

fname = @(r) fullfile(pairDir, pairname(tags{r(1)}, r(2), r(3), r(4)));
todo = false(size(runs,1),1);
for k = 1:size(runs,1), todo(k) = ~exist(fname(runs(k,:)),'file'); end
runs = runs(todo,:);
logf = fullfile(pairDir,'run_log.txt');
logmsg(logf, sprintf('START %d runs to do (%d already done), %d workers', size(runs,1), sum(~todo), nWorkers));

% ========= Runs (parallel) =========
if isempty(gcp('nocreate')), parpool('Processes', nWorkers); end
p = gcp;
for k = 1:size(runs,1)
    r = runs(k,:);
    rain = [repelem(meanrain(r(3)),45) timeseriesrain(r(3),:)];   % 45-yr spin-up at mean rain
    F(k) = parfeval(p, @runOne, 1, here, r, rain, grazingrate(r(2)), palmer_input(r(3),:), fname(r)); %#ok<AGROW>
end
for n = 1:size(runs,1)
    try
        [~, msg] = fetchNext(F);
        logmsg(logf, sprintf('%3d/%d  %s', n, size(runs,1), msg));
    catch err
        logmsg(logf, sprintf('ERROR: %s', err.message));
    end
end
logmsg(logf, 'ALL DONE');

end

% --- Helpers ---
function msg = runOne(here, r, rain, graz, palmer, outfile)
cd(here); t0 = tic;
switch r(1)
    case 1, evalc('data1 = MAIN1(rain, graz, 1);');
    case 2, evalc('data1 = MAIN2(rain, graz, 1);');
    case 3, evalc('data1 = MAIN3(rain, graz, 1);');
    case 4, evalc('data1 = MAIN4(rain, graz, 1, palmer);');
    case 5, evalc('data1 = MAIN5(rain, graz, 1, r(4));');
    case 6, evalc('data1 = MAIN6(rain, graz, 1, r(4));');
end
save(outfile, 'data1', '-v7.3');
close all force;
[~, nm] = fileparts(outfile);
msg = sprintf('%s  (%.0f min)', nm, toc(t0)/60);
end

function nm = pairname(tag, i, j, tol)
if abs(tol-0.10) < 1e-9
    nm = sprintf('data_rain_graze%s_i%d_j%d.mat', tag, i, j);
else
    nm = sprintf('data_rain_graze%s_tol%d_i%d_j%d.mat', tag, round(100*tol), i, j);
end
end

function logmsg(logf, s)
s = sprintf('%s  %s', datestr(now,'yyyy-mm-dd HH:MM'), s);
fprintf('%s\n', s); fid = fopen(logf,'a'); fprintf(fid,'%s\n',s); fclose(fid);
end
