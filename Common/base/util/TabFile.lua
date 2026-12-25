--- tab格式数据解析
--
-- @module tabfile

TabFile = {};

local ColumnType = {
    ["s"] = function (s)
        return s;
    end,

    ["d"] = function (s)
        local n = tonumber(s) or 0;
        return math.floor(n);
    end,

    ["f"] = function (s)
        local n = tonumber(s) or 0;
        return n;
    end,
};

local function StrIsNilOrEmpty(str)
	return str == nil or str == "";
end

local function ParseText(text)
    local backslash_t, backslash_r, backslash_n = string.byte("\t\r\n", 1, 3); 
    local start = 1;
    if text:find("^\xef\xbb\xbf") then
        start = 4;
    end
    
    local tabfile = {};
    local tabline = {};
    table.insert(tabfile, tabline);

    local lastCell = start;

    while start <= #text do 
        local cur = text:byte(start);
        if cur == backslash_t then
            table.insert(tabline, text:sub(lastCell, start - 1));
            lastCell = start + 1;
        end 

        if (cur == backslash_r and text:byte(start + 1) == backslash_n) or (cur == backslash_n) then
            table.insert(tabline, text:sub(lastCell, start - 1));
            if cur == backslash_n then
                lastCell = start + 1;
            else
                lastCell = start + 2;
                start = start  + 1;
            end
            tabline = {};
            table.insert(tabfile, tabline);
        end

        start = start  + 1;
    end

    return tabfile;
end

local function ParseType(columnTypes)
    local ret = {};
    for _, columnType in ipairs(columnTypes) do
        local seg = columnType:find(":");
        assert(seg);

        local colum = columnType:sub(1, seg - 1);
        local type = columnType:sub(seg + 1);
        local typeFn = ColumnType[type];
        assert(typeFn, "unknown type:" .. type);
        
        ret[colum] = typeFn;
    end
    return ret;
end

--- 解析tab格式数据
-- @string data tab格式文件内容
-- @tab[opt] columnTypes 指定加载列及类型，可使用...代表未指定的列。值类型默认为字符串: s: 字符串, d:整数, f:浮点数。例如：{"id:d", "name:s",} 或 {"id:u", "name:s", "...:d"}
-- @string[opt] primaryKey 返回值的索引，如果不指定,则以行号为索引。如果指定索引，一定要指定索引类型。
-- @int[opt] rowNum 从哪一行开始读配置, 默认从第二行开始
-- @treturn table key:primaryKey, value:table,每行的数据
-- @usage local setting = Tabfile.Parse(data, {"id:d", "name:s", "...:f"}, "id", rowNum);
local function Parse(data, columnTypes, primaryKey, rowNum)
    local commonKey = "...";
    local columnNameToType = ParseType(columnTypes or {commonKey .. ":s"});
    assert(not primaryKey or columnNameToType[primaryKey] or columnNameToType[commonKey]);

    local tablines = ParseText(data);
    local commonNames = tablines[1];
    local startRow = rowNum or 2; 

    local tabfile = {};
    for row = startRow, #tablines do
        local tabline = tablines[row];
        if #tabline > 0 then
            local tabrow = {};
            for col, name in ipairs(commonNames) do
                local columnType = columnNameToType[name] or columnNameToType[commonKey];
                if columnType then
                    local cell = tabline[col];
                    tabrow[name] = columnType(cell);
                end
            end

            local key = primaryKey and tabrow[primaryKey] or row;
            if not StrIsNilOrEmpty(key) then
                assert(not tabfile[key], key.." is Repeated!!!!!");
                tabfile[key] = tabrow; 
            end
        end
    end
    return tabfile;
end

--[[
第一行作为列名:
按指定类型加载指定列{"name:s", "hp:d"},可以用"..."指代其余所有列
如果不指定加载列,就加载所有列
值类型默认为字符串: s: 字符串, d:整数, u:无符号整数,f:浮点数(double)
可以指定某列作为索引,如果不指定,则以行号为索引
示例: tab = LoadTabFile("data.tab", {"id:u", "name:s", "...:d"}, "id");
注意,除了文件名以外,后面的加载列参数和索引列名两个参数都是可选的,顺序也无所谓
]]


function TabFile.LoadTableFile(path, columnTypes, primaryKey, rowNum)
	local file = _G.io.open(path, 'rb');
	if not file then
		return;
	end

	if type(columnTypes) == "string" or type(primaryKey) == "table" then
		local tmp = columnTypes;
		columnTypes = primaryKey;
		primaryKey = tmp;
	end

	local data = file:read('*all');
	return Parse(data, columnTypes, primaryKey, rowNum);
end

return TabFile;
