---
--- Created by Jimmy.
--- DateTime: 2017/10/19 0019 10:38
---

VectorUtil = {}

function VectorUtil.newVector3i(x, y, z)
    local vec = Vector3i.new()
    vec.x = x
    vec.y = y
    vec.z = z
    return vec
end

function VectorUtil.newVector3(x, y, z)
    local vec3 = Vector3.new()
    vec3.x = x
    vec3.y = y
    vec3.z = z
    return vec3
end

function VectorUtil.hashVector3(vec3)
    return vec3.x .. ":" .. vec3.y .. ":" .. vec3.z
end

function VectorUtil.toBlockVector3(x, y, z)
    if x < 0 then
        x = x - 1
    end
    if y < 0 then
        y = y - 1
    end
    if z < 0 then
        z = z - 1
    end
    return VectorUtil.newVector3i(x, y, z)
end

return VectorUtil