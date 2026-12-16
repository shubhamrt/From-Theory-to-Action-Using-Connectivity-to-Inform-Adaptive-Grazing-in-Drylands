function [M, meanrain, divlabel] = read_means(dataDir)
% 1895-2022 means of every run from landscape_means.csv
% M(s,i,j,v): s = strategy (Fixed, Rest, Reactive, Palmer, SC, FC), i = grazing level
% (1..9 = 20..60%), j = climate division (1..7), v = grass, shrub, grass grazed (g m-2)
T = readtable(fullfile(dataDir,'landscape_means.csv'),'TextType','string');
strat = strategy_names();
M = nan(6,9,7,3);
for r = 1:height(T)
    s = find(strat == T.strategy(r)); i = (T.grazing_pct(r)-15)/5; j = T.division_index(r);
    M(s,i,j,:) = [T.grass_g_m2(r) T.shrub_g_m2(r) T.forage_g_m2_yr(r)];
end
[~,k] = unique(T.division_index);
meanrain = T.MAR_mm(k);
divlabel = cellstr(T.division(k) + " " + upper(T.state(k)));
end
