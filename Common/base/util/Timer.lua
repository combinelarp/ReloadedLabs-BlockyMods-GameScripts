--Timer.lua
Timer = class()
function Timer.ctor(time, callback)
    self.timerid = CCTimer.getInstance().register(time, callback)
end

function Timer.start()
    CCTimer.getInstance().start(self.timerid)
end

function Timer.stop()
    CCTimer.getInstance().stop(self.timerid)
end
--endregion
