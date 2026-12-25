--region *.lua
--Date
--此文件由[BabeLua]插件自动生成
require "base.util.json"
require "base.webservice.WebService"
require "Match"
require "base.messages.TextFormat"
require "base.prop.PlayerClassInfo"

local CBasePlayer = class("BasePlayer")

function CBasePlayer:initMemberVariables()
    self.clientPeer = nil
    self.entityPlayerMP = nil
    self.platformUid = 0
    self.rakssid = 0
    self.name = nil

    self.staticAttr = {}
    self.staticAttr.hasInit = false

    self.staticAttr.vip = 0 -- vip
    self.staticAttr.supperPlayer = 0 -- spp
    self.staticAttr.lv = 1 -- lv
    self.staticAttr.attack = 0 -- att
    self.staticAttr.defense = 0 -- def
    self.staticAttr.health = 0 --heal
    self.staticAttr.title = "Blockymods" -- title
    self.staticAttr.clanId = 0 -- clanId
    self.staticAttr.clanName = "" -- clanName
    self.staticAttr.classes = 0 --classes

    self.dynamicAttr = {}
    self.dynamicAttr.hasInit = false
    self.dynamicAttr.clz = 0
    self.dynamicAttr.region = 0
    self.dynamicAttr.team = 0
    self.dynamicAttr.pioneer = false
end

function CBasePlayer:getEntityPlayer()
    return self.clientPeer:getEntityPlayer()
end

function CBasePlayer:ctor(clientPeer)
    self:initMemberVariables()
    self:respawn(clientPeer)
end

function CBasePlayer:respawn(clientPeer)
    self.clientPeer = clientPeer
    self.entityPlayerMP = clientPeer:getEntityPlayer()
    self.platformUid = clientPeer:getPlatformUserId()
    self.rakssid = clientPeer:getRakssid()
    self.name = clientPeer:getName()
end

function CBasePlayer:initStaticAttr(gameType)

    if self.dynamicAttr.pioneer then
        return true
    end

    local attrJson = WebService:GetUserAttr(self.platformUid, gameType)
    HostApi.log("initStaticAttr" .. attrJson)
    if (attrJson ~= nil and string.len(attrJson) ~= 0 and attrJson ~= "{}") then
        local res = json.decode(attrJson)
        if (tonumber(res.code) == 1 and res.data ~= nil) then
            local attrObj = res.data
            self.staticAttr.vip = tonumber(attrObj["vip"]) -- vip
            self.staticAttr.supperPlayer = tonumber(attrObj["spp"]) -- spp
            self.staticAttr.lv = tonumber(attrObj["lv"]) -- lv
            self.staticAttr.attack = tonumber(attrObj["att"]) -- att
            self.staticAttr.defense = tonumber(attrObj["def"]) -- def
            self.staticAttr.health = tonumber(attrObj["heal"]) --heal
            self.staticAttr.title = attrObj["title"] -- title
            self.staticAttr.clanId = tonumber(attrObj["clanId"]) --classes
            self.staticAttr.clanName = attrObj["clanName"] --classes
            self.staticAttr.classes = tonumber(attrObj["classes"]) --classes
            self.staticAttr.hasInit = true
            return true
        end
    end
    return false
end

function CBasePlayer:getDisplayName()
    return self.name
end

function CBasePlayer:addNightVisionPotionEffect(seconds)
    if (self.entityPlayerMP ~= nil) then
        self.entityPlayerMP:addNightVisionPotionEffect(seconds)
    end
end

function CBasePlayer:addItem(id, num, damage)
    if (self.entityPlayerMP ~= nil) then
        self.entityPlayerMP:addItem(id, num, damage)
    end
end

function CBasePlayer:addEchantmentItem(id, num, damage, enchantmentId, enchantmentLevel)
    local enchantments = {}
    local enchantment = {}
    enchantment[1] = enchantmentId
    enchantment[2] = enchantmentLevel
    enchantments[1] = enchantment
    self:addEchantmentsItem(id, num, damage, enchantments)
end

function CBasePlayer:addEchantmentsItem(id, num, damage, enchantments)
    if (self.entityPlayerMP ~= nil) then
        self.entityPlayerMP:addEchantmentItem(id, num, damage, enchantments)
    end
end

function CBasePlayer:initVipAttr()

    local maxHeal = 20.0
    local addHeal = self.staticAttr.health
    self.entityPlayerMP:changeMaxHealth(maxHeal + addHeal)

    if (self.staticAttr.vip > 0) then

    end

    if (self.staticAttr.supperPlayer > 0 and self.dynamicAttr.clz == 0) then
        for i, v in pairs(GameConfig.sppItems) do
            self.entityPlayerMP:addItem(v.id, v.num, 0)
        end
    end

    if self.staticAttr.supperPlayer > 0 and self.dynamicAttr.clz > 0 then
        if self.staticAttr.supperPlayer == 1 then
            if self.dynamicAttr.clz <= 5 then
                PlayerClassInfo.setItem(self.dynamicAttr.clz, self)
            else
                PlayerClassInfo.setItem(0, self)
            end
        else
            PlayerClassInfo.setItem(self.dynamicAttr.clz, self)
        end
    end

end

function CBasePlayer:getDefence()
    return self.staticAttr.defense
end

function CBasePlayer:getAttack()
    return self.staticAttr.attack
end

function CBasePlayer:buildShowName()
    local nameList = {}
    local nameListNum = 1

    --superPlayer
    if (self.staticAttr.supperPlayer > 0) then

        local spTitle = "SuperPlayer"
        if (self.staticAttr.supperPlayer == 2) then
            spTitle = "SuperPlayer+"
        end

        nameList[nameListNum] = TextFormat.colorYellow .. spTitle
        nameListNum = nameListNum + 1
    end

    -- title
    if (self.staticAttr.title ~= nil) then
        nameList[nameListNum] = self.staticAttr.title
        nameListNum = nameListNum + 1
    end

    -- pureName line
    local disName = self.name;
    local disNameLen = string.len(disName)
    if (self.staticAttr.lv > 0) then
        disName = "lv" .. tostring(self.staticAttr.lv) .. " " .. self.name
        disNameLen = string.len(disName)
    end

    nameList[nameListNum] = TextFormat.colorWrite .. disName
    nameListNum = nameListNum + 1

    --rebuild name
    local showName
    for i, v in pairs(nameList) do
        local lineName = v
        if (showName == nil) then
            showName = lineName
        else
            showName = showName .. "\n" .. lineName;
        end
    end

    HostApi.log(showName)
    return showName
end

function CBasePlayer:initDynamicAttr(clz, team, region, pioneer)
    self.dynamicAttr.clz = clz
    self.dynamicAttr.region = region
    self.dynamicAttr.team = team
    self.dynamicAttr.pioneer = pioneer
    self.dynamicAttr.hasInit = true
end

BasePlayer = CBasePlayer

return BasePlayer
--endregion
