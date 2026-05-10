% MathDungeon.m
% A roguelike math game using simpleGameEngine
% Solve math problems to defeat enemies and descend the dungeon!

function MathDungeon()
    clc;
    
    % Show title screen
    showTitleScreen();
    
    % Use the retro sprite pack
    spritePath = 'retro_images (1)/retro_pack.png';
    if ~isfile(spritePath)
        error('Cannot find retro_pack.png in retro_images folder!');
    end
    
    % Initialize game engine with retro pack (16x16 sprites, 1px gap)
    SPRITE_SIZE = 16;
    ZOOM = 2;  % Smaller zoom for bigger map view
    game = simpleGameEngine(spritePath, SPRITE_SIZE, SPRITE_SIZE, ZOOM, [15, 10, 20]);
    
    % Sprite IDs from retro_pack.png
    
    % Dungeon terrain
    FLOOR = 2;         % Floor
    WALL = 17;         % Wall
    EXIT = 291;        % Open doorway to next floor
    
    % Player
    PLAYER = 25;       % Main character
    
    % Enemies
    SLIME = 26;        % Enemy
    SKELETON = 222;    % Skeleton enemy
    GHOST = 219;       % Ghost enemy
    
    % Items
    GOLD = 721;        % Gold coin
    POTION = 728;      % Red heart health pickup
    CHEST = 56;        % Chest
    KEY = 754;         % Key sprite
    SWORD = 721;       % Sword (use gold for now)
    HEART = 728;       % Red heart
    LOCKED_EXIT = 289; % Locked door sprite
    
    % UI elements  
    QUESTION = 17;     % Use wall sprite for battle border
    
    % Game state
    state = struct();
    state.floor = 1;
    state.hp = 3;
    state.maxHp = 3;
    state.score = 0;
    state.gameOver = false;
    state.won = false;
    state.difficulty = 1;  % Affects math problem difficulty
    state.hasKey = false;  % Player needs key to unlock exit
    
    % Analytics tracking (for extra credit!)
    state.correctAnswers = [];   % Track each correct answer
    state.wrongAnswers = [];     % Track each wrong answer
    state.answerTimes = [];      % Track time per answer
    state.totalBattles = 0;
    state.enemiesDefeated = 0;
    
    % Map dimensions - bigger dungeon!
    MAP_WIDTH = 24;
    MAP_HEIGHT = 16;
    
    % Generate first level (pass sprite IDs)
    sprites = struct('FLOOR', FLOOR, 'WALL', WALL, 'EXIT', EXIT, 'LOCKED_EXIT', LOCKED_EXIT, ...
                     'GOLD', GOLD, 'POTION', POTION, 'CHEST', CHEST, 'SWORD', SWORD, 'KEY', KEY, ...
                     'SLIME', SLIME, 'SKELETON', SKELETON, 'GHOST', GHOST);
    [map, playerPos, enemies, items, keyEnemyIdx] = generateLevel(MAP_WIDTH, MAP_HEIGHT, state.floor, sprites);
    
    % Main game loop
    fprintf('\n========================================\n');
    fprintf('          MATH DUNGEON\n');
    fprintf('========================================\n');
    fprintf('CONTROLS: Arrow keys/WASD to move, Q to quit\n');
    fprintf('BATTLES: Press 1, 2, 3, or 4 to answer!\n');
    fprintf('========================================\n\n');
    
    while ~state.gameOver
        % Draw the scene
        scene = renderScene(map, playerPos, enemies, items, PLAYER, state.hasKey, LOCKED_EXIT, EXIT);
        drawScene(game, scene);
        
        % Display status with hearts for HP and key status
        hearts = repmat('♥ ', 1, state.hp);
        emptyHearts = repmat('♡ ', 1, state.maxHp - state.hp);
        keyStatus = '';
        if state.hasKey
            keyStatus = ' | 🔑 KEY';
        else
            keyStatus = ' | 🔒 LOCKED';
        end
        title(sprintf('Floor %d  |  %s%s |  Score: %d%s', state.floor, hearts, emptyHearts, state.score, keyStatus), ...
              'FontSize', 12, 'Color', 'white');
        
        % Get input
        key = getKeyboardInput(game);
        
        % Calculate new position
        newPos = playerPos;
        switch key
            case {'uparrow', 'w'}
                newPos(1) = newPos(1) - 1;
            case {'downarrow', 's'}
                newPos(1) = newPos(1) + 1;
            case {'leftarrow', 'a'}
                newPos(2) = newPos(2) - 1;
            case {'rightarrow', 'd'}
                newPos(2) = newPos(2) + 1;
            case 'q'
                state.gameOver = true;
                fprintf('Thanks for playing!\n');
                continue;
            otherwise
                continue;  % Invalid key, skip
        end
        
        % Check bounds and walls
        if newPos(1) < 1 || newPos(1) > MAP_HEIGHT || ...
           newPos(2) < 1 || newPos(2) > MAP_WIDTH || ...
           map(newPos(1), newPos(2)) == WALL
            continue;  % Can't move there
        end
        
        % Check for enemy collision
        enemyIdx = findEnemy(enemies, newPos);
        if enemyIdx > 0
            % Math battle!
            [victory, state] = mathBattle(state, game, scene, QUESTION, FLOOR);
            if victory
                state.enemiesDefeated = state.enemiesDefeated + 1;
                % Check if this was the key enemy
                if enemyIdx == keyEnemyIdx
                    state.hasKey = true;
                    fprintf('\n🔑 You found the KEY! The exit is now unlocked!\n');
                end
                enemies(enemyIdx) = [];  % Remove defeated enemy
                % Update keyEnemyIdx if we removed an enemy before it
                if enemyIdx < keyEnemyIdx
                    keyEnemyIdx = keyEnemyIdx - 1;
                elseif enemyIdx == keyEnemyIdx
                    keyEnemyIdx = 0;  % Key enemy defeated
                end
                state.score = state.score + 10 * state.floor;
            else
                state.hp = state.hp - 1;
                if state.hp <= 0
                    state.gameOver = true;
                    fprintf('\n=== GAME OVER ===\n');
                    fprintf('Defeated on floor %d | Final Score: %d\n', state.floor, state.score);
                    continue;
                end
            end
        else
            % Move player
            playerPos = newPos;
        end
        
        % Check for item pickup (no console output - score updates in title)
        [itemIdx, itemType] = findItem(items, playerPos);
        if itemIdx > 0
            switch itemType
                case GOLD
                    state.score = state.score + 5;
                case POTION
                    state.hp = min(state.hp + 1, state.maxHp);
                case CHEST
                    state.score = state.score + 15 + state.floor * 5;
                case SWORD
                    state.score = state.score + 20;
            end
            items(itemIdx) = [];
        end
        
        % Check for exit (either locked or unlocked)
        exitTile = map(playerPos(1), playerPos(2));
        if exitTile == EXIT || exitTile == LOCKED_EXIT
            if state.hasKey
                state.floor = state.floor + 1;
                state.difficulty = state.difficulty + 0.5;
                state.hasKey = false;  % Reset key for next floor
                fprintf('\n--- Descending to Floor %d ---\n', state.floor);
                
                % Endless mode - keep going forever, problems get harder
                [map, playerPos, enemies, items, keyEnemyIdx] = generateLevel(MAP_WIDTH, MAP_HEIGHT, state.floor, sprites);
            else
                fprintf('\n🔒 The exit is LOCKED! Defeat the enemy with the key!\n');
            end
        end
    end
    
    % Game Over screen with stats
    scene = ones(MAP_HEIGHT, MAP_WIDTH) * FLOOR;
    drawScene(game, scene);
    
    % Calculate accuracy
    totalCorrect = length(state.correctAnswers);
    totalWrong = length(state.wrongAnswers);
    if state.totalBattles > 0
        accuracy = (totalCorrect / state.totalBattles) * 100;
    else
        accuracy = 0;
    end
    
    title({'GAME OVER', '', ...
           sprintf('Floor: %d | Score: %d', state.floor, state.score), ...
           sprintf('Enemies Defeated: %d', state.enemiesDefeated), ...
           sprintf('Accuracy: %.1f%% (%d/%d)', accuracy, totalCorrect, state.totalBattles), '', ...
           'Press any key for stats'}, ...
           'FontSize', 14, 'FontWeight', 'bold', 'Color', 'red');
    
    getKeyboardInput(game);
    
    % Save high score and show stats plot
    saveHighScore(state);
    showStatsPlot(state);
