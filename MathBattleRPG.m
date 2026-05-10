% MathBattleRPG.m
% A dungeon-crawling math RPG with element system, exploration, and battles
% Uses MathRogueSheetRevised.png for ALL sprites
% Based on MathDungeon with enhanced RPG mechanics and ElementSystem integration

function MathBattleRPG()
    clc;
    clear;
  
    % Sheet is 11 columns wide, 16x16 sprites, no gaps
    
    spriteSheet = 'MathRogue.png';
    
    % Check for sprite sheet
    if ~isfile(spriteSheet)
        error('Cannot find MathRogue.png!');
    end
    
    % Create single game engine
    SPRITE_SIZE = 16;
    ZOOM = 2;
    BG_COLOR = [15, 15, 25];
    NUM_COLS = 10;  % Sheet is 10 columns wide (10x10 grid)
    
    game = simpleGameEngine(spriteSheet, SPRITE_SIZE, SPRITE_SIZE, ZOOM, BG_COLOR);
 
    sprites = struct();
    
    % === ELEMENTS ===
    sprites.FIRE = 4;           % Fire orb
    sprites.EARTH = 93;         % Earth orb
    sprites.LIGHTNING = 92;     % Lightning orb
    sprites.WIND = 94;          % Wind orb
    sprites.NEUTRAL = 1;       % Neutral orb
    % Element array for display above heads (index 1=Fire, 2=Earth, 3=Lightning, 4=Wind, 5=Neutral)
    sprites.ELEMENTS = [sprites.FIRE, sprites.EARTH, sprites.LIGHTNING, sprites.WIND, sprites.NEUTRAL];
    
    % === PLAYER CHARACTER ===
    sprites.PLAYER = 70;        % Dungeon sprite
    sprites.PLAYER_BATTLE = 66; % Battle sprite
    
    % === ENEMIES ===
    sprites.TREE = 51;          % Tree enemy - Earth element
    sprites.BIRD = 52;          % Bird enemy - Wind element
    sprites.KNIGHT = 53;        % Fallen Knight - Neutral element
    sprites.GHOST = 54;         % Lightning Ghost - Lightning element
    sprites.ENEMY_HIDDEN = 98;  % Mystery enemy placeholder (hides true identity)
    
    % === BOSSES (every 5 floors) ===
    sprites.BOSS_EARTHWORM = 71;    % Floor 5 boss - Earth element
    sprites.BOSS_BIRD = 72;         % Floor 10 boss - Wind element
    sprites.BOSS_SNAKE = 73;        % Floor 15 boss - Lightning element
    sprites.BOSS_FLAME = 74;        % Floor 20 boss - Fire element
    sprites.BOSS_FINAL = 84;        % Floor 25 boss - Final boss (dungeon sprite)
    
    % === FINAL BOSS (4 tiles - 2x2) ===
    sprites.FINAL_TL = 75;          % Top-left of final boss
    sprites.FINAL_TR = 76;          % Top-right of final boss
    sprites.FINAL_BL = 85;          % Bottom-left of final boss
    sprites.FINAL_BR = 86;          % Bottom-right of final boss
    
    % === DUNGEON TERRAIN ===
    % Using gray tiles from row 4 (IDs 34-44)
    sprites.WALL = 95;          % Gray tile for walls
    sprites.FLOOR = 96;         % Gray tile for floor
    sprites.EXIT = 83;          % Unlocked exit tile
    sprites.LOCKED_EXIT = 82;   % Locked exit tile
    
    % === BORDER SPRITES ===
    % Using gray tiles from row 4 for borders
    sprites.BORDER_TL = 79;     % Row 4, Col 1
    sprites.BORDER_TR = 80;     % Row 4, Col 2
    sprites.BORDER_BL = 89;     % Row 4, Col 3
    sprites.BORDER_BR = 90;     % Row 4, Col 4
    sprites.BORDER = 99;        % Default border tile
    
    % === ITEMS ===
    sprites.GOLD = 97;          % Row 8, Col 1 - Star/coin
    sprites.POTION = 68;        % Row 8, Col 2
    sprites.CHEST = 81;         % Row 8, Col 3
    sprites.KEY = 79;           % Row 8, Col 2 - Key
    sprites.SWORD = 1;          % Row 8, Col 4
    sprites.MANA = 77;           % Mana potion
    sprites.FAIRY = 67;         % Fairy - full heal item
    
    % === ATTACK SPRITES (for animations) ===
    sprites.ATTACK_FIRE = 62;           % Fire attack projectile
    sprites.ATTACK_EARTH_PLAYER = 59;   % Earth attack (player)
    sprites.ATTACK_EARTH_ENEMY = 60;    % Earth attack (enemy)
    sprites.ATTACK_LIGHTNING = 65;      % Lightning attack
    sprites.ATTACK_WIND = 61;           % Wind attack
    sprites.ATTACK_NEUTRAL_PLAYER = 63; % Neutral attack (player)
    sprites.ATTACK_NEUTRAL_ENEMY = 64;  % Neutral attack (enemy)

    % === HEALTH BAR SPRITES ===
    sprites.HP = [22, 35, 21];
    sprites.ENEMY_HP = [22, 35, 21];
    
    % === UI ELEMENTS ===
    sprites.HEART = 1;          % Red orb for HP
    sprites.QUESTION = 38;      % Gray tile for battle border
    
    % Map dimensions
    MAP_WIDTH = 20;
    MAP_HEIGHT = 14;
    
    showTitleScreen();
  
    state = struct();
    
    % Core stats
    state.hp = 100;
    state.maxHp = 100;
    state.mp = 50;
    state.maxMp = 50;
    state.attack = 15;
    state.defense = 5;
    
    % Progression
    state.level = 1;
    state.exp = 0;
    state.expToLevel = 100;
    state.floor = 1;
    
    % Inventory
    state.potions = 3;
    state.manaPotions = 2;
    state.fairies = 1;      % Fairy - full heal item!
    state.gold = 0;
    state.keys = 0;
    
    % Combat stats
    state.streak = 0;
    state.maxStreak = 0;
    state.enemiesDefeated = 0;
    state.bossesDefeated = 0;
    
    % Game state
    state.score = 0;
    state.gameOver = false;
    state.hasKey = false;
    state.playerElement = 5;  % Start with Neutral, can change in battle
    
    % Show controls
    showControls(game, sprites, MAP_WIDTH, MAP_HEIGHT);
    
    % Print starting stats
    elemName = ElementSystem('getName', state.playerElement);
    fprintf('\n');
    fprintf('╔══════════════════════════════════════╗\n');
    fprintf('║         MATH BATTLE RPG              ║\n');
    fprintf('╠══════════════════════════════════════╣\n');
    fprintf('║  Element: %-26s ║\n', elemName);
    fprintf('║  HP: %d/%d  |  MP: %d/%d            ║\n', state.hp, state.maxHp, state.mp, state.maxMp);
    fprintf('║  ATK: %-4d |  DEF: %-4d             ║\n', state.attack, state.defense);
    fprintf('║  Potions: %d  |  Mana Potions: %d     ║\n', state.potions, state.manaPotions);
    fprintf('╚══════════════════════════════════════╝\n\n');
    
 
    [map, playerPos, enemies, items, keyEnemyIdx] = generateDungeon(MAP_WIDTH, MAP_HEIGHT, state.floor, sprites);
    
   
    while ~state.gameOver
        % Render the dungeon
        scene = renderDungeon(map, playerPos, enemies, items, sprites, state);
        drawScene(game, scene);
        
        % Display status
        elemName = ElementSystem('getName', state.playerElement);
        keyStatus = '';
        if state.hasKey
            keyStatus = ' [KEY]';
        end
        title(sprintf('Floor %d | HP: %d/%d | MP: %d | %s%s | Score: %d', ...
              state.floor, state.hp, state.maxHp, state.mp, elemName, keyStatus, state.score), ...
              'FontSize', 11, 'Color', 'white');
        
        % Get player input
        key = getKeyboardInput(game);
        
        % Calculate new position
        newPos = playerPos;
        switch key
            case {'uparrow', 'w'}, newPos(1) = newPos(1) - 1;
            case {'downarrow', 's'}, newPos(1) = newPos(1) + 1;
            case {'leftarrow', 'a'}, newPos(2) = newPos(2) - 1;
            case {'rightarrow', 'd'}, newPos(2) = newPos(2) + 1;
            case 'p'  % Use potion
                if state.potions > 0 && state.hp < state.maxHp
                    state.potions = state.potions - 1;
                    healAmt = 30 + state.level * 5;
                    state.hp = min(state.hp + healAmt, state.maxHp);
                    fprintf('Used potion! HP: %d/%d\n', state.hp, state.maxHp);
                end
                continue;
            case 'm'  % Use mana potion
                if state.manaPotions > 0 && state.mp < state.maxMp
                    state.manaPotions = state.manaPotions - 1;
                    state.mp = min(state.mp + 25, state.maxMp);
                    fprintf('Used mana potion! MP: %d/%d\n', state.mp, state.maxMp);
                end
                continue;
            case 'q'
                state.gameOver = true;
                fprintf('Thanks for playing!\n');
                continue;
            otherwise
                continue;
        end
        
        % Check bounds and walls
        if newPos(1) < 1 || newPos(1) > MAP_HEIGHT || ...
           newPos(2) < 1 || newPos(2) > MAP_WIDTH || ...
           map(newPos(1), newPos(2)) == sprites.WALL
            continue;
        end
        
        % Check for enemy collision - BATTLE!
        enemyIdx = findEnemy(enemies, newPos);
        if enemyIdx > 0
            enemy = enemies(enemyIdx);
            
            % Battle with health-based combat system!
            [victory, state] = battleEnemy(state, game, sprites, enemy, MAP_WIDTH, MAP_HEIGHT);
            
            if victory
                % Check if this enemy had the key
                if enemyIdx == keyEnemyIdx
                    state.hasKey = true;
                    fprintf('\n🔑 You found the KEY!\n');
                end
                
                % Remove defeated enemy
                enemies(enemyIdx) = [];
                if enemyIdx < keyEnemyIdx
                    keyEnemyIdx = keyEnemyIdx - 1;
                elseif enemyIdx == keyEnemyIdx
                    keyEnemyIdx = 0;
                end
                
                % Rewards
                state.enemiesDefeated = state.enemiesDefeated + 1;
                expGain = 15 + state.floor * 5;
                if enemy.isBoss
                    state.bossesDefeated = state.bossesDefeated + 1;
                    expGain = expGain * 3;
                    state.potions = state.potions + 1;
                    state.gold = state.gold + 50;
                    fprintf('\n👑 Boss defeated! +50 Gold, +1 Potion!\n');
                end
                state.exp = state.exp + expGain;
                state.score = state.score + 10 * state.floor;
                
                % Check level up
                state = checkLevelUp(state, game, sprites, MAP_WIDTH, MAP_HEIGHT);
            else
                % Player was defeated in battle
                if state.hp <= 0
                    state.gameOver = true;
                    fprintf('\n=== GAME OVER ===\n');
                end
            end
        else
            % Move player
            playerPos = newPos;
        end
        
        % Check for item pickup
        [itemIdx, itemType] = findItem(items, playerPos);
        if itemIdx > 0
            [state, msg] = pickupItem(state, itemType, sprites);
            if ~isempty(msg)
                fprintf('%s\n', msg);
            end
            items(itemIdx) = [];
        end
        
        % Check for exit (locked or unlocked)
        exitTile = map(playerPos(1), playerPos(2));
        if exitTile == sprites.EXIT || exitTile == sprites.LOCKED_EXIT
            if state.hasKey
                % Advance to next floor!
                state.floor = state.floor + 1;
                %Check if room 25/final voss has been cleared
                if state.floor == 26
                    gameOverScreen(game, state, sprites, MAP_WIDTH, MAP_HEIGHT);
                end
                state.hasKey = false;
                
                % Heal between floors
                state.hp = min(state.hp + 20, state.maxHp);
                state.mp = min(state.mp + 10, state.maxMp);
                
                fprintf('\n=== Descending to Floor %d ===\n', state.floor);
                
                % Generate new floor
                [map, playerPos, enemies, items, keyEnemyIdx] = generateDungeon(MAP_WIDTH, MAP_HEIGHT, state.floor, sprites);
            else
                fprintf('🔒 The exit is LOCKED! Find the key!\n');
            end
        end
    end
    
   
    gameOverScreen(game, state, sprites, MAP_WIDTH, MAP_HEIGHT);
