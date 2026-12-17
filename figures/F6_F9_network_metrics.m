%% F6_F9_network_metrics.m
% Figures 6-9 (30% grazing) and S5-S8 (60%): GE, CD, BC and WLOCOP of the SC and FC water
% and nitrogen networks through time for Fixed, SC and FC management, dry (dashed) and
% wet (solid) endmembers.
clear; clc;
here = fileparts(mfilename('fullpath')); dataDir = fullfile(fileparts(here),'data');
outDir = fullfile(here,'out'); if ~exist(outDir,'dir'), mkdir(outDir); end
grazing = [30 60];
fnames  = {{'Figure_6.tif','Figure_7.tif','Figure_8.tif','Figure_9.tif'}, ...
           {'Figure_S5.tif','Figure_S6.tif','Figure_S7.tif','Figure_S8.tif'}};

for n = 1:2
    g = grazing(n); names = fnames{n};
    [GE, CD, BC, LOCP] = read_network(dataDir, g);   % (c,s,t,k)
    metric_struct = {GE, CD, BC, LOCP};
    metric_names  = {'Global Efficiency (GE)', 'Centralization Degree (CD)', ...
                     'Betweenness Centrality (BC)', 'Weighted Length of Connected Pathways (WLOCOP)'};
    network_labels = {'SC Water','FC Water','SC Nitrogen','FC Nitrogen'};
    letters = 'abcd'; target_strats = [1 5 6];
    Nn = 100*100; BCmax = (Nn-1)*(Nn-2);           % 10,000 nodes (central cells)
    colors = [0.1 0.1 0.1; 0.0 0.45 0.74; 0.85 0.33 0.10];
    years = 1895:2022;
    for m = 1:4
        metric = metric_struct{m};
        S = 0.75;                                     % drawn at 3/4 size, printed at 400 dpi (see scale_fig)
        fig = figure('Color','w','Position',[20 40 round(S*[1604 824])]);
        t = tiledlayout(2,2,'TileSpacing','compact','Padding','compact');
        t.OuterPosition = [0 0 1 1];
        for k = 1:4
            ax = nexttile; hold(ax,'on'); if k == 1, ax1 = ax; end
            for i = 1:3
                s = target_strats(i);
                y_dry = squeeze(metric(1,s,:,k)); y_wet = squeeze(metric(2,s,:,k));   % BC, LOCP: mean over nodes
                if m == 3   % node BC cannot exceed (N-1)(N-2); a mean above this bound is left as a gap
                    y_dry(y_dry > BCmax) = NaN; y_wet(y_wet > BCmax) = NaN;
                end
                plot(ax, years, y_dry, '--', 'Color',colors(i,:), 'LineWidth',1.2);
                plot(ax, years, y_wet, '-',  'Color',colors(i,:), 'LineWidth',2.0);
            end
            title(ax, sprintf('(%c) %s', letters(k), network_labels{k}), 'FontWeight','normal');
            ax.Title.Units = 'normalized'; ax.Title.Position(2) = 1.025;   % clear of the outward top ticks
            xticks(ax, 1900:20:2020);
            xticklabels(ax,{});
            if k >= 3   % year labels drawn as text: R2026a printed '1980' clipped in some panels
                for yr = 1900:20:2020
                    text(ax, (yr-1900)/122, -0.015, num2str(yr), 'Units','normalized', 'HorizontalAlignment','center', ...
                        'VerticalAlignment','top', 'FontSize',9, 'Clipping','off');
                end
                xlabel(ax,'Year'); ax.XLabel.Units = 'normalized'; ax.XLabel.Position(2) = -0.075;
            end
            if k == 1 || k == 3, ylabel(ax, metric_names{m}); end
            xlim(ax,[1900 2022]); grid(ax,'on'); set(ax,'FontSize',9,'Box','on','TickDir','out');
            ylim padded;
            if m == 4 && k == 2   % FC water WLOCOP: common scale unless the values exceed it
                ymx = max(metric(:,target_strats,years>=1900,k),[],'all');   % plotted years
                ylim(ax,[0 max(2.5e7, 1.05*ymx)]);
            end
            if m == 3 && k == 4 && g == 60   % FC nitrogen BC spans several orders of magnitude at 60%
                set(ax,'YScale','log'); ylim(ax,'auto');
            end
        end
        lgd = legend(ax1, {'Fixed (Dry)','Fixed (Wet)','SC (Dry)','SC (Wet)','FC (Dry)','FC (Wet)'}, ...
            'Orientation','horizontal', 'NumColumns',6);
        lgd.Box = 'off'; lgd.FontSize = 10;
        lgd.Title.String = sprintf('Grazing Intensity: %d%%', g); lgd.Title.FontSize = 10; lgd.Title.FontWeight = 'bold';
        lgd.Layout.Tile = 'south';                    % legend below the tiles (R2026a manages legends inside a tiledlayout)
        scale_fig(fig, S); lgd.Title.FontSize = 10*S; lgd.Color = 'none'; drawnow; set(fig,'PaperPositionMode','auto');
        print(fig, fullfile(outDir, names{m}), '-dtiff', sprintf('-r%d', round(300/S))); close(fig);
    end
end
