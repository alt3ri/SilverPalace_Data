local SM_BW_UrbanMemoryUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_UrbanMemoryUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_UrbanMemoryUI/SMC_BW_UrbanMemoryUI"):New()
SM_BW_UrbanMemoryUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_UrbanMemoryUI/SL_BW_UrbanMemoryUI"):New()

function SM_BW_UrbanMemoryUI:OnInitialize(MainModuleConfig)
end

function SM_BW_UrbanMemoryUI:OnUnInitialize()
end

function SM_BW_UrbanMemoryUI:NeedAutoTickSystem()
  return true
end

function SM_BW_UrbanMemoryUI:OnActive()
end

function SM_BW_UrbanMemoryUI:OnControllerFadeInAnimationEnd(WidgetName, ControllerID, SystemType)
  if SystemType == _SP.SystemFunctionController.Config.SystemFunctionType.CoreCollectionSubmitUI then
    self:GetSubModuleSystem("UrbanMemorySubmitSystem"):OnSubmitWidgetReady()
    return
  end
  SM_BW_UrbanMemoryUI.Super.OnControllerFadeInAnimationEnd(self, WidgetName, ControllerID, SystemType)
end

return SM_BW_UrbanMemoryUI
