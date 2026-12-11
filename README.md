# Smart Traffic Intersection Controller — MATLAB

## Run
1. Extract the entire ZIP into a folder.
2. In MATLAB, set Current Folder to that folder.
3. Open and run `TrafficLightSystem.m`. The performance figure and side-by-side replay appear automatically. The Command Window displays a metrics table. Close the animation figure to stop the replay (calculations are already complete).
4. Optionally run `testTrafficSystem` in the Command Window to execute the included checks.

Designed for MATLAB R2019b or newer; no additional toolboxes or hardware required. The source has been reviewed, but MATLAB was not available in the authoring environment to execute the script or verify graphics. Run the tests and demo locally.

## Files
- TrafficLightSystem.m — entry point and all simulation settings
- generateTraffic.m — reproducible changing demand, CSV counts and random arrivals
- simulateTraffic.m — FIFO queues, signal state machine, fixed and adaptive controllers
- compareControllers.m — wait, throughput, queue metrics, graphs and CSV/PNG exports
- visualizeTraffic.m — two animated intersections, four signals, pedestrian indicator and live queues
- exampleTrafficCounts.csv — illustrative example only, not real measured counts
- testTrafficSystem.m — reproducibility, queue accounting, conflicts, bounds, CSV totals and edge-case checks

## Settings
The synthetic default runs for 600 simulated seconds with seed 42, 20 s fixed green, 10–40 s adaptive green, 3 s yellow, 2 s all-red and a 10 s pedestrian phase (including 4 s clearance). Vehicles depart at most once every 2 s per active approach. Each time step is 1 simulated second. Set `cfg.animate=false` to compute results without replay. Set `cfg.frameDelay` to change replay speed. Results are written to traffic_metrics.csv, traffic_history.csv and traffic_comparison.png when exportResults is true.

## Real-world counts
Collect counts for incoming north, east, south and west approaches in consecutive intervals, or use a legitimate public dataset for a single four-way intersection with compatible approach totals. Save a CSV with exact column names `IntervalSeconds,North,East,South,West`. All counts must be nonnegative integers and interval durations positive integers. Change `cfg.realFile` to the CSV filename. The CSV determines the simulation duration. The importer preserves each interval's measured totals and randomizes arrival times within that interval. By default it also adds random traffic at 1 vehicle/min per direction; set `cfg.extraRate=[0 0 0 0]` for no added vehicles. Pedestrian arrivals are synthetic in both modes. Document the source, intersection, observation times and synthetic additions for the report. The supplied example file is synthetic and must not be represented as real data.

## Signal cycle and adaptive rule
NS green -> NS yellow -> all red -> EW green -> EW yellow -> all red -> exclusive pedestrian WALK/CLEAR -> all red -> repeat.

The fixed controller always uses 20 s vehicle greens. At the start of each green, the adaptive controller calculates `round(minGreen + 2*activeQueue - 0.3*opposingQueue)` then clamps it to [minGreen,maxGreen]. All directions are served every cycle. This is a simple heuristic, not a calibrated or optimal traffic-engineering controller. Both controllers use the same arrival arrays, service headway and pedestrian phase for a fair experiment. The phase timings are illustrative and not intended for real signal deployment.

## Performance and limitations
- Average observed wait includes every arrival, including those still queued at the horizon (their final accumulated wait is used). It is not their eventual complete wait. Served-only wait is also reported separately.
- Total queue is measured at the end of each simulated second. Throughput is vehicles released per simulated minute. Vehicles are counted as served at the stop line; replay then illustrates their crossing.
- Animation displays up to four queued vehicles per approach, and the numerical counter shows the full queue. Pedestrian icons represent groups, not individual counts. The simulation models straight-through traffic, one lane per approach, no turning conflicts, no spillback, no downstream congestion, no acceleration or physical traffic calibration. Pedestrians cross in one exclusive phase with unlimited group capacity. The display is illustrative, not a microscopic traffic simulator.
- Adaptive timing is not guaranteed to outperform fixed timing. Compare metrics, include the pedestrian waiting-time trade-off, and repeat with multiple seeds and different demand profiles before drawing conclusions.
