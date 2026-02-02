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

% Define x parameter range
x_values = [0];%, 0.2, 0.4, 0.6, 0.8, 1

methods = {'linear', 'power'};

for method = methods
    for x = x_values
        % Initialize success matrix and trajectories
        success = nan(n_ppt, n_mazes, n_starts);
        trajectories = cell(n_ppt, n_mazes, n_starts);

        %% Run Testing
        for ppt = 1:n_ppt
            for s = 1:n_samples
                agent_idx = (ppt - 1) * n_samples + s;
                for config = 1:n_mazes
                    A_likelihood = map2likelihood_4dir(mazes{config});
                    angles_likelihood = map2angleslikelihood_4dir(mazes{config}); % Updated obstacle handling

                    for start = 1:n_starts
                        [state_y, state_x] = find(mazes{config} == start);
                        state_id = coords2state_4dir(state_x, state_y); % Initial position

                        traj = state_id;
                        [~, state_d] = max(A_likelihood(state_id, :)); % Initial direction

                        % Ensure 2D vector
                        V_target = [goal_x - state_x, goal_y - state_y];

                        for k = 1:K % Remaining time steps
                            A_local = A_likelihood(state_id, :);

                            % Compute distance/angle to target for each direction
                            angles = zeros(1, 4);
                            V_target = [goal_x - state_x, goal_y - state_y];

                            for dir = 1:4
                                [new_x, new_y] = coords2dir_4dir(state_x, state_y, dir);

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
                                weighting = x * A_local + (1 - x) * angles;
                            else
                                weighting = A_local .^ x .* angles .^ (1 - x);
                            end

                            A_local = weighting;
                            rearviewIx = mod(state_d + 1,4) + 1; % Rear-view index
                            A_local(rearviewIx) = 0; % Remove rear-view direction

                            A_local = cumsum(A_local);
                            total = A_local(end);

                            if total > 0
                                A_local = A_local / total;
                            else
                                A_local = ones(1, 4) / 4; % Uniform choice if none available
                            end

                            if total > 0 % If some directions are available
                                rndm = rand; % Random draw
                                dirIx = find(A_local >= rndm, 1);
                                [state_x, state_y] = coords2dir_4dir(state_x, state_y, dirIx);
                                next_state_id = coords2state_4dir(state_x, state_y); % Position
                                state_d = dirIx;
                            else % If stuck, pick a random direction
                                state_d = ceil(rand * 4); % Random direction
                                [state_x, state_y] = coords2dir_4dir(state_x, state_y, state_d);
                                next_state_id = coords2state_4dir(state_x, state_y); % Position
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

        % Save results to file
        save_path = fullfile(pwd, 'outputs');
        if ~exist(save_path, 'dir')
            mkdir(save_path);
        end
        filename = fullfile(save_path, sprintf('EXO_target_combineAA_%s_%.1f_4dir.mat', method{1}, x));
        EXO_target_succ = success;
        EXO_target_combine = trajectories;
        save(filename, 'EXO_target_succ', 'EXO_target_combine');
    end
end


%%function
function state = coords2state_4dir(x, y)
    % Assume maze size is 10x10
    maze_width = 10;
    state = (y - 1) * maze_width + x;
end



function [new_x, new_y] = coords2dir_4dir(x, y, dir)
    switch dir
        case 1
            new_x = x;
            new_y = y - 1; % Up
        case 2
            new_x = x + 1;
            new_y = y; % Right
        case 3
            new_x = x;
            new_y = y + 1; % Down
        case 4
            new_x = x - 1;
            new_y = y; % Left
        otherwise
            error('Invalid direction');
    end
end


function dirVec = getDirection_4dir(d)
    switch d
        case 1
            dirVec = [0, -1]; % Up
        case 2
            dirVec = [1, 0]; % Right
        case 3
            dirVec = [0, 1]; % Down
        case 4
            dirVec = [-1, 0]; % Left
        otherwise
            error('Invalid direction');
    end
end


function likelihood = map2likelihood_4dir(maze) 
    % maze is 10 x 10 matrix
    % -1 for impassible, 0 for normal spaces, numbers for start positions

    % likelihood is a numstates (100) by numdirections (4) vector of isovist
    % segments or vistas

    mazeSize = size(maze);
    numstates = coords2state_4dir(mazeSize(2), mazeSize(1));
    numdirections = 4;

    likelihood = zeros(numstates, numdirections); % Initialize likelihood matrix

    for x = 1:mazeSize(2)
        for y = 1:mazeSize(1)
            for d = 1:numdirections
                vista = 0;
                [scan_x, scan_y] = coords2dir_4dir(x, y, d);
                if scan_x > 0 && scan_x <= mazeSize(2) && scan_y > 0 && scan_y <= mazeSize(1) % in bounds
                    if maze(scan_y, scan_x) >= 0 % it is a valid direction (-1 ruled out on first square only)
                        dirVec = getDirection_4dir(d);
                        if dirVec(1) < 0
                            vista_x = x - 1; % num to the left of x
                        elseif dirVec(1) > 0
                            vista_x = mazeSize(2) - x; % num to the right of x
                        else
                            vista_x = 0;
                        end
                        if dirVec(2) < 0
                            vista_y = y - 1; % num above y
                        elseif dirVec(2) > 0
                            vista_y = mazeSize(1) - y; % num to the below of y
                        else
                            vista_y = 0;
                        end
                        % crop the larger to the smaller
                        if vista_x > 0 && vista_x < vista_y
                            vista_y = vista_x;
                        end
                        if vista_y > 0 && vista_y < vista_x
                            vista_x = vista_y;
                        end
                        vista = sqrt(vista_x^2 + vista_y^2);
                    end
                end
                likelihood(coords2state_4dir(x, y), d) = vista;
            end % directions d
        end % y
    end % x
end


function angles_likelihood = map2angleslikelihood_4dir(maze)
    % maze is 10 x 10 matrix
    % -1 for impassible, 0 for normal spaces, numbers for start positions

    % angles_likelihood is a numstates (100) by numdirections (4) vector

    mazeSize = size(maze);
    numstates = coords2state_4dir(mazeSize(2), mazeSize(1));
    numdirections = 4;

    angles_likelihood = zeros(numstates, numdirections); % Initialize angles_likelihood matrix

    for x = 1:mazeSize(2)
        for y = 1:mazeSize(1)
            state_id = coords2state_4dir(x, y);
            for d = 1:numdirections
                [scan_x, scan_y] = coords2dir_4dir(x, y, d);
                if scan_x > 0 && scan_x <= mazeSize(2) && scan_y > 0 && scan_y <= mazeSize(1) % in bounds
                    if maze(scan_y, scan_x) >= 0 % Valid direction
                        angles_likelihood(state_id, d) = 1; % Set to 1 to indicate passable
                    else
                        angles_likelihood(state_id, d) = 0; % Set to 0 to indicate impassable
                    end
                else
                    angles_likelihood(state_id, d) = 0; % Out of bounds
                end
            end % directions d
        end % y
    end % x
end