end

%% Generate a dungeon level - improved room-based design
function [map, playerPos, enemies, items, keyEnemyIdx] = generateLevel(width, height, floorNum, sprites)
    FLOOR = sprites.FLOOR;
    WALL = sprites.WALL;
    EXIT = sprites.EXIT;
    LOCKED_EXIT = sprites.LOCKED_EXIT;
    GOLD = sprites.GOLD;
    POTION = sprites.POTION;
    CHEST = sprites.CHEST;
    SWORD = sprites.SWORD;
    KEY = sprites.KEY;
    SLIME = sprites.SLIME;
    SKELETON = sprites.SKELETON;
    GHOST = sprites.GHOST;
    
    % Start with all walls
    map = ones(height, width) * WALL;
    
    % Create multiple distinct rooms connected by corridors
    numRooms = 4 + floor(floorNum / 2);
    rooms = [];
    
    % Room 1: Player spawn room (center-left)
    r1 = struct('x', 3, 'y', ceil(height/2)-2, 'w', 4, 'h', 4);
    rooms = [rooms, r1];
    
    % Generate additional rooms
    for i = 2:numRooms
        placed = false;
        attempts = 0;
        while ~placed && attempts < 50
            rw = randi([3, 5]);
            rh = randi([3, 4]);
            rx = randi([2, width - rw - 1]);
            ry = randi([2, height - rh - 1]);
            
            % Check no overlap with existing rooms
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
    
    % Carve out rooms
    for i = 1:length(rooms)
        r = rooms(i);
        for y = r.y:(r.y + r.h - 1)
            for x = r.x:(r.x + r.w - 1)
                if y >= 2 && y <= height-1 && x >= 2 && x <= width-1
                    map(y, x) = FLOOR;
                end
            end
        end
    end
    
    % Connect rooms with corridors (L-shaped)
    for i = 2:length(rooms)
        % Connect room i to room i-1
        r1 = rooms(i-1);
        r2 = rooms(i);
        
        % Center points of each room
        c1x = r1.x + floor(r1.w/2);
        c1y = r1.y + floor(r1.h/2);
        c2x = r2.x + floor(r2.w/2);
        c2y = r2.y + floor(r2.h/2);
        
        % Horizontal then vertical corridor
        for x = min(c1x, c2x):max(c1x, c2x)
            if c1y >= 2 && c1y <= height-1 && x >= 2 && x <= width-1
                map(c1y, x) = FLOOR;
            end
        end
        for y = min(c1y, c2y):max(c1y, c2y)
            if y >= 2 && y <= height-1 && c2x >= 2 && c2x <= width-1
                map(y, c2x) = FLOOR;
            end
        end
    end
    
    % Ensure border is solid walls
    map(1, :) = WALL;
    map(height, :) = WALL;
    map(:, 1) = WALL;
    map(:, width) = WALL;
    
    % Place player in first room
    playerPos = [rooms(1).y + floor(rooms(1).h/2), rooms(1).x + floor(rooms(1).w/2)];
    
    % Place exit in last room (locked initially)
    lastRoom = rooms(end);
    exitY = lastRoom.y + floor(lastRoom.h/2);
    exitX = lastRoom.x + floor(lastRoom.w/2);
    map(exitY, exitX) = LOCKED_EXIT;  % Start locked
    
    % Place enemies in middle rooms
    numEnemies = 2 + floorNum;
    enemies = struct('pos', {}, 'type', {});
    enemyTypes = [SLIME, SKELETON, GHOST];
    
    for i = 1:numEnemies
        placed = false;
        attempts = 0;
        while ~placed && attempts < 100
            % Pick a random room (not first or last)
            if length(rooms) > 2
                roomIdx = randi([2, length(rooms)-1]);
            else
                roomIdx = randi([1, length(rooms)]);
            end
            r = rooms(roomIdx);
            
            er = r.y + randi([0, r.h-1]);
            ec = r.x + randi([0, r.w-1]);
            
            dist = abs(er - playerPos(1)) + abs(ec - playerPos(2));
            if er >= 2 && er <= height-1 && ec >= 2 && ec <= width-1 && ...
               map(er, ec) == FLOOR && dist > 3 && ~isEnemyAt(enemies, [er, ec])
                enemies(end+1).pos = [er, ec]; %#ok<AGROW>
                maxTypeIdx = min(length(enemyTypes), max(1, floorNum));
                enemies(end).type = enemyTypes(randi([1, maxTypeIdx]));
                placed = true;
            end
            attempts = attempts + 1;
        end
    end
    
    % Pick one random enemy to hold the key
    if ~isempty(enemies)
        keyEnemyIdx = randi([1, length(enemies)]);
        fprintf('Enemy #%d has the key!\n', keyEnemyIdx);
    else
        keyEnemyIdx = 0;  % No enemies, no key needed
    end
    
    % Place items scattered in rooms
    numItems = 3 + floorNum;
    items = struct('pos', {}, 'type', {});
    
    for i = 1:numItems
        placed = false;
        attempts = 0;
        while ~placed && attempts < 100
            roomIdx = randi([1, length(rooms)]);
            r = rooms(roomIdx);
            
            ir = r.y + randi([0, r.h-1]);
            ic = r.x + randi([0, r.w-1]);
            
            if ir >= 2 && ir <= height-1 && ic >= 2 && ic <= width-1 && ...
               map(ir, ic) == FLOOR && ~isEnemyAt(enemies, [ir, ic]) && ...
               ~(ir == playerPos(1) && ic == playerPos(2)) && ~isItemAt(items, [ir, ic])
                items(end+1).pos = [ir, ic]; %#ok<AGROW>
                
                roll = rand();
                if roll < 0.5
                    items(end).type = GOLD;
                elseif roll < 0.75
                    items(end).type = POTION;
                elseif roll < 0.9
                    items(end).type = CHEST;
                else
                    items(end).type = SWORD;
                end
                placed = true;
            end
            attempts = attempts + 1;
        end
    end
