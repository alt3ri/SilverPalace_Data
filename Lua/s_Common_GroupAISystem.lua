local s_Common_GroupAISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_GroupAISystem:OnConstruct()
end

function s_Common_GroupAISystem:OnInitialize(WaitingList)
  local StableGridSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPStableGridSystem.StaticClass())
  if nil == StableGridSystem then
    _SP.Logger.LogWarn(string.format("s_Common_GroupAISystem:GetStableGridSystemUE not found"))
    return
  end
  StableGridSystem:ActivateSystem()
  _SP.Logger.Log(string.format("s_Common_GroupAISystem System activated."))
end

function s_Common_GroupAISystem:OnClear(WaitingList)
  local StableGridSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPStableGridSystem.StaticClass())
  if nil == StableGridSystem then
    _SP.Logger.LogWarn(string.format("s_Common_GroupAISystem:GetStableGridSystemUE not found"))
    return
  end
  StableGridSystem:DeactivateSystem()
  _SP.Logger.Log(string.format("s_Common_GroupAISystem System deactivated."))
end

function s_Common_GroupAISystem:OnUnInitialize()
end

function s_Common_GroupAISystem:OnCoreTick(DeltaTime)
end

return s_Common_GroupAISystem
