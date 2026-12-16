function [GE_FC_water, GE_FC_nitrogen] = GE_FC_network(datainput)
% GE_FC_network
% Global efficiency-like metric for the FC (flux/availability-weighted) networks
% Mirrors GE_SC_network3 but uses FC weighting from your FC code.
%
% Inputs (datainput cell, single snapshot like GE_SC_network3):
%   {1} plant (:,:,1)=grass, (:,:,2)=shrub
%   {4} domfieldmap
%   {5} availabilitywater (:,:,1)=water, (:,:,2)=nitrogen from water
%   {6} availabilitywind   (:,:,2)=nitrogen from wind
%   {7} availabilitycow    (:,:,2)=nitrogen from cow
%
% Outputs:
%   GE_FC_water     - mean of in/out closeness with Cost=1/weight (post-netting)
%   GE_FC_nitrogen  - same for nitrogen network

% -------------------- constants & boundary --------------------
fieldsize = 120;
boundry   = 10;

% side boundaries (vectorized like your GE_SC version)
sidebound1 = [];
sidebound2 = [];
for i = 1:boundry
    sidebound1 = [sidebound1, i:fieldsize:(fieldsize*fieldsize)-1];
    sidebound2 = [sidebound2, fieldsize-i+1:fieldsize:(fieldsize*fieldsize)];
end

n = fieldsize*fieldsize;
removeboundary = setdiff(1:n, ...
    [1:fieldsize*boundry, ...
     n - boundry*fieldsize + 1 : n, ...
     sidebound1, sidebound2]);

% -------------------- unpack data (single snapshot) --------------------
domfieldmap = datainput{4};               % 120x120
plant       = datainput{1};               % 120x120x(>=2)
grass       = squeeze(plant(:,:,1));
shrub       = squeeze(plant(:,:,2));

availabilitywater = datainput{5};         % 120x120x>=2 (1:water, 2:N from water)
availabilitywind  = datainput{6};         % 120x120x>=2 (2:N from wind)
availabilitycow   = datainput{7};         % 120x120x>=2 (2:N from cow)

% flatten to vectors (match FC code orientation: they transpose before linearize)
dom_species   = domfieldmap';      dom_species   = dom_species(:);
grass_species = grass';            grass_species = grass_species(:);
shrub_species = shrub';            shrub_species = shrub_species(:);

% WATER availability (for FC water)
wateravailable = squeeze(availabilitywater(:,:,1)); 
wateravailable = wateravailable'; 
wateravailable = abs(wateravailable(:));

% NITROGEN availability components (for FC nitrogen)
nitrogenavailable_water = squeeze(availabilitywater(:,:,2)); 
nitrogenavailable_water = nitrogenavailable_water'; 
nitrogenavailable_water = abs(nitrogenavailable_water(:));

% wind/cow layers may only have nitrogen in 2nd channel in your data layout
nitrogenavailable_wind = squeeze(availabilitywind(:,:,2));
nitrogenavailable_wind = nitrogenavailable_wind';
nitrogenavailable_wind = abs(nitrogenavailable_wind(:));

nitrogenavailable_cow  = squeeze(availabilitycow(:,:,2));
nitrogenavailable_cow  = nitrogenavailable_cow';
nitrogenavailable_cow  = abs(nitrogenavailable_cow(:));

% -------------------- FC WATER --------------------
wi = []; wj = []; wv = [];

