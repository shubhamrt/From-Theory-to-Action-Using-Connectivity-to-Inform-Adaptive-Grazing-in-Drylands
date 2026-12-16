%% F10_synthesis.m
% Figure 10: (a-d) mean grass, shrub and grass grazed of the six strategies at 30% and 60%
% grazing in the dry and wet endmembers, with the change relative to fixed grazing;
% (e-h) mean biomass against mean FC GE (water in the dry, nitrogen in the wet endmember)
% for Fixed, SC and FC management, with 1-99% ranges of the annual values.
clear; clc;
here = fileparts(mfilename('fullpath')); dataDir = fullfile(fileparts(here),'data');
outDir = fullfile(here,'out'); if ~exist(outDir,'dir'), mkdir(outDir); end

% =========================
% LOAD PERFORMANCE DATA
% =========================
grazing_labels = {'Fixed Grazing','Proactive Rest','Reactive Destocking', ...
                  'Palmer Drought','SC Management','FC Management'};
M = read_means(dataDir);                 % M(s,i,j,v), 1895-2022 means
TS30 = read_series(dataDir, 30);         % TS(c,s,v,t), annual values
TS60 = read_series(dataDir, 60);

% Performance conditions: [dry30, dry60, wet30, wet60] -> index into {grazing, climate}
conditions  = [3,2; 9,2; 3,7; 9,7];
cond_labels = {'Dry Endmember, 30% Grazing','Dry Endmember, 60% Grazing', ...
               'Wet Endmember, 30% Grazing','Wet Endmember, 60% Grazing'};

% Mean-over-time-and-space metrics for bars
grass_data  = zeros(6,4);
shrub_data  = zeros(6,4);
grazed_data = zeros(6,4);
for s = 1:6
    for c = 1:4
        gix = conditions(c,1); clx = conditions(c,2);
        grass_data(s,c)  = M(s,gix,clx,1);
        shrub_data(s,c)  = M(s,gix,clx,2);
        grazed_data(s,c) = M(s,gix,clx,3);
    end
end

% =========================
% LOAD CONNECTIVITY METRICS (GE only)
% =========================
GE30 = read_network(dataDir, 30);  % GE(c,s,t,k), 30% grazing
GE60 = read_network(dataDir, 60);  % 60% grazing

% layer indices: 1=SC Water, 2=FC Water, 3=SC Nitrogen, 4=FC Nitrogen
L_FCW = 2; L_FCN = 4;

% Climate index inside network files: 1 = Dry, 2 = Wet
clim_idx_net = struct('dry',1,'wet',2);

% =========================
% FIGURE LAYOUT & STYLE
% =========================
set(0,'DefaultAxesFontName','Helvetica','DefaultAxesFontSize',10);

% Bars color (Tableau-ish)
col_grassBar  = [78 121 167]/255;
col_shrubBar  = [242 142 43 ]/255;
col_grazedBar = [90 177 89 ]/255;
metric_cols   = [col_grassBar; col_shrubBar; col_grazedBar];

% Strategy colors (Okabe–Ito-like)
col_strat = [ ...
    0.84 0.37 0.00;  % Fixed
    0.00 0.45 0.70;  % Proactive
    0.00 0.62 0.45;  % Reactive
    0.90 0.60 0.00;  % Palmer
    0.80 0.47 0.65;  % SC
    0.35 0.35 0.35]; % FC

fig = figure('Position',[60 60 1604 824],'Color','w');
tlo = tiledlayout(2,4,'TileSpacing','compact','Padding','compact');

% -------- LEFT HALF (a–d): BAR PANELS --------
pair_dry = [grass_data(:,1:2) shrub_data(:,1:2) grazed_data(:,1:2)];
pair_wet = [grass_data(:,3:4) shrub_data(:,3:4) grazed_data(:,3:4)];
max_dry = max(pair_dry(:));
max_wet = max(pair_wet(:));
ylims_pair = [0 1.35*max(max_dry,eps); 0 1.35*max(max_wet,eps)];
barW = 0.98;
line_gap_factor = 0.045;   % slightly larger spacing between the three ×-lines
bar_tiles = [1 2 5 6];

