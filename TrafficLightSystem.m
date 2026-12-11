%% SMART TRAFFIC INTERSECTION CONTROLLER
% Run this script from the project folder. No additional toolbox required.
clear; clc; close all;

cfg.duration = 600;           % simulated seconds (synthetic mode)
cfg.seed = 42;
cfg.fixedGreen = 20;
cfg.minGreen = 10;
cfg.maxGreen = 40;
cfg.yellow = 3;
cfg.allRed = 2;
cfg.pedGreen = 10;
cfg.pedClearance = 4;         % no new crossings during last four seconds
cfg.headway = 2;              % seconds between departures per approach
cfg.pedRate = 6;              % pedestrians per minute
cfg.realFile = '';            % e.g. 'myTrafficCounts.csv'; empty = synthetic
cfg.extraRate = [1 1 1 1];    % extra random vehicles/min in CSV mode, N E S W
cfg.animate = true;
cfg.frameDelay = 0.30;        % real seconds per simulated second
cfg.exportResults = true;

[arrivals, pedestrians, inputLabel] = generateTraffic(cfg);
fixed = simulateTraffic(arrivals,pedestrians,cfg,'Fixed');
adaptive = simulateTraffic(arrivals,pedestrians,cfg,'Adaptive');
results = compareControllers(fixed,adaptive,cfg,inputLabel);
disp(results);
if cfg.animate
    visualizeTraffic(fixed,adaptive,cfg,inputLabel);
end
