% testSprites.m - Display the FULL retro_pack.png sprite sheet
% Shows all sprites at once with ID numbers
clc;

% Load the sprite sheet
spritePath = 'retro_images (1)/retro_pack.png';

% Read the image to get dimensions
img = imread(spritePath);
[imgH, imgW, ~] = size(img);

% Calculate sprite sheet dimensions (16x16 sprites with 1px gaps)
spriteSize = 16;
gap = 1;
numCols = floor((imgW + gap) / (spriteSize + gap));
numRows = floor((imgH + gap) / (spriteSize + gap));
totalSprites = numCols * numRows;

fprintf('=== RETRO PACK SPRITE SHEET ===\n');
fprintf('Image size: %d x %d pixels\n', imgW, imgH);
fprintf('Sprite size: %dx%d with %dpx gaps\n', spriteSize, spriteSize, gap);
fprintf('Grid: %d columns x %d rows = %d total sprites\n\n', numCols, numRows, totalSprites);

% Create game engine with small zoom to fit everything
game = simpleGameEngine(spritePath, spriteSize, spriteSize, 1, [30, 30, 40]);

% Create grid showing ALL sprites in order
spriteGrid = zeros(numRows, numCols);
for r = 1:numRows
    for c = 1:numCols
        spriteGrid(r, c) = (r-1) * numCols + c;
    end
end

% Draw the full sheet
drawScene(game, spriteGrid);
title(sprintf('FULL SPRITE SHEET: %d sprites (%d cols x %d rows) | Sprite ID = (row-1)*%d + col', ...
      totalSprites, numCols, numRows, numCols), 'FontSize', 11);

% Print reference grid
fprintf('SPRITE ID REFERENCE:\n');
fprintf('Formula: ID = (row-1) * %d + column\n\n', numCols);

fprintf('Row ranges:\n');
for r = 1:numRows
    startID = (r-1) * numCols + 1;
    endID = r * numCols;
    fprintf('  Row %2d: sprites %3d - %3d\n', r, startID, endID);
end

fprintf('\n=== QUICK REFERENCE ===\n');
fprintf('To find sprite ID: count row (top=1), count column (left=1)\n');
fprintf('ID = (row - 1) * %d + column\n', numCols);
fprintf('\nExample: Row 4, Column 10 = (4-1)*%d + 10 = %d\n', numCols, 3*numCols + 10);