letters = {'(a)','(b)','(c)','(d)','(e)','(f)','(g)','(h)'};

for cond = 1:4
    ax = nexttile(tlo, bar_tiles(cond)); axes(ax); hold on;

    Y = [grass_data(:,cond), shrub_data(:,cond), grazed_data(:,cond)];
    b = bar(Y,'grouped','BarWidth',barW);
    for m = 1:3
        b(m).FaceColor = metric_cols(m,:);
        b(m).EdgeColor = [1 1 1];
        b(m).LineWidth = 0.6;
        b(m).FaceAlpha = 0.98;
    end

    if cond<=2, ylim(ylims_pair(1,:)); else, ylim(ylims_pair(2,:)); end
    yTop   = ylim; yRange = diff(yTop);
    set(ax,'GridColor',0.9*[1 1 1]); grid on; box on; set(ax,'LineWidth',0.9);

    % Subplot letter IN the title
    title(sprintf('%s %s', letters{cond}, cond_labels{cond}), ...
          'FontSize',12,'FontWeight','bold');

    if mod(cond,2)==1, ylabel('Mean biomass (g m^{-2} yr^{-1})','FontSize',11); end
    set(ax,'XTick',1:6,'XTickLabel',grazing_labels,'XTickLabelRotation',36);
    if cond<=2, set(ax,'XTickLabel',[]); end

    % Stacked ×-fold labels (vs Fixed)
    xg = b(1).XEndPoints; yg = b(1).YData; g0 = yg(1);
    xs = b(2).XEndPoints; ys = b(2).YData; s0 = ys(1);
    xz = b(3).XEndPoints; yz = b(3).YData; z0 = yz(1);

    for i = 2:6
        x_center  = mean([xg(i), xs(i), xz(i)]);
        y_grp_top = max([yg(i), ys(i), yz(i)]);
        base_y    = y_grp_top + 0.02*yRange;
        dy        = line_gap_factor * yRange;

        if g0>0
            text(x_center, base_y + 2*dy, sprintf('%.1fx', yg(i)/g0), ...
                 'HorizontalAlignment','center','VerticalAlignment','bottom', ...
                 'Color',metric_cols(1,:),'FontWeight','bold','FontSize',9, ...
                 'Clipping','on','Parent',ax);
        else
            text(x_center, base_y + 2*dy, '—','HorizontalAlignment','center', ...
                 'VerticalAlignment','bottom','Color',metric_cols(1,:), ...
                 'FontWeight','bold','FontSize',9,'Parent',ax);
        end
        if s0>0
            text(x_center, base_y + 1*dy, sprintf('%.1fx', ys(i)/s0), ...
                 'HorizontalAlignment','center','VerticalAlignment','bottom', ...
                 'Color',metric_cols(2,:),'FontWeight','bold','FontSize',9, ...
                 'Clipping','on','Parent',ax);
        else
            text(x_center, base_y + 1*dy, '—','HorizontalAlignment','center', ...
                 'VerticalAlignment','bottom','Color',metric_cols(2,:), ...
                 'FontWeight','bold','FontSize',9,'Parent',ax);
        end
        if z0>0
            text(x_center, base_y + 0*dy, sprintf('%.1fx', yz(i)/z0), ...
                 'HorizontalAlignment','center','VerticalAlignment','bottom', ...
                 'Color',metric_cols(3,:),'FontWeight','bold','FontSize',9, ...
                 'Clipping','on','Parent',ax);
        else
            text(x_center, base_y + 0*dy, '—','HorizontalAlignment','center', ...
                 'VerticalAlignment','bottom','Color',metric_cols(3,:), ...
                 'FontWeight','bold','FontSize',9,'Parent',ax);
        end
    end

    if cond==1
        lg = legend({'Grass biomass','Shrub biomass','Grass grazed'}, ...
                    'Location','northwest','FontSize',9);
        lg.Box = 'off';
    end
end

% -------- RIGHT HALF (e–h): MEAN POINT + 10–90% BARS --------
% Panels: (e) Dry–Grass, (f) Wet–Grass, (g) Dry–Shrub, (h) Wet–Shrub

