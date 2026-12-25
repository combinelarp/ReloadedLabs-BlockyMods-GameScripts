--region *.lua
--Date
--此文件由[BabeLua]插件自动生成

MsgSender = {}

function MsgSender.sendMsg(msg, args)
    MsgSender.sendMsgToTarget(0, msg, args)
end

function MsgSender.sendMsgToTarget(rakssid, msg, args)
    if(msg == nil) then
        HostApi.log("Msg.sendMsg  is nil msg")
        return
    end

    if type(msg) == "number" then
        HostApi.broadCastMsgByType(rakssid, 0, 5, msg, args or "")
    else
        HostApi.broadCastMsg(rakssid, 0, 5, msg)
    end
end

function MsgSender.sendTopTips(time, msg, args)
    MsgSender.sendTopTipsToTarget(0, time, msg, args)
end

function MsgSender.sendTopTipsToTarget(rakssid, time, msg, args)
    if(msg == nil) then
        HostApi.log("Msg.sendTopTips  is nil msg")
        return
    end

    if type(msg) == "number" then
        HostApi.broadCastMsgByType(rakssid, 1, time, msg, args or "")
    else
        HostApi.broadCastMsg(rakssid, 1, time, msg)
    end
end

function MsgSender.sendBottomTips(time, msg, args)
    MsgSender.sendBottomTipsToTarget(0, time, msg, args)
end

function MsgSender.sendBottomTipsToTarget(rakssid, time, msg, args)
    if(msg == nil) then
        HostApi.log("Msg.sendBottomTips  is nil msg")
        return
    end

    if type(msg) == "number" then
        HostApi.broadCastMsgByType(rakssid, 2, time, msg, args or "")
    else
        HostApi.broadCastMsg(rakssid, 2, time, msg)
    end
end

return MsgSender

--endregion
