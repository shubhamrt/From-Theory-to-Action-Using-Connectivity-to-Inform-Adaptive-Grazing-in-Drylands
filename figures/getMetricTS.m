function ts = getMetricTS(M, clim, strat, layer)
% Returns a time series for a given climate/strategy/layer.
% Works for both 4-D (c,s,t,k) and 5-D (c,s,t,k,*) metrics by averaging
% any trailing dimension beyond time.
    slice = squeeze(M(clim, strat, :, layer, :));
    if isvector(slice)
        ts = slice(:);
    else
        ts = mean(slice, 2, 'omitnan');   % average over extra dim(s)
    end
end