end

%% Render the scene
function scene = renderScene(map, playerPos, enemies, items, PLAYER, hasKey, LOCKED_EXIT, EXIT)
    scene = map;
    
    % If player has key, unlock the exit (change LOCKED_EXIT to EXIT)
    if hasKey
        scene(scene == LOCKED_EXIT) = EXIT;  % Change locked door to open door
    end
    
    % Draw items
    for i = 1:length(items)
        scene(items(i).pos(1), items(i).pos(2)) = items(i).type;
    end
    
    % Draw enemies with their specific types
    for i = 1:length(enemies)
        scene(enemies(i).pos(1), enemies(i).pos(2)) = enemies(i).type;
    end
    
    % Draw player on top
    scene(playerPos(1), playerPos(2)) = PLAYER;
end

%% Math battle system - clean multiple choice!
function [victory, state] = mathBattle(state, game, scene, QUESTION, FLOOR)
    
    % Difficulty increases with floor - endless mode scaling
    % Floor 1-3: Addition/Subtraction
    % Floor 4-6: Add Multiplication
    % Floor 7+: Add Division, multi-step problems
    
    if state.floor <= 3
        problemType = randi([1, 2]);  % Addition or Subtraction
    elseif state.floor <= 6
        problemType = randi([1, 3]);  % Add Multiplication
    else
        problemType = randi([1, 4]);  % Add Division
    end
    
    switch problemType
        case 1  % Addition - scales with floor
            maxNum = 10 + (state.floor * 5);
            a = randi([1, maxNum]);
            b = randi([1, maxNum]);
            problem = sprintf('%d + %d', a, b);
            answer = a + b;
            
        case 2  % Subtraction - scales with floor
            maxNum = 10 + (state.floor * 5);
            a = randi([1, maxNum]);
            b = randi([1, a]);
            problem = sprintf('%d - %d', a, b);
            answer = a - b;
            
        case 3  % Multiplication - scales with floor
            maxA = 5 + state.floor;
            maxB = 5 + state.floor;
            a = randi([2, maxA]);
            b = randi([2, maxB]);
            problem = sprintf('%d x %d', a, b);
            answer = a * b;
            
        case 4  % Division - harder floors only
            b = randi([2, 5 + floor(state.floor/2)]);
            answer = randi([2, 10 + state.floor]);
            a = answer * b;
            problem = sprintf('%d ÷ %d', a, b);
    end
    
    % Multi-step problems for very high floors
    if state.floor >= 10 && rand() < 0.4
        c = randi([1, 20]);
        if rand() < 0.5
            oldAnswer = answer;
            answer = answer + c;
            problem = sprintf('(%s) + %d', problem, c);
        else
            oldAnswer = answer;
            answer = answer - c;
            problem = sprintf('(%s) - %d', problem, c);
        end
    end
    
    % Generate 4 multiple choice options
    choices = zeros(1, 4);
    correctPos = randi([1, 4]);
    choices(correctPos) = answer;
    
    % Fill wrong answers
    for i = 1:4
        if i ~= correctPos
            offset = randi([-10, 10]);
            if offset == 0, offset = randi([1, 5]); end
            wrongAnswer = answer + offset;
            while ismember(wrongAnswer, choices) || wrongAnswer < 0
                offset = randi([-15, 15]);
                if offset == 0, offset = 1; end
                wrongAnswer = answer + offset;
            end
            choices(i) = wrongAnswer;
        end
    end
    
    % Create clean battle screen
    [sceneH, sceneW] = size(scene);
    battleScene = ones(sceneH, sceneW) * FLOOR;  % Clear background
    
    % Draw a border
    battleScene(1, :) = QUESTION;
    battleScene(sceneH, :) = QUESTION;
    battleScene(:, 1) = QUESTION;
    battleScene(:, sceneW) = QUESTION;
    
    % Show battle screen
    drawScene(game, battleScene);
    
    % Display problem clearly
    title({...
        'MATH BATTLE!', ...
        '', ...
        sprintf('%s = ?', problem), ...
        '', ...
        sprintf('[1] %d     [2] %d     [3] %d     [4] %d', choices(1), choices(2), choices(3), choices(4)), ...
        '', ...
        'Press 1, 2, 3, or 4'}, ...
        'FontSize', 16, 'FontWeight', 'bold', 'Color', 'white');
    
    % Start timer for answer tracking
    tic;
    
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
    
    % Record answer time
    answerTime = toc;
    state.answerTimes = [state.answerTimes, answerTime];
    state.totalBattles = state.totalBattles + 1;
    
    % Check answer
    userAnswer = choices(selectedChoice);
    victory = (userAnswer == answer);
    
    % Track correct/wrong answers
    if victory
        state.correctAnswers = [state.correctAnswers, answer];
    else
        state.wrongAnswers = [state.wrongAnswers, answer];
    end
    
    % Show result
    drawScene(game, battleScene);
    if victory
        title({'CORRECT!', '', 'Enemy defeated!', sprintf('Time: %.1fs', answerTime)}, ...
            'FontSize', 24, 'FontWeight', 'bold', 'Color', 'green');
    else
        title({'WRONG!', '', sprintf('Answer was %d', answer)}, ...
            'FontSize', 24, 'FontWeight', 'bold', 'Color', 'red');
    end
    
    pause(1.2);
