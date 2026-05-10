% NumberMaze.m
% Educational game: Navigate maze by solving math problems to unlock doors
% Each door has a number - solve the problem to match it!

function NumberMaze()
    clc;
    
    % Use the retro sprite pack
    spritePath = 'retro_images (1)/retro_pack.png';
    if ~isfile(spritePath)
        error('Cannot find retro_pack.png in retro_images folder!');
    end
    
    % Initialize game engine
    SPRITE_SIZE = 16;
    ZOOM = 3;
    game = simpleGameEngine(spritePath, SPRITE_SIZE, SPRITE_SIZE, ZOOM, [30, 30, 60]);
    
    % Sprite IDs
    FLOOR = 2;
    WALL = 17;
    PLAYER = 25;
    DOOR = 289;         % Locked door
    OPEN_DOOR = 291;    % Open door
    GOAL = 728;         % Red heart = goal
    KEY = 754;          % Key sprite
    
    % Game state
    state = struct();
    state.score = 0;
    state.level = 1;
    state.problemsSolved = 0;
    state.gameOver = false;
    state.difficulty = 1;  % Math difficulty
    
    fprintf('\n========================================\n');
    fprintf('          NUMBER MAZE\n');
    fprintf('========================================\n');
    fprintf('Solve math problems to unlock doors!\n');
    fprintf('Reach the goal to advance levels!\n');
    fprintf('Arrow keys/WASD to move, Q to quit\n');
    fprintf('========================================\n\n');
    
    % Generate first level
    [map, playerPos, doors, goalPos] = generateMaze(state.level, FLOOR, WALL, DOOR, GOAL);
    
    % Main game loop
    while ~state.gameOver
        % Render scene
        scene = renderMaze(map, playerPos, doors, goalPos, PLAYER, DOOR, OPEN_DOOR, GOAL);
        drawScene(game, scene);
        
        % Display status
        title(sprintf('Level %d | Problems Solved: %d | Score: %d', ...
            state.level, state.problemsSolved, state.score), ...
            'FontSize', 12, 'Color', 'white', 'FontWeight', 'bold');
        
        % Get input
        key = getKeyboardInput(game);
        
        % Move player
        newPos = playerPos;
        switch key
            case {'uparrow', 'w'}, newPos(1) = newPos(1) - 1;
            case {'downarrow', 's'}, newPos(1) = newPos(1) + 1;
            case {'leftarrow', 'a'}, newPos(2) = newPos(2) - 1;
            case {'rightarrow', 'd'}, newPos(2) = newPos(2) + 1;
            case 'q'
                state.gameOver = true;
                fprintf('Thanks for playing!\n');
                continue;
            otherwise
                continue;
        end
        
        % Check bounds
        if newPos(1) < 1 || newPos(1) > size(map, 1) || ...
           newPos(2) < 1 || newPos(2) > size(map, 2)
            continue;
        end
        
        % Check walls
        if map(newPos(1), newPos(2)) == WALL
            continue;
        end
        
        % Check for locked door
        doorIdx = findDoor(doors, newPos);
        if doorIdx > 0 && ~doors(doorIdx).unlocked
            % Show math problem
            [correct, state] = solveMathProblem(state, game, scene, FLOOR);
            if correct
                doors(doorIdx).unlocked = true;
                state.problemsSolved = state.problemsSolved + 1;
                state.score = state.score + 50;
                fprintf('Door unlocked!\n');
            else
                fprintf('Wrong answer! Door stays locked.\n');
                continue;  % Don't move
            end
        end
        
        % Move player
        playerPos = newPos;
        
        % Check if reached goal
        if isequal(playerPos, goalPos)
            state.score = state.score + 200 * state.level;
            state.level = state.level + 1;
            state.difficulty = state.difficulty + 0.5;
            fprintf('\n*** LEVEL COMPLETE! ***\n');
            fprintf('Moving to Level %d\n\n', state.level);
            [map, playerPos, doors, goalPos] = generateMaze(state.level, FLOOR, WALL, DOOR, GOAL);
        end
    end
    
    % Game over screen
    scene = ones(12, 16) * FLOOR;
    drawScene(game, scene);
    title({sprintf('GAME OVER'), '', ...
           sprintf('Level Reached: %d', state.level), '', ...
           sprintf('Problems Solved: %d', state.problemsSolved), '', ...
           sprintf('Final Score: %d', state.score), '', ...
           'Press any key to exit'}, ...
           'FontSize', 14, 'FontWeight', 'bold', 'Color', 'cyan');
    getKeyboardInput(game);
end

