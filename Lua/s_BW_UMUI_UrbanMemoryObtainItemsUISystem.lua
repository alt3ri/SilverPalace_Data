local s_BW_UMUI_UrbanMemoryObtainItemsUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_UMUI_UrbanMemoryObtainItemsUISystem:OnConstruct(waitingList)
end

function s_BW_UMUI_UrbanMemoryObtainItemsUISystem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.UrbanMemoryObtainItemsUI,
    AudioID = 0,
    WidgetName = "UMG_UrbanMemoryUI_ObtainItemsUI"
  })
end

function s_BW_UMUI_UrbanMemoryObtainItemsUISystem:OnInitializeNetworkData(waitingList)
end

function s_BW_UMUI_UrbanMemoryObtainItemsUISystem:OnActive()
end

function s_BW_UMUI_UrbanMemoryObtainItemsUISystem:OnClear(waitingList)
end

function s_BW_UMUI_UrbanMemoryObtainItemsUISystem:OnUnInitialize()
  self.HandleProxy = nil
end

function s_BW_UMUI_UrbanMemoryObtainItemsUISystem:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  end
end

function s_BW_UMUI_UrbanMemoryObtainItemsUISystem:OnSystemFunctionActive(Params)
  local ParamsData = Params.ActiveParams.UrbanMemoryObtainItemsUI
  local UMG_UrbanMemoryUI_ObtainItemsUI = self.ViewModel:GetWidgetLuaObject("UMG_UrbanMemoryUI_ObtainItemsUI")
  local RewardList = ParamsData.RewardList
  local CurLevel = ParamsData.CurLevel
  local IsNewInfoBreak = ParamsData.IsNewInfoBreak
  UMG_UrbanMemoryUI_ObtainItemsUI:OnLoadData(RewardList, CurLevel, IsNewInfoBreak)
  self.ViewModel:OpenWidget("UMG_UrbanMemoryUI_ObtainItemsUI")
end

function s_BW_UMUI_UrbanMemoryObtainItemsUISystem:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_UrbanMemoryUI_ObtainItemsUI")
end

return s_BW_UMUI_UrbanMemoryObtainItemsUISystem
