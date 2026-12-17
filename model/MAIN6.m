function data= MAIN6(rain, graz, w, tol)
% MAIN6: FC-informed grazing (functional connectivity GE: 4-yr trailing mean vs 16-yr baseline, band +-tol)
% tol = half-width of the tolerance band (default 0.10, i.e. +-10%)
if nargin < 4, tol = 0.10; end
global time fieldsize vectors randp species windir Growth_lim Bmax QV Maintenance Efficiency fail mortality
global drought Reprod
global field_species mid_resource Swater Swind Scow B_threshold deep_resource
global growth_rate loop
global time_series_plant
global fn_r_and_p fn_change_in_biomass time_series_deep_resource time_series_mid_resource
global cwater cwind ccow meangrass grazing


raindata=rain;
meanrain= mean(raindata);

%---------------Constant Variables----------------------------
vectors = 3;          %number of vectors (1=water, 2=wind, 3=cows)
randp = 2;         %number of resources
species = 2;           %number of plant species
windir = w;            %wind direction 1=downhill, 2=uphill, 3=L-to-R, 4=R-to-L
Growth_lim =  [1.125;1.09];  %Limiting growth rate for each species as percent increase in biomass
Bmax = [319;222]; %Maximum biomass for each species (g/m^2)- derived from 'ecotone'
growth_rate= [1.125;1.09]; %Limiting growth rate for each species [species x 1] (% increase)
QV = [243;1.50];  %Vertical Flux - vertical addition of resource (g/m2.yr)
M= [3.50 2.48; 0.0273 0.0273]; %maintenence term (g resource required to maintain each g of biomass)
Maintenance  = M';
E= [17.50 12.40; 0.0273	0.0273];  %Efficiency term (g resource per eahc gram of new growth of biomass)
Efficiency=E';  
fail = [0.005; 0.005];   %failure rate - percentage reduction of propagules
mortality = [0.01; 0.01];     %plant mortality rate - percentage of biomass that dies each year
drought = [1.6; 1.5];         %drought resistance of species -percentage term to relax quantity of biomass killed by water drought
Reprod = [0.75 0.85; 0.20 0.10; 0.05 0.05]; %percentage of propagules moved by each vector (derived loosely from USFAS website)
Reprod=Reprod';      % Matlab reads in arrays column by row - corrected here
initial_randp = [25; 0.50]; % Initial values of randp, (for each resource) corresponding to mid soil layer store (model is insensitive to any realistic value set here)
initial_deep_randp = [25; 0.50]; % Initial values of randp, (for each resource) corresponding to deep soil layer store
B_threshold= [31.9 22.2]; %minimum biomass content for cell to be considered vegetated (i.e. 10% of max biomass - arbitrary number)
time= length(raindata); %integer value for years of simulation

graze=[repelem(1,45) repelem(graz,time-45)];


% graze = ones(1, 45);
% graze(45+1:time) = 0;
% 
% graze(46:2:time) = graz;
% graze(47:2:time) = 1;


%---------------Changing Variables----------------------------


fieldsize= 120;  %field is fieldsize m^2
gradient=10;  %reads in gradient of hill for smoosh calcs (arbitrary value, where 10 represents a maximum gradient)
initial_species = [60;5]; %Initial vegetation cover (g/m2) of each i species (from John and Tony)


%---------------RESOURCE SMOOSH MATRICES-----------------------------------

Swater1(:,:,1) = [0 0.1000 0; 0.1000 0.5000 0.1000; 0.0500 0.1000 0.0500];
Swater1(:,:,2) = [0 0.2000 0; 0.0500 0.5000 0.0500; 0.0500 0.1000 0.0500];  % default smoosh matrix for water i=1 for species 1, i=2 for species 2
Swater2 = [0.0625 0.0625 0.0625; 0.0625 0.500 0.0625; 0.0625 0.0625 0.0625]; % water smoosh for flat field only (gradient = 0)
for i=1:species,Swater(:,:,i)=(Swater1(:,:,i)-Swater2(:,:))*(gradient/10)+Swater2(:,:);end

Swind(:,:,1) = [0 0.0500 0; 0.1500 0.5000 0.1500; 0.0500 0.0500 0.0500];   % Smoosh matrix for wind i=1 for species 1, i=2 for species 2
Swind(:,:,2) = [0 0.0500 0; 0.0500 0.4500 0.0500; 0.0500 0.3000 0.0500];

