function [shortestPath, pathLength] = find_shortest_path(maze, startX, startY, endX, endY)
    % Define helper functions
    function dist = distance(x1, y1, x2, y2)
        dist = sqrt((x1 - x2).^2 + (y1 - y2).^2);
    end

    function exp_array = expand_array(node_x, node_y, hn, xTarget, yTarget, CLOSED, MAX_X, MAX_Y)
        exp_array = [];
        exp_count = 1;
        c2 = size(CLOSED, 1); 
        for k = 1:-1:-1
            for j = 1:-1:-1
                if (k ~= 0 || j ~= 0)
                    s_x = node_x + k;
                    s_y = node_y + j;
                    if (s_x > 0 && s_x <= MAX_X && s_y > 0 && s_y <= MAX_Y)
                        flag = 1;
                        for c1 = 1:c2
                            if (s_x == CLOSED(c1, 1) && s_y == CLOSED(c1, 2))
                                flag = 0;
                            end
                        end
                        if (flag == 1)
                            exp_array(exp_count, 1) = s_x;
                            exp_array(exp_count, 2) = s_y;
                            exp_array(exp_count, 3) = hn + distance(node_x, node_y, s_x, s_y);
                            exp_array(exp_count, 4) = distance(xTarget, yTarget, s_x, s_y);
                            exp_array(exp_count, 5) = exp_array(exp_count, 3) + exp_array(exp_count, 4);
                            exp_count = exp_count + 1;
                        end
                    end
                end
            end
        end
    end

    function new_row = insert_open(xval, yval, parent_xval, parent_yval, hn, gn, fn)
        new_row = [1, xval, yval, parent_xval, parent_yval, hn, gn, fn];
    end

    function i_min = min_fn(OPEN, OPEN_COUNT, xTarget, yTarget)
        temp_array = [];
        k = 1;
        flag = 0;
        goal_index = 0;
        for j = 1:OPEN_COUNT
            if (OPEN(j, 1) == 1)
                temp_array(k, :) = [OPEN(j, :) j];
                if (OPEN(j, 2) == xTarget && OPEN(j, 3) == yTarget)
                    flag = 1;
                    goal_index = j;
                end
                k = k + 1;
            end
        end
        if flag == 1
            i_min = goal_index;
        else
            if ~isempty(temp_array)
                [~, temp_min] = min(temp_array(:, 8));
                i_min = temp_array(temp_min, 9);
            else
                i_min = -1;
            end
        end
    end

    function n_index = node_index(OPEN, xval, yval)
        i = 1;
        while (OPEN(i, 2) ~= xval || OPEN(i, 3) ~= yval)
            i = i + 1;
        end
        n_index = i;
    end

    % Initialize parameters and map
    [MAX_X, MAX_Y] = size(maze);
    MAX_VAL = 10;
    MAP = maze;
    MAP(MAP == 0) = 2; % Free space

    % Initialize OPEN and CLOSED lists
    OPEN = [];
    CLOSED = [];
    CLOSED_COUNT = 0;

    % Add obstacles to CLOSED list
    for i = 1:MAX_X
        for j = 1:MAX_Y
            if MAP(i, j) == -1
                CLOSED_COUNT = CLOSED_COUNT + 1;
                CLOSED(CLOSED_COUNT, :) = [i, j];
            end
        end
    end

    % Initialize starting node
    xNode = startX;
    yNode = startY;
    path_cost = 0;
    goal_distance = distance(xNode, yNode, endX, endY);
    OPEN_COUNT = 1;
    OPEN(OPEN_COUNT, :) = insert_open(xNode, yNode, xNode, yNode, path_cost, goal_distance, goal_distance);

    NoPath = 1;
    while ((xNode ~= endX || yNode ~= endY) && NoPath == 1)
        exp_array = expand_array(xNode, yNode, path_cost, endX, endY, CLOSED, MAX_X, MAX_Y);
        exp_count = size(exp_array, 1);
        for i = 1:exp_count
            flag = 0;
            for j = 1:OPEN_COUNT
                if (exp_array(i, 1) == OPEN(j, 2) && exp_array(i, 2) == OPEN(j, 3))
                    OPEN(j, 8) = min(OPEN(j, 8), exp_array(i, 5));
                    if OPEN(j, 8) == exp_array(i, 5)
                        OPEN(j, 4) = xNode;
                        OPEN(j, 5) = yNode;
                        OPEN(j, 6) = exp_array(i, 3);
                        OPEN(j, 7) = exp_array(i, 4);
                    end
                    flag = 1;
                end
            end
            if flag == 0
                OPEN_COUNT = OPEN_COUNT + 1;
                OPEN(OPEN_COUNT, :) = insert_open(exp_array(i, 1), exp_array(i, 2), xNode, yNode, exp_array(i, 3), exp_array(i, 4), exp_array(i, 5));
            end
        end
        index_min_node = min_fn(OPEN, OPEN_COUNT, endX, endY);
        if index_min_node ~= -1
            xNode = OPEN(index_min_node, 2);
            yNode = OPEN(index_min_node, 3);
            path_cost = OPEN(index_min_node, 6);
            CLOSED_COUNT = CLOSED_COUNT + 1;
            CLOSED(CLOSED_COUNT, :) = [xNode, yNode];
            OPEN(index_min_node, 1) = 0;
        else
            NoPath = 0;
        end
    end

    % Reconstruct the optimal path
    if xNode == endX && yNode == endY
        % Trace back the path
        Optimal_path = [xNode, yNode];
        while xNode ~= startX || yNode ~= startY
            inode = node_index(OPEN, xNode, yNode);
            xNode = OPEN(inode, 4);
            yNode = OPEN(inode, 5);
            Optimal_path = [xNode, yNode; Optimal_path];
        end
        shortestPath = sub2ind(size(MAP), Optimal_path(:, 2), Optimal_path(:, 1));
        pathLength = size(Optimal_path, 1);
    else
        shortestPath = [];
        pathLength = 0;
        disp('No path found');
    end
end