%% export_derived_data.m
% Writes the derived data used by all figures and tables (data folder) from the model
% outputs in outputs/pair_outputs (run_grazingstrategies_batches.m):
%   landscape_means.csv               1895-2022 means for every run (6 strategies x 9 grazing x 7 divisions)
%   landscape_annual_endmembers.csv   annual series, dry and wet endmembers, 30% and 60% grazing
%   maps_endmembers.mat               grass and shrub maps (1895, 1920, ..., 2022), same runs
%   table4_decisions_outcomes.csv     Table 4
%   tableS2_tolerance_band.csv        Table S2
% Network metrics (network_metrics.csv) are written by network/R3_network.m.
% All values are for the central 100 x 100 cells and the years 1895-2022
% (rows 47-174 of the model output; rows 1-46 are the initial state and the 45-yr spin-up).
clear; clc;

here    = fileparts(mfilename('fullpath'));
repo    = fileparts(here);
pairDir = fullfile(repo,'outputs','pair_outputs');
outDir  = fullfile(repo,'data');
load(fullfile(repo,'data','climate','climraindata.mat'),'Data');

% ===== Divisions and strategies =====
meanrain  = Data{1,3};
filter_idx = meanrain <= 300;
meanrain  = meanrain(filter_idx);
divname   = cellstr(char(Data{1,1}(filter_idx)));
statename = cellstr(char(Data{1,2}(filter_idx)));
for j = 1:numel(divname), divname{j} = regexprep(lower(divname{j}),'(^|\s)(\w)','$1${upper($2)}'); end
[~,dry] = min(meanrain); [~,wet] = max(meanrain);

tags   = {'','_shrubmoregrass_1gm','_alternate1','_palmer','_SCconnect','_FCconnect'};   % MAIN1-MAIN6
labels = {'Fixed grazing','Reactive destocking','Proactive rest-rotation','PDSI-indexed','SC-informed','FC-informed'};
pct    = 20:5:60;
in     = 11:110;  yr = 47:174;

% ===== landscape_means.csv =====
fid = fopen(fullfile(outDir,'landscape_means.csv'),'w');
fprintf(fid,'strategy,model_file,division_index,division,state,MAR_mm,grazing_pct,grass_g_m2,shrub_g_m2,forage_g_m2_yr\n');
M = nan(6,9,7,3);
for j = 1:7
    for s = 1:6
        for i = 1:9
            S = load(fullfile(pairDir, sprintf('data_rain_graze%s_i%d_j%d.mat', tags{s}, i, j)));
            plant = S.data1{1,1}; grassremoved = S.data1{1,9};
            M(s,i,j,1) = mean(plant(yr,in,in,1),'all');
            M(s,i,j,2) = mean(plant(yr,in,in,2),'all');
            M(s,i,j,3) = mean(grassremoved(yr,in,in),'all');
            fprintf(fid,'%s,MAIN%d,%d,%s,%s,%.1f,%d,%.6g,%.6g,%.6g\n', labels{s}, s, j, divname{j}, statename{j}, ...
                meanrain(j), pct(i), M(s,i,j,1), M(s,i,j,2), M(s,i,j,3));
            fprintf('means: %s %s %d%%\n', labels{s}, divname{j}, pct(i));
        end
    end
end
fclose(fid);

% ===== annual series, maps and Table 4 (endmembers, 30% and 60%) =====
fid = fopen(fullfile(outDir,'landscape_annual_endmembers.csv'),'w');
fprintf(fid,'endmember,division,MAR_mm,grazing_pct,strategy,year,grass_g_m2,shrub_g_m2,forage_g_m2_yr\n');
mapyears = [1895 1920 1940 1960 1980 2000 2022]; maprow = mapyears - 1895 + 47;
grass = zeros(2,6,2,7,100,100,'single'); shrub = grass;
clims = [dry wet]; cname = {'dry','wet'}; gidx = [3 9]; gpct = [30 60];
dec = nan(2,2,6,4);   % [clim, grazing, strategy, normal/halved/suspended/spell]
for c = 1:2
    for g = 1:2
        for s = 1:6
            S = load(fullfile(pairDir, sprintf('data_rain_graze%s_i%d_j%d.mat', tags{s}, gidx(g), clims(c))));
            plant = S.data1{1,1}; grassremoved = S.data1{1,9};
            ts = [squeeze(mean(plant(yr,in,in,1),[2 3])) squeeze(mean(plant(yr,in,in,2),[2 3])) squeeze(mean(grassremoved(yr,in,in),[2 3]))];
            for t = 1:128
                fprintf(fid,'%s,%s,%.1f,%d,%s,%d,%.6g,%.6g,%.6g\n', cname{c}, divname{clims(c)}, meanrain(clims(c)), ...
                    gpct(g), labels{s}, 1894+t, ts(t,1), ts(t,2), ts(t,3));
            end
            grass(c,s,g,:,:,:) = single(plant(maprow,in,in,1));
            shrub(c,s,g,:,:,:) = single(plant(maprow,in,in,2));
            if s >= 5, dec(c,g,s,:) = decisions(plant, grassremoved, pct(gidx(g))/100); end
        end
    end
