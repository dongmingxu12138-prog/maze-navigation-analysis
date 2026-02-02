% Define data
maps = {'Map_1', 'Map_2', 'Map_3', 'Map_4', 'Map_5', 'Map_6', 'Map_7', 'Map_8', 'Map_9', 'Map_10', ...
        'Map_11', 'Map_12', 'Map_13', 'Map_14', 'Map_15', 'Map_16', 'Map_17', 'Map_18', 'Map_19', 'Map_20', ...
        'Map_21', 'Map_22', 'Map_23', 'Map_24', 'Map_25'};
EXO = [0.303417497, 0.391308779, 0.440288039, 0.510784273, 0.433538815, 0.455125626, 0.426745103, 0.61622192, 0.45531909, 0.491251491, ...
       0.369579722, 0.462054298, 0.709635388, 0.523909194, 0.536669829, 0.551578891, 0.45555184, 0.371075982, 0.480182459, 0.004811999, ...
       0.757069555, 0.361508854, 0.323487776, 0.38669565, 0.410279532];
EXO_target_angle = [0.733706727, 0.680831356, 0.358051374, 0.644787234, 0.753965829, 0.653059798, 0.744549953, 0.466278661, 0.649647999, 0.802429708, ...
                    0.65452647, 0.73309652, 0.404268695, 0.737035879, 0.742024728, 0.801347146, 0.514255765, 0.610341644, 0.768292343, 0.548937231, ...
                    0.612995163, 0.701281116, 0.344971988, 0.650253404, 0.74948401];
EXO_target_angle_4dir = [0.610555556, 0.975555556, 0.288888889, 0.6275, 0.930277778, 0.661944444, 0.808055556, 0.449444444, 0.774444444, 0.954444444, ...
                         0.644444444, 0.775833333, 0.352222222, 0.978611111, 0.811388889, 0.898055556, 0.6, 0.610833333, 0.867777778, 0.648055556, ...
                         0.460555556, 0.681666667, 0.888055556, 0.815, 0.936944444];

% Create figure
figure;
hold on;

% Plot correlation scores for each model
plot(1:25, EXO, 'o-', 'DisplayName', 'EXO', 'Color', 'blue', 'LineWidth', 2);
plot(1:25, EXO_target_angle, 's-', 'DisplayName', 'EXO_target_angle', 'Color', 'red', 'LineWidth', 2);
plot(1:25, EXO_target_angle_4dir, '^-', 'DisplayName', 'EXO_target_angle_4dir', 'Color', 'green', 'LineWidth', 2);

% Set plot properties
set(gca, 'XTick', 1:25, 'XTickLabel', maps, 'XTickLabelRotation', 45);
xlabel('Maze');
ylabel('Correlation Score');
title('Correlation Scores of Different Models Across Mazes');
ylim([0 1]);
legend('show');
grid on;

% Display figure
hold off;