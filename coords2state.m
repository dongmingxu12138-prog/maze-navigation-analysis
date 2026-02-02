function state = coords2state(x, y)
    % Assume maze size is 10x10
    maze_width = 10;
    state = (y - 1) * maze_width + x;
end

function [new_x, new_y] = coords2dir(x, y, dir)
    % dir is 1..8, representing eight directions
    switch dir
        case 1 % Right
            new_x = x + 1;
            new_y = y;
        case 2 % Up-right
            new_x = x + 1;
            new_y = y - 1;
        case 3 % Up
            new_x = x;
            new_y = y - 1;
        case 4 % Up-left
            new_x = x - 1;
            new_y = y - 1;
        case 5 % Left
            new_x = x - 1;
            new_y = y;
        case 6 % Down-left
            new_x = x - 1;
            new_y = y + 1;
        case 7 % Down
            new_x = x;
            new_y = y + 1;
        case 8 % Down-right
            new_x = x + 1;
            new_y = y + 1;
        otherwise
            new_x = x;
            new_y = y;
    end
end

function dirVec = getDirection(d)
    % Convert direction index to direction vector
    switch d
        case 1
            dirVec = [1, 0]; % Right
        case 2
            dirVec = [1, -1]; % Up-right
        case 3
            dirVec = [0, -1]; % Up
        case 4
            dirVec = [-1, -1]; % Up-left
        case 5
            dirVec = [-1, 0]; % Left
        case 6
            dirVec = [-1, 1]; % Down-left
        case 7
            dirVec = [0, 1]; % Down
        case 8
            dirVec = [1, 1]; % Down-right
        otherwise
            dirVec = [0, 0]; % No movement
    end
end