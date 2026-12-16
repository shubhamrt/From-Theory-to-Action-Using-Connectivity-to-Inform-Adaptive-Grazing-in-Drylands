%% FS3_FS4_spatialmaps.m
% Figures S3 (30% grazing) and S4 (60%): vegetation maps (central 100 x 100 m) in 1895, 1920,
% 1940, 1960, 1980, 2000 and 2022 for the six strategies, dry and wet endmembers.
% Colour = total biomass, signed by the dominant life form (grass > 0, shrub < 0).
clear; clc;
here = fileparts(mfilename('fullpath')); dataDir = fullfile(fileparts(here),'data');
outDir = fullfile(here,'out'); if ~exist(outDir,'dir'), mkdir(outDir); end
V = load(fullfile(dataDir,'maps_endmembers.mat'));    % grass, shrub: (endmember, strategy, grazing, year, row, col), int16
V.grass = V.scale*double(V.grass); V.shrub = V.scale*double(V.shrub);   % g m-2
strat = [1 3 2 4 5 6];      % Fixed, Proactive Rest, Reactive, Palmer, SC, FC (strategy order of the map file: MAIN1-MAIN6)
grazing = [30 60]; outname = {'Figure_S3.tif','Figure_S4.tif'};

for n = 1:2
close all;
gl = n;     % grazing index in the map file
wscolors = [
    0.0314 0.1882 0.4196
    0.0314 0.3176 0.6118
    0.1294 0.4431 0.7098
    0.2588 0.5725 0.7765
    0.4196 0.6824 0.8392
    0.6196 0.7922 0.8824
    0.7765 0.8588 0.9373
    0.8706 0.9216 0.9686
    1 1 1
    0.9961 0.8784 0.8235
    0.9882 0.7333 0.6314
    0.9882 0.5725 0.4471
    0.9843 0.4157 0.2902
    0.9373 0.2314 0.1725
    0.7961 0.0941 0.1137
    0.6471 0.0588 0.0824
    0.4039 0 0.0510
    ];

numColors = 121;

% Interpolate to create the new colormap
xOriginal = linspace(0, 1, size(wscolors, 1));
xInterpolated = linspace(0, 1, numColors);
newColormap = interp1(xOriginal, wscolors, xInterpolated, 'linear');

% Apply the new colormap
colormap(newColormap);


timeperiod=1:7; figure('Position',[0 0 1600 770],'Color','w');
timelabel={'1895','1920','1940','1960','1980','2000','2022'};

grass11= squeeze(V.grass(1,strat(1),gl,:,:,:));
shrub11= squeeze(V.shrub(1,strat(1),gl,:,:,:));
grass12= squeeze(V.grass(2,strat(1),gl,:,:,:));
shrub12= squeeze(V.shrub(2,strat(1),gl,:,:,:));
grass21= squeeze(V.grass(1,strat(2),gl,:,:,:));
shrub21= squeeze(V.shrub(1,strat(2),gl,:,:,:));
grass22= squeeze(V.grass(2,strat(2),gl,:,:,:));
shrub22= squeeze(V.shrub(2,strat(2),gl,:,:,:));
grass31= squeeze(V.grass(1,strat(3),gl,:,:,:));
shrub31= squeeze(V.shrub(1,strat(3),gl,:,:,:));
grass32= squeeze(V.grass(2,strat(3),gl,:,:,:));
shrub32= squeeze(V.shrub(2,strat(3),gl,:,:,:));
grass41= squeeze(V.grass(1,strat(4),gl,:,:,:));
shrub41= squeeze(V.shrub(1,strat(4),gl,:,:,:));
grass42= squeeze(V.grass(2,strat(4),gl,:,:,:));
shrub42= squeeze(V.shrub(2,strat(4),gl,:,:,:));
grass51= squeeze(V.grass(1,strat(5),gl,:,:,:));
shrub51= squeeze(V.shrub(1,strat(5),gl,:,:,:));
grass52= squeeze(V.grass(2,strat(5),gl,:,:,:));
shrub52= squeeze(V.shrub(2,strat(5),gl,:,:,:));
grass61= squeeze(V.grass(1,strat(6),gl,:,:,:));
shrub61= squeeze(V.shrub(1,strat(6),gl,:,:,:));
grass62= squeeze(V.grass(2,strat(6),gl,:,:,:));
shrub62= squeeze(V.shrub(2,strat(6),gl,:,:,:));