end

function showTitleScreen()
    % Display the title screen image
    titleImg = imread('TitleScreen.png');
    
    fig = figure('Name', 'Math Battle RPG', 'NumberTitle', 'off', ...
                 'MenuBar', 'none', 'ToolBar', 'none', 'Color', [0.1 0.1 0.15]);
    
    imshow(titleImg);
    title({'', 'Press any key to start'}, ...
          'FontSize', 16, 'FontWeight', 'bold', 'Color', 'yellow');
    
    % Wait for key press
    waitforbuttonpress;
    close(fig);
end


function element = chooseElement(game, sprites, mapW, mapH)
    % Create element selection screen with border
    scene = ones(mapH, mapW) * sprites.FLOOR;
    
    % Decorative border using corner sprites
    scene(1, 1) = sprites.BORDER_TL;
    scene(1, mapW) = sprites.BORDER_TR;
    scene(mapH, 1) = sprites.BORDER_BL;
    scene(mapH, mapW) = sprites.BORDER_BR;
    scene(1, 2:mapW-1) = sprites.BORDER_TL;
    scene(mapH, 2:mapW-1) = sprites.BORDER_BL;
    scene(2:mapH-1, 1) = sprites.BORDER_TL;
    scene(2:mapH-1, mapW) = sprites.BORDER_TR;
    
    % Place element orbs with spacing
    scene(5, 4) = sprites.FIRE;
    scene(5, 8) = sprites.EARTH;
    scene(5, 12) = sprites.LIGHTNING;
    scene(5, 16) = sprites.WIND;
    
    % Show player in center
    scene(8, 10) = sprites.PLAYER;
    
    drawScene(game, scene);
    title({'CHOOSE YOUR ELEMENT', '', ...
           '[1] FIRE - 2x damage, 10% recoil', ...
           '[2] EARTH - Beats Lightning', ...
           '[3] LIGHTNING - Beats Wind', ...
           '[4] WIND - Beats Earth'}, ...
           'FontSize', 11, 'FontWeight', 'bold', 'Color', 'cyan');
    
    element = 0;
    while element == 0
        key = getKeyboardInput(game);
        switch key
            case '1', element = 1;  % FIRE
            case '2', element = 2;  % EARTH
            case '3', element = 3;  % LIGHTNING
            case '4', element = 4;  % WIND
        end
    end
    
    % Confirmation
    elemName = ElementSystem('getName', element);
    scene(8, 10) = sprites.ELEMENTS(element);
    drawScene(game, scene);
    title(sprintf('You chose %s!', elemName), ...
          'FontSize', 18, 'FontWeight', 'bold', 'Color', 'green');
    pause(1);
