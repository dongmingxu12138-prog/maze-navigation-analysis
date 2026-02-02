% Define maze size
mazeSize = 10;

% Goal location
goalX = 4;
goalY = 4;

numMazes = 25;
numStarts = 10;
pathFeatures = zeros(4, numMazes); % 4 features: Euclidean, Manhattan, efficiency, complexity

for m = 1:numMazes
    maze = mazes{m};
    fprintf('Processing maze index: %d\n', m);
    
    % Find start positions
    [startY, startX] = find(maze >= 1 & maze <= 10);
    
    % Initialize feature sums
    distanceToGoalSum = 0;
    manhattanDistanceToGoalSum = 0;
    pathEfficiencySum = 0;
    pathComplexitySum = 0;
    
    for s = 1:numStarts
        % Compute Euclidean distance
        distanceToGoal = sqrt((goalX - startX(s))^2 + (goalY - startY(s))^2);
        distanceToGoalSum = distanceToGoalSum + distanceToGoal;

        disp(startX);
        disp(startY);
        disp(distanceToGoal);
        % Compute Manhattan distance
        manhattanDistanceToGoal = abs(goalX - startX(s)) + abs(goalY - startY(s));
        manhattanDistanceToGoalSum = manhattanDistanceToGoalSum + manhattanDistanceToGoal;
        
        %disp(manhattanDistanceToGoal)
        % Compute shortest path length using A*
        startNode = sub2ind([mazeSize, mazeSize], startY(s), startX(s));
        goalNode = sub2ind([mazeSize, mazeSize], goalY, goalX);
        [shortestPath, pathLength] = a_star_algorithm(maze, startNode, goalNode);
        
        % disp(pathLength);

        % Compute path efficiency
        if pathLength > 0
            pathEfficiency = distanceToGoal / pathLength;
        else
            pathEfficiency = 0;
        end
        pathEfficiencySum = pathEfficiencySum + pathEfficiency;
        
        % Compute path complexity (number of turns)
        pathComplexity = calculate_path_complexity(shortestPath, mazeSize);
        pathComplexitySum = pathComplexitySum + pathComplexity;
    end
    
    % Store feature means
    pathFeatures(:, m) = [distanceToGoalSum / numStarts; manhattanDistanceToGoalSum / numStarts; pathEfficiencySum / numStarts; pathComplexitySum / numStarts];
end



% Export results to Excel
filename = 'PathFeatures.xlsx';
featureTable = array2table(pathFeatures', 'VariableNames', ...
    {'Euclidean_Distance', 'Manhattan_Distance', 'Path_Efficiency', 'Path_Complexity'});

% Write table to Excel
writetable(featureTable, filename);

% Save results to MAT file
save('PathFeatures.mat', 'pathFeatures');

disp('Feature extraction and export completed.');

% A* implementation
function [shortestPath, pathLength] = a_star_algorithm(maze, startNode, goalNode)
    % Custom A* implementation
    [rows, cols] = size(maze);
    openSet = startNode;
    cameFrom = containers.Map('KeyType', 'double', 'ValueType', 'double');
    gScore = inf(rows * cols, 1);
    gScore(startNode) = 0;
    fScore = inf(rows * cols, 1);
    fScore(startNode) = heuristic_cost_estimate(startNode, goalNode, rows, cols);
    
    while ~isempty(openSet)
        % Find node with minimum fScore in openSet
        current = openSet(1);
        for i = 2:length(openSet)
            if fScore(openSet(i)) < fScore(current)
                current = openSet(i);
            end
        end
        
        if current == goalNode
            % Reconstruct path
            shortestPath = reconstruct_path(cameFrom, current);
            pathLength = length(shortestPath);
            return;
        end
        
        openSet(openSet == current) = [];
        [curY, curX] = ind2sub([rows, cols], current);
        neighbors = get_neighbors(curY, curX, rows, cols, maze);
        
        for i = 1:length(neighbors)
            neighbor = neighbors(i);
            tentative_gScore = gScore(current) + 1;
            
            if tentative_gScore < gScore(neighbor)
                cameFrom(neighbor) = current;
                gScore(neighbor) = tentative_gScore;
                fScore(neighbor) = gScore(neighbor) + heuristic_cost_estimate(neighbor, goalNode, rows, cols);
                if ~ismember(neighbor, openSet)
                    openSet = [openSet, neighbor];
                end
            end
        end
    end
    
    error('No path found.');
end

function h = heuristic_cost_estimate(node, goal, rows, cols)
    [y1, x1] = ind2sub([rows, cols], node);
    [y2, x2] = ind2sub([rows, cols], goal);
    h = abs(x1 - x2) + abs(y1 - y2); % Manhattan distance heuristic
end

function neighbors = get_neighbors(y, x, rows, cols, maze)
    neighbors = [];
    if y > 1 && maze(y-1, x) ~= -1 % Up
        neighbors = [neighbors, sub2ind([rows, cols], y-1, x)];
    end
    if y < rows && maze(y+1, x) ~= -1 % Down
        neighbors = [neighbors, sub2ind([rows, cols], y+1, x)];
    end
    if x > 1 && maze(y, x-1) ~= -1 % Left
        neighbors = [neighbors, sub2ind([rows, cols], y, x-1)];
    end
    if x < cols && maze(y, x+1) ~= -1 % Right
        neighbors = [neighbors, sub2ind([rows, cols], y, x+1)];
    end
end

function path = reconstruct_path(cameFrom, current)
    path = current;
    while isKey(cameFrom, current)
        current = cameFrom(current);
        path = [current, path];
    end
end

% Example function to fetch an actual path
function actualPath = get_actual_path(maze, startNode, goalNode)
    % Example placeholder; requires real trajectory data
    actualPath = a_star_algorithm(maze, startNode, goalNode); % Temporary A* result
end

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