% SpriteViewer.m
% Interactive sprite viewer for MathRogueSheetRevised (1).png
% Shows all sprite IDs and tests the ElementSystem

function SpriteViewer()
    clc;
    
    % Load sprite sheet
    spriteSheet = 'MathRogueSheetRevised (1).png';
    if ~isfile(spriteSheet)
        error('Cannot find %s!', spriteSheet);
    end
    
    img = imread(spriteSheet);
    [imgH, imgW, ~] = size(img);
    
    % Sprite parameters - 10x10 grid
    % TRY ADJUSTING THESE VALUES IF ALIGNMENT IS OFF:
    SPRITE_SIZE = 16;   % Size of each sprite (try 16 or 17)
    GAP = 1;            % Gap between sprites (try 0, 1, or 2)
    OFFSET_X = 0;       % X offset from left edge (try 0 or 1)
    OFFSET_Y = 0;       % Y offset from top edge (try 0 or 1)
    
    % Fixed 10x10 grid
    NUM_COLS = 10;
    NUM_ROWS = 10;
    CELL_SIZE = SPRITE_SIZE + GAP;
    
    % Print image info to help debug
    fprintf('DEBUG: Image is %d x %d pixels\n', imgW, imgH);
    fprintf('DEBUG: Expected size with GAP=%d: %d x %d\n', GAP, NUM_COLS * CELL_SIZE, NUM_ROWS * CELL_SIZE);
    fprintf('DEBUG: Try adjusting GAP if sprites are misaligned\n\n');
    
    TOTAL_SPRITES = NUM_ROWS * NUM_COLS;
    
    fprintf('Sprite Sheet: %s\n', spriteSheet);
    fprintf('Image Size: %d x %d pixels\n', imgW, imgH);
    fprintf('Sprite Size: %d x %d\n', SPRITE_SIZE, SPRITE_SIZE);
    fprintf('Grid: %d rows x %d columns = %d sprites\n\n', NUM_ROWS, NUM_COLS, TOTAL_SPRITES);
    
    % Create main figure
    fig = figure('Name', 'Sprite Viewer - MathRogueSheetRevised', ...
                 'NumberTitle', 'off', ...
                 'Position', [50, 50, 1200, 800], ...
                 'Color', [0.2 0.2 0.25]);
    
    % Create tabs
    tabGroup = uitabgroup(fig);
    
    % Tab 1: Full Sprite Grid
    tab1 = uitab(tabGroup, 'Title', 'Sprite Grid', 'BackgroundColor', [0.2 0.2 0.25]);
    
    % Tab 2: Sprite Categories
    tab2 = uitab(tabGroup, 'Title', 'Categories', 'BackgroundColor', [0.2 0.2 0.25]);
    
    % Tab 3: Element System Test
    tab3 = uitab(tabGroup, 'Title', 'Element System', 'BackgroundColor', [0.2 0.2 0.25]);
    
    % Tab 4: Raw Image (for debugging alignment)
    tab4 = uitab(tabGroup, 'Title', 'Raw Image', 'BackgroundColor', [0.2 0.2 0.25]);
    
    %% TAB 4: RAW IMAGE WITH GRID OVERLAY
    ax4 = axes(tab4, 'Position', [0.05 0.1 0.9 0.85]);
    imshow(img, 'Parent', ax4);
    hold(ax4, 'on');
    
    % Draw grid lines to show sprite boundaries
    for i = 0:NUM_COLS
        x = OFFSET_X + i * CELL_SIZE;
        line(ax4, [x x], [0 imgH], 'Color', 'yellow', 'LineWidth', 0.5);
    end
    for i = 0:NUM_ROWS
        y = OFFSET_Y + i * CELL_SIZE;
        line(ax4, [0 imgW], [y y], 'Color', 'yellow', 'LineWidth', 0.5);
    end
    hold(ax4, 'off');
    
    title(ax4, sprintf('Raw Image with Grid (GAP=%d, CELL=%d) - Yellow lines should align with sprite edges', GAP, CELL_SIZE), ...
          'Color', 'white', 'FontSize', 12);
    
    % Controls to adjust alignment
    uicontrol(tab4, 'Style', 'text', ...
              'String', sprintf('If lines don''t align: Edit SpriteViewer.m and change GAP (currently %d). Try 0, 1, or 2.', GAP), ...
              'Position', [20, 10, 800, 30], ...
              'BackgroundColor', [0.2 0.2 0.25], ...
              'ForegroundColor', 'yellow', ...
              'FontSize', 11);
    
    %% TAB 1: SPRITE GRID
    ax1 = axes(tab1, 'Position', [0.02 0.1 0.96 0.85]);
    
    % Create grid display with labels
    DISPLAY_SIZE = 32;  % Larger display size for visibility
    LABEL_HEIGHT = 14;
    gridImg = ones(NUM_ROWS * (DISPLAY_SIZE + LABEL_HEIGHT), NUM_COLS * (DISPLAY_SIZE + 2), 3) * 0.2;
    
    for row = 1:NUM_ROWS
        for col = 1:NUM_COLS
            spriteID = (row - 1) * NUM_COLS + col;
            
            % Extract sprite from sheet using GAP and OFFSET
            y1 = OFFSET_Y + (row - 1) * CELL_SIZE + 1;
            y2 = y1 + SPRITE_SIZE - 1;
            x1 = OFFSET_X + (col - 1) * CELL_SIZE + 1;
            x2 = x1 + SPRITE_SIZE - 1;
            
            if y2 <= imgH && x2 <= imgW
                sprite = img(y1:y2, x1:x2, :);
                
                % Scale up sprite for better visibility
                sprite = imresize(sprite, [DISPLAY_SIZE, DISPLAY_SIZE], 'nearest');
                
                % Place in grid
                gy1 = (row - 1) * (DISPLAY_SIZE + LABEL_HEIGHT) + 1;
                gy2 = gy1 + DISPLAY_SIZE - 1;
                gx1 = (col - 1) * (DISPLAY_SIZE + 2) + 2;
                gx2 = gx1 + DISPLAY_SIZE - 1;
                
                gridImg(gy1:gy2, gx1:gx2, :) = double(sprite) / 255;
            end
        end
    end
    
    imshow(gridImg, 'Parent', ax1);
    hold(ax1, 'on');
    
    % Add sprite ID labels on the grid
    for row = 1:NUM_ROWS
        for col = 1:NUM_COLS
            spriteID = (row - 1) * NUM_COLS + col;
            
            % Position for label (below each sprite)
            labelX = (col - 0.5) * (DISPLAY_SIZE + 2);
            labelY = (row - 1) * (DISPLAY_SIZE + LABEL_HEIGHT) + DISPLAY_SIZE + 8;
            
            text(ax1, labelX, labelY, num2str(spriteID), ...
                 'Color', 'yellow', 'FontSize', 7, ...
                 'HorizontalAlignment', 'center', ...
                 'FontWeight', 'bold');
        end
    end
    hold(ax1, 'off');
    
    title(ax1, sprintf('Sprite Grid - %d sprites | Gap=%d | Click for details', TOTAL_SPRITES, GAP), ...
          'Color', 'white', 'FontSize', 14);
    
    % Add click callback for sprite selection
    set(ax1, 'ButtonDownFcn', @(src, evt) spriteClick(evt, NUM_COLS, DISPLAY_SIZE, LABEL_HEIGHT));
    set(get(ax1, 'Children'), 'ButtonDownFcn', @(src, evt) spriteClick(evt, NUM_COLS, DISPLAY_SIZE, LABEL_HEIGHT));
    
    % Add sprite ID reference text
    uicontrol(tab1, 'Style', 'text', ...
              'String', sprintf('Image: %dx%d | Sprites: %dx%d | Gap: %d | Formula: ID = (row-1) × %d + col', imgW, imgH, SPRITE_SIZE, SPRITE_SIZE, GAP, NUM_COLS), ...
              'Position', [20, 10, 600, 25], ...
              'BackgroundColor', [0.2 0.2 0.25], ...
              'ForegroundColor', 'white', ...
              'FontSize', 10, ...
              'HorizontalAlignment', 'left');
    
    % Selected sprite display
    uicontrol(tab1, 'Style', 'text', ...
              'String', 'Selected: None', ...
              'Position', [650, 10, 300, 25], ...
              'BackgroundColor', [0.2 0.2 0.25], ...
              'ForegroundColor', 'yellow', ...
              'FontSize', 12, ...
              'FontWeight', 'bold', ...
              'HorizontalAlignment', 'left', ...
              'Tag', 'selectedSprite');
    
    %% TAB 2: SPRITE CATEGORIES
    ax2 = axes(tab2, 'Position', [0.05 0.1 0.9 0.85]);
    axis(ax2, 'off');
    
    % Category reference
    categories = {
        'ELEMENTS', '4=Fire, 93=Earth, 92=Lightning, 94=Wind, 5=Neutral';
        'PLAYER', '70';
        'ENEMIES', '61=Tree, 62=Bird, 63=Knight, 64=Ghost, 99=Hidden';
        'BOSSES', '81=Earthworm, 82=Bird, 83=Snake, 84=Flame, 94=Final';
        'TERRAIN', '96=Wall, 95=Floor, 93=Exit, 92=Locked';
        'BORDERS', '79=TL, 80=TR, 89=BL, 90=BR, 99=Default';
        'ITEMS', '97=Gold, 3=Potion, 80=Chest, 79=Key, 1=Sword, 2=Mana';
    };
    
    yPos = 0.95;
    text(ax2, 0.5, yPos, 'SPRITE CATEGORIES', ...
         'FontSize', 18, 'FontWeight', 'bold', 'Color', 'white', ...
         'HorizontalAlignment', 'center');
    
    yPos = yPos - 0.08;
    for i = 1:size(categories, 1)
        text(ax2, 0.1, yPos, categories{i, 1}, ...
             'FontSize', 14, 'FontWeight', 'bold', 'Color', 'cyan', ...
             'HorizontalAlignment', 'left');
        text(ax2, 0.3, yPos, categories{i, 2}, ...
             'FontSize', 12, 'Color', 'white', ...
             'HorizontalAlignment', 'left');
        yPos = yPos - 0.1;
    end
    
    % Quick reference box
    text(ax2, 0.5, 0.15, 'QUICK REFERENCE', ...
         'FontSize', 14, 'FontWeight', 'bold', 'Color', 'yellow', ...
         'HorizontalAlignment', 'center');
    text(ax2, 0.5, 0.08, 'Row 1-5: Characters & Elements | Row 6-7: Enemies | Row 8-9: Bosses & Items', ...
         'FontSize', 11, 'Color', 'white', 'HorizontalAlignment', 'center');
    
    %% TAB 3: ELEMENT SYSTEM TEST
    ax3 = axes(tab3, 'Position', [0.05 0.4 0.9 0.55]);
    axis(ax3, 'off');
    
    % Element System Header
    text(ax3, 0.5, 0.95, 'ELEMENT SYSTEM TEST', ...
         'FontSize', 18, 'FontWeight', 'bold', 'Color', 'white', ...
         'HorizontalAlignment', 'center');
    
    % Element names and colors
    elements = {'Fire', 'Earth', 'Lightning', 'Wind', 'Neutral'};
    elemColors = {'red', [0.6 0.4 0.2], 'blue', 'white', 'gray'};
    elemIDs = [1, 2, 3, 4, 5];
    
    % Display elements
    text(ax3, 0.5, 0.8, 'Elements: Fire(1) → Earth(2) → Lightning(3) → Wind(4) → Fire(1)', ...
         'FontSize', 12, 'Color', 'cyan', 'HorizontalAlignment', 'center');
    text(ax3, 0.5, 0.7, 'Neutral(5) has no advantages or disadvantages', ...
         'FontSize', 11, 'Color', 'gray', 'HorizontalAlignment', 'center');
    
    % Advantage chart
    text(ax3, 0.5, 0.55, 'DAMAGE MULTIPLIERS:', ...
         'FontSize', 14, 'FontWeight', 'bold', 'Color', 'yellow', ...
         'HorizontalAlignment', 'center');
    
    text(ax3, 0.5, 0.45, 'Advantage: 1.5x damage | Disadvantage: 0.75x damage | Neutral: 1.0x', ...
         'FontSize', 11, 'Color', 'white', 'HorizontalAlignment', 'center');
    
    text(ax3, 0.5, 0.35, 'Fire attacks cause 10% recoil damage to user!', ...
         'FontSize', 11, 'Color', 'red', 'HorizontalAlignment', 'center');
    
    % Element selection buttons
    btnPanel = uipanel(tab3, 'Title', 'Test Element Attacks', ...
                       'Position', [0.1 0.05 0.8 0.3], ...
                       'BackgroundColor', [0.25 0.25 0.3], ...
                       'ForegroundColor', 'white');
    
    % Attacker selection
    uicontrol(btnPanel, 'Style', 'text', 'String', 'Attacker:', ...
              'Position', [20, 180, 80, 25], ...
              'BackgroundColor', [0.25 0.25 0.3], 'ForegroundColor', 'white');
    
    attackerPopup = uicontrol(btnPanel, 'Style', 'popupmenu', ...
                              'String', elements, ...
                              'Position', [100, 180, 120, 25], ...
                              'Tag', 'attacker');
    
    % Defender selection
    uicontrol(btnPanel, 'Style', 'text', 'String', 'Defender:', ...
              'Position', [250, 180, 80, 25], ...
              'BackgroundColor', [0.25 0.25 0.3], 'ForegroundColor', 'white');
    
    defenderPopup = uicontrol(btnPanel, 'Style', 'popupmenu', ...
                              'String', elements, ...
                              'Position', [330, 180, 120, 25], ...
                              'Value', 2, ...
                              'Tag', 'defender');
    
    % Base damage input
    uicontrol(btnPanel, 'Style', 'text', 'String', 'Base Damage:', ...
              'Position', [480, 180, 100, 25], ...
              'BackgroundColor', [0.25 0.25 0.3], 'ForegroundColor', 'white');
    
    damageInput = uicontrol(btnPanel, 'Style', 'edit', ...
                            'String', '20', ...
                            'Position', [580, 180, 60, 25], ...
                            'Tag', 'baseDamage');
    
    % Calculate button
    uicontrol(btnPanel, 'Style', 'pushbutton', ...
              'String', 'CALCULATE ATTACK', ...
              'Position', [680, 175, 150, 35], ...
              'FontWeight', 'bold', ...
              'BackgroundColor', [0.3 0.6 0.3], ...
              'ForegroundColor', 'white', ...
              'Callback', @calculateAttack);
    
    % Result display
    uicontrol(btnPanel, 'Style', 'text', ...
              'String', 'Click CALCULATE to test element interactions', ...
              'Position', [20, 20, 820, 120], ...
              'BackgroundColor', [0.2 0.2 0.25], ...
              'ForegroundColor', 'white', ...
              'FontSize', 12, ...
              'HorizontalAlignment', 'center', ...
              'Tag', 'resultText');
    
    % Print sprite reference to command window
    printSpriteReference();