end

%% Show sprite legend screen
function showSpriteLegend(game, FLOOR, WALL, EXIT, PLAYER, SLIME, SKELETON, GHOST, GOLD, POTION, CHEST)
    % Show current sprites AND a range to help find correct ones
    % 12 rows x 16 columns
    legendScene = ones(12, 16) * FLOOR;
    
    % Row 2: Current terrain sprites
    legendScene(2, 2) = FLOOR;
    legendScene(2, 4) = WALL;
    legendScene(2, 6) = EXIT;
    
    % Row 4: Current characters
    legendScene(4, 2) = PLAYER;
    legendScene(4, 4) = SLIME;
    legendScene(4, 6) = SKELETON;
    legendScene(4, 8) = GHOST;
    
    % Row 6: Current items
    legendScene(6, 2) = GOLD;
    legendScene(6, 4) = POTION;
    legendScene(6, 6) = CHEST;
    
    % Row 8-10: Show sprites 97-138 to find gold coin
    idx = 97;
    for r = 8:10
        for c = 2:15
            legendScene(r, c) = idx;
            idx = idx + 1;
        end
    end
    
    % Border
    legendScene(1, :) = WALL;
    legendScene(12, :) = WALL;
    legendScene(:, 1) = WALL;
    legendScene(:, 16) = WALL;
    
    % Draw the legend
    drawScene(game, legendScene);
    
    % Title with sprite info
    title({...
        'SPRITE LEGEND - Press any key to start', ...
        sprintf('Current: FLOOR=%d WALL=%d EXIT=%d PLAYER=%d', FLOOR, WALL, EXIT, PLAYER), ...
        sprintf('Current: GOLD=%d POTION=%d CHEST=%d', GOLD, POTION, CHEST), ...
        'Bottom rows show sprites 97-138 - find the gold coin!'}, ...
        'FontSize', 10, 'FontWeight', 'bold', 'Color', 'white');
    
    % Print sprite IDs to command window
    fprintf('\nSprite IDs shown in bottom rows:\n');
    idx = 97;
    for r = 8:10
        fprintf('Row %d: ', r);
        for c = 2:15
            fprintf('%d ', idx);
            idx = idx + 1;
        end
        fprintf('\n');
    end
    
    % Wait for key press
    getKeyboardInput(game);