for x = removeboundary
    if (shrub_species(x) <= 22.2 && grass_species(x) <= 31.9)
        % straight downward flow weighted by local water availability
        wi(end+1) = x; wj(end+1) = x + fieldsize; wv(end+1) = 1 * wateravailable(x);
    else
        if dom_species(x) == 1
            % grass-dominated weights (as in FC water code)
            edges = [ -fieldsize 0.10; -fieldsize+1 0.00; -fieldsize-1 0.00; ...
                       +1 0.10; -1 0.10; +fieldsize 0.10; ...
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        else
            % shrub-dominated weights
            edges = [ -fieldsize 0.20; -fieldsize+1 0.00; -fieldsize-1 0.00; ...
                       +1 0.05; -1 0.05; +fieldsize 0.10; ...
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        end
        for e = 1:size(edges,1)
            wi(end+1) = x;
            wj(end+1) = x + edges(e,1);
            wv(end+1) = edges(e,2) * wateravailable(x);
        end
    end
end

FC_water_adj_mat = sparse(wi, wj, wv, n, n);

% Netting (keep positive direction of net flow)
Delta  = FC_water_adj_mat - FC_water_adj_mat.';
[i,j,v]= find(Delta);
keep   = v > 0;
FCw_net= sparse(i(keep), j(keep), v(keep), n, n);

% Build digraph, remove boundary nodes
G_water = digraph(FCw_net, 'omitselfloops');
rm_nodes = [1:fieldsize*boundry, n - boundry*fieldsize + 1 : n, sidebound1, sidebound2];
G_water = rmnode(G_water, rm_nodes);

% Efficiency-like metric via closeness (Cost=1/weight)
Cost = 1 ./ G_water.Edges.Weight;
GE_FC_water = mean(centrality(G_water,'outcloseness','Cost',Cost) + ...
                   centrality(G_water,'incloseness','Cost',Cost), 'omitnan');

% -------------------- FC NITROGEN --------------------
wi = []; wj = []; wv = [];
for x = removeboundary
    % Rule 1 (water-driven nitrogen)
    if (shrub_species(x) <= 22.2 && grass_species(x) <= 31.9)
        wi(end+1) = x; wj(end+1) = x + fieldsize; wv(end+1) = nitrogenavailable_water(x);
    else
        if dom_species(x) == 1
            edges = [ -fieldsize 0.10; -fieldsize+1 0.00; -fieldsize-1 0.00; ...
                       +1 0.10; -1 0.10; +fieldsize 0.10; ...
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        else
            edges = [ -fieldsize 0.20; -fieldsize+1 0.00; -fieldsize-1 0.00; ...
                       +1 0.05; -1 0.05; +fieldsize 0.10; ...
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        end
        for e = 1:size(edges,1)
            wi(end+1) = x;
            wj(end+1) = x + edges(e,1);
            wv(end+1) = edges(e,2) * nitrogenavailable_water(x);
        end
    end

    % Rule 2 (wind-driven nitrogen)
    if (shrub_species(x) <= 22.2)
        wi(end+1) = x; wj(end+1) = x + fieldsize; wv(end+1) = nitrogenavailable_wind(x);
    else
        if dom_species(x) == 1
            edges = [ -fieldsize 0.05; -fieldsize+1 0.00; -fieldsize-1 0.00; ...
                       +1 0.15; -1 0.15; +fieldsize 0.05; ...
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        else
            edges = [ -fieldsize 0.05; -fieldsize+1 0.00; -fieldsize-1 0.00; ...
                       +1 0.05; -1 0.05; +fieldsize 0.30; ...
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        end
        for e = 1:size(edges,1)
            wi(end+1) = x;
            wj(end+1) = x + edges(e,1);
            wv(end+1) = edges(e,2) * nitrogenavailable_wind(x);
        end
    end

    % Rule 3 (cow-driven nitrogen)
    if (shrub_species(x) > 22.2 && grass_species(x) > 31.9)
        wi(end+1) = x; wj(end+1) = x - fieldsize; wv(end+1) = nitrogenavailable_cow(x);
    else
        if dom_species(x) == 1
            addv = 0.10;
        else
            addv = 0.0625;
        end
        edges = [ -fieldsize addv; -fieldsize+1 addv; -fieldsize-1 addv; ...
                   +1 addv; -1 addv; +fieldsize addv; ...
                   +fieldsize+1 addv; +fieldsize-1 addv ];
        for e = 1:size(edges,1)
            wi(end+1) = x;
            wj(end+1) = x + edges(e,1);
            wv(end+1) = edges(e,2) * nitrogenavailable_cow(x);
        end
    end
end

FC_nitrogen_adj_mat = sparse(wi, wj, wv, n, n);

% Netting
Delta  = FC_nitrogen_adj_mat - FC_nitrogen_adj_mat.';
[i,j,v]= find(Delta);
keep   = v > 0;
FCn_net= sparse(i(keep), j(keep), v(keep), n, n);

% Remove boundary nodes & compute metric
G_nitrogen = digraph(FCn_net, 'omitselfloops');
G_nitrogen = rmnode(G_nitrogen, rm_nodes);

Cost = 1 ./ G_nitrogen.Edges.Weight;
GE_FC_nitrogen = mean(centrality(G_nitrogen,'outcloseness','Cost',Cost) + ...
                      centrality(G_nitrogen,'incloseness','Cost',Cost), 'omitnan');
end
