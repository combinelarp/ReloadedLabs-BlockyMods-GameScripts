--region *.lua
--Date
--此文件由[BabeLua]插件自动生成

InventoryUtil = {}

function InventoryUtil:fillItem(inv)
	local nextSlot = 0
	nextSlot = self:fillItemByType(inv, nextSlot, GameConfig.inventory[1].food,
	GameConfig.inventory[1].foodNumRange[1], GameConfig.inventory[1].foodNumRange[2])

	nextSlot = self:fillItemByType(inv, nextSlot, GameConfig.inventory[1].equip,
	GameConfig.inventory[1].equipNumRange[1], GameConfig.inventory[1].equipNumRange[2])

	nextSlot = self:fillItemByType(inv, nextSlot, GameConfig.inventory[1].weapon,
	GameConfig.inventory[1].weaponNumRange[1], GameConfig.inventory[1].weaponNumRange[2])

	nextSlot = self:fillItemByType(inv, nextSlot, GameConfig.inventory[1].materials,
	GameConfig.inventory[1].materialsNumRange[1], GameConfig.inventory[1].materialsNumRange[2])
end

function InventoryUtil:fillItemByType(inv, slotBegin, config, rangeLow, rangeUpper)

	local itemSlot = slotBegin
	local items = self:randomItem(config, rangeLow, rangeUpper)
	for i, v in pairs(items) do
		if v.num > 64 then
			v.num = 64
		end
		inv:initByItem(itemSlot, v.id, v.num, 0)
		itemSlot = itemSlot + 1
	end

	return itemSlot
end

function InventoryUtil:randomItem(subconfig, numMin, numMax)

	-- 随机出该类型  Item 可以选出的种类数
	local number = 0;
	number = math.random(numMax - numMin + 1)
	number = numMin + number

	-- 计算概率范围
	local total = 0;
	for i, v in pairs(subconfig) do
		v.choose = false
		v.probfloor = total

		total = total + v.probability
		v.probUpper = total
	end

	local choose = 1
	local rsItems = {}
	while (choose < number) do
		local rs = math.random(0, total);

		for i, v in pairs(subconfig) do
			if (rs >= v.probfloor and rs < v.probUpper and v.choose == false) then

				local item = Item.getItemById(v.id);
				local num = self:randomItemNum(v); --每个种类的数目也是随机

				if(item == nil) then
					HostApi.log("get item null"..tostring(v.id))
				end

				if (item:getItemStackLimit() < 64) then
					num = 1;
				end

				rsItems[choose] = {}
				rsItems[choose].id = v.id
				rsItems[choose].num = num

				v.choose = true
				choose = choose + 1;
				break
			end
		end
	end

	return rsItems
end

function InventoryUtil:randomItemNum(item)
	local rs = 0
	local range = item.randomRange[2] - item.randomRange[1]
	if (range ~= 0) then
		rs = math.random(0, range);
	end

	rs = item.randomRange[1] + rs

	return rs
end

function InventoryUtil:prepareChest(serverworld, config)
	for i,v in pairs(config) do
		local vc = Vector3i.new()
		vc.x = v.x
		vc.y = v.y
		vc.z = v.z
		serverworld:setBlock(vc, 54, 0, 3)
	end
end

return InventoryUtil
--endregion
