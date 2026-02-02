% Initialize parameters
K = 45; % Max time steps per run
n_samples = 20;
n_ppt = 18; % Number of participants
n_mazes = 25; % Number of maze configurations
n_starts = 10; % Number of start positions

success = nan(n_samples * n_ppt, n_mazes, n_starts); % Success matrix
trajectories = cell(n_samples * n_ppt, n_mazes, n_starts); % Trajectory storage

load('mazes.mat')

% Get the first maze to check dimensions
first_maze = mazes{1};
[maze_height, maze_width] = size(first_maze);

% Goal location
goal_x = 4; % Assume goal is at (5, 5)
goal_y = 4;

% Define weight range
x_values = linspace(0, 1, 50);

methods = {'linear', 'power'};

% Initialize storage
combine_data_linear = cell(1,length(x_values));
combine_data_power = cell(1,length(x_values))

for method = methods
    for x_idx = 1:length(x_values)
        x = x_values(x_idx);
        % Initialize success matrix and trajectories
        success = nan(n_ppt, n_mazes, n_starts);
        trajectories = cell(n_ppt, n_mazes, n_starts);

        %% Run simulation
        for ppt = 1:n_ppt
            for s = 1:n_samples
                agent_idx = (ppt - 1) * n_samples + s;
                for config = 1:n_mazes
                    A_likelihood = map2likelihood(mazes{config});
                    angles_likelihood = map2angleslikelihood(mazes{config}); % Updated obstacle handling

                    for start = 1:n_starts
                        [state_y, state_x] = find(mazes{config} == start);
                        state_id = coords2state(state_x, state_y); % Initial position

                        traj = state_id;
                        [~, state_d] = max(A_likelihood(state_id, :)); % Initial direction

                        % Ensure 2D vector
                        V_target = [goal_x - state_x, goal_y - state_y];

                        for k = 1:K % Remaining time steps
                            A_local = A_likelihood(state_id, :);

                            % Compute distance/angle to target for each direction
                            angles = zeros(1, 8);
                            V_target = [goal_x - state_x, goal_y - state_y];
            
                            for dir = 1:8
                                [new_x, new_y] = coords2dir(state_x, state_y, dir);

                                % Check bounds and obstacles
                                if new_x < 1 || new_x > maze_width || new_y < 1 || new_y > maze_height || angles_likelihood(state_id, dir) == 0
                                    angles(dir) = 0;
                                else
                                    V_direction = [new_x - state_x, new_y - state_y];
                                    norm_V_direction = norm(V_direction);
                                    norm_V_target = norm(V_target);

                                    if norm_V_direction > 0 && norm_V_target > 0
                                        V_direction_unit = V_direction / norm_V_direction;
                                        V_target_unit = V_target / norm_V_target;

                                        % Dot product (cosine)
                                        dot_product = dot(V_target_unit, V_direction_unit);
                                        angle_factor = (dot_product + 1) / 2;
                                    else
                                        angle_factor = 0.5; % Handle zero vectors
                                    end

                                    angles(dir) = angle_factor;
                                end
                            end

                            % Compute weights
                            A_local = A_local .^ 2; % Distance weighting

                            % Choose linear or power combination
                            if strcmp(method, 'linear')
                                weighting = x * A_local + (1-x) * angles;
                            else
                                weighting = A_local .^ x .* angles .^ (1 - x);
                            end

                            A_local = weighting;
                            rearviewIx = mod(state_d + 2 : state_d + 4, 8) + 1; % Rear-view indices
                            A_local(rearviewIx) = 0; % Remove rear-view directions

                            A_local = cumsum(A_local);
                            total = A_local(end);

                            if total > 0
                                A_local = A_local / total;
                            else
                                A_local = ones(1, 8) / 8; % Uniform choice if none available
                            end

                            if total > 0 % If some directions are available
                                rndm = rand; % Random draw
                                dirIx = find(A_local >= rndm, 1);
                                [state_x, state_y] = coords2dir(state_x, state_y, dirIx);
                                next_state_id = coords2state(state_x, state_y); % Position
                                state_d = dirIx;
                            else % If stuck, pick a random direction
                                state_d = ceil(rand * 8); % Random direction
                            end

                            traj = [traj, next_state_id]; % Update trajectory

                            if next_state_id == 34 % Reached goal
                                success(agent_idx, config, start) = 1;
                                trajectories{agent_idx, config, start} = traj;
                                break;
                            elseif k == K
                                trajectories{agent_idx, config, start} = traj;
                                success(agent_idx, config, start) = 0;
                                break;
                            else
                                state_id = next_state_id;
                            end
                        end
                    end
                end
            end
        end
        % Store results
        if strcmp(method,'linear')
            combine_data_linear{x_idx}.success = success;
            combine_data_linear{x_idx}.trajectories = trajectories;
        else
            combine_data_power{x_idx}.success = success;
            combine_data_power{x_idx}.trajectories = trajectories;
        end

        % Print progress
        fprintf('Progress: %s_%.2f (%d/%d)\n', method{1}, x, x_idx, length(x_values));
    end
