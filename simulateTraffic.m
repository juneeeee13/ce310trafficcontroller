function out = simulateTraffic(arrivals,pedestrians,cfg,mode)
% Discrete-time FIFO queue simulation with conflict-free signal phases.
% 1 NS green, 2 NS yellow, 3 all red, 4 EW green, 5 EW yellow,
% 6 all red, 7 pedestrian phase (all vehicle red), 8 all red.
T = size(arrivals,1);
assert(size(arrivals,2)==4 && T>0 && size(pedestrians,1)==T && size(pedestrians,2)==1);
assert(all(arrivals(:)>=0 & arrivals(:)==floor(arrivals(:))) && ...
    all(pedestrians(:)>=0 & pedestrians(:)==floor(pedestrians(:))));
assert(ismember(mode,{'Fixed','Adaptive'}),'Unknown controller mode.');
assert(cfg.pedGreen>cfg.pedClearance && cfg.allRed>=2 && cfg.yellow>=3);
q = {[],[],[],[]}; pq = []; servedWait = []; pedWait = [];
phase = 1; elapsed = 0; duration = 0;
out.queue = zeros(T,4); out.departures = zeros(T,4);
out.phase = zeros(T,1); out.remaining = zeros(T,1);
out.walk = false(T,1); out.pedQueue = zeros(T,1); out.pedDepartures = zeros(T,1);
out.greenDuration = zeros(T,1); out.arrivals = arrivals;
out.pedArrivals = pedestrians; out.mode = mode;
for t = 1:T
    for d = 1:4
        q{d} = [q{d}, repmat(t,1,arrivals(t,d))];
    end
    pq = [pq,repmat(t,1,pedestrians(t))];
    if elapsed==0
        switch phase
            case {1,4}
                if phase==1, active=[1 3]; other=[2 4];
                else, active=[2 4]; other=[1 3]; end
                if strcmp(mode,'Fixed')
                    duration=cfg.fixedGreen;
                else
                    n=cellfun(@numel,q);
                    % Bounded queue feedback; update at each green phase start.
                    duration = round(cfg.minGreen+2*sum(n(active))-0.3*sum(n(other)));
                    duration = min(cfg.maxGreen,max(cfg.minGreen,duration));
                end
            case {2,5}
                duration=cfg.yellow;
            case {3,6,8}
                duration=cfg.allRed;
            case 7
                duration=cfg.pedGreen;
        end
    end
    out.phase(t)=phase;
    out.remaining(t)=duration-elapsed;
    if phase==1 || phase==4
        out.greenDuration(t)=duration;
        if phase==1, active=[1 3]; else, active=[2 4]; end
        if mod(elapsed,cfg.headway)==0
            for d=active
                if ~isempty(q{d})
                    servedWait(end+1)=t-q{d}(1); %#ok<AGROW>
                    q{d}(1)=[];
                    out.departures(t,d)=1;
                end
            end
        end
    elseif phase==7 && elapsed < cfg.pedGreen-cfg.pedClearance
        out.walk(t)=true;
        % Model one exclusive pedestrian crossing group; unlimited group size.
        if ~isempty(pq)
            out.pedDepartures(t)=numel(pq);
            pedWait=[pedWait,t-pq]; %#ok<AGROW>
            pq=[];
        end
    end
    out.queue(t,:)=cellfun(@numel,q);
    out.pedQueue(t)=numel(pq);
    elapsed=elapsed+1;
    if elapsed>=duration
        phase=mod(phase,8)+1;
        elapsed=0;
    end
end
% Include unfinished waits through the end of the observation period.
% All arrivals are included, so a large remaining backlog cannot disappear
% from the reported average simply because those cars have not departed.
pendingWait = [];
for d=1:4, pendingWait=[pendingWait,T+1-q{d}]; end %#ok<AGROW>
out.vehicleWait = [servedWait,pendingWait];
out.servedWait = servedWait;
out.pedWait = [pedWait,T+1-pq];
out.totalArrivals=sum(arrivals(:));
out.served=sum(out.departures(:));
out.pending=sum(out.queue(end,:));
% Accounting and signal-conflict checks.
assert(out.totalArrivals==out.served+out.pending,'Vehicle conservation failed.');
assert(all(sum(arrivals,1)==sum(out.departures,1)+out.queue(end,:)),'Approach conservation failed.');
assert(sum(pedestrians)==sum(out.pedDepartures)+out.pedQueue(end),'Pedestrian conservation failed.');
assert(~any(any(out.departures(~ismember(out.phase,[1 4]),:))),'Departure outside green.');
assert(~any(any(out.departures(out.phase==1,[2 4]))));
assert(~any(any(out.departures(out.phase==4,[1 3]))));
assert(~any(out.pedDepartures(~out.walk)),'Pedestrian admitted during WAIT.');
assert(sum(out.vehicleWait)==sum(out.queue(:)),'Queue/wait accounting failed.');
assert(sum(out.pedWait)==sum(out.pedQueue),'Pedestrian wait accounting failed.');
end
