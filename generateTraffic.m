function [arrivals,pedestrians,label] = generateTraffic(cfg)
% Columns are NORTH, EAST, SOUTH, WEST incoming approaches.
% A row represents arrivals at the beginning of one simulated second.
rng(cfg.seed,'twister');
if isempty(cfg.realFile)
    T = cfg.duration;
    % Changing demand patterns, in vehicles per minute per approach.
    % These are illustrative synthetic rates, NOT measured traffic data.
    profile = [14 4 13 4; 4 14 4 13; 8 8 8 8; 16 4 14 4];
    block = min(4,1+floor((0:T-1)'*4/T));
    arrivals = randomCounts(profile(block,:)/60);
    label = 'Synthetic changing demand';
else
    data = readtable(cfg.realFile);
    required = {'IntervalSeconds','North','East','South','West'};
    assert(all(ismember(required,data.Properties.VariableNames)), ...
        'CSV must contain IntervalSeconds, North, East, South, West.');
    lengths = data.IntervalSeconds;
    counts = data{:,required(2:end)};
    assert(isnumeric(lengths) && isnumeric(counts) && ~isempty(lengths), ...
        'CSV must have numeric, nonempty rows.');
    assert(all(isfinite(lengths)) && all(lengths>0 & lengths==floor(lengths)), ...
        'IntervalSeconds must contain positive integers.');
    assert(all(isfinite(counts(:))) && all(counts(:)>=0 & counts(:)==floor(counts(:))), ...
        'Vehicle counts must be nonnegative integers.');
    T = sum(lengths); arrivals = zeros(T,4); start = 1;
    for k=1:numel(lengths)
        n = lengths(k);
        for d=1:4
            if counts(k,d)>0
                % Preserve recorded totals but randomize within-interval times.
                times = randi(n,counts(k,d),1);
                arrivals(start:start+n-1,d) = accumarray(times,1,[n 1]);
            end
        end
        start = start+n;
    end
    arrivals = arrivals + randomCounts(repmat(cfg.extraRate/60,T,1));
    label = 'CSV interval counts + synthetic additional demand';
end
pedestrians = randomCounts(repmat(cfg.pedRate/60,T,1));
end

function counts = randomCounts(lambda)
% Stochastic rounding: E[count] = lambda; no Statistics Toolbox required.
assert(all(isfinite(lambda(:)) & lambda(:)>=0),'Arrival rates must be nonnegative.');
counts = floor(lambda) + (rand(size(lambda)) < lambda-floor(lambda));
end
