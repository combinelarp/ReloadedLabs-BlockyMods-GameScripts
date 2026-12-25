--region *.lua
--Date
--此文件由[BabeLua]插件自动生成
require "config.GameConfig"

PlayerClassInfo = {}

PlayerClassInfo.default = 0
PlayerClassInfo.warrior = 1
PlayerClassInfo.tanker = 2
PlayerClassInfo.swordsman = 3
PlayerClassInfo.archer = 4
PlayerClassInfo.priest = 5
PlayerClassInfo.assassin = 6
PlayerClassInfo.blackmage = 7
PlayerClassInfo.devilwarrior = 8
PlayerClassInfo.bomber = 9
PlayerClassInfo.godarcher = 10

PlayerClassInfo.Classes = {}

function PlayerClassInfo.setItem(class, player)
    if (class > 0 and class <= 10) then
        for i, v in pairs(GameConfig.clzItems[class]) do
            player:addItem(v.id, v.num, 0)
        end
    end

    if (class == 5) then
        player:addItem(527, 1, 0)
    elseif (class == 6) then
        player:addEchantmentItem(268, 1, 0, 16, 1)
        player:addItem(512, 1, 0)
    elseif (class == 7) then
        player:addItem(529, 3, 0)
    elseif (class == 8) then
        player:addEchantmentItem(299, 1, 0, 0, 1)
        player:addEchantmentItem(275, 1, 0, 16, 1)
    elseif (class == 10) then
        player:addEchantmentItem(261, 1, 0, 50, 1)
    end
end


function PlayerClassInfo:addClasses(platformId, classInfo)
    self.Classes[tostring(platformId)] = classInfo
end

function PlayerClassInfo:getClasses(platformId)
    return self.Classes[tostring(platformId)]
end


--endregion
