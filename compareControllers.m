function results = compareControllers(fixed,adaptive,cfg,inputLabel)
% Calculate and plot performance using the identical arrival stream.
a = metrics(fixed); b = metrics(adaptive);
Metric = {'Vehicle arrivals';'Vehicles served';'Vehicles still queued'; ...
    'Mean observed vehicle wait (s)';'Mean served-only wait (s)'; ...
    'Maximum observed vehicle wait (s)';'Mean total queue (vehicles)'; ...
    'Maximum total queue (vehicles)';'Throughput (vehicles/min)'; ...
    'Pedestrians served';'Pedestrians still queued';'Mean observed pedestrian wait (s)'};
results = table(Metric,a,b,'VariableNames',{'Metric','Fixed','Adaptive'});
T=size(fixed.queue,1); t=(1:T)';
f=figure('Name','Controller Performance','Color','w','Position',[100 100 1100 720]);
subplot(2,2,1);
plot(t,sum(fixed.queue,2),'LineWidth',1.4); hold on;
plot(t,sum(adaptive.queue,2),'LineWidth',1.4);
xlabel('Simulated time (s)'); ylabel('Vehicles waiting'); title('Total vehicle queue');
legend('Fixed','Adaptive','Location','best'); grid on;
subplot(2,2,2);
plot(t,cumsum(sum(fixed.departures,2)),'LineWidth',1.4); hold on;
plot(t,cumsum(sum(adaptive.departures,2)),'LineWidth',1.4);
xlabel('Simulated time (s)'); ylabel('Vehicles served'); title('Cumulative throughput');
legend('Fixed','Adaptive','Location','best'); grid on;
subplot(2,2,3);
bar([a(4) b(4); a(6) b(6); a(12) b(12)]);
set(gca,'XTickLabel',{'Mean vehicle','Max vehicle','Mean pedestrian'});
ylabel('Seconds'); title('Observed waiting times'); legend('Fixed','Adaptive','Location','best'); grid on;
subplot(2,2,4);
bar([a(7) b(7);a(8) b(8);a(3) b(3)]);
set(gca,'XTickLabel',{'Mean queue','Max queue','End queue'});
ylabel('Vehicles'); title('Queue comparison'); legend('Fixed','Adaptive','Location','best'); grid on;
if exist('sgtitle','file'), sgtitle(['Controller comparison | ',inputLabel]); end
if cfg.exportResults
    writetable(results,'traffic_metrics.csv');
    history=table(t,sum(fixed.arrivals,2),sum(fixed.queue,2),sum(adaptive.queue,2), ...
        sum(fixed.departures,2),sum(adaptive.departures,2),fixed.phase,adaptive.phase, ...
        fixed.pedQueue,adaptive.pedQueue,'VariableNames',{'Second','Arrivals','FixedQueue', ...
        'AdaptiveQueue','FixedDepartures','AdaptiveDepartures','FixedPhase','AdaptivePhase', ...
        'FixedPedQueue','AdaptivePedQueue'});
    writetable(history,'traffic_history.csv');
    saveas(f,'traffic_comparison.png');
end
end

function v=metrics(s)
T=size(s.queue,1); totalQ=sum(s.queue,2);
v=[s.totalArrivals;s.served;s.pending;safeMean(s.vehicleWait);safeMean(s.servedWait); ...
    max([0,s.vehicleWait]);mean(totalQ);max(totalQ);s.served*60/T; ...
    sum(s.pedDepartures);s.pedQueue(end);safeMean(s.pedWait)];
end

function y=safeMean(x)
if isempty(x), y=NaN; else, y=mean(x); end
end
