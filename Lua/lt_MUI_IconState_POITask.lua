local lt_MUI_IconState_POITask = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_POITask:InitState()
  self.POITaskModule = _SP.ModuleManager.CurrentModule:GetSubModule("POITaskModule")
  if not self.POITaskModule then
    _SP.Logger:LogError("POITaskModule is nil")
    return
  end
  self.BindID = self.POITaskModule:RegisterPOITaskStateChangeDelegate(self, self.OnStateChange)
  self:OnStateChange(self.TagInfo.TagID)
end

function lt_MUI_IconState_POITask:OnDestroy()
  if self.BindID then
    self.POITaskModule:UnRegisterPOITaskStateChangeDelegate(self.BindID)
    self.BindID = nil
  end
end

function lt_MUI_IconState_POITask:OnStateChange(TaskID)
  if TaskID ~= self.TagInfo.TagID then
    return
  end
  if not self.POITaskModule then
    _SP.Logger:LogError("POITaskModule is nil")
    return
  end
  local isTriggered, showIcon = self.POITaskModule:GetPoiTaskTriggerInfo(TaskID)
  if isTriggered then
    self:SetAndLoadIcon(self.Widget.MiniMap_Icon, showIcon)
  end
end

return lt_MUI_IconState_POITask
