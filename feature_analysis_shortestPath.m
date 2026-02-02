% Load maze data
load('mazes.mat', 'mazes');

% Define Euclidean distances
euclideanDistances = [
    5.725400094, 5.824314335, 4.716396948, 5.223275622, 5.554503976,
    5.549020167, 4.947518166, 5.156408199, 5.002745091, 5.180825405,
    5.605759539, 4.78162156, 5.198771603, 5.521930443, 5.351513179,
    5.437674892, 5.087125572, 4.866514723, 5.848313937, 5.604298837,
    4.433742445, 5.567253188, 5.094849598, 5.207205591, 5.23733769
];

numMazes = numel(mazes);
numStarts = 10; % Number of start points per maze
averageShortestPaths = zeros(1, numMazes);
averagePathEfficiencies = zeros(1, numMazes);
averagePathComplexities = zeros(1, numMazes);

for m = 1:numMazes
    maze = mazes{m};
    fprintf('Processing maze index: %d\n', m);
    
    % Define goal location
    endX = 4;
    endY = 4;
    
    % Find start positions
    [startY, startX] = find(maze >= 1 & maze <= 10);

    totalPathLength = 0;
    totalPathComplexity = 0;

    figure;
    axis([1 11 1 11])
    grid on;
    hold on;

    % Configure subplot layout
    tiledlayout(4, 3, 'Padding', 'compact', 'TileSpacing', 'compact');

    for s = 1:numStarts
        % Identify current start
        currentStart = maze(startY(s), startX(s));
        % Treat other start points as empty cells
        tempMaze = maze;
        tempMaze(tempMaze >= 1 & tempMaze <= 10) = 0;
        tempMaze(startY(s), startX(s)) = currentStart;

        % Compute shortest path
        [shortestPath, pathLength] = find_shortest_path(tempMaze, startX(s), startY(s), endX, endY);
        totalPathLength = totalPathLength + pathLength;
        
        % Compute path complexity
        pathComplexity = calculate_path_complexity(shortestPath, 10);
        totalPathComplexity = totalPathComplexity + pathComplexity;

        % Plot path
        nexttile;
        axis([1 11 1 11])
        grid on;
        hold on;

        plot(startX(s) + 0.5, startY(s) + 0.5, 'bo');
        text(startX(s) + 1, startY(s) + 0.5, 'Start');

        plot(endX + 0.5, endY + 0.5, 'gd');
        text(endX + 1, endY + 0.5, 'End');

        [obsX, obsY] = find(tempMaze == -1);
        plot(obsX + 0.5, obsY + 0.5, 'ro');

        if ~isempty(shortestPath)
            [pathY, pathX] = ind2sub(size(tempMaze), shortestPath);
            plot(pathX + 0.5, pathY + 0.5, 'b-', 'LineWidth', 2);
        end

        title(sprintf('Start %d', currentStart));
        hold off;
    end

    sgtitle(sprintf('Shortest Paths from Each Start to End (Maze %d)', m));

    % Compute average shortest path length
    averageShortestPath = totalPathLength / numStarts;
    averageShortestPaths(m) = averageShortestPath;

    % Compute path efficiency
    averagePathEfficiency =  euclideanDistances(m) / averageShortestPath;
    averagePathEfficiencies(m) = averagePathEfficiency;

    % Compute average path complexity
    averagePathComplexity = totalPathComplexity / numStarts;
    averagePathComplexities(m) = averagePathComplexity;

    % Report average shortest path length
    fprintf('Average Shortest Path Length for Maze %d: %f\n', m, averageShortestPath);

    % Save per-maze figure
    % saveas(gcf, sprintf('Maze_%d_Shortest_Paths.png', m));
    close(gcf);
end

% Export average shortest paths and efficiencies to file
filename = 'AverageShortestPathsAndEfficiencies.txt';
fileID = fopen(filename, 'w');
fprintf(fileID, 'Average Shortest Path Lengths and Efficiencies for Each Maze:\n');
for m = 1:numMazes
    fprintf(fileID, 'Maze %d: Average Shortest Path Length: %f, Average Path Efficiency: %f, Average Path Complexity: %f\n', ...
        m, averageShortestPaths(m), averagePathEfficiencies(m), averagePathComplexities(m));
end
fclose(fileID);

% Save results to MAT file
save('AverageShortestPathsAndEfficiencies.mat', 'averageShortestPaths', 'averagePathEfficiencies', 'averagePathComplexities');

disp('Computation completed and results exported.');

% Compute path complexity
function complexity = calculate_path_complexity(path, mazeSize)
    directions = [];
    for i = 2:length(path)
        [y1, x1] = ind2sub([mazeSize, mazeSize], path(i-1));
        [y2, x2] = ind2sub([mazeSize, mazeSize], path(i));
        direction = [y2 - y1, x2 - x1];
        directions = [directions; direction];
    end
    complexity = sum(sum(abs(diff(directions, 1, 1)) > 0, 2) > 0);
end