function [GE_SC_water, GE_SC_nitrogen] = GE_SC_network(datainput)

fieldsize = 120;
boundry = 10;

% Precompute boundary indices
sidebound1 = [];
sidebound2 = [];
for i = 1:boundry
    sidebound1 = [sidebound1, i:fieldsize:(fieldsize*fieldsize)-1];
    sidebound2 = [sidebound2, fieldsize-i+1:fieldsize:(fieldsize*fieldsize)];
end
removeboundary = setdiff(1:fieldsize*fieldsize, ...
    [1:fieldsize*boundry, ...
     (fieldsize*fieldsize)-boundry*fieldsize+1:fieldsize*fieldsize, ...
     sidebound1, sidebound2]);

% Unpack datainput
domfieldmap = datainput{4};
grass = squeeze(datainput{1}(:,:,1));
shrub = squeeze(datainput{1}(:,:,2));
cvector_time = datainput{8};

% Flatten maps
dom_species = domfieldmap(:);
grass_species = grass(:);
shrub_species = shrub(:);

% ==== SC WATER ====
% Triplet storage
wi = []; wj = []; wv = [];
for x = removeboundary
    if (shrub_species(x) <= 22.2 && grass_species(x) <= 31.9)
        wi(end+1) = x; wj(end+1) = x+fieldsize; wv(end+1) = 1;
    else
        if dom_species(x) == 1
            edges = [ -fieldsize 0.10; -fieldsize+1 0.00; -fieldsize-1 0.00;
                       +1 0.10; -1 0.10; +fieldsize 0.10; 
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        else
            edges = [ -fieldsize 0.20; -fieldsize+1 0.00; -fieldsize-1 0.00;
                       +1 0.05; -1 0.05; +fieldsize 0.10;
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        end
        for e = 1:size(edges,1)
            wi(end+1) = x;
            wj(end+1) = x + edges(e,1);
            wv(end+1) = edges(e,2);
        end
    end
end
n = fieldsize*fieldsize;
SC_water_adj_mat = sparse(wi, wj, wv, n, n);

% Netting
Delta = SC_water_adj_mat - SC_water_adj_mat.';
[i,j,v] = find(Delta);
keep = v > 0;
SCw_net = sparse(i(keep), j(keep), v(keep), n, n);

% Remove boundary nodes
G_water = digraph(SCw_net, 'omitselfloops');
rm_nodes = [1:fieldsize*boundry, ...
            (n)-boundry*fieldsize+1:n, ...
            sidebound1, sidebound2];
G_water = rmnode(G_water, rm_nodes);

Cost = 1 ./ G_water.Edges.Weight;
GE_SC_water = mean(centrality(G_water,'outcloseness','Cost',Cost) + ...
                   centrality(G_water,'incloseness','Cost',Cost), 'omitnan');

% ==== SC NITROGEN ====
wi = []; wj = []; wv = [];
for x = removeboundary
    % Rule 1
    if (shrub_species(x) <= 22.2 && grass_species(x) <= 31.9)
        wi(end+1) = x; wj(end+1) = x+fieldsize; wv(end+1) = 0.45;
    else
        if dom_species(x) == 1
            edges = [ -fieldsize 0.10; -fieldsize+1 0.00; -fieldsize-1 0.00;
                       +1 0.10; -1 0.10; +fieldsize 0.10;
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        else
            edges = [ -fieldsize 0.20; -fieldsize+1 0.00; -fieldsize-1 0.00;
                       +1 0.05; -1 0.05; +fieldsize 0.10;
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        end
        for e = 1:size(edges,1)
            wi(end+1) = x;
            wj(end+1) = x + edges(e,1);
            wv(end+1) = edges(e,2) * 0.45;
        end
    end

    % Rule 2
    if (shrub_species(x) <= 22.2)
        wi(end+1) = x; wj(end+1) = x+fieldsize; wv(end+1) =0.45;
    else
        if dom_species(x) == 1
            edges = [ -fieldsize 0.05; -fieldsize+1 0.00; -fieldsize-1 0.00;
                       +1 0.15; -1 0.15; +fieldsize 0.05;
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        else
            edges = [ -fieldsize 0.05; -fieldsize+1 0.00; -fieldsize-1 0.00;
                       +1 0.05; -1 0.05; +fieldsize 0.30;
                       +fieldsize+1 0.05; +fieldsize-1 0.05 ];
        end
        for e = 1:size(edges,1)
            wi(end+1) = x;
            wj(end+1) = x + edges(e,1);
            wv(end+1) = edges(e,2) * 0.45;
        end
    end

    % Rule 3
    if (shrub_species(x) > 22.2 && grass_species(x) > 31.9)
        wi(end+1) = x; wj(end+1) = x-fieldsize; wv(end+1) = 0.1;
    else
        if dom_species(x) == 1
            addv = 0.10;
        else
            addv = 0.0625;
        end
        edges = [ -fieldsize addv; -fieldsize+1 addv; -fieldsize-1 addv;
                   +1 addv; -1 addv; +fieldsize addv;
                   +fieldsize+1 addv; +fieldsize-1 addv ];
        for e = 1:size(edges,1)
            wi(end+1) = x;
            wj(end+1) = x + edges(e,1);
            wv(end+1) = edges(e,2) * 0.1;
        end
    end
end

SC_nitrogen_adj_mat = sparse(wi, wj, wv, n, n);

% Netting
Delta = SC_nitrogen_adj_mat - SC_nitrogen_adj_mat.';
[i,j,v] = find(Delta);
keep = v > 0;
SCn_net = sparse(i(keep), j(keep), v(keep), n, n);

% Remove boundary nodes
G_nitrogen = digraph(SCn_net, 'omitselfloops');
G_nitrogen = rmnode(G_nitrogen, rm_nodes);

Cost = 1 ./ G_nitrogen.Edges.Weight;
GE_SC_nitrogen = mean(centrality(G_nitrogen,'outcloseness','Cost',Cost) + ...
                      centrality(G_nitrogen,'incloseness','Cost',Cost), 'omitnan');

       
end