end


function showControls(game, sprites, mapW, mapH)
    scene = ones(mapH, mapW) * sprites.FLOOR;
    
    % Decorative border
    scene(1, 1) = sprites.BORDER_TL;
    scene(1, mapW) = sprites.BORDER_TR;
    scene(mapH, 1) = sprites.BORDER_BL;
    scene(mapH, mapW) = sprites.BORDER_BR;
    scene(1, 2:mapW-1) = sprites.BORDER_TL;
    scene(mapH, 2:mapW-1) = sprites.BORDER_BL;
    scene(2:mapH-1, 1) = sprites.BORDER_TL;
    scene(2:mapH-1, mapW) = sprites.BORDER_TR;
    
    drawScene(game, scene);
    title({'CONTROLS', '', ...
           'Arrow Keys / WASD - Move in dungeon', ...
           '[Q] Quit game', '', ...
           'BATTLE MENU:', ...
           '[F] Fight - Answer math to attack', ...
           '[I] Items - Use potions or Fairy', ...
           '[E] Elements - Change your element type', ...
           '[Q] Quit game', '', ...
           'BATTLE SYSTEM:', ...
           'Correct answer = You attack + Enemy misses!', ...
           'Wrong answer = Enemy attacks you!', ...
           'BOSS every 5 floors!', '', ...
           'Press any key to continue'}, ...
           'FontSize', 9, 'FontWeight', 'bold', 'Color', 'white');
    
    getKeyboardInput(game);
end


function [map, playerPos, enemies, items, keyEnemyIdx] = generateDungeon(width, height, floorNum, sprites)
    % Start with all walls
    map = ones(height, width) * sprites.WALL;
    
    % Create rooms
    numRooms = 3 + floor(floorNum / 2);
    rooms = [];
    
    % Room 1: Player spawn (left side)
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
            
            % Check no overlap
            overlap = false;
            for j = 1:length(rooms)
                if rx < rooms(j).x + rooms(j).w + 2 && rx + rw + 2 > rooms(j).x && ...
                   ry < rooms(j).y + rooms(j).h + 2 && ry + rh + 2 > rooms(j).y
                    overlap = true;
                    break;
                end
            end
            
            if ~overlap
                rooms = [rooms, struct('x', rx, 'y', ry, 'w', rw, 'h', rh)];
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
                    map(y, x) = sprites.FLOOR;
                end
            end
        end
    end
    
    % Connect rooms with corridors
    for i = 2:length(rooms)
        r1 = rooms(i-1);
        r2 = rooms(i);
        
        c1x = r1.x + floor(r1.w/2);
        c1y = r1.y + floor(r1.h/2);
        c2x = r2.x + floor(r2.w/2);
        c2y = r2.y + floor(r2.h/2);
        
        % Horizontal corridor
        for x = min(c1x, c2x):max(c1x, c2x)
            if c1y >= 2 && c1y <= height-1 && x >= 2 && x <= width-1
                map(c1y, x) = sprites.FLOOR;
            end
        end
        % Vertical corridor
        for y = min(c1y, c2y):max(c1y, c2y)
            if y >= 2 && y <= height-1 && c2x >= 2 && c2x <= width-1
                map(y, c2x) = sprites.FLOOR;
            end
        end
    end
    
    % Ensure border is solid
    map(1, :) = sprites.WALL;
    map(height, :) = sprites.WALL;
    map(:, 1) = sprites.WALL;
    map(:, width) = sprites.WALL;
    
    % Place player in first room
    playerPos = [rooms(1).y + floor(rooms(1).h/2), rooms(1).x + floor(rooms(1).w/2)];
    
    % Place exit in last room (starts LOCKED)
    lastRoom = rooms(end);
    exitY = lastRoom.y + floor(lastRoom.h/2);
    exitX = lastRoom.x + floor(lastRoom.w/2);
    map(exitY, exitX) = sprites.LOCKED_EXIT;
    
    % Generate enemies
    numEnemies = 2 + floorNum;
    enemies = struct('pos', {}, 'type', {}, 'element', {}, 'hp', {}, 'maxHp', {}, 'attack', {}, 'name', {}, 'isBoss', {});
    
    % 4 base enemies with matching elements
    enemyTypes = {sprites.TREE, sprites.BIRD, sprites.KNIGHT, sprites.GHOST};
    enemyNames = {'Tree', 'Bird', 'Fallen Knight', 'Lightning Ghost'};
    enemyElements = [2, 4, 5, 3];  % Earth, Wind, Neutral, Lightning
    
    for i = 1:numEnemies
        placed = false;
        attempts = 0;
        while ~placed && attempts < 100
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
               map(er, ec) == sprites.FLOOR && dist > 3 && ~isEnemyAt(enemies, [er, ec])
                
                % Determine enemy type - more variety as floors increase
                maxTypeIdx = min(length(enemyTypes), max(1, ceil(floorNum/2) + 1));
                typeIdx = randi([1, maxTypeIdx]);
                
                enemies(end+1).pos = [er, ec];
                enemies(end).type = enemyTypes{typeIdx};
                enemies(end).name = enemyNames{typeIdx};
                enemies(end).element = enemyElements(typeIdx);  % Enemy has matching element!
                enemies(end).hp = 30 + floorNum * 10 + typeIdx * 15;
                enemies(end).maxHp = enemies(end).hp;
                enemies(end).attack = 5 + floorNum * 2 + typeIdx * 3;
                enemies(end).isBoss = false;
                enemies(end).isFinalBoss = false;
                
                placed = true;
            end
            attempts = attempts + 1;
        end
    end
    
    % Add boss on every 5th floor - BOSS BATTLE!
    if mod(floorNum, 5) == 0 && ~isempty(rooms)
        bossRoom = rooms(max(1, length(rooms)-1));
        br = bossRoom.y + floor(bossRoom.h/2);
        bc = bossRoom.x + floor(bossRoom.w/2);
        
        % Boss sprites and names based on floor level
        % Floor 5: Earthworm, Floor 10: Bird, Floor 15: Snake, Floor 20: Flame, Floor 25+: Final
        bossSprites = [sprites.BOSS_EARTHWORM, sprites.BOSS_BIRD, sprites.BOSS_SNAKE, sprites.BOSS_FLAME, sprites.BOSS_FINAL];
        bossNames = {'Earthworm', 'Flying Bird', 'Lightning Snake', 'Flame Astronoch', 'THE DESTROYER'};
        bossElements = [2, 4, 3, 1, 5];  % Earth, Wind, Lightning, Fire, Neutral
        
        bossIdx = min(ceil(floorNum / 5), length(bossNames));
        isFinalBoss = (bossIdx >= 5);  % Floor 25+ is final boss
        
        if map(br, bc) == sprites.FLOOR
            enemies(end+1).pos = [br, bc];
            enemies(end).type = bossSprites(bossIdx);
            enemies(end).name = bossNames{bossIdx};
            enemies(end).element = bossElements(bossIdx);  % Boss has matching element!
            enemies(end).hp = 150 + floorNum * 25;  % Bosses have more HP
            enemies(end).maxHp = enemies(end).hp;
            enemies(end).attack = 20 + floorNum * 4;  % Bosses hit harder
            enemies(end).isBoss = true;
            enemies(end).isFinalBoss = isFinalBoss;  % Flag for 4-tile boss
            
            if isFinalBoss
                % Final boss is MUCH stronger
                enemies(end).hp = 500 + floorNum * 30;
                enemies(end).maxHp = enemies(end).hp;
                enemies(end).attack = 40 + floorNum * 5;
                fprintf('\n🔥⚡🌍💨 THE DESTROYER AWAITS! 🔥⚡🌍💨\n');
            else
                fprintf('\n⚠️ WARNING: %s guards this floor! ⚠️\n', bossNames{bossIdx});
            end
        end
    end
    
    % Pick key holder
    if ~isempty(enemies)
        keyEnemyIdx = randi([1, length(enemies)]);
    else
        keyEnemyIdx = 0;
    end
    
    % Generate items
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
               map(ir, ic) == sprites.FLOOR && ~isEnemyAt(enemies, [ir, ic]) && ...
               ~(ir == playerPos(1) && ic == playerPos(2)) && ~isItemAt(items, [ir, ic])
                
                items(end+1).pos = [ir, ic];
                
                roll = rand();
                if roll < 0.35
                    items(end).type = sprites.GOLD;
                elseif roll < 0.55
                    items(end).type = sprites.POTION;
                elseif roll < 0.70
                    items(end).type = sprites.MANA;
                elseif roll < 0.85
                    items(end).type = sprites.CHEST;
                elseif roll < 0.95
                    items(end).type = sprites.SWORD;
                else
                    items(end).type = sprites.FAIRY;  % Rare fairy!
                end
                placed = true;
            end
            attempts = attempts + 1;
        end
    end
