local s_CSM_E_ElementManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_E_ElementManager:OnConstruct(waitingList)
  self.ElementManager = UE.USPElementManager.Get(_SP.GetWorld())
  if self.ElementManager == nil then
    _SP.Logger.LogError("s_CSM_E_ElementManager:OnConstruct: ElementManager is nil.")
  end
end

function s_CSM_E_ElementManager:OnInitialize(waitingList)
end

function s_CSM_E_ElementManager:OnInitializeNetworkData(waitingList)
end

function s_CSM_E_ElementManager:OnActive()
end

function s_CSM_E_ElementManager:OnClear(waitingList)
end

function s_CSM_E_ElementManager:OnUnInitialize()
  if self.ElementManager ~= nil then
    self.ElementManager:ClearAllElement()
    self.ElementManager = nil
  end
end

function s_CSM_E_ElementManager:OnCoreTick(DeltaTime)
end

return s_CSM_E_ElementManager