strats       = [1 5 6];                 % Fixed, SC, FC
strat_labels = grazing_labels(strats);
base_cols    = col_strat(strats,:);

% Marker shapes & sizes
mk30   = 'o';          % 30% -> circle
mk60   = 's';          % 60% -> square
msz    = 80;           % bigger markers
edgeLW = 1.0;

% Bar styles
LS30 = '-';            % solid for 30%
LS60 = ':';            % dotted for 60%
barFaceAlpha = 0.16;   % translucent fill
barEdgeAlpha = 0.85;   % slightly transparent edges
barEdgeW     = 1.4;


% Quantiles wrapper
if exist('quantile','file')
    qfun = @(v,p) quantile(v,p);
else
    qfun = @(v,p) prctile(v,100*p);
end

% Panel setup
pan = [3 4 7 8];
titles_short = { ...
    '(e) Dry: FC–Water GE (Grass)', ...
    '(f) Wet: FC–Nitrogen GE (Grass)', ...
    '(g) Dry: FC–Water GE (Shrub)', ...
    '(h) Wet: FC–Nitrogen GE (Shrub)'};
isWet_flag   = [0 1 0 1];
isGrass_flag = [1 1 0 0];

for p = 1:4
    ax = nexttile(tlo, pan(p)); axes(ax); hold on; box on; grid on;

    % Preallocate arrays for 6 groups (3 strategies × 2 intensities)
    G = numel(strats)*2;
    xm = nan(G,1); xq1 = nan(G,1); xq9 = nan(G,1);
    ym = nan(G,1); yq1 = nan(G,1); yq9 = nan(G,1);
    cols = nan(G,3);
    is60 = false(G,1);
    mks  = repmat({'o'},G,1);

    g = 0;
    Xmin = inf; Xmax = -inf; Ymin = inf; Ymax = -inf;

    for k = 1:numel(strats)
        s   = strats(k);
        col = base_cols(k,:);

        for intensity60 = [0 1]   % 0 -> 30%, 1 -> 60%
            g = g + 1;

            % Choose series by climate & intensity
            if intensity60, TSuse = TS60; GEuse = GE60; else, TSuse = TS30; GEuse = GE30; end
            if isWet_flag(p)
                layer = L_FCN; climNet = clim_idx_net.wet;
            else
                layer = L_FCW; climNet = clim_idx_net.dry;
            end

            sp = 1 + ~isGrass_flag(p);     % 1=grass, 2=shrub

            % Time series
            x_ts = squeeze(TSuse(climNet, s, sp, :));
            y_ts = getMetricTS(GEuse, climNet, s, layer);
            n = min(numel(x_ts), numel(y_ts)); x_ts = x_ts(1:n); y_ts = y_ts(1:n);

            % Means & 10–90% ranges
            xm(g)  = mean(x_ts,'omitnan');
            tmpx   = qfun(x_ts,[0.01 0.99]); xq1(g) = tmpx(1); xq9(g) = tmpx(2);

            ym(g)  = mean(y_ts,'omitnan');
            tmpy   = qfun(y_ts,[0.01 0.99]); yq1(g) = tmpy(1); yq9(g) = tmpy(2);

            cols(g,:) = col;
            is60(g)   = logical(intensity60);

            % choose marker char directly (avoid arithmetic on chars)
            if intensity60
                mks{g} = mk60;   % 's'
            else
                mks{g} = mk30;   % 'o'
            end

            % Track global limits
            Xmin = min([Xmin, xq1(g), xm(g)]);
            Xmax = max([Xmax, xq9(g), xm(g)]);
            Ymin = min([Ymin, yq1(g), ym(g)]);
            Ymax = max([Ymax, yq9(g), ym(g)]);
        end
    end

    % Limits + bar thickness
    xr = max(eps, Xmax - Xmin); yr = max(eps, Ymax - Ymin);
    xlim([Xmin - 0.06*xr, Xmax + 0.06*xr]);
    ylim([Ymin - 0.08*yr, Ymax + 0.08*yr]);
    th_y = 0.045 * yr;   % thickness of horizontal biomass bars
    th_x = 0.045 * xr;   % thickness of vertical GE bars

    % Draw bars and mean points
    for g = 1:G
        col = cols(g,:);
        ls  = LS60; if ~is60(g), ls = LS30; end

        % horizontal bar: biomass 10–90% at y = mean(GE)
        x1 = xq1(g); x2 = xq9(g);
        y1 = ym(g) - th_y/2; y2 = ym(g) + th_y/2;
        ph = patch([x1 x2 x2 x1], [y1 y1 y2 y2], col, ...
            'FaceAlpha', barFaceAlpha, 'EdgeColor', col, ...
            'LineStyle', ls, 'LineWidth', barEdgeW, 'Parent', ax);
        try, set(ph,'EdgeAlpha',barEdgeAlpha); end %#ok<TRYNC>

        % vertical bar: GE 10–90% at x = mean(biomass)
        y1 = yq1(g); y2 = yq9(g);
        x1 = xm(g) - th_x/2; x2 = xm(g) + th_x/2;
        pv = patch([x1 x2 x2 x1], [y1 y1 y2 y2], col, ...
            'FaceAlpha', barFaceAlpha, 'EdgeColor', col, ...
            'LineStyle', ls, 'LineWidth', barEdgeW, 'Parent', ax);
        try, set(pv,'EdgeAlpha',barEdgeAlpha); end %#ok<TRYNC>

        % mean point
        scatter(xm(g), ym(g), msz, col, 'filled', ...
            'Marker', mks{g}, 'MarkerEdgeColor','k', 'LineWidth', edgeLW, 'Parent', ax);
    end

    % Labels & titles
    title(titles_short{p}, 'FontWeight','bold');
    if isGrass_flag(p)
        xlabel('Mean grass biomass (g m^{-2} yr^{-1})');
    else
        xlabel('Mean shrub biomass (g m^{-2} yr^{-1})');
    end
    if isWet_flag(p)
        ylabel('Mean FC–Nitrogen GE');
    else
        ylabel('Mean FC–Water GE');
    end
