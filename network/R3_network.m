%% R3_network.m
% Network metrics (GE, CD, BC, WLOCOP) for the SC water, FC water, SC nitrogen and
% FC nitrogen networks, every year 1895-2022, for all six strategies at 30% and 60%
% grazing in the dry (Southwest Arizona) and wet (Southern Desert New Mexico) endmembers.
% Reads the model outputs written by run_grazingstrategies_batches.m and writes
% network_metrics.csv (BC and WLOCOP averaged over the 10,000 nodes) to the data folder.
% Years are processed in blocks of 16 on a parallel pool (~12 h on 6 workers).
clear; clc;

here    = fileparts(mfilename('fullpath'));
repo    = fileparts(here);
pairDir = fullfile(repo,'outputs','pair_outputs');   % model outputs
outDir  = fullfile(repo,'data');                      % derived data
blkDir  = fullfile(repo,'outputs','network_blocks'); if ~exist(blkDir,'dir'), mkdir(blkDir); end
addpath(here);

tags   = {'','_alternate1','_shrubmoregrass_1gm','_palmer','_SCconnect','_FCconnect'};
labels = {'Fixed grazing','Proactive rest-rotation','Reactive destocking','PDSI-indexed','SC-informed','FC-informed'};
nets   = {'SC water','FC water','SC nitrogen','FC nitrogen'};
clims  = [2 7];  clim_names = {'dry','wet'};
grazing_idx = [3 9];  grazing_pct = [30 60];
B = 16; blocks = 1:B:128;

% ===== Networks and metrics, block by block (restartable) =====
jobs = [];
for c = 1:2, for g = 1:2, for s = 1:6, for b = blocks
    f = fullfile(blkDir, sprintf('net%s_i%d_j%d_y%03d.mat', tags{s}, grazing_idx(g), clims(c), b));
    if ~exist(f,'file'), jobs = [jobs; c g s b]; end %#ok<AGROW>
end, end, end, end
if ~isempty(jobs)
    if isempty(gcp('nocreate')), parpool('Processes', 6); end
    parfor k = 1:size(jobs,1)
        c = jobs(k,1); g = jobs(k,2); s = jobs(k,3); b = jobs(k,4);
        S = load(fullfile(pairDir, sprintf('data_rain_graze%s_i%d_j%d.mat', tags{s}, grazing_idx(g), clims(c))));
        yrs = b:min(b+B-1,128);
        [SCw, FCw] = networkconst_water(S.data1, yrs);
        [SCn, FCn] = networkconst_nitrogen(S.data1, yrs);
        GE = nan(numel(yrs),4); CD = GE; BC = GE; LOCP = GE;
        for q = 1:numel(yrs)
            G_all = {SCw{yrs(q)}, FCw{yrs(q)}, SCn{yrs(q)}, FCn{yrs(q)}};
            for n = 1:4
                [ge, cd, bc, lo] = network_metrics(G_all{n});
                GE(q,n) = ge; CD(q,n) = cd; BC(q,n) = mean(bc,'omitnan'); LOCP(q,n) = mean(lo,'omitnan');
            end
        end
        parsave(fullfile(blkDir, sprintf('net%s_i%d_j%d_y%03d.mat', tags{s}, grazing_idx(g), clims(c), b)), GE, CD, BC, LOCP, yrs);
        fprintf('%s %s %d%% years %d-%d done\n', labels{s}, clim_names{c}, grazing_pct(g), yrs(1), yrs(end));
    end
end

% ===== Collect into network_metrics.csv =====
endmember = {}; grazing = []; strategy = {}; network = {}; year = []; GEc = []; CDc = []; BCc = []; LOc = [];
for c = 1:2, for g = 1:2, for s = 1:6, for n = 1:4, for b = blocks
    R = load(fullfile(blkDir, sprintf('net%s_i%d_j%d_y%03d.mat', tags{s}, grazing_idx(g), clims(c), b)));
    k = numel(R.yrs);
    endmember = [endmember; repmat(clim_names(c),k,1)]; grazing = [grazing; repmat(grazing_pct(g),k,1)]; %#ok<AGROW>
    strategy  = [strategy;  repmat(labels(s),k,1)];     network = [network; repmat(nets(n),k,1)];        %#ok<AGROW>
    year = [year; 1894 + R.yrs(:)]; GEc = [GEc; R.GE(:,n)]; CDc = [CDc; R.CD(:,n)];                       %#ok<AGROW>
    BCc  = [BCc; R.BC(:,n)]; LOc = [LOc; R.LOCP(:,n)];                                                    %#ok<AGROW>
end, end, end, end, end
T = table(endmember, grazing, strategy, network, year, GEc, CDc, BCc, LOc, 'VariableNames', ...
    {'endmember','grazing_pct','strategy','network','year','GE','CD','BC_mean','WLOCOP_mean'});
writetable(T, fullfile(outDir,'network_metrics.csv'));
fprintf('network_metrics.csv written\n');

function parsave(f, GE, CD, BC, LOCP, yrs) %#ok<INUSD>
save(f, 'GE','CD','BC','LOCP','yrs');
end
