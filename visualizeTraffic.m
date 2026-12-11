function visualizeTraffic(fixed,adaptive,cfg,inputLabel)
% Side-by-side replay of the exact simulation histories used for metrics.
f = figure('Name','Smart Traffic Intersection Controller','Color',[.94 .96 .98], ...
    'Position',[50 80 1250 650],'NumberTitle','off');
ax1=subplot(1,2,1,'Parent',f); ax2=subplot(1,2,2,'Parent',f);
h1=createIntersection(ax1,'FIXED TIMING'); h2=createIntersection(ax2,'ADAPTIVE TIMING');
if exist('sgtitle','file'), sgtitle(['Identical input streams | ',inputLabel]); end
T=size(fixed.queue,1);
for t=1:T
    if ~isgraphics(f), return; end
    updateIntersection(h1,fixed,t,cfg);
    updateIntersection(h2,adaptive,t,cfg);
    drawnow;
    if cfg.frameDelay>0, pause(cfg.frameDelay); end
end
end

function h=createIntersection(ax,label)
hold(ax,'on'); axis(ax,[0 100 0 100]); axis(ax,'equal');
xlim(ax,[0 100]); ylim(ax,[0 100]); axis(ax,'off');
set(ax,'Color','none');
rectangle(ax,'Position',[0 0 100 100],'FaceColor',[.79 .86 .78],'EdgeColor','none');
road=[.24 .27 .31];
rectangle(ax,'Position',[0 40 100 20],'FaceColor',road,'EdgeColor','none');
rectangle(ax,'Position',[40 0 20 100],'FaceColor',road,'EdgeColor','none');
plot(ax,[0 36],[50 50],'--','Color',[1 .84 .27],'LineWidth',1.5);
plot(ax,[64 100],[50 50],'--','Color',[1 .84 .27],'LineWidth',1.5);
plot(ax,[50 50],[0 36],'--','Color',[1 .84 .27],'LineWidth',1.5);
plot(ax,[50 50],[64 100],'--','Color',[1 .84 .27],'LineWidth',1.5);
% Stop lines and one marked pedestrian crosswalk on the north leg.
plot(ax,[40 50],[67 67],'w','LineWidth',2);
plot(ax,[50 60],[36 36],'w','LineWidth',2);
plot(ax,[64 64],[50 60],'w','LineWidth',2);
plot(ax,[36 36],[40 50],'w','LineWidth',2);
for x=40:2.5:57.5
    rectangle(ax,'Position',[x 61 1.3 4],'FaceColor',[.92 .92 .92],'EdgeColor','none');
end
% Incoming signals N E S W, each with red / yellow / green lamps.
locations=[63 69;69 29;29 19;24 57];
h.lamp=gobjects(4,3); h.qText=gobjects(4,1);
queueLocations=[33 88;88 65;67 12;12 34]; names={'N','E','S','W'};
for d=1:4
    x=locations(d,1); y=locations(d,2);
    rectangle(ax,'Position',[x y 5.2 13],'Curvature',.2,'FaceColor',[.12 .14 .18],'EdgeColor','none');
    for j=1:3
        h.lamp(d,j)=rectangle(ax,'Position',[x+1 y+9.1-4*(j-1) 3.2 3.2], ...
            'Curvature',[1 1],'FaceColor',[.26 .28 .30],'EdgeColor','none');
    end
    h.qText(d)=text(ax,queueLocations(d,1),queueLocations(d,2),[names{d},': 0'], ...
        'FontWeight','bold','FontSize',10,'HorizontalAlignment','center', ...
        'BackgroundColor',[.95 .97 .95],'Margin',2,'Color',[.12 .19 .20]);
end
% A fixed pool of graphical objects avoids allocating objects each frame.
colors=[.20 .62 .96;.98 .59 .20;.68 .44 .90;.15 .78 .69];
h.cars=gobjects(4,4); h.moving=gobjects(4,2);
for d=1:4
    for j=1:4
        h.cars(d,j)=rectangle(ax,'Position',[0 0 1 1],'Curvature',.15, ...
            'FaceColor',colors(d,:),'EdgeColor',[.13 .18 .23],'Visible','off');
    end
    for j=1:2
        h.moving(d,j)=rectangle(ax,'Position',[0 0 1 1],'Curvature',.15, ...
            'FaceColor',colors(d,:),'EdgeColor',[.13 .18 .23],'Visible','off');
    end
