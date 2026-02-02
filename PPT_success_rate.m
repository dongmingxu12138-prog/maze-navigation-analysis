% Load data file
data = load('humans.mat');

% Use the correct variable name
val = data.humans;

% Get data dimensions
num_ppts = size(val, 1);
num_mazes = size(val, 2);
num_starts = size(val, 3);

% Initialize counters
success_counts = zeros(num_ppts, 1);
total_counts = zeros(num_ppts, 1);

% Compute success rate
for ppt = 1:num_ppts
    for maze = 1:num_mazes
        for start = 1:num_starts
            traj = val{ppt, maze, start};
            
            % Skip empty trajectories and check success
            if ~isempty(traj)
                total_counts(ppt) = total_counts(ppt) + 1;
                if traj(end) == 34 % Assume 34 is the goal state
                    success_counts(ppt) = success_counts(ppt) + 1;
                end
            end
        end
    end
end

% Compute success rate
success_rates = success_counts ./ total_counts;

% Print each participant's success rate
for ppt = 1:num_ppts
    fprintf('Participant %d: Success Rate = %.2f\n', ppt, success_rates(ppt));
end