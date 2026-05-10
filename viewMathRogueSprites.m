% viewMathRogueSprites.m
% Display all sprites from thumbnail_MathRogueSheet.png with their IDs
% Click on any sprite to see its ID in the command window

function viewMathRogueSprites()
    clc;
    
    % Load sprite sheet
    spritePath = 'thumbnail_MathRogueSheet.png';
    if ~isfile(spritePath)
        error('Cannot find thumbnail_MathRogueSheet.png!');
    end
    
    img = imread(spritePath);
    [height, width, ~] = size(img);
    
    % Sprite parameters
    SPRITE_SIZE = 16;
    
    % Calculate grid
    numCols = floor(width / SPRITE_SIZE);
    numRows = floor(height / SPRITE_SIZE);
    totalSprites = numCols * numRows;
    
    fprintf('========================================\n');
    fprintf('   MathRogue Sprite Sheet Viewer\n');
    fprintf('========================================\n');
    fprintf('Image size: %d x %d pixels\n', width, height);
    fprintf('Sprite size: %d x %d pixels\n', SPRITE_SIZE, SPRITE_SIZE);
    fprintf('Grid: %d columns x %d rows\n', numCols, numRows);
    fprintf('Total sprites: %d\n', totalSprites);
    fprintf('========================================\n\n');
    
    % Print sprite ID map
    fprintf('SPRITE ID MAP:\n');
    fprintf('==============\n');
    for row = 1:numRows
        fprintf('Row %2d: ', row);
        for col = 1:numCols
            spriteID = (row - 1) * numCols + col;
            fprintf('%3d ', spriteID);
        end
        fprintf('\n');
    end
    fprintf('\n');
    
    % Create figure with sprite sheet
    fig = figure('Name', 'MathRogue Sprites - CLICK to get ID', ...
                 'NumberTitle', 'off', ...
                 'Position', [100, 100, 800, 600]);
    
    imshow(img, 'InitialMagnification', 'fit');
    hold on;
    
    % Draw grid with sprite IDs
    for row = 1:numRows
        for col = 1:numCols
            x = (col - 1) * SPRITE_SIZE;
            y = (row - 1) * SPRITE_SIZE;
            spriteID = (row - 1) * numCols + col;
            
            % Draw rectangle
            rectangle('Position', [x + 0.5, y + 0.5, SPRITE_SIZE - 1, SPRITE_SIZE - 1], ...
                     'EdgeColor', 'cyan', 'LineWidth', 1);
            
            % Add ID label
            text(x + SPRITE_SIZE/2, y + SPRITE_SIZE/2, num2str(spriteID), ...
                 'Color', 'yellow', 'FontSize', 8, ...
                 'HorizontalAlignment', 'center', ...
                 'VerticalAlignment', 'middle', ...
                 'FontWeight', 'bold');
        end
    end
    
    title(sprintf('CLICK on any sprite to see its ID | %d cols x %d rows = %d sprites', ...
          numCols, numRows, totalSprites), 'FontSize', 14, 'Color', 'white');
    
    % Set up click callback
    set(fig, 'WindowButtonDownFcn', @(src, evt) spriteClick(evt, numCols, SPRITE_SIZE));
    
    % Print helpful info
    fprintf('CLICK on any sprite in the figure to see its ID!\n\n');
    fprintf('Common sprite locations (estimates):\n');
    fprintf('  Row 1: Colored orbs (red, orange, yellow, green, blue)\n');
    fprintf('  Row 2: Fire/flame effects\n');
    fprintf('  Row 5: Characters (wizard, knight, etc.)\n');
    fprintf('  Row 6: Creatures/enemies\n');
    fprintf('  Row 7: Items (star, key, potion, sword, chest)\n');
    fprintf('  Row 8: Colored blocks (for terrain)\n');
    fprintf('========================================\n');
end

function spriteClick(evt, numCols, SPRITE_SIZE)
    % Get click coordinates
    clickPoint = evt.IntersectionPoint;
    x = clickPoint(1);
    y = clickPoint(2);
    
    % Calculate sprite position
    col = floor(x / SPRITE_SIZE) + 1;
    row = floor(y / SPRITE_SIZE) + 1;
    
    % Calculate sprite ID
    spriteID = (row - 1) * numCols + col;
    
    % Display result
    fprintf('\n>>> CLICKED: Row %d, Col %d => SPRITE ID = %d <<<\n', row, col, spriteID);
    fprintf('    Use this in MathDungeon.m like: PLAYER = %d;\n', spriteID);
end