%% Generate maze
function [map, playerPos, doors, goalPos] = generateMaze(level, FLOOR, WALL, DOOR, GOAL)
    % Map size increases with level
    width = 16 + level * 2;
    height = 12 + level;
    map = ones(height, width) * WALL;
    
    % Create rooms and corridors
    numRooms = 3 + level;
    rooms = [];
    
    % Generate rooms
    for i = 1:numRooms
        placed = false;
        attempts = 0;
        while ~placed && attempts < 50
            rw = randi([3, 5]);
            rh = randi([3, 4]);
            rx = randi([2, width - rw - 1]);
            ry = randi([2, height - rh - 1]);
            
            % Check overlap
            overlap = false;
            for j = 1:length(rooms)
                if rx < rooms(j).x + rooms(j).w + 2 && rx + rw + 2 > rooms(j).x && ...
                   ry < rooms(j).y + rooms(j).h + 2 && ry + rh + 2 > rooms(j).y
                    overlap = true;
                    break;
                end
            end
            
            if ~overlap
                rooms = [rooms, struct('x', rx, 'y', ry, 'w', rw, 'h', rh)]; %#ok<AGROW>
                placed = true;
            end
            attempts = attempts + 1;
        end
    end
    
    % Carve rooms
    for i = 1:length(rooms)
        r = rooms(i);
        for y = r.y:(r.y + r.h - 1)
            for x = r.x:(r.x + r.w - 1)
                map(y, x) = FLOOR;
            end
        end
    end
    
    % Connect rooms with corridors and place doors
    doors = struct('pos', {}, 'unlocked', {});
    for i = 2:length(rooms)
        r1 = rooms(i-1);
        r2 = rooms(i);
        
        c1x = r1.x + floor(r1.w/2);
        c1y = r1.y + floor(r1.h/2);
        c2x = r2.x + floor(r2.w/2);
        c2y = r2.y + floor(r2.h/2);
        
        % Horizontal corridor
        for x = min(c1x, c2x):max(c1x, c2x)
            map(c1y, x) = FLOOR;
        end
        
        % Vertical corridor
        for y = min(c1y, c2y):max(c1y, c2y)
            map(y, c2x) = FLOOR;
        end
        
        % Place door at corridor junction
        doorPos = [c1y, c2x];
        if map(doorPos(1), doorPos(2)) == FLOOR
            doors(end+1).pos = doorPos; %#ok<AGROW>
            doors(end).unlocked = false;
        end
    end
    
    % Player starts in first room
    playerPos = [rooms(1).y + 1, rooms(1).x + 1];
    
    % Goal in last room
    lastRoom = rooms(end);
    goalPos = [lastRoom.y + floor(lastRoom.h/2), lastRoom.x + floor(lastRoom.w/2)];
end

%% Render maze
function scene = renderMaze(map, playerPos, doors, goalPos, PLAYER, DOOR, OPEN_DOOR, GOAL)
    scene = map;
    
    % Draw doors
    for i = 1:length(doors)
        if doors(i).unlocked
            scene(doors(i).pos(1), doors(i).pos(2)) = OPEN_DOOR;
        else
            scene(doors(i).pos(1), doors(i).pos(2)) = DOOR;
        end
    end
    
    % Draw goal
    scene(goalPos(1), goalPos(2)) = GOAL;
    
    % Draw player
    scene(playerPos(1), playerPos(2)) = PLAYER;
end

%% Solve math problem
function [correct, state] = solveMathProblem(state, game, scene, FLOOR)
    % Generate problem based on difficulty
    difficulty = state.difficulty;
    
    if difficulty < 2
        % Easy: single digit addition/subtraction
        a = randi([1, 10]);
        b = randi([1, 10]);
        if rand() < 0.5
            problem = sprintf('%d + %d', a, b);
            answer = a + b;
        else
            if a < b, temp = a; a = b; b = temp; end
            problem = sprintf('%d - %d', a, b);
            answer = a - b;
        end
    elseif difficulty < 4
        % Medium: multiplication
        a = randi([2, 10]);
        b = randi([2, 10]);
        problem = sprintf('%d x %d', a, b);
        answer = a * b;
    else
        % Hard: mixed operations
        a = randi([5, 20]);
        b = randi([2, 10]);
        c = randi([1, 10]);
        problem = sprintf('%d x %d - %d', a, b, c);
        answer = a * b - c;
    end
    
    % Generate choices
    choices = zeros(1, 4);
    correctPos = randi([1, 4]);
    choices(correctPos) = answer;
    
    for i = 1:4
        if i ~= correctPos
            offset = randi([-8, 8]);
            if offset == 0, offset = 5; end
            wrongAnswer = answer + offset;
            while ismember(wrongAnswer, choices) || wrongAnswer < 0
                offset = randi([-10, 10]);
                if offset == 0, offset = 1; end
                wrongAnswer = answer + offset;
            end
            choices(i) = wrongAnswer;
        end
    end
    
    % Show problem
    battleScene = ones(size(scene, 1), size(scene, 2)) * FLOOR;
    drawScene(game, battleScene);
    
    title({...
        'SOLVE TO UNLOCK DOOR!', ...
        '', ...
        sprintf('%s = ?', problem), ...
        '', ...
        sprintf('[1] %d     [2] %d     [3] %d     [4] %d', choices(1), choices(2), choices(3), choices(4)), ...
        '', ...
        'Press 1, 2, 3, or 4'}, ...
        'FontSize', 14, 'FontWeight', 'bold', 'Color', 'yellow');
    
    % Wait for answer
    selectedChoice = 0;
    while selectedChoice == 0
        key = getKeyboardInput(game);
        switch key
            case '1', selectedChoice = 1;
            case '2', selectedChoice = 2;
            case '3', selectedChoice = 3;
            case '4', selectedChoice = 4;
        end
    end
    
    % Check answer
    userAnswer = choices(selectedChoice);
    correct = (userAnswer == answer);
    
    % Show result
    drawScene(game, battleScene);
    if correct
        title({'CORRECT!', '', 'Door unlocked!'}, ...
            'FontSize', 20, 'FontWeight', 'bold', 'Color', 'green');
    else
        title({'WRONG!', '', sprintf('Answer was %d', answer)}, ...
            'FontSize', 20, 'FontWeight', 'bold', 'Color', 'red');
    end
    pause(1);
end

%% Helper functions
function idx = findDoor(doors, pos)
    idx = 0;
    for i = 1:length(doors)
        if isequal(doors(i).pos, pos)
            idx = i;
            return;
        end
    end
end