end
h.pedWaiting=rectangle(ax,'Position',[33 62 2.6 2.6],'Curvature',[1 1], ...
    'FaceColor',[.65 .15 .65],'EdgeColor','w','Visible','off');
h.pedMoving=gobjects(1,4);
for j=1:4
    h.pedMoving(j)=rectangle(ax,'Position',[0 0 2.6 2.6],'Curvature',[1 1], ...
        'FaceColor',[.65 .15 .65],'EdgeColor','w','Visible','off');
end
h.pedText=text(ax,2,21,'Ped: WAIT','FontSize',9,'FontWeight','bold','BackgroundColor',[.95 .97 .95]);
h.info=text(ax,2,97,'','FontSize',10,'FontWeight','bold','VerticalAlignment','top', ...
    'BackgroundColor',[.95 .97 .95],'Margin',3);
h.footer=text(ax,2,3,'','FontSize',9,'FontWeight','bold','BackgroundColor',[.95 .97 .95],'Margin',3);
title(ax,label,'FontSize',15,'FontWeight','bold');
end

function updateIntersection(h,s,t,cfg)
phase=s.phase(t); status=ones(1,4);  % 1 red, 2 yellow, 3 green
switch phase
    case 1, status([1 3])=3;
    case 2, status([1 3])=2;
    case 4, status([2 4])=3;
    case 5, status([2 4])=2;
end
on=[.96 .19 .20;1 .76 .12;.16 .82 .38]; off=[.24 .26 .29];
names={'N','E','S','W'};
for d=1:4
    for j=1:3
        if status(d)==j, c=on(j,:); else, c=off; end
        set(h.lamp(d,j),'FaceColor',c);
    end
    n=s.queue(t,d);
    set(h.qText(d),'String',sprintf('%s: %d',names{d},n));
    for j=1:4
        if j<=n
            set(h.cars(d,j),'Visible','on','Position',carPosition(d,-6.5*(j-1)));
        else
            set(h.cars(d,j),'Visible','off');
        end
    end
    % Vehicles admitted during green travel across for three replay frames.
    recent=find(s.departures(max(1,t-2):t,d)>0)+max(1,t-2)-1;
    for j=1:2
        if j<=numel(recent)
            set(h.moving(d,j),'Visible','on','Position',carPosition(d,12*(t-recent(j)+1)));
        else
            set(h.moving(d,j),'Visible','off');
        end
    end
end
if s.walk(t), pedLabel='WALK'; pedColor=[.05 .45 .22];
elseif phase==7, pedLabel='CLEAR'; pedColor=[.65 .39 .08];
else, pedLabel='WAIT'; pedColor=[.67 .12 .15]; end
set(h.pedText,'String',sprintf('Ped: %s | Queue: %d',pedLabel,s.pedQueue(t)),'Color',pedColor);
if s.pedQueue(t)>0, set(h.pedWaiting,'Visible','on'); else, set(h.pedWaiting,'Visible','off'); end
recent=find(s.pedDepartures(max(1,t-3):t)>0)+max(1,t-3)-1;
for j=1:4
    if j<=numel(recent)
        set(h.pedMoving(j),'Visible','on','Position',[36+7*(t-recent(j)+1) 62 2.6 2.6]);
    else
        set(h.pedMoving(j),'Visible','off');
    end
end
labels={'N/S GREEN','N/S YELLOW','ALL RED','E/W GREEN','E/W YELLOW','ALL RED','PEDESTRIANS','ALL RED'};
set(h.info,'String',sprintf('Time %03d s | %s\nPhase remaining: %d s',t,labels{phase},s.remaining(t)));
set(h.footer,'String',sprintf('Served: %d | Waiting: %d | Pedestrians served: %d', ...
    sum(sum(s.departures(1:t,:))),sum(s.queue(t,:)),sum(s.pedDepartures(1:t))));
end

function p=carPosition(d,progress)
% Progress is positive in the driving direction; queued cars are behind line.
% Vehicle rectangles use the lower-left corner.
switch d
    case 1, p=[43.1 68-progress 3.8 5.5];
    case 2, p=[65-progress 53.1 5.5 3.8];
    case 3, p=[53.1 30.5+progress 3.8 5.5];
    case 4, p=[30.5+progress 43.1 5.5 3.8];
end
% Moving and queued positions use the same origin for continuity.
end