end

function spriteClick(evt, numCols, displaySize, labelHeight)
    % Get click position
    pos = evt.IntersectionPoint;
    col = floor(pos(1) / (displaySize + 2)) + 1;
    row = floor(pos(2) / (displaySize + labelHeight)) + 1;
    
    % Calculate sprite ID
    spriteID = (row - 1) * numCols + col;
    
    % Update display
    selectedText = findobj('Tag', 'selectedSprite');
    if ~isempty(selectedText)
        set(selectedText, 'String', sprintf('Selected: ID = %d (Row %d, Col %d)', spriteID, row, col));
    end
    
    fprintf('Sprite ID: %d (Row %d, Col %d)\n', spriteID, row, col);
end

function calculateAttack(~, ~)
    % Get selections
    attackerPopup = findobj('Tag', 'attacker');
    defenderPopup = findobj('Tag', 'defender');
    damageInput = findobj('Tag', 'baseDamage');
    resultText = findobj('Tag', 'resultText');
    
    attacker = get(attackerPopup, 'Value');
    defender = get(defenderPopup, 'Value');
    baseDamage = str2double(get(damageInput, 'String'));
    
    if isnan(baseDamage)
        baseDamage = 20;
    end
    
    % Use ElementSystem to calculate
    try
        [damage, recoil] = ElementSystem('calculateAttack', attacker, defender, baseDamage);
        hasAdv = ElementSystem('hasAdvantage', attacker, defender);
        hasDisadv = ElementSystem('hasAdvantage', defender, attacker);
        attackerName = ElementSystem('getName', attacker);
        defenderName = ElementSystem('getName', defender);
        
        % Build result string
        if hasAdv
            advText = 'ADVANTAGE! (1.5x)';
            advColor = 'green';
        elseif hasDisadv
            advText = 'DISADVANTAGE (0.75x)';
            advColor = 'red';
        else
            advText = 'Neutral (1.0x)';
            advColor = 'white';
        end
        
        resultStr = sprintf('%s attacks %s!\n\nBase Damage: %d\n%s\nFinal Damage: %d', ...
                           attackerName, defenderName, baseDamage, advText, damage);
        
        if recoil > 0
            resultStr = sprintf('%s\n\nFire Recoil: -%d HP to attacker!', resultStr, recoil);
        end
        
        set(resultText, 'String', resultStr);
        
        % Also print to command window
        fprintf('\n=== ELEMENT ATTACK TEST ===\n');
        fprintf('%s vs %s\n', attackerName, defenderName);
        fprintf('Base: %d | Final: %d | Recoil: %d\n', baseDamage, damage, recoil);
        fprintf('%s\n', advText);
        
    catch ME
        set(resultText, 'String', sprintf('Error: %s\nMake sure ElementSystem.m exists!', ME.message));
    end
