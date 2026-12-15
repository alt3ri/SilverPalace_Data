local s_CSM_GT_GuideData_Anyway = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GT_GuideData_Anyway:OnConstruct(waitingList)
  self.OnWidgetCloseEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurrentPopupGuideID = 0
  self.CurrentGuideBookID = 0
end

function s_CSM_GT_GuideData_Anyway:OnInitialize(waitingList)
end

function s_CSM_GT_GuideData_Anyway:OnUnInitialize()
  if self.GuideModule then
    self:UnRegisterGuideDelegate()
  end
end

function s_CSM_GT_GuideData_Anyway:RegisterGuideDelegate()
  if self.GuideModule then
    self.GraphicStartHandle = self.GuideModule:RegisterGuideStartDelegate(self, self.OnGuideGraphicStart)
    self.GraphicStopHandle = self.GuideModule:RegisterGuideStopDelegate(self, self.OnGuideGraphicStop)
  end
end

function s_CSM_GT_GuideData_Anyway:UnRegisterGuideDelegate()
  if self.GuideModule then
    self.GuideModule:UnRegisterGuideStartDelegate(self.GraphicStartHandle)
    self.GuideModule:UnRegisterGuideStopDelegate(self.GraphicStopHandle)
  end
end

function s_CSM_GT_GuideData_Anyway:OnGuideGraphicStart(entry_id, guide_cfg, guide_step_type)
  if self.ParentSubModule and self.ParentSubModule:GetGuideTipsDisabled() then
    _SP.Logger.LogFormat("s_CSM_GT_GuideData_Anyway:OnGuideGraphicStart: GuideTipsDisabled, entry_id=%s", tostring(entry_id))
    self:OnSystemExit()
    return
  end
  if guide_step_type ~= _SP.DataManager.DataEnumTypeConfig.GuideStepType.Graphic then
    return
  end
  local graphic_guide_id = guide_cfg and guide_cfg.StepParams or nil
  local popup_guide_id = tonumber(graphic_guide_id)
  if not popup_guide_id then
    _SP.Logger.LogError("s_CSM_GT_GuideData_Anyway:OnGuideGraphicStart: StepParams is nil or invalid, entry_id=%s, StepParams=%s", tostring(entry_id), tostring(graphic_guide_id))
    if self.GuideModule and entry_id and entry_id > 0 then
      self.GuideModule:OnStepFinished(entry_id)
    end
    return
  end
  self.CurrentPopupGuideID = popup_guide_id
  self.CurrentGuideBookID = entry_id
  _SP.Logger.LogFormat("s_CSM_GT_GuideData_Anyway:OnGuideGraphicStart: PopupGuideID = %s", tostring(popup_guide_id))
  self:StartGuideByID(popup_guide_id)
  self.ParentSubModule:OpenWidget("UMG_GuideTips_2K")
  self.ParentSubModule:OnGuideStart_ForAutomationTest(function()
    self:OnSystemExit()
  end)
end

function s_CSM_GT_GuideData_Anyway:OnGuideGraphicStop(GuideID, Reason, ReasonParam, guide_step_type)
  if guide_step_type ~= _SP.DataManager.DataEnumTypeConfig.GuideStepType.Graphic then
    return
  end
  if self.CurrentGuideBookID == GuideID then
    self:OnCloseWidget()
  end
end

function s_CSM_GT_GuideData_Anyway:StartGuideByID(ID)
  _SP.Logger.LogFormat("s_CSM_GT_GuideData_Anyway:StartGuideByID: ID = %s", tostring(ID))
  local Data = self:OnGetGuideDataByID(ID)
  local guideWidget = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_GuideTips_2K")
  Data.EngineSystem = self
  guideWidget:SetData(Data)
end

function s_CSM_GT_GuideData_Anyway:OnSystemExit()
  self:OnCloseWidget()
  local CurrentGuideID = self.CurrentGuideBookID
  if self.GuideModule and CurrentGuideID > 0 then
    self.GuideModule:OnStepFinished(CurrentGuideID)
  end
  if CurrentGuideID > 0 and self.GuideBookModule then
    self.GuideBookModule:OnGuideComplete(CurrentGuideID, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
  end
  self.CurrentGuideBookID = 0
  self.CurrentPopupGuideID = 0
end

function s_CSM_GT_GuideData_Anyway:OnActive()
end

function s_CSM_GT_GuideData_Anyway:OnGetGuideTableTitleData()
  return self:GetSubModuleOtherSystem("GuideData"):OnGetGuideTableTitleData()
end

function s_CSM_GT_GuideData_Anyway:OnClear(waitingList)
end

function s_CSM_GT_GuideData_Anyway:OnGetGuideTableDataTitleByID(ID)
  return self:GetSubModuleOtherSystem("GuideData"):OnGetGuideTableDataTitleByID(ID)
end

function s_CSM_GT_GuideData_Anyway:_GetPlatformContentColumnName()
  return self:GetSubModuleOtherSystem("GuideData"):_GetPlatformContentColumnName()
end

function s_CSM_GT_GuideData_Anyway:OnGetGuideTableDataContentByID(GroupID)
  return self:GetSubModuleOtherSystem("GuideData"):OnGetGuideTableDataContentByID(GroupID)
end

function s_CSM_GT_GuideData_Anyway:OnGetGuideDataByID(ID)
  return self:GetSubModuleOtherSystem("GuideData"):OnGetGuideDataByID(ID)
end

function s_CSM_GT_GuideData_Anyway:OnCloseWidget()
  self.OnWidgetCloseEvent:Broadcast()
  self.ParentSubModule:CloseWidget("UMG_GuideTips_2K")
end

return s_CSM_GT_GuideData_Anyway