for k=1:6
    for time=1:7

        if k==1
            subaxis(6,14,time,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass11(timeperiod(time),:,:))-squeeze(shrub11(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass11(timeperiod(time),:,:))+squeeze(shrub11(timeperiod(time),:,:)))); hold on;end

        if k==2
            subaxis(6,14,time+14,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass21(timeperiod(time),:,:))-squeeze(shrub21(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass21(timeperiod(time),:,:))+squeeze(shrub21(timeperiod(time),:,:)))); hold on;end

        if k==3
            subaxis(6,14,time+28,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass31(timeperiod(time),:,:))-squeeze(shrub31(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass31(timeperiod(time),:,:))+squeeze(shrub31(timeperiod(time),:,:)))); hold on;end


        if k==4
            subaxis(6,14,time+42,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass41(timeperiod(time),:,:))-squeeze(shrub41(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass41(timeperiod(time),:,:))+squeeze(shrub41(timeperiod(time),:,:)))); hold on;end

        if k==5
            subaxis(6,14,time+56,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass51(timeperiod(time),:,:))-squeeze(shrub51(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass51(timeperiod(time),:,:))+squeeze(shrub51(timeperiod(time),:,:)))); hold on;end

        if k==6
            subaxis(6,14,time+70,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass61(timeperiod(time),:,:))-squeeze(shrub61(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass61(timeperiod(time),:,:))+squeeze(shrub61(timeperiod(time),:,:)))); hold on;end



        xticks('');
        yticks('');

        if k==1
            title([timelabel{time}],'fontweight','normal','fontsize',11);end

        box off
        daspect([1,1,1]);
        axis tight
        c=colorbar;

        c.Position=[0.936 0.18 0.02 0.6];
        c.Label.String='Shrub Dominated              Total Biomass (g/m^-^2)              Grass Dominated';
        set(gca,'FontSize',11,'FontWeight','Normal');
        clim([-225 225]);
        c.Ticks=([-225 -200:50:200 225]);
        c.TickLabels=([{'225','200','150','100','50','0','50','100','150','200','225'}]);
        c.Visible="off";


        if k==1 && time==1
            c.Visible="on";end

        colormap(newColormap);
        axis off;
        xlim([3 98]);
        ylim([3 98]);

    end
end




subaxis(1,1,1,'ML',0.045,'MR',0.952,'MT',0.075,'MB',0.79,'sh',0.01,'sv',0.01);

plot([0,1],[1,1],'k');hold on
box off
ylim([0 1]);
xticks([]);
yticks([]);
ylabel('Fixed');
set(gca,'fontweight','normal','fontsize',11);

subaxis(1,1,1,'ML',0.045,'MR',0.952,'MT',0.229,'MB',0.635,'sh',0.01,'sv',0.01);

plot([0,1],[1,1],'k');hold on
box off
ylim([0 1]);
xticks([]);
yticks([]);
ylabel('Proactive');
set(gca,'fontweight','normal','fontsize',11);


subaxis(1,1,1,'ML',0.045,'MR',0.952,'MT',0.38,'MB',0.48,'sh',0.01,'sv',0.01);

plot([0,1],[1,1],'k');hold on
box off
ylim([0 1]);
xticks([]);
yticks([]);
ylabel('Reactive');
set(gca,'fontweight','normal','fontsize',11);



subaxis(1,1,1,'ML',0.045,'MR',0.952,'MT',0.535,'MB',0.33,'sh',0.01,'sv',0.01);

plot([0,1],[1,1],'k');hold on
box off
ylim([0 1]);
xticks([]);
yticks([]);
ylabel('Palmer');
set(gca,'fontweight','normal','fontsize',11);

subaxis(1,1,1,'ML',0.045,'MR',0.952,'MT',0.685,'MB',0.18,'sh',0.01,'sv',0.01);

