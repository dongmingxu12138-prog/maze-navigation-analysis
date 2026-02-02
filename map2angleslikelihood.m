function angles_likelihood = map2angleslikelihood(maze)
% maze is 10 x 10 matrix
% -1 for impassible, 0 for normal spaces, numbers for start positions

% angles_likelihood is a numstates (100) by numdirections (8) vector

mazeSize = size(maze);
numstates = coords2state(mazeSize(2), mazeSize(1));
numdirections = 8;

angles_likelihood = zeros(numstates, numdirections); % Initialize angles_likelihood matrix

for x = 1:mazeSize(2)
    for y = 1:mazeSize(1)
        state_id = coords2state(x, y);
        for d = 1:numdirections
            [scan_x, scan_y] = coords2dir(x, y, d);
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

end % function