end


function scene = renderDungeon(map, playerPos, enemies, items, sprites, state)
    scene = map;
    
    % Unlock exit if player has key (change locked to unlocked)
    if state.hasKey
        scene(scene == sprites.LOCKED_EXIT) = sprites.EXIT;
    end
    
    % Draw items
    for i = 1:length(items)
        scene(items(i).pos(1), items(i).pos(2)) = items(i).type;
    end
    
    % Draw enemies as HIDDEN (mystery) sprites - true identity revealed in battle!
    for i = 1:length(enemies)
        scene(enemies(i).pos(1), enemies(i).pos(2)) = sprites.ENEMY_HIDDEN;
    end
    
    % Draw player on top
    scene(playerPos(1), playerPos(2)) = sprites.PLAYER;
end


function [victory, state] = battleEnemy(state, game, sprites, enemy, mapW, mapH)
    % POKEMON-STYLE BATTLE SYSTEM with attack animations!
    
    enemyHp = enemy.hp;
    enemyMaxHp = enemy.maxHp;
    battleOver = false;
    victory = false;
    
    % Player and enemy positions for animations
    PLAYER_X = 5;
    PLAYER_Y = 8;
    ENEMY_X = mapW - 4;
    ENEMY_Y = 8;
    
    % Difficulty scales with floor, bosses are harder
    baseDifficulty = state.floor;
    if enemy.isBoss
        baseDifficulty = baseDifficulty + 2;
    end
    if enemy.isFinalBoss
        baseDifficulty = baseDifficulty + 5;  % VERY HARD MATH for final boss!
    end
    
    % Battle intro with enemy reveal
    scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
    drawScene(game, scene);
    
    if enemy.isFinalBoss
        title({'THE FINAL BATTLE!', '', ...
               'THE DESTROYER appears!', ...
               'Master of ALL elements!', '', ...
               'Press any key to fight!'}, ...
               'FontSize', 14, 'FontWeight', 'bold', 'Color', 'magenta');
    elseif enemy.isBoss
        title({sprintf('BOSS BATTLE!'), ...
               sprintf('%s appears!', enemy.name), ...
               '', 'Press any key to fight!'}, ...
               'FontSize', 14, 'FontWeight', 'bold', 'Color', 'red');
    else
        title({sprintf('A wild %s appeared!', enemy.name), ...
               '', 'Press any key to fight!'}, ...
               'FontSize', 14, 'Color', 'white');
    end
    getKeyboardInput(game);
    
    % Main battle loop
    while ~battleOver
        % FINAL BOSS switches elements each turn!
        if enemy.isFinalBoss
            enemy.element = randi([1, 4]);  % Random: Fire, Earth, Lightning, or Wind
        end
        
        % Recalculate advantages based on current element
        hasAdv = ElementSystem('hasAdvantage', state.playerElement, enemy.element);
        hasDisadv = ElementSystem('hasAdvantage', enemy.element, state.playerElement);
        playerElemName = ElementSystem('getName', state.playerElement);
        enemyElemName = ElementSystem('getName', enemy.element);
        
        % Show POKEMON-STYLE MENU
        scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
        drawScene(game, scene);
        
        % Build item counts string
        itemStr = sprintf('Potions:%d Mana:%d Fairy:%d', state.potions, state.manaPotions, state.fairies);
        
        title({sprintf('%s (HP:%d/%d) vs %s (HP:%d/%d)', ...
               playerElemName, state.hp, state.maxHp, enemy.name, max(0,enemyHp), enemyMaxHp), ...
               '', 'What will you do?', '', ...
               '[F] FIGHT    [I] ITEMS    [E] ELEMENTS', ...
               itemStr}, ...
               'FontSize', 11, 'FontWeight', 'bold', 'Color', 'white');
        
        % Get menu choice
        menuChoice = '';
        while isempty(menuChoice)
            key = getKeyboardInput(game);
            switch lower(key)
                case 'f', menuChoice = 'fight';
                case 'i', menuChoice = 'items';
                case 'e', menuChoice = 'elements';
            end
        end
        
        % Process menu choice
        if strcmp(menuChoice, 'items')
            % ITEMS SUBMENU
            scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
            drawScene(game, scene);
            title({sprintf('ITEMS - HP:%d/%d  MP:%d/%d', state.hp, state.maxHp, state.mp, state.maxMp), '', ...
                   sprintf('[P] Potion (%d) - Heal 30+ HP', state.potions), ...
                   sprintf('[M] Mana Potion (%d) - Restore 25 MP', state.manaPotions), ...
                   sprintf('[F] Fairy (%d) - FULL HEAL!', state.fairies), ...
                   '[B] Back'}, ...
                   'FontSize', 10, 'Color', 'cyan');
            
            itemUsed = false;
            while ~itemUsed
                key = getKeyboardInput(game);
                switch lower(key)
                    case 'p'
                        if state.potions > 0 && state.hp < state.maxHp
                            state.potions = state.potions - 1;
                            healAmt = 30 + state.level * 5;
                            state.hp = min(state.hp + healAmt, state.maxHp);
                            scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
                            drawScene(game, scene);
                            title(sprintf('Used Potion! HP: %d/%d (+%d)', state.hp, state.maxHp, healAmt), ...
                                  'FontSize', 16, 'Color', 'green');
                            pause(1);
                            itemUsed = true;
                        end
                    case 'm'
                        if state.manaPotions > 0 && state.mp < state.maxMp
                            state.manaPotions = state.manaPotions - 1;
                            state.mp = min(state.mp + 25, state.maxMp);
                            scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
                            drawScene(game, scene);
                            title(sprintf('Used Mana Potion! MP: %d/%d', state.mp, state.maxMp), ...
                                  'FontSize', 16, 'Color', 'blue');
                            pause(1);
                            itemUsed = true;
                        end
                    case 'f'
                        if state.fairies > 0
                            state.fairies = state.fairies - 1;
                            state.hp = state.maxHp;
                            state.mp = state.maxMp;
                            scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
                            drawScene(game, scene);
                            title({'FAIRY USED!', 'Full HP and MP restored!'}, ...
                                  'FontSize', 16, 'Color', 'magenta');
                            pause(1.2);
                            itemUsed = true;
                        end
                    case 'b'
                        itemUsed = true;  % Go back without using item
                end
            end
            continue;  % Return to main menu
            
        elseif strcmp(menuChoice, 'elements')
            % ELEMENT CHANGE SUBMENU
            scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
            drawScene(game, scene);
            
            % Show element options with advantages
            title({'CHANGE ELEMENT', '', ...
                   sprintf('[1] Fire    [2] Earth    [3] Lightning'), ...
                   sprintf('[4] Wind    [5] Neutral'), ...
                   '', sprintf('Enemy is %s type', enemyElemName), ...
                   '[B] Back'}, ...
                   'FontSize', 10, 'Color', 'yellow');
            
            elemChanged = false;
            while ~elemChanged
                key = getKeyboardInput(game);
                switch key
                    case '1'
                        state.playerElement = 1;
                        elemChanged = true;
                    case '2'
                        state.playerElement = 2;
                        elemChanged = true;
                    case '3'
                        state.playerElement = 3;
                        elemChanged = true;
                    case '4'
                        state.playerElement = 4;
                        elemChanged = true;
                    case '5'
                        state.playerElement = 5;
                        elemChanged = true;
                    case 'b'
                        elemChanged = true;
                end
            end
            
            if key ~= 'b'
                newElemName = ElementSystem('getName', state.playerElement);
                scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
                drawScene(game, scene);
                title(sprintf('Changed to %s element!', newElemName), ...
                      'FontSize', 14, 'Color', 'yellow');
                pause(0.8);
            end
            continue;  % Return to main menu
            
        else
            % FIGHT - Show math problem
            difficulty = baseDifficulty;
            if hasAdv
                difficulty = max(1, difficulty - 1);
            elseif hasDisadv
                difficulty = difficulty + 1;
            end
            
            [problem, answer] = generateProblem(difficulty);
            choices = generateChoices(answer);
            
            % Show advantage status
            advText = '';
            advColor = 'yellow';
            if hasAdv
                advText = ' [SUPER EFFECTIVE!]';
                advColor = 'green';
            elseif hasDisadv
                advText = ' [NOT VERY EFFECTIVE]';
                advColor = 'red';
            end
            
            scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
            drawScene(game, scene);
            title({sprintf('%s Attack!%s', playerElemName, advText), ...
                   '', sprintf('%s = ?', problem), '', ...
                   sprintf('[1] %d   [2] %d   [3] %d   [4] %d', choices(1), choices(2), choices(3), choices(4)), ...
                   '[S] Special Attack (20 MP)'}, ...
                   'FontSize', 10, 'FontWeight', 'bold', 'Color', advColor);
            
            % Get answer
            action = '';
            selectedChoice = 0;
            while isempty(action)
                key = getKeyboardInput(game);
                switch key
                    case '1', action = 'answer'; selectedChoice = 1;
                    case '2', action = 'answer'; selectedChoice = 2;
                    case '3', action = 'answer'; selectedChoice = 3;
                    case '4', action = 'answer'; selectedChoice = 4;
                    case 's'
                        if state.mp >= 20
                            action = 'special';
                        end
                end
            end
            
            % Process attack
            if strcmp(action, 'special')
                % SPECIAL ATTACK - Guaranteed hit with animation!
                state.mp = state.mp - 20;
                [damage, recoil] = ElementSystem('calculateAttack', state.playerElement, enemy.element, state.attack * 2);
                
                % ATTACK ANIMATION - projectile moves toward enemy
                attackSprite = getAttackSprite(sprites, state.playerElement, true);
                animateAttack(game, sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH, ...
                             PLAYER_X, PLAYER_Y, ENEMY_X, ENEMY_Y, attackSprite, true);
                
                if recoil > 0
                    state.hp = state.hp - recoil;
                end
                enemyHp = enemyHp - damage;
                
                scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
                drawScene(game, scene);
                elemName = ElementSystem('getName', state.playerElement);
                title({sprintf('%s BLAST!', elemName), sprintf('Deals %d damage!', damage)}, ...
                      'FontSize', 14, 'Color', 'magenta');
                pause(1);
                
            else
                % NORMAL ATTACK - based on answer
                userAnswer = choices(selectedChoice);
                correct = (userAnswer == answer);
                
                if correct
                    % CORRECT - Attack animation then damage
                    [damage, recoil] = ElementSystem('calculateAttack', state.playerElement, enemy.element, state.attack);
                    
                    state.streak = state.streak + 1;
                    if state.streak > state.maxStreak
                        state.maxStreak = state.streak;
                    end
                    streakBonus = floor(state.streak / 3) * 5;
                    damage = damage + streakBonus;
                    
                    % ATTACK ANIMATION
                    attackSprite = getAttackSprite(sprites, state.playerElement, true);
                    animateAttack(game, sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH, ...
                                 PLAYER_X, PLAYER_Y, ENEMY_X, ENEMY_Y, attackSprite, true);
                    
                    if recoil > 0
                        state.hp = state.hp - recoil;
                    end
                    enemyHp = enemyHp - damage;
                    state.score = state.score + 10 + state.streak;
                    
                    scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
                    drawScene(game, scene);
                    title({sprintf('CORRECT! Streak: %d', state.streak), ...
                           sprintf('Dealt %d damage!', damage)}, ...
                           'FontSize', 14, 'Color', 'green');
                    pause(0.8);
                    
                    % Enemy misses!
                    scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
                    drawScene(game, scene);
                    title({sprintf('%s attacks!', enemy.name), 'But you dodged!'}, ...
                           'FontSize', 14, 'Color', 'cyan');
                    pause(0.6);
                    
                else
                    % WRONG - Enemy attacks with animation!
                    state.streak = 0;
                    
                    scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
                    drawScene(game, scene);
                    title(sprintf('WRONG! Answer was %d', answer), 'FontSize', 14, 'Color', 'red');
                    pause(0.5);
                    
                    % ENEMY ATTACK ANIMATION
                    enemyAttackSprite = getAttackSprite(sprites, enemy.element, false);
                    animateAttack(game, sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH, ...
                                 ENEMY_X, ENEMY_Y, PLAYER_X, PLAYER_Y, enemyAttackSprite, false);
                    
                    enemyDamage = max(5, enemy.attack - state.defense);
                    state.hp = state.hp - enemyDamage;
                    
                    scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
                    drawScene(game, scene);
                    title({sprintf('%s attacks!', enemy.name), ...
                           sprintf('You took %d damage!', enemyDamage)}, ...
                           'FontSize', 14, 'Color', 'red');
                    pause(0.8);
                end
            end
        end
        
        % Check battle end
        if enemyHp <= 0
            battleOver = true;
            victory = true;
            scene = createBattleScene(sprites, state, enemy, 0, enemyMaxHp, mapW, mapH);
            drawScene(game, scene);
            if enemy.isBoss
                title({sprintf('BOSS DEFEATED!'), sprintf('%s has fallen!', enemy.name)}, ...
                       'FontSize', 16, 'FontWeight', 'bold', 'Color', 'yellow');
            else
                title({sprintf('VICTORY!'), sprintf('%s defeated!', enemy.name)}, ...
                       'FontSize', 16, 'Color', 'green');
            end
            pause(1.5);
            
        elseif state.hp <= 0
            battleOver = true;
            victory = false;
            scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
            drawScene(game, scene);
            title({'DEFEATED!', 'You have fallen...'}, 'FontSize', 16, 'Color', 'red');
            pause(1.5);
        end
    end
