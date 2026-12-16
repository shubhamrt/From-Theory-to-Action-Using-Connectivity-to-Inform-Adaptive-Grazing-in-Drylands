function scale_fig(fig, s)
% Shrinks every font, line and marker of a figure drawn at s x its intended size, so that
% printing it at 300/s dpi gives the same picture as drawing it full size at 300 dpi.
% (Needed because a laptop screen clips a window wider or taller than the screen.)
f = findall(fig, '-property','FontSize');   v = get(f, {'FontSize'});
w = findall(fig, '-property','LineWidth');  lw = get(w, {'LineWidth'});
m = findall(fig, '-property','MarkerSize'); ms = get(m, {'MarkerSize'});
c = findall(fig, 'Type','scatter');         cs = get(c, {'SizeData'});
isax = arrayfun(@(h) isa(h,'matlab.graphics.axis.Axes'), f);
for k = [find(isax); find(~isax)]'           % axes first, then their texts (values read beforehand)
    set(f(k), 'FontSize', v{k}*s);
end
for k = 1:numel(w), set(w(k), 'LineWidth', lw{k}*s); end
for k = 1:numel(m), set(m(k), 'MarkerSize', ms{k}*s); end
for k = 1:numel(c), set(c(k), 'SizeData', cs{k}*s^2); end
drawnow;
end
