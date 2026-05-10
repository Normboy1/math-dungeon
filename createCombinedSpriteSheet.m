% createCombinedSpriteSheet.m
% Combines retro_pack.png and thumbnail_MathRogueSheet.png into one sheet
% for use with MathBattleRPG

function createCombinedSpriteSheet()
    clc;
    fprintf('=== Combined Sprite Sheet Creator ===\n\n');
    
    % Load both sprite sheets
    primaryPath = 'retro_images (1)/retro_pack.png';
    secondaryPath = 'thumbnail_MathRogueSheet.png';
    outputPath = 'MathBattleRPG_sprites.png';
    
    % Check files exist
    if ~isfile(primaryPath)
        error('Cannot find retro_pack.png at: %s', primaryPath);
    end
    if ~isfile(secondaryPath)
        error('Cannot find MathRogueSheet at: %s', secondaryPath);
    end
    
    % Load images
    fprintf('Loading retro_pack.png...\n');
    [retroImg, ~, retroAlpha] = imread(primaryPath);
    
    fprintf('Loading thumbnail_MathRogueSheet.png...\n');
    [rogueImg, ~, rogueAlpha] = imread(secondaryPath);
    
    % Get dimensions
    fprintf('\nRetro pack size: %d x %d\n', size(retroImg, 2), size(retroImg, 1));
    fprintf('MathRogue size: %d x %d\n', size(rogueImg, 2), size(rogueImg, 1));
    
    % Sprite size (16x16 with 1px gap for retro, 16x16 no gap for rogue)
    SPRITE_SIZE = 16;
    RETRO_GAP = 1;  % retro_pack has 1px gaps
    ROGUE_GAP = 0;  % MathRogue has no gaps
    
    % Calculate retro pack grid
    retroCols = floor((size(retroImg, 2) + RETRO_GAP) / (SPRITE_SIZE + RETRO_GAP));
    retroRows = floor((size(retroImg, 1) + RETRO_GAP) / (SPRITE_SIZE + RETRO_GAP));
    retroTotal = retroCols * retroRows;
    fprintf('Retro pack: %d cols x %d rows = %d sprites\n', retroCols, retroRows, retroTotal);
    
    % Calculate MathRogue grid
    rogueCols = floor(size(rogueImg, 2) / SPRITE_SIZE);
    rogueRows = floor(size(rogueImg, 1) / SPRITE_SIZE);
    rogueTotal = rogueCols * rogueRows;
    fprintf('MathRogue: %d cols x %d rows = %d sprites\n', rogueCols, rogueRows, rogueTotal);
    
    % Create combined sheet
    % Keep retro pack as-is, append MathRogue sprites below
    % We'll use the same format as retro (with 1px gaps)
    
    totalSprites = retroTotal + rogueTotal;
    combinedCols = retroCols;  % Keep same width
    combinedRows = retroRows + ceil(rogueTotal / combinedCols);
    
    % Create output image (with gaps)
    outWidth = combinedCols * (SPRITE_SIZE + RETRO_GAP) - RETRO_GAP;
    outHeight = combinedRows * (SPRITE_SIZE + RETRO_GAP) - RETRO_GAP;
    
    % Initialize with transparent/background color
    combinedImg = uint8(zeros(outHeight, outWidth, 3));
    combinedAlpha = uint8(zeros(outHeight, outWidth));
    
    % Copy retro pack (already has correct format)
    retroHeight = size(retroImg, 1);
    retroWidth = size(retroImg, 2);
    combinedImg(1:retroHeight, 1:retroWidth, :) = retroImg;
    if ~isempty(retroAlpha)
        combinedAlpha(1:retroHeight, 1:retroWidth) = retroAlpha;
    else
        combinedAlpha(1:retroHeight, 1:retroWidth) = 255;
    end
    
    % Copy MathRogue sprites into new rows
    fprintf('\nCopying MathRogue sprites...\n');
    rogueStartRow = retroRows + 1;  % 1-indexed sprite row
    
    spriteIdx = 0;
    for srcRow = 1:rogueRows
        for srcCol = 1:rogueCols
            % Source position in MathRogue (no gaps)
            srcY = (srcRow - 1) * SPRITE_SIZE + 1;
            srcX = (srcCol - 1) * SPRITE_SIZE + 1;
            
            % Destination position in combined (with gaps)
            destSpriteRow = rogueStartRow + floor(spriteIdx / combinedCols);
            destSpriteCol = mod(spriteIdx, combinedCols) + 1;
            
            destY = (destSpriteRow - 1) * (SPRITE_SIZE + RETRO_GAP) + 1;
            destX = (destSpriteCol - 1) * (SPRITE_SIZE + RETRO_GAP) + 1;
            
            % Check bounds
            if destY + SPRITE_SIZE - 1 <= outHeight && destX + SPRITE_SIZE - 1 <= outWidth
                % Copy sprite
                combinedImg(destY:destY+SPRITE_SIZE-1, destX:destX+SPRITE_SIZE-1, :) = ...
                    rogueImg(srcY:srcY+SPRITE_SIZE-1, srcX:srcX+SPRITE_SIZE-1, :);
                
                if ~isempty(rogueAlpha)
                    combinedAlpha(destY:destY+SPRITE_SIZE-1, destX:destX+SPRITE_SIZE-1) = ...
                        rogueAlpha(srcY:srcY+SPRITE_SIZE-1, srcX:srcX+SPRITE_SIZE-1);
                else
                    combinedAlpha(destY:destY+SPRITE_SIZE-1, destX:destX+SPRITE_SIZE-1) = 255;
                end
            end
            
            spriteIdx = spriteIdx + 1;
        end
    end
    
    % Save combined sheet
    fprintf('\nSaving combined sheet to: %s\n', outputPath);
    imwrite(combinedImg, outputPath, 'Alpha', combinedAlpha);
    
    % Calculate new sprite IDs for MathRogue assets
    fprintf('\n=== NEW SPRITE ID MAPPING ===\n');
    fprintf('Retro pack sprites: 1 to %d (unchanged)\n', retroTotal);
    fprintf('MathRogue sprites start at: %d\n', retroTotal + 1);
    fprintf('\n');
    
    % MathRogue element orbs (assuming row 1 of MathRogue)
    rogueOffset = retroTotal;
    fprintf('--- MATHROGUE SPRITE IDS (add %d to original ID) ---\n', rogueOffset);
    fprintf('If MathRogue element orbs are at IDs 1-4:\n');
    fprintf('  FIRE = %d\n', rogueOffset + 1);
    fprintf('  EARTH = %d\n', rogueOffset + 2);
    fprintf('  LIGHTNING = %d\n', rogueOffset + 3);
    fprintf('  WIND = %d\n', rogueOffset + 4);
    fprintf('  NEUTRAL = %d\n', rogueOffset + 5);
    fprintf('\n');
    
    % Display the combined sheet
    figure('Name', 'Combined Sprite Sheet', 'NumberTitle', 'off');
    imshow(combinedImg);
    title(sprintf('Combined Sheet: %d x %d (%d total sprites)', outWidth, outHeight, totalSprites));
    
    fprintf('Done! Use MathBattleRPG_sprites.png as your sprite sheet.\n');
    fprintf('MathRogue sprites start at ID %d\n', rogueOffset + 1);
end
