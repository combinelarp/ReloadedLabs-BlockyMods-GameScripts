--region *.lua
--Date
--此文件由[BabeLua]插件自动生成


IProps = class()

IProps.PROP_HEALTH = "props.g1001.potion_of_healing_one"
IProps.PROP_HIGH_HEALTH = "props.g1001.potion_of_healing"
IProps.PROP_LEAPING = "props.g1001.potion_of_leaping"
IProps.PROP_ACC = "props.g1001.head_start_scroll"
IProps.PROP_HIGH_ACC = "props.g1001.advanced_head_start_scroll"
IProps.PROP_CHEST_DETECTOR = "props.g1001.chest_detector"
IProps.PROP_XIAN_DOU = "props.g1001.xian_dou"
IProps.PROP_HEIMOFA = "props.g1001.hei_mofazhen"
IProps.PROP_BAIMOFA = "props.g1001.bai_mofazhen"
IProps.PROP_INVISIBILITY_GOLD = "props.g1001.yinshen_fuzhou_gold"
IProps.PROP_INVISIBILITY = "props.g1001.yinshen_fuzhou"
IProps.PROP_FLY_GOLD = "props.g1001.feixing_pifeng_gold"
IProps.PROP_FLY = "props.g1001.feixing_pifeng"
IProps.PROP_ARROW_POISON = "props.g1001.judu_jian"
IProps.PROP_MAGIC_SQUARE = "props.g1001.mo_fang"
IProps.PROP_TELEPORT = "props.g1001.chuansong_men"
IProps.PROP_LAUNCHER = "props.g1001.fa_she_qi"
IProps.PROP_FLAME_BOMBS = "props.g1001.huo_yan_dan"
IProps.PROP_AGILE_POTION = "props.g1001.min_jie_yao_shui"
IProps.PROP_GOLD_ITEM_7 = "props.g1001.gold.item.7"
IProps.PROP_DIAMOND_ITEM_3 = "props.g1001.diamond.item.3"


function IProps:init(serverworld)
    self.world = serverworld
end


-- need override
function IProps:getTeamMates()

end

-- need override
function IProps:getEnemys()

end

-- need override
function IProps:getChestPosList()

end


function IProps:useProp(player, prop)
    self.user = player
    if(self.user:getEntityPlayer() == nil ) then 
        return 
    end

    local useRes = true
    if(prop ==  self.PROP_CHEST_DETECTOR) then
        useRes = self:useChestDetector() -- 探测箱子

    elseif(prop ==  self.PROP_HIGH_ACC) then
        useRes = self:useAdvaceHeadStart() -- 高级倒计时前提前走 1.5s

    elseif(prop ==  self.PROP_ACC) then
        useRes = self:useHeadStart()  -- 倒计时前提前走  0.5s 

    elseif(prop == self.PROP_INVISIBILITY_GOLD ) then
        useRes = self:useInvisiblityGold()   -- 高级隐身披风 20s

    elseif(prop ==  self.PROP_INVISIBILITY) then
        useRes = self:useInvisiblity()   -- 隐身披风 10s 

    elseif(prop ==  self.PROP_LEAPING) then
        useRes = self:usePotionLeaping() --- 跳跃药水

    elseif(prop ==  self.PROP_HIGH_HEALTH) then
        useRes = self:usePotionHeal()  -- 恢复药水

    elseif(prop ==  self.PROP_FLY_GOLD) then
        useRes = self:useFlyGold()  -- 高级飞行 10s

    elseif(prop ==  self.PROP_FLY) then
        useRes = self:useFly()  -- 飞行 5 s

    elseif(prop ==  self.PROP_XIAN_DOU) then
        useRes = self:useXianDou()  -- 仙豆 恢复 饱食度
    else
        HostApi.log("can't find prop logic prop " ..prop)
    end

    if(useRes) then

    end
end