end

function attackSprite = getAttackSprite(sprites, element, isPlayer)
    % Get the attack projectile sprite for an element
    % isPlayer = true for player attacks, false for enemy attacks
    if nargin < 3
        isPlayer = true;
    end
    
    switch element
        case 1  % Fire
            attackSprite = sprites.ATTACK_FIRE;
        case 2  % Earth
            if isPlayer
                attackSprite = sprites.ATTACK_EARTH_PLAYER;
            else
                attackSprite = sprites.ATTACK_EARTH_ENEMY;
            end
        case 3  % Lightning
            attackSprite = sprites.ATTACK_LIGHTNING;
        case 4  % Wind
            attackSprite = sprites.ATTACK_WIND;
        otherwise  % Neutral
            if isPlayer
                attackSprite = sprites.ATTACK_NEUTRAL_PLAYER;
            else
                attackSprite = sprites.ATTACK_NEUTRAL_ENEMY;
            end
    end
end

function animateAttack(game, sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH, ...
                       startX, startY, endX, endY, attackSprite, isPlayerAttack)
    % Animate a projectile moving from start to end position
    steps = 6;
    
    for i = 1:steps
        % Calculate current position
        t = i / steps;
        curX = round(startX + (endX - startX) * t);
        curY = round(startY + (endY - startY) * t);
        
        % Create scene with projectile
        scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH);
        
        % Add projectile
        if curY >= 1 && curY <= mapH && curX >= 1 && curX <= mapW
            scene(curY, curX) = attackSprite;
        end
        
        drawScene(game, scene);
        
        if isPlayerAttack
            title('ATTACK!', 'FontSize', 14, 'Color', 'yellow');
        else
            title('INCOMING!', 'FontSize', 14, 'Color', 'red');
        end
        
        pause(0.08);
    end