end

%% Helper functions
function idx = findEnemy(enemies, pos)
    idx = 0;
    for i = 1:length(enemies)
        if isequal(enemies(i).pos, pos)
            idx = i;
            return;
        end
    end
end

function result = isEnemyAt(enemies, pos)
    result = findEnemy(enemies, pos) > 0;
end

function [idx, itemType] = findItem(items, pos)
    idx = 0;
    itemType = 0;
    for i = 1:length(items)
        if isequal(items(i).pos, pos)
            idx = i;
            itemType = items(i).type;
            return;
        end
    end
end

function result = isItemAt(items, pos)
    result = findItem(items, pos) > 0;
end

function showTitleScreen()
    % Display the title screen image
    if ~isfile('TitleScreen.png')
        return;  % Skip if no title screen
    end
    
    titleImg = imread('TitleScreen.png');
    
    fig = figure('Name', 'Math Dungeon', 'NumberTitle', 'off', ...
                 'MenuBar', 'none', 'ToolBar', 'none', 'Color', [0.1 0.1 0.15]);
    
    imshow(titleImg);
    
    % Show high scores if they exist
    highScores = loadHighScores();
    if ~isempty(highScores)
        scoreText = sprintf('High Score: %d (Floor %d)', highScores(1).score, highScores(1).floor);
    else
        scoreText = 'No high scores yet!';
    end
    
    title({'', scoreText, '', 'Press any key to start'}, ...
          'FontSize', 14, 'FontWeight', 'bold', 'Color', 'yellow');
    
    % Wait for key press
    waitforbuttonpress;
    close(fig);
