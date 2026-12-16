function [SC_water,FC_water] = networkconst_water(data, years)
% Builds the structural (SC) and functional (FC) water networks for each year.
% data  = model output of one run (data1), years = analysis years (1-128, default all)
% Nodes are the 100 x 100 interior cells (10-cell boundary removed); each cell sends water
% to its downslope neighbours with weights set by the cell's vegetation (bare, grass, shrub).
% FC weights are also scaled by the water the model moved that year.
% Reciprocal flows are netted: net(i,j) = max(A(i,j) - A(j,i), 0).
if nargin < 2, years = 1:128; end
fieldsize = 120; boundry = 10;
for i = 1:boundry
    sidebound1(i*fieldsize-fieldsize+1:i*fieldsize) = i:fieldsize:(fieldsize*fieldsize)-1; %#ok<AGROW>
    sidebound2(i*fieldsize-fieldsize+1:i*fieldsize) = fieldsize-i+1:fieldsize:(fieldsize*fieldsize); %#ok<AGROW>
end
bnd = [1:fieldsize*boundry (fieldsize*fieldsize)-boundry*fieldsize+1:fieldsize*fieldsize sidebound1 sidebound2];
removeboundary = setdiff(1:fieldsize*fieldsize, bnd);
N = fieldsize*fieldsize; nR = numel(removeboundary);
OFF = [-fieldsize, -fieldsize+1, -fieldsize-1, 1, -1, fieldsize, fieldsize+1, fieldsize-1];

domfieldmap = data{4}; domfieldmap = domfieldmap(47:end,:,:);
plant = data{1,1};
grass = squeeze(plant(47:end,:,:,1)); shrub = squeeze(plant(47:end,:,:,2));
availabilitywater = data{5};

cA = [0.10 0.00 0.00 0.10 0.10 0.10 0.05 0.05];   % dom_species == 1
cB = [0.20 0.00 0.00 0.05 0.05 0.10 0.05 0.05];   % otherwise

for t = years
    dom_species   = squeeze(domfieldmap(t,:,:))';  dom_species   = dom_species(:);
    grass_species = squeeze(grass(t,:,:))';        grass_species = grass_species(:);
    shrub_species = squeeze(shrub(t,:,:))';        shrub_species = shrub_species(:);
    wateravailable = squeeze(availabilitywater(t+46,:,:,1))';
    wateravailable = abs(wateravailable(:));

    VS = zeros(nR,8); VF = zeros(nR,8);
    for n = 1:nR
        x = removeboundary(n);
        rS = zeros(1,8); rF = zeros(1,8);
        if (shrub_species(x)<=22.2 && grass_species(x)<=31.9)
            rS(6) = 1;
            rF(6) = 1*wateravailable(x);
        elseif dom_species(x)==1
            rS = cA;
            rF = [cA(1)*wateravailable(x), 0.00, 0.00, cA(4)*wateravailable(x), cA(5)*wateravailable(x), ...
                  cA(6)*wateravailable(x), cA(7)*wateravailable(x), cA(8)*wateravailable(x)];
        else
            rS = cB;
            rF = [cB(1)*wateravailable(x), 0.00, 0.00, cB(4)*wateravailable(x), cB(5)*wateravailable(x), ...
                  cB(6)*wateravailable(x), cB(7)*wateravailable(x), cB(8)*wateravailable(x)];
        end
        VS(n,:) = rS; VF(n,:) = rF;
    end
    I = repmat(removeboundary(:), 1, 8); J = I + OFF;
    A = sparse(I(:), J(:), VS(:), N, N);  Anet = max(A - A.', 0);
    G = digraph(Anet, 'omitselfloops');   SC_water{t} = rmnode(G, bnd); %#ok<AGROW>
    A = sparse(I(:), J(:), VF(:), N, N);  Anet = max(A - A.', 0);
    G = digraph(Anet, 'omitselfloops');   FC_water{t} = rmnode(G, bnd); %#ok<AGROW>
end
end