end

function scene = createBattleScene(sprites, state, enemy, enemyHp, enemyMaxHp, mapW, mapH)
    % Create battle scene with player (sprite 66) and enemy
    scene = ones(mapH, mapW) * sprites.FLOOR;
    
    % Decorative border
    scene(1, 1) = sprites.BORDER_TL;
    scene(1, mapW) = sprites.BORDER_TR;
    scene(mapH, 1) = sprites.BORDER_BL;
    scene(mapH, mapW) = sprites.BORDER_BR;
    scene(1, 2:mapW-1) = sprites.BORDER_TL;
    scene(mapH, 2:mapW-1) = sprites.BORDER_BL;
    scene(2:mapH-1, 1) = sprites.BORDER_TL;
    scene(2:mapH-1, mapW) = sprites.BORDER_TR;
    
    % Player side (left) - use BATTLE sprite (66)
    playerY = 8;
    playerX = 5;
    scene(playerY, playerX) = sprites.PLAYER_BATTLE;  % Battle sprite!
    scene(playerY - 1, playerX) = sprites.ELEMENTS(state.playerElement);
    
    % Enemy side (right)
    enemyY = 8;
    enemyX = mapW - 4;
    
    % Check if this is the FINAL BOSS (uses 4 tiles!)
    if enemy.isFinalBoss
        % Final boss takes up 2x2 tiles
        scene(enemyY - 1, enemyX - 1) = sprites.FINAL_TL;
        scene(enemyY - 1, enemyX) = sprites.FINAL_TR;
        scene(enemyY, enemyX - 1) = sprites.FINAL_BL;
        scene(enemyY, enemyX) = sprites.FINAL_BR;
    else
        scene(enemyY, enemyX) = enemy.type;
        scene(enemyY - 1, enemyX) = sprites.ELEMENTS(enemy.element);
    end
end


function state = checkLevelUp(state, game, sprites, mapW, mapH)
    while state.exp >= state.expToLevel
        state.exp = state.exp - state.expToLevel;
        state.level = state.level + 1;
        state.expToLevel = floor(state.expToLevel * 1.5);
        
        % Stat increases
        state.maxHp = state.maxHp + 10;
        state.hp = state.maxHp;  % Full heal
        state.maxMp = state.maxMp + 5;
        state.mp = state.maxMp;
        state.attack = state.attack + 3;
        state.defense = state.defense + 1;
        
        % Show level up with decorative border
        scene = ones(mapH, mapW) * sprites.FLOOR;
        scene(1, 1) = sprites.BORDER_TL;
        scene(1, mapW) = sprites.BORDER_TR;
        scene(mapH, 1) = sprites.BORDER_BL;
        scene(mapH, mapW) = sprites.BORDER_BR;
        scene(1, 2:mapW-1) = sprites.BORDER_TL;
        scene(mapH, 2:mapW-1) = sprites.BORDER_BL;
        scene(2:mapH-1, 1) = sprites.BORDER_TL;
        scene(2:mapH-1, mapW) = sprites.BORDER_TR;
        scene(7, floor(mapW/2)) = sprites.PLAYER;
        
        drawScene(game, scene);
        title({sprintf('LEVEL UP! Level %d', state.level), '', ...
               sprintf('HP: %d | MP: %d', state.maxHp, state.maxMp), ...
               sprintf('ATK: %d | DEF: %d', state.attack, state.defense), '', ...
               'Press any key'}, ...
               'FontSize', 12, 'FontWeight', 'bold', 'Color', 'yellow');
        
        fprintf('\n*** LEVEL UP! Level %d ***\n', state.level);
        getKeyboardInput(game);
    end