Scow(:,:,1) = [0.1000 0.1000 0.1000; 0.1000 0.2000 0.1000; 0.1000 0.1000 0.1000];  % Smoosh matrix for cow i=1 for species 1, i=2 for species 2
Scow(:,:,2) = [0.0625 0.0625 0.0625; 0.0625 0.5000 0.0625; 0.0625 0.0625 0.0625];


%---------------POPULATE FIElD_SPECIES ARRAY-------------------------------

field_species=zeros(fieldsize,fieldsize,species); %3 dimensional array - x and y are field size, each z is biomass of EACH species
for i=1:species %populate field_species array
    field_species(:,:,i)=initial_species(i); %field_species contains biomass (g/m2) for each species in cell
end    

%Calculation of 'RandomField' data was done ouside of this code - its a matrix of random numbers approximating white noise
RandomField=csvread ('random100.dat',1,0); %stored data will only work for fields of up to 100 x 100
    RandomField= [RandomField(:,1:10) RandomField RandomField(:,end-9:end)];
    RandomField= [RandomField(1:10,:); RandomField; RandomField(end-9:end,:)];

%shrubs represents a seed source and not established plants(i.e.biomass<B_threshold)
        for column=1:fieldsize
            for row=1:fieldsize
               field_species(row,column,1)=field_species(row,column,1)*RandomField(row,column); %multiply initial species by random value (random value is a %)
               % field_species(row,column,2)=field_species(row,column,2)*(1-RandomField(row,column));
            end %end of row loop
        end %end of column loop

        % field_species(:,:,1)=field_species(:,:,1).*60/mean(mean(field_species(:,:,1)));

%---------------POPULATE mid_resource ARRAY---------------------------------
%3 dimensional array - x and y are field size, each z is mass of EACH resource mid_resource in mid layer resource store, deep_resource is deep soil layer
%store for resources and layers are defined to match the two plant species being considered.  Resources are added to and remove from these stores by
%the action of the plants (see part_two()) and NOT by vectors. 

mid_resource=zeros(fieldsize,fieldsize,randp); %Mid layer resource store (name is a legacy that I am too lazy to change)
for i=1:randp
    mid_resource(:,:,i)=initial_randp(i);  % mid_resource contains mass (g/m2) of resource in each cell
end 

deep_resource=zeros(fieldsize,fieldsize,randp); %Deep layer resource store (deep is a name that means what is says it means)
for i=1:randp
    deep_resource(:,:,i)=initial_deep_randp(i);  % deep store contains mass (g/m2) of resource
end

growth_rate=zeros(fieldsize,fieldsize,species);%initialise array to hold data for redistribution in biomass for each time step


for i=1:2
 time_series_plant(1,:,:,i)=field_species(:,:,i);
 time_series_mid_resource(1,:,:,i)=mid_resource(:,:,i);
 time_series_deep_resource(1,:,:,i)=deep_resource(:,:,i);
end
 domfieldmap(1,:,:)=ones(fieldsize,fieldsize);
 availabilitywater(1,:,:,:)=zeros(fieldsize,fieldsize,4);
 availabilitywind(1,:,:,:)=zeros(fieldsize,fieldsize,4);
 availabilitycow(1,:,:,:)=zeros(fieldsize,fieldsize,4);

%---------------TIME LOOP - CALCULATE CHANGE OF RESOURCE AND BIOMASS-------


for loop=1:length(raindata)    %time     
    loop

 if loop < 46
        grazing = graze(loop);
 end

 % opengl software;