end

% ---- Legends ----
% (e): color = strategy
axE = nexttile(tlo,3); axes(axE);
h_col = gobjects(numel(strats),1);
for k=1:numel(strats)
    h_col(k) = scatter(nan, nan, msz, base_cols(k,:), 'filled', ...
        'Marker','o', 'MarkerEdgeColor','k', 'LineWidth', edgeLW);
end
legend(h_col, strat_labels, 'Location','northeast','Box','off');

% (h): grazing intensity encodings (shape + line style), in the empty upper right of (h)
axF = nexttile(tlo,8); axes(axF);
h_shape30 = scatter(nan, nan, msz, [0.6 0.6 0.6], 'filled', 'Marker', mk30, 'MarkerEdgeColor','k', 'LineWidth', edgeLW);
h_shape60 = scatter(nan, nan, msz, [0.6 0.6 0.6], 'filled', 'Marker', mk60, 'MarkerEdgeColor','k', 'LineWidth', edgeLW);
h_bar30    = plot(nan, nan, LS30, 'Color',[0.35 0.35 0.35], 'LineWidth', barEdgeW);
h_bar60    = plot(nan, nan, LS60, 'Color',[0.35 0.35 0.35], 'LineWidth', barEdgeW);
legend([h_shape30 h_shape60 h_bar30 h_bar60], ...
       {'30% grazing (marker)','60% grazing (marker)','30% bar (solid)','60% bar (dotted)'}, ...
       'Location','northeast','Box','off');

% -------- Figure title & save --------
sgtitle(tlo, 'Connectivity-based Management: Performance and Functional Connectivity Links', ...
        'FontSize',16,'FontWeight','bold','Color',[0.2 0.2 0.2]);

set(fig,'PaperUnits','inches','PaperPositionMode','manual','PaperPosition',[0 0 1604 824]/96);
print(fig, fullfile(outDir,'Figure_10.tif'), '-dtiff', '-r300');
