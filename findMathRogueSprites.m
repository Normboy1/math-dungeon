% findMathRogueSprites.m
% Interactive tool to find sprite IDs in thumbnail_MathRogueSheet.png
% Click on any sprite to see its ID number

function findMathRogueSprites()
    % Load sprite sheet
    spritePath = 'thumbnail_MathRogueSheet.png';
    img = imread(spritePath);
    
    % Calculate grid dimensions - this sheet appears to use 16x16 sprites
    SPRITE_SIZE = 16;
    GAP = 0;  % No gap between sprites
    [height, width, ~] = size(img);
    
    numCols = floor(width / SPRITE_SIZE);
    numRows = floor(height / SPRITE_SIZE);
    
    fprintf('Sprite sheet: %d columns x %d rows = %d total sprites\n', numCols, numRows, numCols*numRows);
    fprintf('Image size: %d x %d pixels\n', width, height);
    
    % Create figure
    fig = figure('Name', 'MathRogue Sprite Finder - Click on any sprite', 'NumberTitle', 'off');
    imshow(img);
    hold on;
    
    % Draw grid and label sprites
    for row = 1:numRows
        for col = 1:numCols
            % Calculate pixel position
            x = (col - 1) * SPRITE_SIZE;
            y = (row - 1) * SPRITE_SIZE;
            
            % Calculate sprite ID (1-indexed, row-major)
            spriteID = (row - 1) * numCols + col;
            
            % Draw grid box
            rectangle('Position', [x, y, SPRITE_SIZE, SPRITE_SIZE], ...
                     'EdgeColor', 'cyan', 'LineWidth', 0.5);
            
            % Add sprite ID text
            text(x + SPRITE_SIZE/2, y + SPRITE_SIZE/2, num2str(spriteID), ...
                 'Color', 'yellow', 'FontSize', 7, 'HorizontalAlignment', 'center', ...
                 'FontWeight', 'bold', 'BackgroundColor', [0 0 0 0.5]);
        end
    end
    
    % Add click handler
    set(fig, 'WindowButtonDownFcn', @(src, evt) clickHandler(src, evt, numCols, SPRITE_SIZE, GAP));
    
    title(sprintf('Click any sprite to see its ID | %d columns x %d rows | Total: %d sprites', ...
          numCols, numRows, numCols*numRows), 'Color', 'white', 'FontSize', 12);
end

function clickHandler(~, evt, numCols, SPRITE_SIZE, GAP)
    % Get click position
    pos = evt.IntersectionPoint;
    x = pos(1);
    y = pos(2);
    
    % Calculate which sprite was clicked
    col = floor(x / SPRITE_SIZE) + 1;
    row = floor(y / SPRITE_SIZE) + 1;
    
    % Calculate sprite ID
    spriteID = (row - 1) * numCols + col;
    
    % Display result
    fprintf('\n========================================\n');
    fprintf('CLICKED: Row %d, Column %d\n', row, col);
    fprintf('SPRITE ID = %d\n', spriteID);
    fprintf('========================================\n');
end
