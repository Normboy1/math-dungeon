% pickSprites.m
% Interactive sprite picker for MathRogueSheetRevised.png
% Click on sprites to assign them to game categories

function pickSprites()
    clc;
    fprintf('=== SPRITE PICKER - MathRogueSheetRevised ===\n\n');
    
    % Load the sprite sheet
    sheetPath = 'MathRogueSheetRevised.png';
    if ~isfile(sheetPath)
        error('Cannot find %s!', sheetPath);
    end
    
    [img, ~, ~] = imread(sheetPath);
    
    % Sprite settings for MathRogueSheetRevised
    SPRITE_SIZE = 16;
    GAP = 0;
    
    % Calculate grid (11 columns based on image analysis)
    imgHeight = size(img, 1);
    imgWidth = size(img, 2);
    numCols = 11;  % Fixed based on sheet layout
    numRows = floor(imgHeight / SPRITE_SIZE);
    
    fprintf('Sheet: %d cols x %d rows\n', numCols, numRows);
    
    % Print sprite reference guide
    fprintf('\n=== SPRITE REFERENCE GUIDE ===\n');
    fprintf('ROW 1 (1-11):  Element orbs - Fire(1), Earth(2), Lightning(3), Wind(4), Neutral(5), HP bars(6-11)\n');
    fprintf('ROW 2 (12-22): Green progress bars\n');
    fprintf('ROW 3 (23-33): Red progress bars\n');
    fprintf('ROW 4 (34-44): Gray/empty bars\n');
    fprintf('ROW 5 (45-55): Characters - Wizard(45), Knight(46), others\n');
    fprintf('ROW 6 (56-66): Small enemies - Slime(56), creatures(57-60)\n');
    fprintf('ROW 7 (67-77): Large bosses - Dragons(67-69), Globe(70)\n');
    fprintf('ROW 8 (78-88): Items/Blocks - Star(78), Key(79), Blocks(80-88)\n');
    fprintf('ROW 9 (89-99): Terrain - Green(89), Red(90), Orange(91), Blue(92)\n');
    fprintf('================================\n\n');
    
    % Categories to assign
    categories = {
        'FIRE',      'Fire element orb';
        'EARTH',     'Earth element orb';
        'LIGHTNING', 'Lightning element orb';
        'WIND',      'Wind element orb';
        'NEUTRAL',   'Neutral element orb';
        'PLAYER',    'Player character';
        'SLIME',     'Weak enemy';
        'KNIGHT',    'Medium enemy';
        'DRAGON',    'Strong enemy';
        'BOSS',      'Boss enemy';
        'FLOOR',     'Floor tile';
        'BORDER',    'Battle border';
        'GOLD',      'Gold/coin item';
        'KEY',       'Key item';
    };
    
    % Initialize selections with suggested defaults
    selections = struct();
    selections.FIRE = 1;
    selections.EARTH = 2;
    selections.LIGHTNING = 3;
    selections.WIND = 4;
    selections.NEUTRAL = 5;
    selections.PLAYER = 45;
    selections.SLIME = 56;
    selections.KNIGHT = 46;
    selections.DRAGON = 59;
    selections.BOSS = 67;
    selections.FLOOR = 89;
    selections.BORDER = 90;
    selections.GOLD = 78;
    selections.KEY = 79;
    
    % Show current selections
    fprintf('=== CURRENT SELECTIONS (defaults) ===\n');
    catNames = categories(:,1);
    for i = 1:length(catNames)
        fprintf('%2d. %-12s = %d\n', i, catNames{i}, selections.(catNames{i}));
    end
    
    % Create figure
    fig = figure('Name', 'Sprite Picker - Click to Select', ...
                 'NumberTitle', 'off', ...
                 'Position', [100 100 800 600]);
    
    % Display image scaled up
    imshow(img, 'InitialMagnification', 400);
    hold on;
    
    % Draw grid
    for col = 1:numCols
        x = col * SPRITE_SIZE;
        plot([x x], [1 imgHeight], 'b-', 'LineWidth', 0.3, 'Color', [0.5 0.5 1 0.5]);
    end
    for row = 1:numRows
        y = row * SPRITE_SIZE;
        plot([1 imgWidth], [y y], 'b-', 'LineWidth', 0.3, 'Color', [0.5 0.5 1 0.5]);
    end
    
    title('Click sprite, then enter category number (1-14) | Q=Quit & Save', 'FontSize', 11);
    
    % Main interaction loop
    fprintf('\n=== CLICK SPRITES TO REASSIGN ===\n');
    fprintf('After clicking, enter category number (1-14) to assign\n');
    fprintf('Press Q in figure to quit and save\n\n');
    
    running = true;
    while running && ishandle(fig)
        try
            [x, y] = ginput(1);
            
            if isempty(x)
                continue;
            end
            
            % Calculate sprite ID
            col = floor(x / SPRITE_SIZE) + 1;
            row = floor(y / SPRITE_SIZE) + 1;
            
            if col >= 1 && col <= numCols && row >= 1 && row <= numRows
                spriteId = (row - 1) * numCols + col;
                
                % Highlight
                rectX = (col - 1) * SPRITE_SIZE + 0.5;
                rectY = (row - 1) * SPRITE_SIZE + 0.5;
                rectangle('Position', [rectX, rectY, SPRITE_SIZE-1, SPRITE_SIZE-1], ...
                         'EdgeColor', 'yellow', 'LineWidth', 2);
                
                fprintf('\n>> Sprite ID %d (Row %d, Col %d)\n', spriteId, row, col);
                fprintf('Assign to category (1-14, or 0 to skip): ');
                
                % Show categories
                for i = 1:length(catNames)
                    fprintf('%d=%s ', i, catNames{i});
                    if mod(i, 5) == 0, fprintf('\n'); end
                end
                fprintf('\n');
                
                % Get input
                choice = input('> ');
                if ~isempty(choice) && choice >= 1 && choice <= length(catNames)
                    catName = catNames{choice};
                    selections.(catName) = spriteId;
                    fprintf('Set %s = %d\n', catName, spriteId);
                end
            end
            
        catch ME
            if strcmp(ME.identifier, 'MATLAB:ginput:FigureDeletionPause')
                running = false;
            end
        end
    end
    
    % Print final selections
    fprintf('\n');
    fprintf('========================================\n');
    fprintf('=== COPY TO MathBattleRPG.m ===\n');
    fprintf('========================================\n');
    fprintf('%% battleSprites for MathRogueSheetRevised.png\n');
    for i = 1:length(catNames)
        fn = catNames{i};
        fprintf('battleSprites.%s = %d;\n', fn, selections.(fn));
    end
    fprintf('battleSprites.ELEMENTS = [1, 2, 3, 4, 5];\n');
    fprintf('========================================\n');
end
