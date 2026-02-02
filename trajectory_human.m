% Load data file
data = load('humans.mat');

% Use the correct variable name
val = data.humans;

% Initialize output container
output_data = {};

% Extract data
for maze = 1:size(val, 2)
    for start = 1:size(val, 3)
        for ppt = 1:size(val, 1)
            traj = val{ppt, maze, start};
            
            % Skip empty trajectories
            if isempty(traj)
                continue;
            end
            
            % Extract initial position and direction
            initial_state = traj(1);
            [initial_x, initial_y] = state2coords(initial_state);
            initial_position = [initial_x, initial_y];
            
            if length(traj) > 1
                initial_direction = traj(2);
            else
                initial_direction = NaN;
            end
            
            % Extract success flag and step count
            is_success = (traj(end) == 34); % Assume 34 is the goal state
            steps = length(traj);

            % Convert trajectory from state IDs to coordinates
            traj_coords = cell(1, length(traj));
            for t = 1:length(traj)
                [x, y] = state2coords(traj(t));
                traj_coords{t} = sprintf('%d,%d', x, y); % Format as "x,y" string
            end
            
            % Build output row
            output_data{end+1, 1} = 'humans'; % Model name
            output_data{end, 2} = maze;
            output_data{end, 3} = start;
            output_data{end, 4} = ppt;
            output_data{end, 5} = sprintf('%d,%d', initial_x, initial_y); % Format as "x,y" string
            output_data{end, 6} = initial_direction;
            output_data{end, 7} = is_success;
            output_data{end, 8} = steps;
            output_data{end, 9} = traj_coords; % Cell array of coordinate strings
        end
    end
end

% Convert to table and export to Excel
column_names = {'Model', 'Maze', 'Start', 'PPT', 'InitialPosition', 'InitialDirection', 'Success', 'Steps', 'Trajectory'};
output_table = cell2table(output_data, 'VariableNames', column_names);
writetable(output_table, 'human.xlsx', 'WriteVariableNames', true);