end

function printSpriteReference()
    fprintf('\n');
    fprintf('╔══════════════════════════════════════════════════════════════╗\n');
    fprintf('║           SPRITE ID REFERENCE - MathRogueSheetRevised        ║\n');
    fprintf('╠══════════════════════════════════════════════════════════════╣\n');
    fprintf('║  ELEMENTS:  Fire=4, Earth=93, Lightning=92, Wind=94, Neutral=5 ║\n');
    fprintf('║  PLAYER:    70                                               ║\n');
    fprintf('║  ENEMIES:   Tree=61, Bird=62, Knight=63, Ghost=64, Hidden=99 ║\n');
    fprintf('║  BOSSES:    Earthworm=81, Bird=82, Snake=83, Flame=84, Final=94 ║\n');
    fprintf('║  TERRAIN:   Wall=96, Floor=95, Exit=93, Locked=92            ║\n');
    fprintf('║  BORDERS:   TL=79, TR=80, BL=89, BR=90, Default=99           ║\n');
    fprintf('║  ITEMS:     Gold=97, Potion=3, Chest=80, Key=79, Sword=1, Mana=2 ║\n');
    fprintf('╠══════════════════════════════════════════════════════════════╣\n');
    fprintf('║  Formula: ID = (row-1) × 10 + col                            ║\n');
    fprintf('╚══════════════════════════════════════════════════════════════╝\n\n');
end
