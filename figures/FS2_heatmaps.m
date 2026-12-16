%% FS2_heatmaps.m
% Figure S2: 1895-2022 mean grass, shrub and grass grazed for every strategy, grazing level
% and climate division (cell values), coloured by % change from fixed grazing.
clear; clc;
here = fileparts(mfilename('fullpath')); dataDir = fullfile(fileparts(here),'data');
outDir = fullfile(here,'out'); if ~exist(outDir,'dir'), mkdir(outDir); end

[M, meanrain] = read_means(dataDir);     % M(s,i,j,v)

% ===== Colormap =====
wscolors = [
    0.0314 0.1882 0.4196
    0.0314 0.3176 0.6118
    0.1294 0.4431 0.7098
    0.2588 0.5725 0.7765
    0.4196 0.6824 0.8392
    0.6196 0.7922 0.8824
    0.7765 0.8588 0.9373
    0.8706 0.9216 0.9686
    1     1     1
    0.9961 0.8784 0.8235
    0.9882 0.7333 0.6314
    0.9882 0.5725 0.4471
    0.9843 0.4157 0.2902
    0.9373 0.2314 0.1725
    0.7961 0.0941 0.1137
    0.6471 0.0588 0.0824
    0.4039 0      0.0510
];
numColors = 121;
xOriginal = linspace(0, 1, size(wscolors, 1));
xInterpolated = linspace(0, 1, numColors);
newColormap = interp1(xOriginal, wscolors, xInterpolated, 'linear');

[A,B]=sort(meanrain);

% Treat tiny absolute values as zero for % change
tau = 0.05;   % adjust if needed

fig=figure(1);
fig.Position=[0 0 1600 770];
clf;

% ===== Scenario names =====
titles = { ...
    'Fixed Grazing', ...
    'Proactive Rest', ...
    'Reactive Destocking', ...
    'Palmer Drought', ...
    'SC Management', ...
    'FC Management'};

% ===== Baseline (fixed grazing) =====
base_grass        = squeeze(M(1,:,:,1))';   % (climate x grazing)
base_shrub        = squeeze(M(1,:,:,2))';
base_grassremoved = squeeze(M(1,:,:,3))';

% Store axes positions for dynamic panel letters
axPos = zeros(18,4);   % 3*6 panels
axIdx = 0;

% ===== Loop over all scenarios =====
for s = 1:6

    % --- Means (climate x grazing) ---
    totalgrass        = squeeze(M(s,:,:,1))';
    totalshrub        = squeeze(M(s,:,:,2))';
    totalgrassremoved = squeeze(M(s,:,:,3))';

    % ===== Grass biomass deviation from baseline =====
    subaxis(3,6,s,'ML',0.07,'MR',0.01,'MT',0.05,'MB',0.13,'sh',0.015,'sv',0.035);
    value = 100*(totalgrass - base_grass) ./ max(base_grass, eps);
    maskBothZero = (abs(totalgrass) < tau) & (abs(base_grass) < tau);
    value(maskBothZero) = 0;   % force 0% when both are near-zero
    imagesc(value(B,:)); clim([-120 120]); colormap(newColormap);

    if s==1
        ylabel('Mean Annual Rainfall (mm)');
    else
        yticklabels('');
    end
    title(titles{s});
    yticks(1:7);
    if s==1
        labels = arrayfun(@(x) sprintf('%.1f', x), A, 'UniformOutput', false);
        yticklabels(labels);
    else
        yticklabels('');
    end
    xticklabels('');
    valueG=value(B,:);
    for row=1:7
        for col=1:9
            txt = sprintf('%.1f', totalgrass(B(row),col));
            bgValue = valueG(row,col);
            if bgValue < 33.33 && bgValue > -33.33
                textColor = 'k';
            else
                textColor = 'w';
            end
            text(col,row,txt,'HorizontalAlignment','center','VerticalAlignment','middle','FontSize',8,'Color',textColor);
        end
    end
    axIdx = axIdx + 1; axPos(axIdx,:) = get(gca,'Position');

    % ===== Shrub biomass deviation from baseline =====
    subaxis(3,6,s+6,'ML',0.07,'MR',0.01,'MT',0.05,'MB',0.13,'sh',0.015,'sv',0.035);
    value = 100*(totalshrub - base_shrub) ./ max(base_shrub, eps);
    maskBothZero = (abs(totalshrub) < tau) & (abs(base_shrub) < tau);
    value(maskBothZero) = 0;
    imagesc(value(B,:)); clim([-120 120]); colormap(newColormap);
    yticks(1:7);

    if s==1
        yticklabels(labels);
        ylabel('Mean Annual Rainfall (mm)');
    else
        yticklabels('');
    end
    xticklabels('');
    valueS=value(B,:);
    for row=1:7
        for col=1:9
            txt = sprintf('%.1f', totalshrub(B(row),col));
            bgValue = valueS(row,col);
            if bgValue < 33.33 && bgValue > -33.33
                textColor = 'k';
            else
                textColor = 'w';
            end
            text(col,row,txt,'HorizontalAlignment','center','VerticalAlignment','middle','FontSize',8,'Color',textColor);
        end
    end
    axIdx = axIdx + 1; axPos(axIdx,:) = get(gca,'Position');

    % ===== Grass grazed deviation from baseline =====
    subaxis(3,6,s+12,'ML',0.07,'MR',0.01,'MT',0.05,'MB',0.13,'sh',0.015,'sv',0.035);
    value = 100*(totalgrassremoved - base_grassremoved) ./ max(base_grassremoved, eps);
    maskBothZero = (abs(totalgrassremoved) < tau) & (abs(base_grassremoved) < tau);
    value(maskBothZero) = 0;
    imagesc(value(B,:)); clim([-120 120]); colormap(newColormap);

    yticks(1:7);
    if s==1
        yticklabels(labels);
        ylabel('Mean Annual Rainfall (mm)');
    else
        yticklabels('');
    end
    xticklabels(string(20:5:60));
    xticks(1:9)
    if s==4
        xlabel('Grazing (%)');
    end
    valueR=value(B,:);
    for row=1:7
        for col=1:9
            txt = sprintf('%.1f', totalgrassremoved(B(row),col));
            bgValue = valueR(row,col);
            if bgValue < 33.33 && bgValue > -33.33
                textColor = 'k';
            else
                textColor = 'w';
            end
            text(col,row,txt,'HorizontalAlignment','center','VerticalAlignment','middle','FontSize',8,'Color',textColor);
        end
    end
    axIdx = axIdx + 1; axPos(axIdx,:) = get(gca,'Position');
