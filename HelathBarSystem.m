function [HP, ENEMY_HP] = HelathBarSystem(hp, enemyHp)

    
    
    if state.hp==state.maxHp
            sprites.HP = 5;
        elseif state.hp<=state.maxHp*(13/14)
            sprites.HP = 6;
        elseif state.hp<=state.maxHp*(12/14)
            sprites.HP = 7;
        elseif state.hp<=state.maxHp*(11/14)
            sprites.HP = 8;
        elseif state.hp<=state.maxHp*(10/14)
            sprites.HP = 9;
        elseif state.hp<=state.maxHp*(9/14)
            sprites.HP = 10;
        elseif state.hp<=state.maxHp*(8/14)
            sprites.HP = 11;
        elseif state.hp<=state.maxHp*(7/14)
            sprites.HP = 12;
        elseif state.hp<=state.maxHp*(6/14)
            sprites.HP = 13;
        elseif state.hp<=state.maxHp*(5/14)
            sprites.HP = 14;
        elseif state.hp<=state.maxHp*(4/14)
            sprites.HP = 15;
        elseif state.hp<=state.maxHp*(3/14)
            sprites.HP = 16;
        elseif state.hp<=state.maxHp*(2/14)
            sprites.HP = 17;
        elseif state.hp<=state.maxHp*(1/14)
            sprites.HP = 18;
        elseif state.hp<=0
            sprites.HP = 19;
    end
if state.enemyHp==state.enemyMaxHp
            sprites.ENEMY_HP = 5;
        elseif state.enemyHp<=state.enemyMaxHp*(13/14)
            sprites.ENEMY_HP = 6;
        elseif state.enemyHp<=state.enemyMaxHp*(12/14)
            sprites.ENEMY_HP = 7;
        elseif state.enemyHp<=state.enemyMaxHp*(11/14)
            sprites.ENEMY_HP = 8;
        elseif state.enemyHp<=state.enemyMaxHp*(10/14)
            sprites.ENEMY_HP = 9;
        elseif state.enemyHp<=state.enemyMaxHp*(9/14)
            sprites.ENEMY_HP = 10;
        elseif state.enemyHp<=state.enemyMaxHp*(8/14)
            sprites.ENEMY_HP = 11;
        elseif state.enemyHp<=state.enemyMaxHp*(7/14)
            sprites.ENEMY_HP = 12;
        elseif state.enemyHp<=state.enemyMaxHp*(6/14)
            sprites.ENEMY_HP = 13;
        elseif state.enemyHp<=state.enemyMaxHp*(5/14)
            sprites.ENEMY_HP = 14;
        elseif state.enemyHp<=state.enemyMaxHp*(4/14)
            sprites.ENEMY_HP = 15;
        elseif state.enemyHp<=state.enemyMaxHp*(3/14)
            sprites.ENEMY_HP = 16;
        elseif state.enemyHp<=state.enemyMaxHp*(2/14)
            sprites.ENEMY_HP = 17;
        elseif state.enemyHp<=state.enemyMaxHp*(1/14)
            sprites.ENEMY_HP = 18;
        elseif state.enemyHp<=0
            sprites.ENEMY_HP = 19;
    end
end