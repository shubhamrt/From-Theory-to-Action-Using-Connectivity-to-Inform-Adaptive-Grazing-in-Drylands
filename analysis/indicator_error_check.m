%% indicator_error_check.m
% Section S3: could an illustrative +-5% error in annual FC water GE move the 4-yr trailing mean
% across the +-10% band around the 16-yr baseline? For each decision year t (1910 to 2022) the last
% four annual values (end of years t-4 to t-1) are raised by 5% and the preceding 11 lowered by 5%,
% and then the reverse. These two cases bound the ratio of the trailing mean to the baseline mean
% (end of years t-15 to t-1). A window is counted when this interval spans a band boundary.
% Uses the FC water series under FC management in data/network_metrics.csv.
clear; clc;

here    = fileparts(mfilename('fullpath'));
dataDir = fullfile(fileparts(here),'data');
T = readtable(fullfile(dataDir,'network_metrics.csv'),'TextType','string');

tol = 0.10; err = 0.05; dec_years = 1910:2022;
clims = ["dry","wet"]; gpct = [30 60];
fprintf('%-6s %-8s %s\n','Climate','Grazing','Windows spanning a band boundary');
for c = 1:2
    for g = 1:2
        S = T(T.endmember==clims(c) & T.grazing_pct==gpct(g) & T.strategy=="FC-informed" & T.network=="FC water",:);
        S = sortrows(S,'year');
        n = 0;
        for t = dec_years
            w = S.GE(S.year >= t-15 & S.year <= t-1);     % 15 annual values: end of years t-15 to t-1
            last = w(end-3:end); prev = w(1:end-4);
            r1 = ratio(last*(1+err), prev*(1-err));
            r2 = ratio(last*(1-err), prev*(1+err));
            lo = min(r1,r2); hi = max(r1,r2);
            if (lo <= 1-tol && 1-tol <= hi) || (lo <= 1+tol && 1+tol <= hi), n = n + 1; end
        end
        fprintf('%-6s %-8s %d of %d\n', clims(c), sprintf('%d%%',gpct(g)), n, numel(dec_years));
    end
end

% --- Helpers ---
function r = ratio(last, prev)
r = mean(last) / mean([prev; last]);
end
