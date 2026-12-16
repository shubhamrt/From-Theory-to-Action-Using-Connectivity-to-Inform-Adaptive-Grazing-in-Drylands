function TS = read_series(dataDir, g)
% Annual landscape means 1895-2022 at g% grazing (30 or 60), from landscape_annual_endmembers.csv
% TS(c,s,v,t): c = dry, wet; s = Fixed, Rest, Reactive, Palmer, SC, FC; v = grass, shrub, grass grazed
T = readtable(fullfile(dataDir,'landscape_annual_endmembers.csv'),'TextType','string');
T = T(T.grazing_pct == g,:);
strat = strategy_names(); clim = ["dry","wet"];
TS = nan(2,6,3,128);
for r = 1:height(T)
    c = find(clim == T.endmember(r)); s = find(strat == T.strategy(r)); t = T.year(r) - 1894;
    TS(c,s,:,t) = [T.grass_g_m2(r) T.shrub_g_m2(r) T.forage_g_m2_yr(r)];
end
end