end

function saveHighScore(state)
    % Save high score to .mat file
    highScores = loadHighScores();
    
    newScore = struct('score', state.score, 'floor', state.floor, ...
                      'accuracy', length(state.correctAnswers) / max(1, state.totalBattles) * 100, ...
                      'date', datestr(now, 'yyyy-mm-dd HH:MM'));
    
    highScores = [highScores, newScore];
    
    % Sort by score (descending) and keep top 10
    [~, idx] = sort([highScores.score], 'descend');
    highScores = highScores(idx);
    if length(highScores) > 10
        highScores = highScores(1:10);
    end
    
    % Save to file
    save('MathDungeon_HighScores.mat', 'highScores');
    fprintf('\n📊 High score saved!\n');
    
    % Print leaderboard
    fprintf('\n=== HIGH SCORES ===\n');
    for i = 1:min(5, length(highScores))
        fprintf('%d. Score: %d | Floor: %d | Accuracy: %.0f%%\n', ...
                i, highScores(i).score, highScores(i).floor, highScores(i).accuracy);
    end
end

function highScores = loadHighScores()
    % Load high scores from .mat file
    if isfile('MathDungeon_HighScores.mat')
        data = load('MathDungeon_HighScores.mat', 'highScores');
        highScores = data.highScores;
    else
        highScores = [];
    end
