local StoryConfig = require("Module/MainModule_Story/SM_S_Story/SMC_S_Story")
local s_S_SS_StoryScenarioSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_S_SS_StoryScenarioSystem:OnConstruct()
  self.GameplayID = 0
end

function s_S_SS_StoryScenarioSystem:OnInitialize(WaitingList)
end

function s_S_SS_StoryScenarioSystem:OnUnInitialize()
end

function s_S_SS_StoryScenarioSystem:QuitGameplay()
end

return s_S_SS_StoryScenarioSystem