plot([0,1],[1,1],'k');hold on
box off
ylim([0 1]);
xticks([]);
yticks([]);
ylabel('SC-based');
set(gca,'fontweight','normal','fontsize',11);


subaxis(1,1,1,'ML',0.045,'MR',0.952,'MT',0.84,'MB',0.03,'sh',0.01,'sv',0.01);

plot([0,1],[1,1],'k');hold on
box off
ylim([0 1]);
xticks([]);
yticks([]);
ylabel('FC-based');
set(gca,'fontweight','normal','fontsize',11);


subaxis(1,1,1,'ML',0.048,'MR',0.515,'MT',0.033,'MB',0.960,'sh',0.01,'sv',0.01);
plot([1,1],[0,1],'k');hold on
box off
set(gca, 'XAxisLocation', 'top');
% set(gca, 'YDir', 'reverse');

xlim([0 1]);
xticks([]);
yticks([]);
xlabel(sprintf('Dry Endmember at %d %% Grazing', grazing(n)));
set(gca,'fontweight','normal','fontsize',11);


subaxis(1,1,1,'ML',0.495,'MR',0.07,'MT',0.033,'MB',0.960,'sh',0.01,'sv',0.01);
plot([1,1],[0,1],'k');hold on
box off
set(gca, 'XAxisLocation', 'top');
% set(gca, 'YDir', 'reverse');

xlim([0 1]);
xticks([]);
yticks([]);
xlabel(sprintf('Wet Endmember at %d %% Grazing', grazing(n)));
set(gca,'fontweight','normal','fontsize',11);





for k=1:6
    for time=1:7

               if k==1
            subaxis(6,14,time+7,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass12(timeperiod(time),:,:))-squeeze(shrub12(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass12(timeperiod(time),:,:))+squeeze(shrub12(timeperiod(time),:,:)))); hold on;end

        if k==2
            subaxis(6,14,time+21,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass22(timeperiod(time),:,:))-squeeze(shrub22(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass22(timeperiod(time),:,:))+squeeze(shrub22(timeperiod(time),:,:)))); hold on;end

        if k==3
            subaxis(6,14,time+35,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass32(timeperiod(time),:,:))-squeeze(shrub32(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass32(timeperiod(time),:,:))+squeeze(shrub32(timeperiod(time),:,:)))); hold on;end


        if k==4
            subaxis(6,14,time+49,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass42(timeperiod(time),:,:))-squeeze(shrub42(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass42(timeperiod(time),:,:))+squeeze(shrub42(timeperiod(time),:,:)))); hold on;end

        if k==5
            subaxis(6,14,time+63,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass52(timeperiod(time),:,:))-squeeze(shrub52(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass52(timeperiod(time),:,:))+squeeze(shrub52(timeperiod(time),:,:)))); hold on;end

        if k==6
            subaxis(6,14,time+77,'ML',0.05,'MR',0.07,'MT',0.07,'MB',0.02,'sh',0.005,'sv',0.005);
            a=squeeze(grass62(timeperiod(time),:,:))-squeeze(shrub62(timeperiod(time),:,:));
            imagesc(sign(a).*(squeeze(grass62(timeperiod(time),:,:))+squeeze(shrub62(timeperiod(time),:,:)))); hold on;end


        xticks('');
        yticks('');

        if k==1
            title([timelabel{time}],'fontweight','normal','fontsize',11);end

        box off
        daspect([1,1,1]);
        axis tight
        c=colorbar;

        c.Position=[0.936 0.18 0.02 0.6];
        c.Label.String='Shrub Dominated              Total Biomass (g/m^2)              Grass Dominated';
        set(gca,'FontSize',11,'FontWeight','Normal');
        clim([-225 225]);
        c.Ticks=([-225 -200:50:200 225]);
        c.TickLabels=([{'225','200','150','100','50','0','50','100','150','200','225'}]);
        c.Visible="off";

        colormap(newColormap);
        axis off;
                xlim([3 98]);
        ylim([3 98]);


    end
end
set(gcf,'PaperUnits','inches','PaperPositionMode','manual','PaperPosition',[0 0 1600 770]/96);
print(gcf, fullfile(outDir,outname{n}), '-dtiff', '-r300');
end
