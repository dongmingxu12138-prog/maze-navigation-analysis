% Define feature values
euclideanDistances = [
    5.725400094, 5.824314335, 4.716396948, 5.223275622, 5.554503976,
    5.549020167, 4.947518166, 5.156408199, 5.002745091, 5.180825405,
    5.605759539, 4.78162156, 5.198771603, 5.521930443, 5.351513179,
    5.437674892, 5.087125572, 4.866514723, 5.848313937, 5.604298837,
    4.433742445, 5.567253188, 5.094849598, 5.207205591, 5.23733769
];

manhattanDistances = [
    7.4, 7.5, 6.1, 6.7, 7.2,
    7.3, 6.4, 6.7, 6.3, 6.2,
    7.4, 6, 6.5, 7.2, 7,
    6.8, 6.6, 6.2, 7.6, 7.3,
    5.4, 7.3, 6.5, 6.8, 6.9
];

pathEfficiencies = [
    0.525266064, 0.781552136, 0.709589815, 0.655141553, 0.540700298,
    0.693370754, 0.650989232, 0.508683145, 0.635890697, 0.84352321,
    0.561475827, 0.628830268, 0.535955835, 0.760392925, 0.67931328,
    0.629310316, 0.641377576, 0.690241305, 0.69622785, 0.520720559,
    0.677378534, 0.655800684, 0.581686215, 0.709404916, 0.707748336
];

pathComplexities = [
    3.1, 2.1, 1.7, 2.9, 2.5,
    2.7, 2.5, 3.1, 2.7, 2.2,
    2.8, 3.3, 2.7, 1.3, 2.9,
    3, 2.8, 3.1, 2.8, 3.3,
    3, 2.6, 3.1, 2.7, 2.4
];

% Feature names
featureNames = {'Euclidean Distance', 'Manhattan Distance', 'Path Efficiency', 'Path Complexity'};

% Maze indices
mazeIndices = 1:25;

% Special maze indices and colors
specialMazes = [3, 8, 13, 21];
specialColor = 'r';
specialMaze23 = 23;
specialColor23 = [0.5, 0.5, 0.5];
normalColor = 'b';

% Create figure window
figure;
tiledlayout(2, 2);

% Plot scatter charts
features = {euclideanDistances, manhattanDistances, pathEfficiencies, pathComplexities};
for i = 1:length(features)
    nexttile;
    hold on;
    
    % Initialize value groups
    normalValues = [];
    specialValues = [];
    special23Values = [];
    
    % Plot feature value for each maze
    for j = 1:length(mazeIndices)
        if ismember(j, specialMazes)
            scatter(mazeIndices(j), features{i}(j), 'filled', 'MarkerFaceColor', specialColor);
            specialValues = [specialValues; features{i}(j)];
        elseif j == specialMaze23
            scatter(mazeIndices(j), features{i}(j), 'filled', 'MarkerFaceColor', specialColor23);
            special23Values = [special23Values; features{i}(j)];
        else
            scatter(mazeIndices(j), features{i}(j), 'filled', 'MarkerFaceColor', normalColor);
            normalValues = [normalValues; features{i}(j)];
        end
    end
    
    % % Compute and display means
    % normalMean = mean(normalValues);
    % specialMean = mean(specialValues);
    % special23Mean = mean(special23Values);
    % 
    % % Get y-axis range and compute top-right position
    % yLimits = ylim;
    % yRange = yLimits(2) - yLimits(1);
    % text(25.5, yLimits(2) - 0.05 * yRange, ['Normal Mean: ' num2str(normalMean)], 'Color', normalColor, 'FontSize', 8, 'HorizontalAlignment', 'right');
    % text(25.5, yLimits(2) - 0.10 * yRange, ['Special Mean: ' num2str(specialMean)], 'Color', specialColor, 'FontSize', 8, 'HorizontalAlignment', 'right');
    % text(25.5, yLimits(2) - 0.15 * yRange, ['Special23 Mean: ' num2str(special23Mean)], 'Color', specialColor23, 'FontSize', 8, 'HorizontalAlignment', 'right');
    
    hold off;
    xlabel('Maze Number');
    ylabel(featureNames{i});
    title(['Feature: ' featureNames{i}]);
end

% Export means to file
filename = 'FeatureMeans.txt';
fileID = fopen(filename, 'w');
fprintf(fileID, 'Feature Means for Each Maze:\n');
for i = 1:length(features)
    fprintf(fileID, '%s Normal Mean: %f\n', featureNames{i}, mean(features{i}));
end
fclose(fileID);

disp('Computation completed and results exported.');