end
fclose(fid);
endmember = {'dry','wet'}; strategy = labels; grazing_pct = gpct; year = mapyears; %#ok<NASGU>
scale = 0.01;                                         % stored as int16 in units of 0.01 g m-2
grass = int16(round(double(grass)/scale)); shrub = int16(round(double(shrub)/scale));
dims = {'endmember x strategy x grazing x year x row x col (central 100 x 100 cells); biomass = scale * value (g m-2)'}; %#ok<NASGU>
save(fullfile(outDir,'maps_endmembers.mat'),'grass','shrub','endmember','strategy','grazing_pct','year','scale','dims');

% ===== Table 4 =====
fid = fopen(fullfile(outDir,'table4_decisions_outcomes.csv'),'w');
fprintf(fid,'scenario,strategy,years_normal_pct,years_halved_pct,years_suspended_pct,mean_spell_yr,grass_g_m2,shrub_g_m2,forage_g_m2_yr,cumulative_forage_g_m2\n');
cl = {'Dry','Wet'};
for c = 1:2
    for g = 1:2
        rows = {sprintf('Fixed %d%%',gpct(g)),1,gidx(g); 'Fixed 20%',1,1; sprintf('SC %d%%',gpct(g)),5,gidx(g); sprintf('FC %d%%',gpct(g)),6,gidx(g)};
        for r = 1:4
            s = rows{r,2}; i = rows{r,3}; m = squeeze(M(s,i,clims(c),:));
            if s == 1
                d = '100,0,0,';
            elseif m(1) < 1     % grass collapsed: normal and suspended grazing remove similar amounts
                d = 'n.d.,n.d.,n.d.,n.d.';
            else
                q = squeeze(dec(c,g,s,:)); d = sprintf('%.0f,%.0f,%.0f,%.1f', q);
            end
            fprintf(fid,'%s,%s,%s,%.1f,%.1f,%.1f,%.0f\n', sprintf('%s, %d%%',cl{c},gpct(g)), rows{r,1}, d, m(1), m(2), m(3), 128*m(3));
        end
    end
end
fclose(fid);

% ===== Table S2 (tolerance band) =====
fid = fopen(fullfile(outDir,'tableS2_tolerance_band.csv'),'w');
fprintf(fid,'rule,scenario,outcome,band_10pct_default,band_5pct,change_5pct,band_20pct,change_20pct\n');
outc = {'Grass (g m-2)','Shrub (g m-2)','Forage (g m-2 yr-1)'}; rule = {'SC','FC'};
for r = 1:2
    s = r + 4;
    for c = 1:2
        for g = 1:2
            m0 = squeeze(M(s,gidx(g),clims(c),:));
            b = zeros(3,2); tols = [5 20];
            for t = 1:2
                S = load(fullfile(pairDir, sprintf('data_rain_graze%s_tol%d_i%d_j%d.mat', tags{s}, tols(t), gidx(g), clims(c))));
                b(:,t) = [mean(S.data1{1,1}(yr,in,in,1),'all'); mean(S.data1{1,1}(yr,in,in,2),'all'); mean(S.data1{1,9}(yr,in,in),'all')];
            end
            for k = 1:3
                fprintf(fid,'%s,%s,%s,%.1f,%.1f,%s,%.1f,%s\n', rule{r}, sprintf('%s, %d%%',cl{c},gpct(g)), outc{k}, ...
                    m0(k), b(k,1), change(b(k,1),m0(k)), b(k,2), change(b(k,2),m0(k)));
            end
        end
    end
end
fclose(fid);
fprintf('Derived data written to %s\n', outDir);

% --- Helpers ---
function out = change(x, x0)
if x0 < 1, out = 'n.d.'; else, out = sprintf('%+.0f', 100*(x-x0)/x0); end
end

function q = decisions(plant, grassremoved, nominal)
% Grazing decision of each year, inferred from the simulated removal: suspended when the
% mean removal over the plot is <= 1 g m-2 (nominal removal when grazing is suspended);
% otherwise normal or halved, whichever the realised removal fraction is closer to.
% q = [% normal, % halved, % suspended, mean length of reduced-or-suspended spells (yr)]
in = 11:110; n = 128;
susp = false(n,1); frac = zeros(n,1);
for t = 1:n
    row = 46 + t;                                   % model output row of year t
    R = squeeze(grassremoved(row,:,:)); G = squeeze(plant(row-1,in,in,1));
    susp(t) = mean(R,'all') <= 1 + 1e-6;
    frac(t) = mean(R(in,in),'all') / max(mean(G,'all'),1e-12);
end
half = ~susp & abs(frac-nominal/2) < abs(frac-nominal);
norm = ~susp & ~half;
red  = ~norm; d = diff([0; red; 0]); spells = find(d==-1) - find(d==1);
q = [100*mean(norm) 100*mean(half) 100*mean(susp) mean(spells)];
end
