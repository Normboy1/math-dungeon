% MathBattle.m
% Wave-based math combat game with bosses
% Progress through addition, subtraction, multiplication, and division

function MathBattle()
    clc;
    clear;
    
    % Initialize variables
    playerHealth = 100;
    playerMaxHealth = 100;
    normalEnemyHealth = 50;
    normalEnemyMaxHealth = 50;
    bossHealth1 = 250;
    bossHealth2 = 250;
    bossHealth3 = 250;
    finalBossHealth = 350;
    waveCount = 0;
    enemyCount = 1;
    PlayerDmg = 50/3;
    score = 0;
    
    % Title screen
    fprintf('========================================\n');
    fprintf('           MATH BATTLE\n');
    fprintf('========================================\n');
    fprintf('Defeat enemies by solving math problems!\n');
    fprintf('Wrong answers = you take damage!\n');
    fprintf('========================================\n\n');
    
    % Tutorial prompt
    tutorialChoice = input('Would you like a tutorial? (y/n): ', 's');
    if strcmpi(tutorialChoice, 'y')
        showTutorial();
    end
    
    fprintf('\n*** GAME START ***\n\n');
    
    % =============================================
    % PHASE 1: Waves 1-10 (Addition Problems)
    % =============================================
    fprintf('=== PHASE 1: ADDITION ===\n\n');
    
    while waveCount < 10 && playerHealth > 0
        waveCount = waveCount + 1;
        
        % Update enemy count based on wave
        if waveCount >= 8
            enemyCount = 4;
        elseif waveCount >= 5
            enemyCount = 3;
        elseif waveCount >= 2
            enemyCount = 2;
        else
            enemyCount = 1;
        end
        
        fprintf('--- Wave %d (%d enemies) ---\n', waveCount, enemyCount);
        
        % Fight all enemies in this wave
        for e = 1:enemyCount
            currentEnemyHealth = normalEnemyMaxHealth;
            fprintf('Enemy %d/%d appears!\n', e, enemyCount);
            
            while currentEnemyHealth > 0 && playerHealth > 0
                % Generate new random numbers for each problem
                x1 = randi([1, 50 + waveCount * 10]);
                x2 = randi([1, 50 + waveCount * 10]);
                
                % Display problem and get answer
                fprintf('Your HP: %d/%d | Enemy HP: %d/%d\n', playerHealth, playerMaxHealth, currentEnemyHealth, normalEnemyMaxHealth);
                userAnswer = input(sprintf('What is %d + %d? ', x1, x2));
                
                if userAnswer == x1 + x2
                    fprintf('Correct! You deal %.0f damage!\n', PlayerDmg);
                    currentEnemyHealth = currentEnemyHealth - PlayerDmg;
                    score = score + 10;
                else
                    fprintf('Incorrect! The answer was %d. Attack missed!\n', x1 + x2);
                    playerHealth = playerHealth - 10;
                end
                
                if currentEnemyHealth <= 0
                    fprintf('Enemy defeated!\n\n');
                end
            end
            
            if playerHealth <= 0
                gameOver(score, waveCount);
                return;
            end
        end
    end
    
    % =============================================
    % BOSS 1: Addition Boss
    % =============================================
    fprintf('\n*** BOSS BATTLE 1 ***\n');
    fprintf('The Addition Master appears!\n\n');
    
    while bossHealth1 > 0 && playerHealth > 0
        x1 = randi([1, 200]);
        x2 = randi([1, 200]);
        
        fprintf('Your HP: %d/%d | Boss HP: %d/250\n', playerHealth, playerMaxHealth, bossHealth1);
        userAnswer = input(sprintf('What is %d + %d? ', x1, x2));
        
        if userAnswer == x1 + x2
            fprintf('Correct! You deal %.0f damage!\n', PlayerDmg);
            bossHealth1 = bossHealth1 - PlayerDmg;
            score = score + 20;
        else
            fprintf('Incorrect! The answer was %d. Boss attacks!\n', x1 + x2);
            playerHealth = playerHealth - 15;
        end
    end
    
    if playerHealth <= 0
        gameOver(score, waveCount);
        return;
    end
    
    fprintf('\n*** BOSS 1 DEFEATED! ***\n');
    fprintf('You recover some health!\n\n');
    playerHealth = min(playerHealth + 30, playerMaxHealth);
    score = score + 100;
    
    % =============================================
    % PHASE 2: Waves 11-20 (Subtraction Problems)
    % =============================================
    fprintf('=== PHASE 2: SUBTRACTION ===\n\n');
    enemyCount = 1;
    
    while waveCount < 20 && playerHealth > 0
        waveCount = waveCount + 1;
        
        % Update enemy count
        if waveCount >= 18
            enemyCount = 4;
        elseif waveCount >= 15
            enemyCount = 3;
        elseif waveCount >= 12
            enemyCount = 2;
        else
            enemyCount = 1;
        end
        
        fprintf('--- Wave %d (%d enemies) ---\n', waveCount, enemyCount);
        
        for e = 1:enemyCount
            currentEnemyHealth = normalEnemyMaxHealth;
            fprintf('Enemy %d/%d appears!\n', e, enemyCount);
            
            while currentEnemyHealth > 0 && playerHealth > 0
                x1 = randi([50, 200]);
                x2 = randi([1, x1]);  % Ensure positive result
                
                fprintf('Your HP: %d/%d | Enemy HP: %d/%d\n', playerHealth, playerMaxHealth, currentEnemyHealth, normalEnemyMaxHealth);
                userAnswer = input(sprintf('What is %d - %d? ', x1, x2));
                
                if userAnswer == x1 - x2
                    fprintf('Correct! You deal %.0f damage!\n', PlayerDmg);
                    currentEnemyHealth = currentEnemyHealth - PlayerDmg;
                    score = score + 10;
                else
                    fprintf('Incorrect! The answer was %d. Attack missed!\n', x1 - x2);
                    playerHealth = playerHealth - 10;
                end
                
                if currentEnemyHealth <= 0
                    fprintf('Enemy defeated!\n\n');
                end
            end
            
            if playerHealth <= 0
                gameOver(score, waveCount);
                return;
            end
        end
    end
    
    % =============================================
    % BOSS 2: Subtraction Boss
    % =============================================
    fprintf('\n*** BOSS BATTLE 2 ***\n');
    fprintf('The Subtraction Sorcerer appears!\n\n');
    
    while bossHealth2 > 0 && playerHealth > 0
        x1 = randi([100, 300]);
        x2 = randi([1, x1]);
        
        fprintf('Your HP: %d/%d | Boss HP: %d/250\n', playerHealth, playerMaxHealth, bossHealth2);
        userAnswer = input(sprintf('What is %d - %d? ', x1, x2));
        
        if userAnswer == x1 - x2
            fprintf('Correct! You deal %.0f damage!\n', PlayerDmg);
            bossHealth2 = bossHealth2 - PlayerDmg;
            score = score + 20;
        else
            fprintf('Incorrect! The answer was %d. Boss attacks!\n', x1 - x2);
            playerHealth = playerHealth - 15;
        end
    end
    
    if playerHealth <= 0
        gameOver(score, waveCount);
        return;
    end
    
    fprintf('\n*** BOSS 2 DEFEATED! ***\n');
    fprintf('You recover some health!\n\n');
    playerHealth = min(playerHealth + 30, playerMaxHealth);
    score = score + 100;
    
    % =============================================
    % PHASE 3: Waves 21-30 (Multiplication Problems)
    % =============================================
    fprintf('=== PHASE 3: MULTIPLICATION ===\n\n');
    enemyCount = 1;
    
    while waveCount < 30 && playerHealth > 0
        waveCount = waveCount + 1;
        
        % Update enemy count
        if waveCount >= 28
            enemyCount = 5;
        elseif waveCount >= 25
            enemyCount = 4;
        elseif waveCount >= 22
            enemyCount = 3;
        else
            enemyCount = 1;
        end
        
        fprintf('--- Wave %d (%d enemies) ---\n', waveCount, enemyCount);
        
        for e = 1:enemyCount
            currentEnemyHealth = normalEnemyMaxHealth;
            fprintf('Enemy %d/%d appears!\n', e, enemyCount);
            
            while currentEnemyHealth > 0 && playerHealth > 0
                x1 = randi([2, 12 + floor(waveCount/5)]);
                x2 = randi([2, 12 + floor(waveCount/5)]);
                
                fprintf('Your HP: %d/%d | Enemy HP: %d/%d\n', playerHealth, playerMaxHealth, currentEnemyHealth, normalEnemyMaxHealth);
                userAnswer = input(sprintf('What is %d x %d? ', x1, x2));
                
                if userAnswer == x1 * x2
                    fprintf('Correct! You deal %.0f damage!\n', PlayerDmg);
                    currentEnemyHealth = currentEnemyHealth - PlayerDmg;
                    score = score + 10;
                else
                    fprintf('Incorrect! The answer was %d. Attack missed!\n', x1 * x2);
                    playerHealth = playerHealth - 10;
                end
                
                if currentEnemyHealth <= 0
                    fprintf('Enemy defeated!\n\n');
                end
            end
            
            if playerHealth <= 0
                gameOver(score, waveCount);
                return;
            end
        end
    end
    
    % =============================================
    % BOSS 3: Multiplication Boss
    % =============================================
    fprintf('\n*** BOSS BATTLE 3 ***\n');
    fprintf('The Multiplication Mage appears!\n\n');
    
    while bossHealth3 > 0 && playerHealth > 0
        x1 = randi([5, 15]);
        x2 = randi([5, 15]);
        
        fprintf('Your HP: %d/%d | Boss HP: %d/250\n', playerHealth, playerMaxHealth, bossHealth3);
        userAnswer = input(sprintf('What is %d x %d? ', x1, x2));
        
        if userAnswer == x1 * x2
            fprintf('Correct! You deal %.0f damage!\n', PlayerDmg);
            bossHealth3 = bossHealth3 - PlayerDmg;
            score = score + 20;
        else
            fprintf('Incorrect! The answer was %d. Boss attacks!\n', x1 * x2);
            playerHealth = playerHealth - 15;
        end
    end
    
    if playerHealth <= 0
        gameOver(score, waveCount);
        return;
    end
    
    fprintf('\n*** BOSS 3 DEFEATED! ***\n');
    fprintf('You recover some health!\n\n');
    playerHealth = min(playerHealth + 30, playerMaxHealth);
    score = score + 100;
    
    % =============================================
    % FINAL BOSS: Division Problems
    % =============================================
    fprintf('\n========================================\n');
    fprintf('*** FINAL BOSS: THE DIVISION DEMON ***\n');
    fprintf('========================================\n\n');
    
    while finalBossHealth > 0 && playerHealth > 0
        % Generate division problem with clean answer
        x2 = randi([2, 12]);
        answer = randi([2, 20]);
        x1 = x2 * answer;
        
        fprintf('Your HP: %d/%d | FINAL BOSS HP: %d/350\n', playerHealth, playerMaxHealth, finalBossHealth);
        userAnswer = input(sprintf('What is %d ÷ %d? ', x1, x2));
        
        if userAnswer == answer
            fprintf('Correct! You deal %.0f damage!\n', PlayerDmg);
            finalBossHealth = finalBossHealth - PlayerDmg;
            score = score + 25;
        else
            fprintf('Incorrect! The answer was %d. Boss attacks!\n', answer);
            playerHealth = playerHealth - 20;
        end
    end
    
    if playerHealth <= 0
        gameOver(score, waveCount);
        return;
    end
    
    % Victory!
    fprintf('\n========================================\n');
    fprintf('*** VICTORY! ***\n');
    fprintf('========================================\n');
    fprintf('You defeated the Division Demon!\n');
    fprintf('Final Score: %d\n', score + 500);
    fprintf('Waves Completed: 30\n');
    fprintf('Bosses Defeated: 4\n');
    fprintf('========================================\n');
    fprintf('Congratulations, Math Champion!\n');
end

%% Tutorial function
function showTutorial()
    fprintf('\n=== TUTORIAL ===\n');
    fprintf('1. You will face waves of enemies\n');
    fprintf('2. Each enemy requires solving math problems to defeat\n');
    fprintf('3. Correct answers deal damage to enemies\n');
    fprintf('4. Wrong answers cause YOU to take damage\n');
    fprintf('5. After every 10 waves, you face a BOSS\n');
    fprintf('6. Bosses have more health and deal more damage\n');
    fprintf('7. Problem types progress:\n');
    fprintf('   - Waves 1-10: Addition\n');
    fprintf('   - Waves 11-20: Subtraction\n');
    fprintf('   - Waves 21-30: Multiplication\n');
    fprintf('   - Final Boss: Division\n');
    fprintf('================\n');
    input('Press Enter to start the game...');
end

%% Game Over function
function gameOver(score, wave)
    fprintf('\n========================================\n');
    fprintf('*** GAME OVER ***\n');
    fprintf('========================================\n');
    fprintf('You were defeated!\n');
    fprintf('Final Score: %d\n', score);
    fprintf('Waves Reached: %d\n', wave);
    fprintf('========================================\n');
    fprintf('Better luck next time!\n');
end
