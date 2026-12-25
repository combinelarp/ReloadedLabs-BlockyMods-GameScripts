---
--- Created by Jimmy.
--- DateTime: 2017/10/18 0018 9:55
---

require "base.util.class"

ClassInfo = class()

ClassInfo.platformUid = 0
ClassInfo.class = 0
ClassInfo.team = 0
ClassInfo.region = ""
ClassInfo.pioneer = false

function ClassInfo:ctor(platformUid, class, team, region, pioneer)
    self.platformUid = platformUid
    self.class = class
    self.team = team
    self.region = region
    self.pioneer = pioneer
end