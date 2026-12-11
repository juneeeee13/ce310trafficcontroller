function testTrafficSystem
% Run from project folder: testTrafficSystem
c.fixedGreen=20; c.minGreen=10; c.maxGreen=40; c.yellow=3; c.allRed=2;
c.pedGreen=10; c.pedClearance=4; c.headway=2; c.seed=42; c.duration=600;
c.pedRate=6; c.realFile=''; c.extraRate=[0 0 0 0];
[a,p]=generateTraffic(c); [b,r]=generateTraffic(c);
assert(isequal(a,b)&&isequal(p,r),'Seed reproducibility failed.');
for mode={'Fixed','Adaptive'}
    s=simulateTraffic(a,p,c,mode{1});
    assert(s.totalArrivals==sum(a(:)));
    assert(all(s.phase>=1 & s.phase<=8));
    assert(all(s.remaining>=1));
    g=s.greenDuration(s.greenDuration>0);
    if strcmp(mode{1},'Fixed'), assert(all(g==c.fixedGreen));
    else, assert(all(g>=c.minGreen & g<=c.maxGreen)); end
    empty=simulateTraffic(zeros(120,4),zeros(120,1),c,mode{1});
    assert(empty.served==0 && empty.pending==0 && isempty(empty.vehicleWait));
    one=zeros(80,4); one(1,1)=1;
    z=simulateTraffic(one,zeros(80,1),c,mode{1});
    assert(z.served==1 && z.pending==0 && z.vehicleWait==0);
    heavy=simulateTraffic(ones(120,4),ones(120,1),c,mode{1});
    assert(heavy.pending>0 && heavy.served>0);
end
c.realFile='exampleTrafficCounts.csv';
[a,~]=generateTraffic(c); data=readtable(c.realFile);
assert(isequal(sum(a,1),sum(data{:,2:5},1)),'CSV total preservation failed.');
fprintf('All traffic simulation tests passed.\n');
end