end

function [state, msg] = pickupItem(state, itemType, sprites)
    msg = '';
    
    if itemType == sprites.GOLD
        state.gold = state.gold + 10;
        state.score = state.score + 5;
        msg = '+10 Gold!';
    elseif itemType == sprites.POTION
        state.potions = state.potions + 1;
        msg = '+1 Potion!';
    elseif itemType == sprites.MANA
        state.manaPotions = state.manaPotions + 1;
        msg = '+1 Mana Potion!';
    elseif itemType == sprites.CHEST
        state.gold = state.gold + 25;
        state.score = state.score + 20;
        msg = 'Treasure! +25 Gold!';
    elseif itemType == sprites.SWORD
        state.attack = state.attack + 2;
        state.score = state.score + 15;
        msg = 'Sword! +2 Attack!';
    elseif itemType == sprites.FAIRY
        state.fairies = state.fairies + 1;
        state.score = state.score + 25;
        msg = 'FAIRY! Full heal item!';
    end
end


function [problem, answer] = generateProblem(difficulty)
    if difficulty <= 2
        a = randi([1, 10 + difficulty * 5]);
        b = randi([1, 10 + difficulty * 5]);
        problem = sprintf('%d + %d', a, b);
        answer = a + b;
    elseif difficulty <= 4
        if rand() < 0.5
            a = randi([10, 50]);
            b = randi([1, a]);
            problem = sprintf('%d - %d', a, b);
            answer = a - b;
        else
            a = randi([10, 50]);
            b = randi([10, 50]);
            problem = sprintf('%d + %d', a, b);
            answer = a + b;
        end
    elseif difficulty <= 7
        a = randi([2, 10 + floor(difficulty/2)]);
        b = randi([2, 10 + floor(difficulty/2)]);
        problem = sprintf('%d x %d', a, b);
        answer = a * b;
    else
        if rand() < 0.5
            b = randi([2, 12]);
            answer = randi([2, 15]);
            a = answer * b;
            problem = sprintf('%d / %d', a, b);
        else
            a = randi([5, 15]);
            b = randi([2, 10]);
            c = randi([1, 20]);
            problem = sprintf('%d x %d + %d', a, b, c);
            answer = a * b + c;
        end
    end
end

function choices = generateChoices(answer)
    choices = zeros(1, 4);
    correctPos = randi([1, 4]);
    choices(correctPos) = answer;
    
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
end


function gameOverScreen(game, state, sprites, mapW, mapH)
    scene = ones(mapH, mapW) * sprites.FLOOR;
    
    % Decorative border
    scene(1, 1) = sprites.BORDER_TL;
    scene(1, mapW) = sprites.BORDER_TR;
    scene(mapH, 1) = sprites.BORDER_BL;
    scene(mapH, mapW) = sprites.BORDER_BR;
    scene(1, 2:mapW-1) = sprites.BORDER_TL;
    scene(mapH, 2:mapW-1) = sprites.BORDER_BL;
    scene(2:mapH-1, 1) = sprites.BORDER_TL;
    scene(2:mapH-1, mapW) = sprites.BORDER_TR;
    scene(7, floor(mapW/2)) = sprites.PLAYER;
    
    drawScene(game, scene);
    title({'GAME OVER', '', ...
           sprintf('Level: %d | Floor: %d', state.level, state.floor), ...
           sprintf('Enemies: %d | Bosses: %d', state.enemiesDefeated, state.bossesDefeated), ...
           sprintf('Best Streak: %d | Gold: %d', state.maxStreak, state.gold), ...
           sprintf('FINAL SCORE: %d', state.score), '', ...
           'Press any key to continue...'}, ...
           'FontSize', 11, 'FontWeight', 'bold', 'Color', 'red');
    
    getKeyboardInput(game);
    
    % RETRO NAME ENTRY SYSTEM (3 letters)
    playerName = enterName(game, sprites, mapW, mapH, state.score);
    
    % Save and show leaderboard
    saveHighScore(playerName, state.score, state.floor, state.level);
    showLeaderboard(game, sprites, mapW, mapH);
    
    fprintf('\n');
    fprintf('╔══════════════════════════════════════╗\n');
    fprintf('║            GAME OVER                 ║\n');
    fprintf('╠══════════════════════════════════════╣\n');
    fprintf('║  Player: %-27s ║\n', playerName);
    fprintf('║  Level: %-28d ║\n', state.level);
    fprintf('║  Floor Reached: %-20d ║\n', state.floor);
    fprintf('║  Enemies Defeated: %-17d ║\n', state.enemiesDefeated);
    fprintf('║  Bosses Defeated: %-18d ║\n', state.bossesDefeated);
    fprintf('║  Best Streak: %-22d ║\n', state.maxStreak);
    fprintf('║  Gold Collected: %-19d ║\n', state.gold);
    fprintf('║  FINAL SCORE: %-22d ║\n', state.score);
    fprintf('╚══════════════════════════════════════╝\n');
end

function playerName = enterName(game, sprites, mapW, mapH, score)
    % RETRO 3-LETTER NAME ENTRY like arcade games!
    letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    name = ['A', 'A', 'A'];  % Start with AAA
    currentPos = 1;  % Which letter we're editing (1-3)
    letterIdx = [1, 1, 1];  % Index into letters array for each position
    
    done = false;
    while ~done
        % Create scene
        scene = ones(mapH, mapW) * sprites.FLOOR;
        
        % Border
        scene(1, 1) = sprites.BORDER_TL;
        scene(1, mapW) = sprites.BORDER_TR;
        scene(mapH, 1) = sprites.BORDER_BL;
        scene(mapH, mapW) = sprites.BORDER_BR;
        scene(1, 2:mapW-1) = sprites.BORDER_TL;
        scene(mapH, 2:mapW-1) = sprites.BORDER_BL;
        scene(2:mapH-1, 1) = sprites.BORDER_TL;
        scene(2:mapH-1, mapW) = sprites.BORDER_TR;
        
        drawScene(game, scene);
        
        % Build display with cursor indicator
        nameDisplay = '';
        for i = 1:3
            if i == currentPos
                nameDisplay = [nameDisplay, '[', name(i), ']'];
            else
                nameDisplay = [nameDisplay, ' ', name(i), ' '];
            end
        end
        
        title({'ENTER YOUR NAME', '', ...
               sprintf('SCORE: %d', score), '', ...
               nameDisplay, '', ...
               'UP/DOWN - Change letter', ...
               'LEFT/RIGHT - Move cursor', ...
               'ENTER/SPACE - Confirm'}, ...
               'FontSize', 12, 'FontWeight', 'bold', 'Color', 'yellow');
        
        % Get input
        key = getKeyboardInput(game);
        
        switch key
            case {'uparrow', 'w'}
                % Next letter
                letterIdx(currentPos) = letterIdx(currentPos) + 1;
                if letterIdx(currentPos) > 26
                    letterIdx(currentPos) = 1;
                end
                name(currentPos) = letters(letterIdx(currentPos));
                
            case {'downarrow', 's'}
                % Previous letter
                letterIdx(currentPos) = letterIdx(currentPos) - 1;
                if letterIdx(currentPos) < 1
                    letterIdx(currentPos) = 26;
                end
                name(currentPos) = letters(letterIdx(currentPos));
                
            case {'leftarrow', 'a'}
                % Move cursor left
                currentPos = currentPos - 1;
                if currentPos < 1
                    currentPos = 3;
                end
                
            case {'rightarrow', 'd'}
                % Move cursor right
                currentPos = currentPos + 1;
                if currentPos > 3
                    currentPos = 1;
                end
                
            case {'return', 'space'}
                % Confirm name
                done = true;
        end
    end
    
    playerName = name;
