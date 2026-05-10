% findSprites.m
% Interactive tool to find sprite IDs in retro_pack.png
% Click on any sprite to see its ID number

function findSprites()
    % Load sprite sheet
    spritePath = 'retro_images (1)/retro_pack.png';
    img = imread(spritePath);
    
    % Calculate grid dimensions
    SPRITE_SIZE = 16;
    GAP = 1;
    [height, width, ~] = size(img);
    
    numCols = floor((width + 1) / (SPRITE_SIZE + GAP));
    numRows = floor((height + 1) / (SPRITE_SIZE + GAP));
    
    fprintf('Sprite sheet: %d columns x %d rows = %d total sprites\n', numCols, numRows, numCols*numRows);
    
    % Create figure
    fig = figure('Name', 'Sprite Finder - Click on any sprite', 'NumberTitle', 'off');
    imshow(img);
    hold on;
    
    % Draw grid and label sprites
    for row = 1:numRows
        for col = 1:numCols
            % Calculate pixel position
            x = (col - 1) * (SPRITE_SIZE + GAP);
            y = (row - 1) * (SPRITE_SIZE + GAP);
            
            % Calculate sprite ID
            spriteID = (row - 1) * numCols + col;
            
            % Draw grid box
            rectangle('Position', [x, y, SPRITE_SIZE, SPRITE_SIZE], ...
                     'EdgeColor', 'cyan', 'LineWidth', 0.5);
            
            % Add sprite ID text (every 4th sprite to avoid clutter)
            if mod(spriteID, 4) == 1
                text(x + SPRITE_SIZE/2, y + SPRITE_SIZE/2, num2str(spriteID), ...
                     'Color', 'yellow', 'FontSize', 6, 'HorizontalAlignment', 'center', ...
                     'FontWeight', 'bold');
            end
        end
    end
    
    % Add click handler
    set(fig, 'WindowButtonDownFcn', @(src, evt) clickHandler(src, evt, numCols, SPRITE_SIZE, GAP));
    
    title(sprintf('Click any sprite to see its ID | Total sprites: %d', numCols*numRows), ...
          'Color', 'white', 'FontSize', 12);
end

function clickHandler(~, evt, numCols, SPRITE_SIZE, GAP)
    % Get click position
    pos = evt.IntersectionPoint;
    x = pos(1);
    y = pos(2);
    
    % Calculate which sprite was clicked
    col = floor(x / (SPRITE_SIZE + GAP)) + 1;
    row = floor(y / (SPRITE_SIZE + GAP)) + 1;
    
    % Calculate sprite ID
    spriteID = (row - 1) * numCols + col;
    
    % Display result
    fprintf('\n========================================\n');
    fprintf('CLICKED: Row %d, Column %d\n', row, col);
    fprintf('SPRITE ID = %d\n', spriteID);
    fprintf('========================================\n');
    fprintf('Copy this to MathDungeon.m:\n');
    fprintf('  HEART = %d;   %% if this is the red heart\n', spriteID);
    fprintf('  GOLD = %d;    %% if this is the gold coin\n', spriteID);
    fprintf('  EXIT = %d;    %% if this is the door\n', spriteID);
    fprintf('========================================\n\n');
end
