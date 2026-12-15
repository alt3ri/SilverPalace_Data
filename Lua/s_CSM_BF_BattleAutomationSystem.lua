local s_CSM_BF_BattleAutomationSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PLAYER_DEATH_ATTACK_INFO_BGID_NET_INDEX = 304

function s_CSM_BF_BattleAutomationSystem:OnConstruct(waitingList)
end

function s_CSM_BF_BattleAutomationSystem:OnInitialize(waitingList)
  _SP.Logger.Log("BFBattleAutomation: OnInitialize")
end

function s_CSM_BF_BattleAutomationSystem:OnUnInitialize()
end

return s_CSM_BF_BattleAutomationSystem