end

function saveHighScore(name, score, floor, level)
    % Load existing scores
    scores = loadHighScores();
    
    % Add new score
    newEntry = struct('name', name, 'score', score, 'floor', floor, 'level', level);
    scores = [scores, newEntry];
    
    % Sort by score (descending)
    [~, sortIdx] = sort([scores.score], 'descend');
    scores = scores(sortIdx);
    
    % Keep top 10
    if length(scores) > 10
        scores = scores(1:10);
    end
    
    % Save to file
    try
        save('MathBattleRPG_Scores.mat', 'scores');
    catch
        fprintf('Warning: Could not save high scores.\n');
    end
end

function scores = loadHighScores()
    scores = struct('name', {}, 'score', {}, 'floor', {}, 'level', {});
    
    try
        if isfile('MathBattleRPG_Scores.mat')
            data = load('MathBattleRPG_Scores.mat', 'scores');
            scores = data.scores;
        end
    catch
        % Return empty if can't load
    end
end

function showLeaderboard(game, sprites, mapW, mapH)
    scores = loadHighScores();
    
    % Create scene
    scene = ones(mapH, mapW) * sprites.FLOOR;
    
    % Border
    scene(1, 1) = sprites.BORDER_TL;
    scene(1, mapW) = sprites.BORDER_TR;
    scene(mapH, 1) = sprites.BORDER_BL;
    scene(mapH, mapW) = sprites.BORDER_BR;
    scene(1, 2:mapW-1) = sprites.BORDER_TL;
    scene(mapH, 2:mapW-1) = sprites.BORDER_BL;
    scene(2:mapH-1, 1) = sprites.BORDER_TL;
    scene(2:mapH-1, mapW) = sprites.BORDER_TR;
    
    drawScene(game, scene);
    
    % Build leaderboard text
    leaderText = {'HIGH SCORES', ''};
    
    if isempty(scores)
        leaderText{end+1} = 'No scores yet!';
    else
        for i = 1:min(5, length(scores))
            leaderText{end+1} = sprintf('%d. %s - %d pts (Floor %d)', ...
                                        i, scores(i).name, scores(i).score, scores(i).floor);
        end
    end
    
    leaderText{end+1} = '';
    leaderText{end+1} = 'Press any key to exit';
    
    title(leaderText, 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'cyan');
    
    getKeyboardInput(game);
end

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
    result = false;
    for i = 1:length(items)
        if isequal(items(i).pos, pos)
            result = true;
            return;
        end
    end
end

%% ========================================================================
%  ELEMENT SYSTEM (integrated)
%  ========================================================================

function varargout = ElementSystem(action, varargin)
    % ELEMENTSYSTEM - Handle all element-related calculations
    % Elements: 1=Fire, 2=Earth, 3=Lightning, 4=Wind, 5=Neutral
    
    switch lower(action)
        case 'hasadvantage'
            varargout{1} = elemHasAdvantage(varargin{1}, varargin{2});
        case 'getname'
            varargout{1} = elemGetName(varargin{1});
        case 'getcolor'
            varargout{1} = elemGetColor(varargin{1});
        case 'getdamagemultiplier'
            varargout{1} = elemGetDamageMultiplier(varargin{1}, varargin{2});
        case 'calculateattack'
            [varargout{1}, varargout{2}] = elemCalculateAttack(varargin{1}, varargin{2}, varargin{3});
        case 'getrandom'
            varargout{1} = randi([1, 4]);  % Fire, Earth, Lightning, Wind
        otherwise
            error('ElementSystem: Unknown action "%s"', action);
    end
end

function advantage = elemHasAdvantage(attacker, defender)
    % Check if attacker element beats defender element
    % FIRE (1) beats everything except Neutral
    % EARTH (2) beats LIGHTNING (3)
    % LIGHTNING (3) beats WIND (4)
    % WIND (4) beats EARTH (2)
    % NEUTRAL (5) is impartial
    
    if attacker == 5 || defender == 5
        advantage = false;
        return;
    end
    
    if attacker == 1  % Fire beats everything
        advantage = true;
        return;
    end
    
    if attacker == 2 && defender == 3  % Earth beats Lightning
        advantage = true;
        return;
    end
    
    if attacker == 3 && defender == 4  % Lightning beats Wind
        advantage = true;
        return;
    end
    
    if attacker == 4 && defender == 2  % Wind beats Earth
        advantage = true;
        return;
    end
    
    advantage = false;
end

function name = elemGetName(elementId)
    names = {'FIRE', 'EARTH', 'LIGHTNING', 'WIND', 'NEUTRAL'};
    if elementId >= 1 && elementId <= 5
        name = names{elementId};
    else
        name = 'UNKNOWN';
    end
end

function color = elemGetColor(elementId)
    colors = {'red', 'brown', 'yellow', 'cyan', 'white'};
    if elementId >= 1 && elementId <= 5
        color = colors{elementId};
    else
        color = 'gray';
    end
end

function multiplier = elemGetDamageMultiplier(attackerElement, defenderElement)
    if elemHasAdvantage(attackerElement, defenderElement)
        multiplier = 1.5;
    elseif elemHasAdvantage(defenderElement, attackerElement)
        multiplier = 0.75;
    else
        multiplier = 1.0;
    end
end

function [damageDealt, recoilTaken] = elemCalculateAttack(attackerElement, defenderElement, baseDamage)
    % Fire does 2x damage but takes 10% recoil
    if attackerElement == 1 && defenderElement ~= 5
        damageDealt = floor(baseDamage * 2.0);
        recoilTaken = floor(damageDealt * 0.10);
    else
        multiplier = elemGetDamageMultiplier(attackerElement, defenderElement);
        damageDealt = floor(baseDamage * multiplier);
        recoilTaken = 0;
    end
end
