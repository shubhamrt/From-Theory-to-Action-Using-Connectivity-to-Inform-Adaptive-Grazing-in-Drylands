%% F3_endmembers.m
% Figure 3: mean grass, shrub and grass grazed (1895-2022) against grazing intensity,
% dry (132.1 mm) and wet (286.8 mm) endmembers, six strategies.
clear; clc;
here = fileparts(mfilename('fullpath')); dataDir = fullfile(fileparts(here),'data');
outDir = fullfile(here,'out'); if ~exist(outDir,'dir'), mkdir(outDir); end

M = read_means(dataDir);                          % M(s,i,j,v)
names = {'Fixed','Proactive Rest','Reactive Destocking','Palmer','SC','FC'};
rows  = {'Mean Grass Biomass','Mean Shrub Biomass','Mean Grazed Biomass'};
ylims = {[0 50],[0 25],[0 12]};
g = 20:5:60; dry = 2; wet = 7;
S = 0.75;                                         % drawn at 3/4 size, printed at 400 dpi (see scale_fig)
fig = figure('Color','w','Position',[50 50 round(S*[1600 770])]);
let = 'a':'r';
tl = tiledlayout(fig, 3, 6, 'TileSpacing','compact', 'Padding','compact');
for s = 1:6
    for r = 1:3
        ax = nexttile(tl, (r-1)*6+s); hold(ax,'on');
        h1 = plot(ax, g, squeeze(M(s,:,dry,r)), '-o', 'Color','k', 'LineWidth',1.5, 'MarkerSize',5);
        h2 = plot(ax, g, squeeze(M(s,:,wet,r)), '-s', 'Color',[0 0.447 0.741], 'LineWidth',1.5, ...
                  'MarkerSize',4, 'MarkerFaceColor',[0 0.447 0.741]);
        xlim(ax,[20 60]); ylim(ax, ylims{r}); grid(ax,'on'); box(ax,'on');
        if r == 1, title(ax, names{s}, 'FontWeight','normal'); end
        if s == 1, ylabel(ax, rows{r}); else, yticklabels(ax, {}); end
        if r == 3, xlabel(ax, 'Grazing (%)'); else, xticklabels(ax, {}); end
        text(ax, 0, 1.01, sprintf('(%c)', let((s-1)*3+r)), 'Units','normalized', 'FontWeight','bold', 'VerticalAlignment','bottom');
        if s == 6 && r == 3
            legend(ax, [h1 h2], {'Dry (132.1 mm)','Wet (286.8 mm)'}, 'Location','northeast', 'Box','off');
        end
    end
end
scale_fig(fig, S); set(fig,'PaperPositionMode','auto');
print(fig, fullfile(outDir,'Figure_3.tif'), '-dtiff', sprintf('-r%d', round(300/S)));