function IProps:randomUser(filterUser, users)
        if(#users <= 1) then
            return nil
        end

        local retUser = nil
        local number = 1
        while(number < #users) do
            local temp = users[number]
            if(temp.rakssid ~= filterUser.rakssid and temp:getEntityPlayer() ~= nil) then
                retUser = temp
                break
            end
        end
        return retUser
end

-- 空间撕裂器 传送到队友身边
function IProps:useSpaceBreak()
    local toUser = self:randomUser(self.user, self:getTeamMates())
    if(toUser ~= nil) then
        local toPos = toUser:getEntityPlayer():getPosition()
        HostApi.resetPos(self.user.getRakssid(), toPos.x, toPos.y, toPos.z)
        return true
    end

    return false
end

-- 魔法阵 传送到敌人身边
function IProps:useMagicSqueue()
    local toUser = self:randomUser(self.user, self:getEnemys())
    if(toUser ~= nil) then
        local toPos = toUser:getEntityPlayer():getPosition()
        HostApi.resetPos(self.user.getRakssid(), toPos.x, toPos.y, toPos.z)
        return true
    end

    return false
end


function IProps:removeBlockForTeleport(vec)
    
        local vecList = {}
        local index = 1
		local y = vec.y + 2;

		vecList[index] = Vector3.new1(vec.x - 1, y, vec.z);

        index = index + 1
		vecList[index] = Vector3.new1(vec.x + 1, y, vec.z);

        index = index + 1
		vecList[index] = Vector3.new1(vec.x, y, vec.z + 1);
	
        index = index + 1
		vecList[index] = Vector3.new1(vec.x, y, vec.z - 1);
		
        index = index + 1
		vecList[index] = Vector3.new1(vec.x - 1, y, vec.z + 1);
		
        index = index + 1
		vecList[index] = Vector3.new1(vec.x - 1, y, vec.z -1);
		
        index = index + 1
		vecList[index] = Vector3.new1(vec.x + 1, y, vec.z + 1);
		
        index = index + 1
		vecList[index] = Vector3.new1(vec.x + 1, y, vec.z - 1);
		
        for i, v in pairs(vecList) do
            local blockId = self.world:getBlockId(v)
			if (blockId ~= BlockID.Air and blockId ~= BlockID.Chest) then
				self.world:setBlock(v, BlockID.Air)
			end
        end
end


-- 传送到箱子旁边
function IProps:useChestDetector()

        local function caculateDis(vecFrom, vecEnd)
            return math.sqrt( math.pow(vecFrom.x - vecEnd.x, 2) + math.pow(vecFrom.z - vecEnd.z, 2) );
        end

        local chestList = self:getChestPosList()
		local playerPos = self.user:getEntityPlayer():getPosition()
        local posTemp= {}
        posTemp.x = playerPos.x
        posTemp.y = playerPos.y
        posTemp.z = playerPos.z
        local finalDis = 0
        local finalChestPos = nil
        for i,v in pairs(chestList) do
            local dis = caculateDis(playerPos, v)
            if(dis > 10)then
               if((finalDis == 0) or (dis < finalDis))then 
                    finalDis = dis
                    finalChestPos = v
               end
            end
        end

        if(finalDis ~= 0 and finalChestPos ~= nil) then
            for i=1, 3 do
                local vecTop = Vector3.new()
                vecTop.x = finalChestPos.x
                vecTop.y = finalChestPos.y + i
                vecTop.z = finalChestPos.z

                local blockId = self.world:getBlockId(vecTop)
                if(blockId ~= BlockID.Air and blockId ~= BlockID.Chest) then
                    self.world:setBlock(vecTop, BlockID.Air)
                end
            end

        end

        self:removeSecondGroundBlock(finalChestPos)
		
		finalChestPos.y = finalChestPos.y + 1;
		finalChestPos.x = finalChestPos.x + 0.5;
		finalChestPos.z = finalChestPos.z + 0.5;
		HostApi.resetPos(self.user.getRakssid(), finalChestPos.x, finalChestPos.y, finalChestPos.z);
        return true
end

function IProps:useAdvaceHeadStart()
    self.user.propAttr.AheadMoveTime = 2000 -- 毫秒 sectimer 不支持 暂时改为 2s 
    return true
end

function IProps:useHeadStart()
    self.user.propAttr.AheadMoveTime = 1000 --  毫秒  sectimer 不支持 毫秒 暂时改为 1s
    return true
end

-- 高级隐身披风
function IProps:useInvisiblityGold()
    self.user.entityPlayerMP:addEffect(14, 20*1000);
    return true
end

-- 隐身披风
function IProps:useInvisiblity()
    self.user.entityPlayerMP:addEffect(14, 10*1000);
    return true
end

-- 跳跃药水
function IProps:usePotionLeaping()
    self.user.addItem()
    return true
end

-- 治疗药水
function IProps:usePotionHeal()
    self.user.addItem()
    return true
end

-- 高级飞行 10s
function IProps:useFlyGold()
    local userTemp = self.user
    if(userTemp:getEntityPlayer() ~= nil) then
        userTemp:getEntityPlayer():setFly(true)
    end

    local timer = SecTimer.createTimer(
    function(ticks)
        if(ticks == 10) then 
            if(userTemp:getEntityPlayer() ~= nil) then
                userTemp:getEntityPlayer():setFly(false)
            end
            SecTimer.stopTimer(timer)
        end
    end
    )
    
    SecTimer.startTimer(timer)
    return true
end

-- 飞行 5s
function IProps:useFly()
    local userTemp = self.user
    if(userTemp:getEntityPlayer() ~= nil) then
        userTemp:getEntityPlayer():setFly(true)
    end

    local timer = SecTimer.createTimer(
    function(ticks)
        if(ticks == 5) then 
            if(userTemp:getEntityPlayer() ~= nil) then
                userTemp:getEntityPlayer():setFly(false)
            end
            SecTimer.stopTimer(timer)
        end
    end
    )
    
    SecTimer.startTimer(timer)
    return true
end

-- 仙豆
function IProps:useXianDou()
    if(self.user:getEntityPlayer() ~= nil) then 
        self.user:getEntityPlayer():getFoodStats():setFoodLevel(20)
    end
    return true
end

return IProps
--endregion