end

function showStatsPlot(state)
    % Show performance stats plot
    if state.totalBattles == 0
        return;  % No battles to show
    end
    
    fig = figure('Name', 'Game Statistics', 'NumberTitle', 'off', ...
                 'Position', [100, 100, 800, 600], 'Color', [0.15 0.15 0.2]);
    
    % Plot 1: Answer times over battles
    subplot(2, 2, 1);
    if ~isempty(state.answerTimes)
        bar(state.answerTimes, 'FaceColor', [0.3 0.7 0.9]);
        xlabel('Battle #', 'Color', 'white');
        ylabel('Time (seconds)', 'Color', 'white');
        title('Answer Time per Battle', 'Color', 'white', 'FontSize', 12);
        set(gca, 'Color', [0.2 0.2 0.25], 'XColor', 'white', 'YColor', 'white');
    end
    
    % Plot 2: Correct vs Wrong pie chart
    subplot(2, 2, 2);
    correct = length(state.correctAnswers);
    wrong = length(state.wrongAnswers);
    if correct + wrong > 0
        pie([correct, wrong], {'Correct', 'Wrong'});
        title(sprintf('Accuracy: %.1f%%', correct/(correct+wrong)*100), ...
              'Color', 'white', 'FontSize', 12);
        colormap([0.3 0.8 0.3; 0.9 0.3 0.3]);
    end
    
    % Plot 3: Average time trend (moving average)
    subplot(2, 2, 3);
    if length(state.answerTimes) >= 3
        windowSize = min(3, length(state.answerTimes));
        movAvg = movmean(state.answerTimes, windowSize);
        plot(movAvg, 'LineWidth', 2, 'Color', [0.9 0.6 0.2]);
        xlabel('Battle #', 'Color', 'white');
        ylabel('Avg Time (s)', 'Color', 'white');
        title('Answer Speed Trend', 'Color', 'white', 'FontSize', 12);
        set(gca, 'Color', [0.2 0.2 0.25], 'XColor', 'white', 'YColor', 'white');
    else
        text(0.5, 0.5, 'Need more battles for trend', ...
             'HorizontalAlignment', 'center', 'Color', 'white', 'FontSize', 12);
        axis off;
    end
    
    % Plot 4: Summary stats text
    subplot(2, 2, 4);
    axis off;
    summaryText = {
        sprintf('GAME SUMMARY')
        sprintf('')
        sprintf('Floor Reached: %d', state.floor)
        sprintf('Final Score: %d', state.score)
        sprintf('Enemies Defeated: %d', state.enemiesDefeated)
        sprintf('Total Battles: %d', state.totalBattles)
        sprintf('Correct Answers: %d', correct)
        sprintf('Wrong Answers: %d', wrong)
        sprintf('Avg Answer Time: %.2fs', mean(state.answerTimes))
        sprintf('Fastest Answer: %.2fs', min(state.answerTimes))
    };
    text(0.1, 0.9, summaryText, 'FontSize', 11, 'Color', 'white', ...
         'VerticalAlignment', 'top', 'FontName', 'FixedWidth');
    
    sgtitle('Math Dungeon - Performance Report', 'Color', 'white', 'FontSize', 14, 'FontWeight', 'bold');
    
    fprintf('\nClose the stats window to exit.\n');
    uiwait(fig);
end
