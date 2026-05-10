% SpellingQuest.m
% Educational game: Collect letters to spell target words
% Avoid enemies and race against time!

function SpellingQuest()
    clc;
    
    % Use the retro sprite pack
    spritePath = 'retro_images (1)/retro_pack.png';
    if ~isfile(spritePath)
        error('Cannot find retro_pack.png in retro_images folder!');
    end
    
    % Initialize game engine
    SPRITE_SIZE = 16;
    ZOOM = 3;
    game = simpleGameEngine(spritePath, SPRITE_SIZE, SPRITE_SIZE, ZOOM, [20, 20, 40]);
    
    % Sprite IDs
    FLOOR = 2;
    WALL = 17;
    PLAYER = 25;
    ENEMY = 219;
    
    % Letter sprites (A-Z) - using number/letter area of sprite sheet
    % Row 26-27 has letters, approximately sprites 800-850
    LETTERS = 800:825;  % 26 letters
    
    % Game state
    state = struct();
    state.score = 0;
    state.level = 1;
    state.lives = 3;
    state.gameOver = false;
    state.collectedLetters = '';
    state.timeLeft = 60;
    state.lastTime = tic;
    
    % Word lists by difficulty
    wordLists = {
        {'CAT', 'DOG', 'BAT', 'HAT', 'RAT'}, ...
        {'FISH', 'BIRD', 'FROG', 'BEAR', 'DEER'}, ...
        {'TIGER', 'EAGLE', 'SHARK', 'WHALE', 'SNAKE'}, ...
        {'DRAGON', 'WIZARD', 'CASTLE', 'KNIGHT', 'FOREST'}
    };
    
    fprintf('\n========================================\n');
    fprintf('        SPELLING QUEST\n');
    fprintf('========================================\n');
    fprintf('Collect letters to spell the target word!\n');
    fprintf('Arrow keys/WASD to move, Q to quit\n');
    fprintf('========================================\n\n');
    
    % Generate first level
    [map, playerPos, enemies, letterTiles, targetWord] = generateLevel(state.level, wordLists, FLOOR, WALL, ENEMY, LETTERS);
    state.targetWord = targetWord;
    state.collectedLetters = '';
    
    % Main game loop
    while ~state.gameOver
        % Update timer
        elapsed = toc(state.lastTime);
        if elapsed >= 1
            state.timeLeft = state.timeLeft - 1;
            state.lastTime = tic;
            if state.timeLeft <= 0
                state.lives = state.lives - 1;
                if state.lives <= 0
                    state.gameOver = true;
                    break;
                else
                    fprintf('Time up! Life lost. Lives remaining: %d\n', state.lives);
                    state.timeLeft = 60;
                    state.collectedLetters = '';
                    [map, playerPos, enemies, letterTiles, targetWord] = generateLevel(state.level, wordLists, FLOOR, WALL, ENEMY, LETTERS);
                    state.targetWord = targetWord;
                end
            end
        end
        
        % Render scene
        scene = renderScene(map, playerPos, enemies, letterTiles, PLAYER);
        drawScene(game, scene);
        
        % Display status
        hearts = repmat('♥ ', 1, state.lives);
        title(sprintf('Level %d | %s | Target: %s | Collected: %s | Time: %ds | Score: %d', ...
            state.level, hearts, state.targetWord, state.collectedLetters, state.timeLeft, state.score), ...
            'FontSize', 11, 'Color', 'white', 'FontWeight', 'bold');
        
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
        
        % Check bounds and walls
        if newPos(1) < 1 || newPos(1) > size(map, 1) || ...
           newPos(2) < 1 || newPos(2) > size(map, 2) || ...
           map(newPos(1), newPos(2)) == WALL
            continue;
        end
        
        % Check enemy collision
        if isEnemyAt(enemies, newPos)
            state.lives = state.lives - 1;
            if state.lives <= 0
                state.gameOver = true;
                break;
            else
                fprintf('Hit by enemy! Lives remaining: %d\n', state.lives);
                state.collectedLetters = '';
                state.timeLeft = 60;
                [map, playerPos, enemies, letterTiles, targetWord] = generateLevel(state.level, wordLists, FLOOR, WALL, ENEMY, LETTERS);
                state.targetWord = targetWord;
                continue;
            end
        end
        
        % Check letter collection
        [idx, letter] = findLetter(letterTiles, newPos);
        if idx > 0
            state.collectedLetters = [state.collectedLetters, letter];
            letterTiles(idx) = [];
            fprintf('Collected: %s\n', letter);
            
            % Check if word is complete
            if strcmp(state.collectedLetters, state.targetWord)
                state.score = state.score + 100 * state.level + state.timeLeft * 2;
                state.level = state.level + 1;
                fprintf('\n*** WORD COMPLETE! ***\n');
                fprintf('Moving to Level %d\n\n', state.level);
                state.collectedLetters = '';
                state.timeLeft = 60;
                [map, playerPos, enemies, letterTiles, targetWord] = generateLevel(state.level, wordLists, FLOOR, WALL, ENEMY, LETTERS);
                state.targetWord = targetWord;
                continue;
            end
        end
        
        % Move player
        playerPos = newPos;
        
        % Move enemies (simple chase AI)
        enemies = moveEnemies(enemies, playerPos, map, WALL);
    end
    
    % Game over screen
    scene = ones(12, 16) * FLOOR;
    drawScene(game, scene);
    title({sprintf('GAME OVER'), '', ...
           sprintf('Level Reached: %d', state.level), '', ...
           sprintf('Final Score: %d', state.score), '', ...
           'Press any key to exit'}, ...
           'FontSize', 16, 'FontWeight', 'bold', 'Color', 'red');
    getKeyboardInput(game);
