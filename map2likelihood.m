function likelihood = map2likelihood(maze) 
% maze is 10 x 10 matrix
% -1 for impassible, 0 for normal spaces, numbers for start positions

% likelihood is a numstates (100) by numdirections (8) vector of isovist
% segments or vistas

mazeSize = size(maze);
numstates = coords2state(mazeSize(2), mazeSize(1));
numdirections = 8;


for x = 1:mazeSize(2)
    for y = 1:mazeSize(1)
        for d = 1:numdirections
            vista = 0;
            [scan_x, scan_y] = coords2dir(x, y, d);
            if scan_x>0 && scan_x<=mazeSize(2) && scan_y>0 && scan_y<=mazeSize(1) % in bounds
                if maze(scan_y, scan_x) >= 0 %it is a valid direction (-1 ruled out on first sqare only)
                    dirVec = getDirection(d);
                    if dirVec(1)<0
                        vista_x = x-1; % num to the left of x
                    elseif dirVec(1)>0
                        vista_x = mazeSize(2)-x; % num to the right of x
                    else
                        vista_x = 0;
                    end
                    if dirVec(2)<0
                        vista_y = y-1; % num above y
                    elseif dirVec(2)>0
                        vista_y = mazeSize(1)-y; % num to the right of y
                    else
                        vista_y = 0;
                    end
                    % crop the larger to the smaller
                    if vista_x>0 && vista_x<vista_y
                        vista_y = vista_x;
                    end
                    if vista_y>0 && vista_y<vista_x
                        vista_x = vista_y;
                    end
                    vista = sqrt(vista_x^2 + vista_y^2);
                end
            end
            likelihood (coords2state(x,y), d) = vista;
        end % directions d
    end % y
end % x



end % function
    
                
                

                
                    
                
                
