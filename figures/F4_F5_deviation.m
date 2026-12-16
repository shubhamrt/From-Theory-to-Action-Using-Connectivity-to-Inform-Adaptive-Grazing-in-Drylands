%% F4_F5_deviation.m
% Figures 4 (30% grazing) and 5 (60%): annual grass, shrub and grass grazed of five
% strategies as deviation from fixed grazing (7-yr moving mean), dry and wet endmembers.
clear; clc;
here = fileparts(mfilename('fullpath')); dataDir = fullfile(fileparts(here),'data');
outDir = fullfile(here,'out'); if ~exist(outDir,'dir'), mkdir(outDir); end
grazing = [30 60]; outname = {'Figure_4.tif','Figure_5.tif'};

for n = 1:2
    grazing_level = (grazing(n)-15)/5;
    TS = read_series(dataDir, grazing(n));         % TS(c,s,v,t)
    years = 1895:2022; nY = numel(years);
    clim_names = {'Dry (132.1 mm)', 'Wet (286.8 mm)'};
    var_names  = {'Grass Biomass',  'Shrub Biomass',  'Grass Grazed'};
    letters    = 'abcdef';
    fixed_fill = [0.88 0.88 0.88];
    colors = [0.00 0.45 0.74; 0.85 0.33 0.10; 0.13 0.63 0.18; 0.58 0.00 0.83; 0.80 0.07 0.07];
    lstyles = {'-','--',':','-.','-'}; lwidths = [1.9 1.9 2.1 1.9 1.9];
    mks = {'o','s','d','^','v'}; msz = 20;
    TSn = zeros(size(TS));
    for c = 1:2, for v = 1:3
        ref = mean(squeeze(TS(c,1,v,:)));
        for s = 1:6, TSn(c,s,v,:) = 100*(squeeze(TS(c,s,v,:)) - ref)/ref; end
    end, end
    S = 0.75;                                         % drawn at 3/4 size, printed at 400 dpi (see scale_fig)
    fig = figure('Color','w','Position',[20 40 round(S*[1542 760])]);
    tl = tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
    tl.OuterPosition = [0 0 1 1];
    lgd_h = gobjects(7,1); plot_id = 1;
    for v = 1:3
        for c = 1:2
            ax = nexttile; hold(ax,'on');
            fixed_abs = movmean(squeeze(TS(c,1,v,:)),7);
            fixed_pct = movmean(squeeze(TSn(c,1,v,:)),7);
            h_area = area(ax, years, fixed_pct, 'FaceColor',fixed_fill, 'EdgeColor','none', 'FaceAlpha',0.85);
            h_fix  = plot(ax, years, fixed_pct, 'Color','k', 'LineWidth',2.5);
            h_strat = gobjects(5,1);
            for s = 2:6
                y = movmean(squeeze(TSn(c,s,v,:)),7); delta = y - fixed_pct;
                h_strat(s-1) = plot(ax, years, delta, 'Color',colors(s-1,:), 'LineStyle',lstyles{s-1}, 'LineWidth',lwidths(s-1));
                idx = 1:8:nY;
                scatter(ax, years(idx), delta(idx), msz, colors(s-1,:), mks{s-1}, 'filled', ...
                    'MarkerFaceAlpha',0.75, 'MarkerEdgeAlpha',0.75, 'HandleVisibility','off');
            end
            if plot_id == 1, lgd_h(1) = h_area; lgd_h(2) = h_fix; lgd_h(3:7) = h_strat; end
            yline(ax, 0, 'k:', 'LineWidth',0.8, 'HandleVisibility','off');
            grid(ax,'on'); ax.GridAlpha = 0.15; ax.FontSize = 9; ax.Box = 'on'; ax.Layer = 'top';
            xlim(ax,[1895 2022]); xticks(ax,[1900 1920 1940 1960 1980 2000 2020]);
            title(ax, sprintf('(%c) %s \x2013 %s', letters(plot_id), var_names{v}, clim_names{c}), 'FontWeight','normal', 'FontSize',9);
            ylabel(ax, '% deviation from fixed grazing');
            if v == 3, xlabel(ax,'Year'); end
                        txt = sprintf('Fixed: %.1f\x2013%.1f', min(fixed_abs), max(fixed_abs));
            text(ax, 1, 1.01, txt, 'Units','normalized', 'HorizontalAlignment','right', ...
                'VerticalAlignment','bottom', 'FontSize',7.5, 'Color','k', 'Clipping','off');
            plot_id = plot_id + 1;
        end
    end
    lgd = legend(lgd_h, {'Fixed Grazing','Fixed Trend','Proactive Rest','Reactive Destocking', ...
        'Palmer Drought','SC Management','FC Management'}, 'Orientation','horizontal', 'NumColumns',7, 'Location','southoutside');
    lgd.Box = 'off'; lgd.FontSize = 9;
    lgd.Title.String = sprintf('Grazing Intensity = %d%%', 20 + 5*(grazing_level-1));
    lgd.Title.FontSize = 10; lgd.Title.FontWeight = 'bold';
    scale_fig(fig, S); lgd.Title.FontSize = 10*S; lgd.Color = 'none';
    lgd.Layout.Tile = 'south'; drawnow;     % legend below the tiles (R2026a manages legends inside a tiledlayout)
    set(fig,'PaperPositionMode','auto');
    print(fig, fullfile(outDir, outname{n}), '-dtiff', sprintf('-r%d', round(300/S))); close(fig);
end
