local s_CSM_BDUI_NumberPopWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local NUMBER_POP_WIDGET_NAME = "UMG_BattleDynamicUI_NumberPop"

function s_CSM_BDUI_NumberPopWidgetSystem:OnConstruct()
  self.bNumberPopWidgetOpened = false
  self.DynamicScaleChangeEventID = nil
end

function s_CSM_BDUI_NumberPopWidgetSystem:OnInitialize()
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
end

function s_CSM_BDUI_NumberPopWidgetSystem:OnActive(WaitingList)
  self:OpenNumberPopWidget()
end

function s_CSM_BDUI_NumberPopWidgetSystem:OnClear(WaitingList)
  self:CloseNumberPopWidget()
end

function s_CSM_BDUI_NumberPopWidgetSystem:OnUnInitialize()
  if self.DynamicScaleChangeEventID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
    self.DynamicScaleChangeEventID = nil
  end
  self:CloseNumberPopWidget()
end

function s_CSM_BDUI_NumberPopWidgetSystem:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local PlatformConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil == PlatformConfig then
    _SP.Logger.LogError(string.format("s_CSM_BDUI_NumberPopWidgetSystem:OnDynamicScaleChange:: Not found [%d] scale platform config.", ScalePlatform))
    return
  end
  local LevelConfig = PlatformConfig[ScaleLevel]
  if nil == LevelConfig then
    _SP.Logger.LogError(string.format("s_CSM_BDUI_NumberPopWidgetSystem:OnDynamicScaleChange:: Not found [%d] scale level config.", ScaleLevel))
    return
  end
  UE.UNumberPopSystem.SetUIMaxActiveEntries(LevelConfig.NumberPopMaxActiveEntries)
  UE.UNumberPopSystem.SetUIMaterialLayersEnabled(LevelConfig.NumberPopMaterialLayers ~= false)
end

function s_CSM_BDUI_NumberPopWidgetSystem:OpenNumberPopWidget()
  if self.bNumberPopWidgetOpened then
    return
  end
  self.bNumberPopWidgetOpened = true
  self.ParentSubModule:OpenWidget(NUMBER_POP_WIDGET_NAME)
end

function s_CSM_BDUI_NumberPopWidgetSystem:CloseNumberPopWidget()
  if not self.bNumberPopWidgetOpened then
    return
  end
  self.bNumberPopWidgetOpened = false
  self.ParentSubModule:CloseWidget(NUMBER_POP_WIDGET_NAME)
end

return s_CSM_BDUI_NumberPopWidgetSystem
