local TabFile = require "base.util.TabFile";

--[[
MessageSetting =
{
	[tipId] = 
	{
		[language] = "",
	}	
}
]] 


MessageSetting = MessageSetting;

function Init()
	MessageSetting = {};
	local tabFile = TabFile.LoadTableFile("../server/gametip.csv", "TipTemplateId", {"TipTemplateId:s", "Chinese:s", "English:s"}, 3);
	for k, v in pairs(tabFile) do
		MessageSetting[k] = {};
		for vk, vv in pairs (v) do
			if vk ~= "" and vk ~= "TipTemplateId" then
				MessageSetting[k][vk] = vv;
				--print(k, vk, vv);
			end
		end
	end
end

function getMessage(tipId, language)
	return MessageSetting[tipId] and MessageSetting[tipId][language];
end

Init();

return MessageSetting;