function [GE, CD, BC, LOCP] = read_network(dataDir, g)
% Network metrics 1895-2022 at g% grazing (30 or 60), from network_metrics.csv
% Each array is (c,s,t,k): c = dry, wet; s = Fixed, Rest, Reactive, Palmer, SC, FC;
% t = year; k = SC water, FC water, SC nitrogen, FC nitrogen. BC and LOCP (WLOCOP) are node means.
T = readtable(fullfile(dataDir,'network_metrics.csv'),'TextType','string');
T = T(T.grazing_pct == g,:);
strat = strategy_names(); clim = ["dry","wet"];
nets = ["SC water","FC water","SC nitrogen","FC nitrogen"];
GE = nan(2,6,128,4); CD = GE; BC = GE; LOCP = GE;
c = arrayfun(@(x) find(clim == x), T.endmember);
s = arrayfun(@(x) find(strat == x), T.strategy);
k = arrayfun(@(x) find(nets == x), T.network);
idx = sub2ind(size(GE), c, s, T.year - 1894, k);
GE(idx) = T.GE; CD(idx) = T.CD; BC(idx) = T.BC_mean; LOCP(idx) = T.WLOCOP_mean;
end