end

% ===== Single horizontal colorbar with custom ticks/labels =====
c = colorbar('southoutside');
c.Position = [0.07 0.055 0.44 0.03];
c.Label.String = '% change from fixed grazing value (baseline)';
c.Ticks = -120:20:120;
tickLabs = string(c.Ticks);
tickLabs(1)  = "< -120";
tickLabs(end)= "> 120";
c.TickLabels = tickLabs;

% ===== Panel labels (a–r) =====
letters = 'abcdefghijklmnopqr';  % 18 panels
dx = 0.002;  dy = 0.02;
for k = 1:18
    x = axPos(k,1) + dx;
    y = axPos(k,2) + axPos(k,4) - 0.03 + dy;
    annotation('textbox',[x y 0.05 0.04], ...
        'String',['(' letters(k) ')'], ...
        'FontSize',9,'FontWeight','Normal', ...
        'FitBoxToText','on','Color','k','EdgeColor','none');
end

% ===== Row labels =====
subaxis(1,1,1,'ML',0.025,'MR',0.97,'MT',0.05,'MB',0.7,'sh',0.01,'sv',0.01);
plot([0,1],[1,1],'k'); hold on; box off; ylim([0 1]);
xticks([]); yticks([]); ylabel('Mean Grass Biomass (g m^-^2 yr^-^1)');
set(gca,'fontweight','normal','fontsize',9);

subaxis(1,1,1,'ML',0.025,'MR',0.97,'MT',0.34,'MB',0.42,'sh',0.01,'sv',0.01);
plot([0,1],[1,1],'k'); hold on; box off; ylim([0 1]);
xticks([]); yticks([]); ylabel('Mean Shrub Biomass (g m^-^2 yr^-^1)');
set(gca,'fontweight','normal','fontsize',9);

subaxis(1,1,1,'ML',0.025,'MR',0.97,'MT',0.62,'MB',0.13,'sh',0.01,'sv',0.01);
plot([0,1],[1,1],'k'); hold on; box off; ylim([0 1]);
xticks([]); yticks([]); ylabel('Mean Grass Grazed (g m^-^2 yr^-^1)');
set(gca,'fontweight','normal','fontsize',9);

set(gcf,'PaperUnits','inches','PaperPositionMode','manual','PaperPosition',[0 0 1600 770]/96);
print(gcf, fullfile(outDir,'Figure_S2.tif'), '-dtiff', '-r300');
