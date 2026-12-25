--region *.lua
--Date
--此文件由[BabeLua]插件自动生成
require"base.util.json"

WebService = {}
WebService.ver = nil
WebService.RankAddr = nil
WebService.RewardAddr = nil
WebService.PropAddr = nil

WebService.userAttrPath = "/minigame/i/api/{version}/user-details/{userId}"
WebService.consumeAPI = "/props/api/{version}/consume/{userid}";
WebService.rankAPI = "/minigame/api/{version}/ranks/{gametype}";
WebService.rewardAPI = "/minigame/api/{version}/rewards/{gametype}/{userId}";

function WebService:init(version, rankAddr, rewardAddr, propAddr, gameId)
    self.ver = version
    self.RankAddr = rankAddr
    self.RewardAddr = rewardAddr
    self.PropAddr = propAddr
    self.gameId = gameId
end

function WebService:GetPlayerReward(platformUid, gametype, kills, iswin)
    local path = self.RewardAddr..self.rewardAPI;
    path = string.gsub(path, "{version}", self.ver)
    path = string.gsub(path, "{userId}",  tostring(platformUid))
    path = string.gsub(path, "{gametype}", gametype)

    local params = {}
    local param = {}
    param[1] = "gameId"
    param[2] = self.gameId
    params[1] = param

    local param2 = {}
    param2[1] = "kill"
    param2[2] =  tostring(kills)
    params[2] = param2

    local param3 = {}
    param3[1] = "isWinner"
    param3[2] = tostring(iswin)
    params[3] = param3

    HostApi.log("Path:" .. path)
    HostApi.log("Params:" .. json.encode(params))

    resJson = HttpRequest.syncPost(path, params, "{}")
    return resJson
end

function WebService:PostGameResult(gameType, resultJson)
    local path = self.RankAddr..self.rankAPI;
    path = string.gsub(path, "{version}", self.ver)
    path = string.gsub(path, "{gametype}", gameType)
    
    local params = {}
    resJson = HttpRequest.syncPost(path, params, resultJson)
    HostApi.log("settle result..."..resJson)
    return resJson
end

function WebService:UseProps(platformUid, PropId)

end

function WebService:GetUserAttr(platformUid, gameType)
    local path = self.RankAddr..self.userAttrPath;
    path = string.gsub(path, "{version}", self.ver)
    path = string.gsub(path, "{userId}", tostring(platformUid))
    
    local params = {}
    local param = {}
    param[1] = "typeId"
    param[2] = gameType
    params[1] = param
    return HttpRequest.syncGet(path, params)
end

--endregion
