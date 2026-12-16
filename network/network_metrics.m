function [GE, CD, BC, LOCP] = network_metrics(G)
% Network metrics of one network G (digraph, edge weights = flux)
% GE   - global efficiency: mean of in- and out-closeness, cost = 1/weight
% CD   - centralization of weighted in+out degree
% BC   - betweenness centrality of each node, cost = 1/weight
% LOCP - weighted length of connected pathways (WLOCOP) of each node

W = G.Edges.Weight;
D = 1 ./ W;

% --- Global Efficiency
closeness = centrality(G, 'outcloseness', 'Cost', D) + ...
            centrality(G, 'incloseness', 'Cost', D);
GE = mean(closeness, 'omitnan');

% --- Centralization
deg = centrality(G,"indegree",'Importance',W) + ...
      centrality(G,"outdegree",'Importance',W);
CD = sum(max(deg) - deg) / (length(deg) * (length(deg)-1));

% --- Betweenness Centrality
BC = centrality(G, 'betweenness', 'Cost', D);

% --- Weighted Length of Connected Pathways
Dmat = distances(G); Dmat(Dmat==Inf) = 0;
LOCP = sum(Dmat, 1, 'omitnan');
end
