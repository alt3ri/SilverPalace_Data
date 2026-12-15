local s_CSM_UIC_InputUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_InputUISystem:OnConstruct(waitingList)
end

function s_CSM_UIC_InputUISystem:OnInitialize(waitingList)
  self.Operation_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Common_Operation")
end

function s_CSM_UIC_InputUISystem:OnUnInitialize()
end

function s_CSM_UIC_InputUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_UIC_InputUISystem:OnActive()
  if self.Operation_Lua then
    self.Operation_Lua:UpdateOperation()
  end
end

function s_CSM_UIC_InputUISystem:OnClear(waitingList)
end

function s_CSM_UIC_InputUISystem:OnCoreTick(DeltaTime)
  if self.Operation_Lua then
    self.Operation_Lua:OnCoreTick(DeltaTime)
  end
end

return s_CSM_UIC_InputUISystem
