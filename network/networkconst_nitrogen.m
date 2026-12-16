function [SC_nitrogen,FC_nitrogen] = networkconst_nitrogen(data, years)
% Builds the structural (SC) and functional (FC) nitrogen networks for each year.
% As networkconst_water.m, but nitrogen moves with water, wind and cattle (applied in turn);
% FC weights use the nitrogen each vector moved that year.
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
availabilitywater = data{5}; availabilitywind = data{6}; availabilitycow = data{7};

% coefficients, offsets in the order of OFF
w1A = [0.10 0.00 0.00 0.10 0.10 0.10 0.05 0.05]; w1B = [0.20 0.00 0.00 0.05 0.05 0.10 0.05 0.05];
w2A = [0.05 0.00 0.00 0.15 0.15 0.05 0.05 0.05]; w2B = [0.05 0.00 0.00 0.05 0.05 0.30 0.05 0.05];
w3A = 0.10*ones(1,8);                             w3B = 0.0625*ones(1,8);

for t = years
    dom_species   = squeeze(domfieldmap(t,:,:))';  dom_species   = dom_species(:);
    grass_species = squeeze(grass(t,:,:))';        grass_species = grass_species(:);
    shrub_species = squeeze(shrub(t,:,:))';        shrub_species = shrub_species(:);
    nw  = squeeze(availabilitywater(t+45,:,:,2))'; nw  = abs(nw(:));
    nwi = squeeze(availabilitywind(t+45,:,:,2))';  nwi = abs(nwi(:));
    nc  = squeeze(availabilitycow(t+45,:,:,2))';   nc  = abs(nc(:));

    VS = zeros(nR,8); VF = zeros(nR,8);
    for n = 1:nR
        x = removeboundary(n);
        s_ = shrub_species(x); g_ = grass_species(x); d1 = (dom_species(x)==1);
        % ---- structural
        r = zeros(1,8);
        if (s_<=22.2 && g_<=31.9), r(6) = 0.45;
        elseif d1, r = w1A*0.45; else, r = w1B*0.45; end
        if (s_<=22.2), r(6) = 0.45;
        elseif d1, r = r + w2A*0.45; else, r = r + w2B*0.45; end
        if (s_>22.2 && g_>31.9), r(1) = 0.1;
        elseif d1, r = r + w3A*0.1; else, r = r + w3B*0.1; end
        VS(n,:) = r;
        % ---- functional
        r = zeros(1,8);
        if (s_<=22.2 && g_<=31.9), r(6) = nw(x);
        elseif d1, r = w1A*nw(x); else, r = w1B*nw(x); end
        if (s_<=22.2), r(6) = nwi(x);
        elseif d1, r = r + w2A*nwi(x); else, r = r + w2B*nwi(x); end
        if (s_>22.2 && g_>31.9), r(1) = nc(x);
        elseif d1, r = r + w3A*nc(x); else, r = r + w3B*nc(x); end
        VF(n,:) = r;
    end
    I = repmat(removeboundary(:), 1, 8); J = I + OFF;
    A = sparse(I(:), J(:), VS(:), N, N);  Anet = max(A - A.', 0);
    G = digraph(Anet, 'omitselfloops');   SC_nitrogen{t} = rmnode(G, bnd); %#ok<AGROW>
    A = sparse(I(:), J(:), VF(:), N, N);  Anet = max(A - A.', 0);
    G = digraph(Anet, 'omitselfloops');   FC_nitrogen{t} = rmnode(G, bnd); %#ok<AGROW>
end
end
