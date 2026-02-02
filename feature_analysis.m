numMazes = 25;
mazeFeatures = zeros(numMazes, 8); % 8 features: density, center/edge obstacles, dead-ends, center/edge density, aggregation, two-wide dead-ends

for m = 1:numMazes
    maze = mazes{m};
    fprintf('Processing maze index: %d\n', m);
    
    % Compute obstacle density
    obstacleDensity = sum(maze(:) == -1) / numel(maze);
    
    % Compute center and edge obstacle counts
    centerObstacles = sum(sum(maze(4:7, 4:7) == -1));
    edgeObstacles = sum(sum(maze(:) == -1)) - centerObstacles;
    
    % Compute center obstacle density
    centerDensity = centerObstacles / (4 * 4);
    
    % Compute edge obstacle density
    totalObstacles = sum(sum(maze(:) == -1));
    edgeDensity = edgeObstacles / ((10 * 10) - (4 * 4));
    
    % Count dead-ends
    deadEnds = 0;
    for i = 1:rows
        for j = 1:cols
            if maze(i, j) >= 0
                % Check for an upper dead-end pattern
                if (i > 1 && maze(i-1, j) == -1) && (j > 1 && maze(i, j-1) == -1) && (j < cols && maze(i, j+1) == -1)
                    fprintf('Upper dead-end at: (%d, %d)\n', i, j);
                    deadEnds = deadEnds + 1;
                end
    
                % Check for a lower dead-end pattern
                if (i < rows && maze(i+1, j) == -1) && (j > 1 && maze(i, j-1) == -1) && (j < cols && maze(i, j+1) == -1)
                    fprintf('Lower dead-end at: (%d, %d)\n', i, j);
                    deadEnds = deadEnds + 1;
                end
    
                % Check for a left dead-end pattern
                if (j > 1 && maze(i, j-1) == -1) && (i > 1 && maze(i-1, j) == -1) && (i < rows && maze(i+1, j) == -1)
                    fprintf('Left dead-end at: (%d, %d)\n', i, j);
                    deadEnds = deadEnds + 1;
                end
    
                % Check for a right dead-end pattern
                if (j < cols && maze(i, j+1) == -1) && (i > 1 && maze(i-1, j) == -1) && (i < rows && maze(i+1, j) == -1)
                    fprintf('Right dead-end at: (%d, %d)\n', i, j);
                    deadEnds = deadEnds + 1;
                end
            end
        end
    end
    


    % Count two-wide dead-ends
    twoWideDeadEnds = 0;
    for i = 1:rows
        for j = 1:cols
            if maze(i, j) >= 0
                % Check for a two-wide upper pattern
                if (i > 1 && maze(i-1, j) == -1)
                    if (j > 1 && j < cols-1 && maze(i-1, j+1) == -1 && maze(i, j-1) == -1 && maze(i, j+2) == -1 && maze(i+1, j) >= 0)
                        % fprintf('Matches upper two-wide pattern at: (%d, %d)\n', i, j);
                        twoWideDeadEnds = twoWideDeadEnds + 1;
                    end
                end
    
                % Check for a two-wide lower pattern
                if (i < rows && maze(i+1, j) == -1)
                    if (j > 1 && j < cols-1 && maze(i+1, j+1) == -1 && maze(i, j-1) == -1 && maze(i, j+2) == -1 && maze(i-1, j) >= 0)
                        % fprintf('Matches lower two-wide pattern at: (%d, %d)\n', i, j);
                        twoWideDeadEnds = twoWideDeadEnds + 1;
                    end
                end
    
                % Check for a two-wide left pattern
                if (j > 1 && maze(i, j-1) == -1)
                    if (i < rows-1 && i > 1 && maze(i+1, j-1) == -1 && maze(i-1, j) == -1 && maze(i+2, j) == -1 && maze(i, j+1) >= 0)
                        % fprintf('Matches left two-wide pattern at: (%d, %d)\n', i, j);
                        twoWideDeadEnds = twoWideDeadEnds + 1;
                    end
                end
    
                % Check for a two-wide right pattern
                if (j < cols && maze(i, j+1) == -1)
                    if (i < rows-1 && i > 1 && maze(i+1, j+1) == -1 && maze(i-1, j) == -1 && maze(i+2, j) == -1 && maze(i, j-1) >= 0)
                        % fprintf('Matches right two-wide pattern at: (%d, %d)\n', i, j);
                        twoWideDeadEnds = twoWideDeadEnds + 1;
                    end
                end
            end
        end
    end


    % Compute obstacle aggregation
    obstacleAggregation = calculateObstacleAggregation(maze);

    % Store features
    mazeFeatures(m, :) = [obstacleDensity, centerObstacles, edgeObstacles, deadEnds, centerDensity, edgeDensity, obstacleAggregation, twoWideDeadEnds];
end

% Compute obstacle aggregation
function obstacleAggregation = calculateObstacleAggregation(maze)
    [rows, cols] = size(maze);
    aggregation = 0;
    obstacleCount = sum(maze(:) == -1);
    
    for i = 1:rows
        for j = 1:cols
            if maze(i, j) == -1
                neighbors = [
                    (i > 1 && maze(i-1, j) == -1),
                    (i < rows && maze(i+1, j) == -1),
                    (j > 1 && maze(i, j-1) == -1),
                    (j < cols && maze(i, j+1) == -1)
                ];
                aggregation = aggregation + sum(neighbors);
            end
        end
    end
    
    obstacleAggregation = aggregation / obstacleCount; % Mean adjacency
end

% Export results to Excel
filename = 'MazeFeatures1.xlsx';
featureTable = array2table(mazeFeatures, 'VariableNames', ...
    {'Obstacle_Density', 'Center_Obstacles', 'Edge_Obstacles', 'Has_DeadEnds', 'Center_Density', 'Edge_Density', 'Obstacle_Aggregation', 'Two_Wide_DeadEnds'});

% Write table to Excel
writetable(featureTable, filename);

% Save results to MAT file
save('MazeFeatures1.mat', 'mazeFeatures');

disp('Feature extraction and export completed.');