maxNumCompThreads(1);

    if loop > 30
        [GE_FC_water, GE_FC_nitrogen] = GE_FC_network(datainput);
        GE_FC_water_timeseries(loop-30)    = GE_FC_water;
        GE_FC_nitrogen_timeseries(loop-30) = GE_FC_nitrogen;
    end

    % Decision for year t (= loop): GE is computed at the start of each year from the vegetation
    % left at the end of the previous year. The 4-yr trailing mean uses the last 4 values (end of
    % years t-4 to t-1); the 16-yr baseline covers year t and the 15 years before it, i.e. the mean
    % of the last 15 values (end of years t-15 to t-1). Spin-up (loop 31 to 45) fills the first window.
    if loop > 45
        decision_base1  = mean(GE_FC_water_timeseries(end-14:end));      % 16-yr baseline
        decision_base2  = mean(GE_FC_nitrogen_timeseries(end-14:end));   % 16-yr baseline
        decision_early1 = mean(GE_FC_water_timeseries(end-3:end));       % 4-yr trailing mean
        decision_early2 = mean(GE_FC_nitrogen_timeseries(end-3:end));    % 4-yr trailing mean

        if (decision_early1 > (1-tol)*decision_base1 && decision_early1 < (1+tol)*decision_base1) + (decision_early2 > (1-tol)*decision_base2 && decision_early2 < (1+tol)*decision_base2) == 2
            grazing = graze(loop);
        end

        if (decision_early1 > (1-tol)*decision_base1 && decision_early1 < (1+tol)*decision_base1) + (decision_early2 > (1-tol)*decision_base2 && decision_early2 < (1+tol)*decision_base2) == 1
            grazing = graze(loop)/2;
        end

        if (decision_early1 > (1-tol)*decision_base1 && decision_early1 < (1+tol)*decision_base1) + (decision_early2 > (1-tol)*decision_base2 && decision_early2 < (1+tol)*decision_base2) == 0
            grazing = 1;
        end
    end



    QV(1)=raindata(loop);
    % cwater=0.45; cwind=0.45; ccow=0.1; %default
    % cwater=0.45*(1+((QV(1)-meanrain)/meanrain));
    % cwind=0.90-cwater;
    % ccow=0.1;

    meangrass= mean(mean(squeeze(field_species(11:end-10,11:end-10,1))));

    cwater=0.45*(1+max(-1,min(1,(QV(1)-meanrain)/meanrain)));   % f(x) bounded to [-1, 1] (Eq. S1)
    cwind=0.90-cwater;
    ccow=0.1;
 
    cvector(loop,:)=[cwater cwind ccow];
  
    %-----------MODIFY INPUT VARIABLES IF APPROPRIATE----------------------
    %Example of code that can be used to specify a drought (delete % signs to execute this section)
    %    if ((loop>10)&&(loop<21)) %drought between years 51 and 56
    %        QV(1)=25;  %i.e. very low rainfall
    %    else
    %        QV(1)=raindata(loop,2); %value from input data
    %    end
    %Example of code that can be used to remove some proportion of either species - Disturbances
    %if ((loop>220)&&(loop<222))  %during itteration (year)221
    %    field_species(:,:,2)=0.1; %all shrubs die leaving a seed bank
    %end

    %-----------CALL SUBROUTINES-------------------------------------------
    %PART ONE - calc randp movement (top soil layer) under action of vectors 
    [fn_r_and_p,field_map,resavailwater,resavailwind,resavailcow,removegrassspatial]=part_one(); %move resource according to biomass distribution
    %PART TWO - Calc use of resource by biomass, move remainder to mid and deep stores
    [fn_change_in_biomass]=part_two(); %Distribute biomass according to resource levels
    %-----------STORE RESULTS----------------------------------------------

    for i=1:species 
        time_series_plant(loop+1,:,:,i)=field_species(:,:,i);
        time_series_mid_resource(loop+1,:,:,i)=mid_resource(:,:,i);
        time_series_deep_resource(loop+1,:,:,i)=deep_resource(:,:,i);       
    end
    
    domfieldmap(loop+1,:,:)=field_map;
    availabilitywater(loop+1,:,:,:)=resavailwater; 
    availabilitywind(loop+1,:,:,:)=resavailwind; 
    availabilitycow(loop+1,:,:,:)=resavailcow; 
    grassremovalspatial(loop+1,:,:)=removegrassspatial;


% opengl software;
maxNumCompThreads(1);

 
    datainput{1} = field_species;
    datainput{2} = mid_resource;
    datainput{3} = deep_resource;
    datainput{4} = field_map;
    datainput{5} = resavailwater;
    datainput{6} = resavailwind;
    datainput{7} = resavailcow;
    datainput{8} = [cwater cwind ccow];
    datainput{9} = removegrassspatial;

end %end of time loop
data{1}=time_series_plant;
data{2}=time_series_mid_resource;
data{3}=time_series_deep_resource;
data{4}=domfieldmap;
data{5}=availabilitywater;
data{6}=availabilitywind;
data{7}=availabilitycow;
data{8}=cvector;
data{9}=grassremovalspatial;

end