end



% Compute success rate, average steps, and correlation per maze
for i = 1:length(x_values)

    for m = 1:numMaps
        % Linear
        successes_linear = combine_data_linear{i}.success(:, m, :);
        trajectories_linear = combine_data_linear{i}.trajectories(:, m, :);
        successRates_linear(i, m) = mean(successes_linear(:));
        steps_linear = cellfun(@length, trajectories_linear);
        averageSteps_linear(i, m) = mean(steps_linear(:));

        % Power
        successes_power = combine_data_power{i}.success(:, m, :);
        trajectories_power = combine_data_power{i}.trajectories(:, m, :);
        successRates_power(i, m) = mean(successes_power(:));
        steps_power = cellfun(@length, trajectories_power);
        averageSteps_power(i, m) = mean(steps_power(:));
        
        % Compute correlation score (requires humans data)
        if exist('humans', 'var')
            c_linear = 0;
            c_power = 0;
            for s = 1:10
                humanTraj = humans(:, m, s);
                combineTraj_linear = combine_data_linear{i}.trajectories(:, m, s);
                combineTraj_power = combine_data_power{i}.trajectories(:, m, s);
                H = compressTraj(humanTraj, numStates);
                C_linear = compressTraj(combineTraj_linear, numStates);
                C_power = compressTraj(combineTraj_power, numStates);
                c_linear = c_linear + corr(H, C_linear, 'Type', 'Pearson');
                c_power = c_power + corr(H, C_power, 'Type', 'Pearson');
            end
            correlationScores_linear(i, m) = c_linear / 10;
            correlationScores_power(i, m) = c_power / 10;
        end
    end
end

% Compute overall averages
overallSuccessRates_linear = mean(successRates_linear, 2);
overallAverageSteps_linear = mean(averageSteps_linear, 2);
overallCorrelationScores_linear = mean(correlationScores_linear, 2);
overallSuccessRates_power = mean(successRates_power, 2);
overallAverageSteps_power = mean(averageSteps_power, 2);
overallCorrelationScores_power = mean(correlationScores_power, 2);

% Save results to file
save('analysis0_1.mat', 'successRates_linear', 'averageSteps_linear', 'correlationScores_linear', ...
    'successRates_power', 'averageSteps_power', 'correlationScores_power', ...
    'overallSuccessRates_linear', 'overallAverageSteps_linear', 'overallCorrelationScores_linear', ...
    'overallSuccessRates_power', 'overallAverageSteps_power', 'overallCorrelationScores_power');


% Debug: print lengths
disp(['Length of x_values: ', num2str(length(x_values))]);
disp(['Length of overallSuccessRates_linear: ', num2str(length(overallSuccessRates_linear))]);
disp(['Length of overallSuccessRates_power: ', num2str(length(overallSuccessRates_power))]);
disp(['Length of overallAverageSteps_linear: ', num2str(length(overallAverageSteps_linear))]);
disp(['Length of overallAverageSteps_power: ', num2str(length(overallAverageSteps_power))]);
disp(['Length of overallCorrelationScores_linear: ', num2str(length(overallCorrelationScores_linear))]);
disp(['Length of overallCorrelationScores_power: ', num2str(length(overallCorrelationScores_power))]);


% Plot results
figure;

subplot(3, 2, 1);
plot(x_values, overallSuccessRates_linear, 'b-', 'LineWidth', 2);
xlabel('Weight');
ylabel('Success Rate');
title('Linear - Success Rate');
grid on;

subplot(3, 2, 2);
plot(x_values, overallSuccessRates_power, 'r-', 'LineWidth', 2);
xlabel('Weight');
ylabel('Success Rate');
title('Power - Success Rate');
grid on;

subplot(3, 2, 3);
plot(x_values, overallAverageSteps_linear, 'b-', 'LineWidth', 2);
xlabel('Weight');
ylabel('Average Steps');
title('Linear - Average Steps');
grid on;

subplot(3, 2, 4);
plot(x_values, overallAverageSteps_power, 'r-', 'LineWidth', 2);
xlabel('Weight');
ylabel('Average Steps');
title('Power - Average Steps');
grid on;

subplot(3, 2, 5);
plot(x_values, overallCorrelationScores_linear, 'b-', 'LineWidth', 2);
xlabel('Weight');
ylabel('Correlation Scores');
title('Linear - Correlation Scores');
grid on;

subplot(3, 2, 6);
plot(x_values, overallCorrelationScores_power, 'r-', 'LineWidth', 2);
xlabel('Weight');
ylabel('Correlation Scores');
title('Power - Correlation Scores');
grid on;

%% function compressTraj
function C = compressTraj(trajs, numStates)
    T = [];
    for i = 1:length(trajs)
        T = [T, trajs{i}];
    end
    C = zeros(numStates, 1);
    for i = 1:length(T)
        C(T(i)) = C(T(i)) + 1;
    end
end