end

%% Generate level
function [map, playerPos, enemies, letterTiles, targetWord] = generateLevel(level, wordLists, FLOOR, WALL, ENEMY, LETTERS)
    % Map size
    width = 20;
    height = 14;
    map = ones(height, width) * FLOOR;
    
    % Add border walls
    map(1, :) = WALL;
    map(height, :) = WALL;
    map(:, 1) = WALL;
    map(:, width) = WALL;
    
    % Add some random walls
    numWalls = 10 + level * 3;
    for i = 1:numWalls
        wx = randi([2, width-1]);
        wy = randi([2, height-1]);
        map(wy, wx) = WALL;
    end
    
    % Player start position
    playerPos = [2, 2];
    
    % Select target word
    listIdx = min(level, length(wordLists));
    wordList = wordLists{listIdx};
    targetWord = wordList{randi([1, length(wordList)])};
    
    % Place letter tiles for target word
    letterTiles = struct('pos', {}, 'letter', {}, 'sprite', {});
    for i = 1:length(targetWord)
        placed = false;
        attempts = 0;
        while ~placed && attempts < 100
            lx = randi([2, width-1]);
            ly = randi([2, height-1]);
            if map(ly, lx) == FLOOR && ~(ly == playerPos(1) && lx == playerPos(2))
                letterTiles(end+1).pos = [ly, lx]; %#ok<AGROW>
                letterTiles(end).letter = targetWord(i);
                % Map A-Z to sprite IDs
                letterIdx = double(targetWord(i)) - double('A') + 1;
                letterTiles(end).sprite = LETTERS(letterIdx);
                placed = true;
            end
            attempts = attempts + 1;
        end
    end
    
    % Place enemies
    numEnemies = 2 + floor(level / 2);
    enemies = struct('pos', {});
    for i = 1:numEnemies
        placed = false;
        attempts = 0;
        while ~placed && attempts < 100
            ex = randi([2, width-1]);
            ey = randi([2, height-1]);
            dist = abs(ey - playerPos(1)) + abs(ex - playerPos(2));
            if map(ey, ex) == FLOOR && dist > 5
                enemies(end+1).pos = [ey, ex]; %#ok<AGROW>
                placed = true;
            end
            attempts = attempts + 1;
        end
    end
end

%% Render scene
function scene = renderScene(map, playerPos, enemies, letterTiles, PLAYER)
    scene = map;
    
    % Draw letters
    for i = 1:length(letterTiles)
        scene(letterTiles(i).pos(1), letterTiles(i).pos(2)) = letterTiles(i).sprite;
    end
    
    % Draw enemies
    for i = 1:length(enemies)
        scene(enemies(i).pos(1), enemies(i).pos(2)) = 219;
    end
    
    % Draw player
    scene(playerPos(1), playerPos(2)) = PLAYER;
end

%% Move enemies
function enemies = moveEnemies(enemies, playerPos, map, WALL)
    for i = 1:length(enemies)
        % Simple chase: move toward player
        ePos = enemies(i).pos;
        
        % Choose direction
        if rand() < 0.7  % 70% chance to chase
            if abs(ePos(1) - playerPos(1)) > abs(ePos(2) - playerPos(2))
                % Move vertically
                if ePos(1) < playerPos(1)
                    newPos = [ePos(1) + 1, ePos(2)];
                else
                    newPos = [ePos(1) - 1, ePos(2)];
                end
            else
                % Move horizontally
                if ePos(2) < playerPos(2)
                    newPos = [ePos(1), ePos(2) + 1];
                else
                    newPos = [ePos(1), ePos(2) - 1];
                end
            end
        else
            % Random move
            dir = randi([1, 4]);
            switch dir
                case 1, newPos = [ePos(1) - 1, ePos(2)];
                case 2, newPos = [ePos(1) + 1, ePos(2)];
                case 3, newPos = [ePos(1), ePos(2) - 1];
                case 4, newPos = [ePos(1), ePos(2) + 1];
            end
        end
        
        % Check if valid move
        if newPos(1) >= 1 && newPos(1) <= size(map, 1) && ...
           newPos(2) >= 1 && newPos(2) <= size(map, 2) && ...
           map(newPos(1), newPos(2)) ~= WALL
            enemies(i).pos = newPos;
        end
    end
end

%% Helper functions
function result = isEnemyAt(enemies, pos)
    result = false;
    for i = 1:length(enemies)
        if isequal(enemies(i).pos, pos)
            result = true;
            return;
        end
    end
end

function [idx, letter] = findLetter(letterTiles, pos)
    idx = 0;
    letter = '';
    for i = 1:length(letterTiles)
        if isequal(letterTiles(i).pos, pos)
            idx = i;
            letter = letterTiles(i).letter;
            return;
        end
    end
end
