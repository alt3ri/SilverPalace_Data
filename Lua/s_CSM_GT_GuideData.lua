local s_CSM_GT_GuideData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GT_GuideData:OnConstruct(waitingList)
  self.OnWidgetCloseEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurrentPopupGuideID = 0
  self.CurrentGuideBookID = 0
end

function s_CSM_GT_GuideData:OnInitialize(waitingList)
  self.isTimeDilation = false
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.GuideTipsUI,
    WidgetName = "UMG_GuideTips_2K"
  })
  self.GuideModule = self:GetOtherSubModule("Guide")
  if self.GuideModule then
    self:RegisterGuideDelegate()
  end
  self.GuideBookModule = self:GetOtherSubModule("UIGraphicHandBook")
  self.IsAllPagesViewed = false
end

function s_CSM_GT_GuideData:OnUnInitialize()
  if self.GuideModule then
    self:UnRegisterGuideDelegate()
  end
end

function s_CSM_GT_GuideData:RegisterGuideDelegate()
  if self.GuideModule then
    self.GraphicStartHandle = self.GuideModule:RegisterGuideStartDelegate(self, self.OnGuideGraphicStart)
    self.GraphicStopHandle = self.GuideModule:RegisterGuideStopDelegate(self, self.OnGuideGraphicStop)
  end
end

function s_CSM_GT_GuideData:UnRegisterGuideDelegate()
  if self.GuideModule then
    self.GuideModule:UnRegisterGuideStartDelegate(self.GraphicStartHandle)
    self.GuideModule:UnRegisterGuideStopDelegate(self.GraphicStopHandle)
  end
end

function s_CSM_GT_GuideData:OnGuideGraphicStart(entry_id, guide_cfg, guide_step_type, guide_group_id)
  if guide_step_type ~= _SP.DataManager.DataEnumTypeConfig.GuideStepType.Graphic then
    return
  end
  local graphic_guide_id = guide_cfg and guide_cfg.StepParams or nil
  if not graphic_guide_id or type(graphic_guide_id) ~= "string" then
    _SP.Logger.LogError("s_CSM_GT_GuideData:OnGuideGraphicStart: graphic_guide_id is nil!")
    self:_FailGraphicGuideActivation(entry_id)
    return
  end
  local popup_guide_id = tonumber(graphic_guide_id)
  if not popup_guide_id then
    _SP.Logger.LogError("s_CSM_GT_GuideData:OnGuideGraphicStart: graphic_guide_id is invalid number!")
    self:_FailGraphicGuideActivation(entry_id)
    return
  end
  self:OpenGuideWidget(entry_id, math.floor(popup_guide_id), guide_group_id)
end

function s_CSM_GT_GuideData:OnGuideGraphicStop(GuideID, Reason, ReasonParam, guide_step_type)
  if guide_step_type ~= _SP.DataManager.DataEnumTypeConfig.GuideStepType.Graphic then
    return
  end
  if self.CurrentGuideBookID == GuideID then
    self:OnCloseWidget()
  end
end

function s_CSM_GT_GuideData:_FailGraphicGuideActivation(GuideStepID)
  if type(GuideStepID) ~= "number" or GuideStepID <= 0 then
    return false
  end
  if self.CurrentGuideBookID == GuideStepID then
    self.CurrentGuideBookID = 0
    self.CurrentPopupGuideID = 0
  end
  if self.GuideModule then
    self.GuideModule:OnStepFinished(GuideStepID)
    return true
  end
  return false
end

function s_CSM_GT_GuideData:OnSystemFunctionActive(Params)
  local ActiveParams = Params and Params.ActiveParams or nil
  local GuideTipsParams = ActiveParams and ActiveParams.GuideTipsUI or nil
  local PopupGuideID = GuideTipsParams and GuideTipsParams.PopupGuideID or nil
  local GuideBookID = nil ~= GuideTipsParams and GuideTipsParams.GuideBookID or nil
  local GuideGroupID = nil ~= GuideTipsParams and GuideTipsParams.GuideGroupID or nil
  if type(PopupGuideID) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_PGU_Data:OnSystemFunctionActive: Invalid PopupGuideID = %s", tostring(PopupGuideID))
    if type(GuideBookID) == "number" and GuideBookID > 0 then
      self:_FailGraphicGuideActivation(GuideBookID)
    end
    self:OnSystemExit(false)
    return
  end
  if self.ParentSubModule and self.ParentSubModule:GetGuideTipsDisabled() then
    _SP.Logger.LogFormat("s_CSM_GT_GuideData:OnSystemFunctionActive: GuideTipsDisabled PopupGuideID = %s", tostring(PopupGuideID))
    self:_FailGraphicGuideActivation(GuideBookID)
    self:OnSystemExit(false)
    return
  end
  self.CurrentPopupGuideID = PopupGuideID
  self.CurrentGuideBookID = GuideBookID
  self.CurrentGuideGroupID = GuideGroupID
  self.ParentSubModule:BroadcastGuideTipsSystemActive(GuideBookID)
  _SP.Logger.LogFormat("s_CSM_GT_GuideData:OnSystemFunctionActive: PopupGuideID = %s", tostring(PopupGuideID))
  self:StartGuideByID(PopupGuideID)
  self.ParentSubModule:OpenWidget("UMG_GuideTips_2K")
  self.ParentSubModule:OnGuideStart_ForAutomationTest(function()
    self:OnSystemExit(false)
  end)
end

function s_CSM_GT_GuideData:StartGuideByID(ID, EngineSystem)
  _SP.Logger.LogFormat("s_CSM_GT_GuideData:StartGuideByID: ID = %s", tostring(ID))
  local Data = self:OnGetGuideDataByID(ID)
  local guideWidget = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_GuideTips_2K")
  if EngineSystem then
    Data.EngineSystem = EngineSystem
  else
    Data.EngineSystem = self
  end
  guideWidget:SetData(Data)
end

function s_CSM_GT_GuideData:OnSystemFunctionDeActive(Params)
  self:OnCloseWidget()
  self.ParentSubModule:CloseWidget("UMG_GuideTips_2K")
end

function s_CSM_GT_GuideData:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
  if SystemFunctionGroup_From == SystemFunctionGroup_Belong then
    local CurrentGuideID = self.CurrentGuideBookID
    local PopupGuideID = self.CurrentPopupGuideID
    if self.GuideModule and CurrentGuideID > 0 then
      self.GuideModule:OnStepFinished(CurrentGuideID)
    end
    local bShortcutHandled = false
    if CurrentGuideID > 0 and self.GuideBookModule then
      bShortcutHandled = self.GuideBookModule:OnGuideComplete(CurrentGuideID, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Skip, "", self.IsAllPagesViewed) == true
    end
    if not bShortcutHandled and self.IsAllPagesViewed == true and type(PopupGuideID) == "number" and PopupGuideID > 0 then
      self:_ReqGraphicGuideReadReward(PopupGuideID)
    end
    self.CurrentGuideBookID = 0
    self.CurrentPopupGuideID = 0
  end
end

function s_CSM_GT_GuideData:_ReqGraphicGuideReadReward(PopupGuideID)
  if not self.GuideBookModule then
    _SP.Logger.LogWarn("s_CSM_GT_GuideData:_ReqGraphicGuideReadReward: UIGraphicHandBook is nil, PopupGuideID = %s", tostring(PopupGuideID))
    return
  end
  local HandBookSystem = self.GuideBookModule:GetSubModuleSystem("HandBook")
  if not HandBookSystem then
    _SP.Logger.LogWarn("s_CSM_GT_GuideData:_ReqGraphicGuideReadReward: HandBook is nil, PopupGuideID = %s", tostring(PopupGuideID))
    return
  end
  HandBookSystem:ReqReadRewardByPopupGuideID(PopupGuideID)
end

function s_CSM_GT_GuideData:OnSystemExit(IsAllPagesViewed)
  if self.HandleProxy then
    self.IsAllPagesViewed = IsAllPagesViewed or false
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_GT_GuideData:OnActive()
end

function s_CSM_GT_GuideData:OpenGuideWidget(GuideBookID, PopupGuideID, InGuideGroupID)
  if not GuideBookID then
    _SP.Logger.LogError("Please input GuideBookID!")
    return
  end
  self:OnPopupQueueActivate({}, GuideBookID, PopupGuideID, InGuideGroupID)
end

function s_CSM_GT_GuideData:OnPopupQueueActivate(OutParams, GuideBookID, PopupGuideID, InGuideGroupID)
  OutParams.SwitchGroupName = "GuideTipsUI"
  if not _SP.SystemFunctionController:SwitchDependentGroup("GuideTipsUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, nil, {
    GuideBookID = GuideBookID,
    PopupGuideID = PopupGuideID,
    GuideGroupID = InGuideGroupID
  }) then
    _SP.Logger.LogWarn("s_CSM_GT_GuideData:OnPopupQueueActivate: SwitchDependentGroup failed!")
    if self.GuideModule and GuideBookID > 0 then
      self.GuideModule:OnStepFinished(GuideBookID)
    end
  end
end

function s_CSM_GT_GuideData:OnGetGuideTableTitleData()
  local tableType = _SP.DataManager.DBConfig.TableType.C_GraphicGuideContentTable
  if not tableType then
    return false
  end
  local t = _SP.DataManager:GetTable(tableType)
  return t
end

function s_CSM_GT_GuideData:OnClear(waitingList)
end

function s_CSM_GT_GuideData:OnGetGuideTableDataTitleByID(ID)
  local C_GraphicGuideContentTable = self:OnGetGuideTableTitleData()
  local result = {}
  if not C_GraphicGuideContentTable then
    _SP.Logger.LogError("s_CSM_GT_GuideData:OnGetGuideTableDataTitleByID: C_GraphicGuideContentTable not found !")
    return result
  end
  for Id, Row in pairs(C_GraphicGuideContentTable) do
    if Row.GraphicGuideGroupID == ID then
      result[#result + 1] = Row
    end
  end
  return result
end

function s_CSM_GT_GuideData:_GetPlatformContentColumnName()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return "HandleContent"
  end
  return "PCContent"
end

function s_CSM_GT_GuideData:OnGetGuideTableDataContentByID(GroupID)
  local contentTable = {}
  contentTable = self:OnGetGuideTableDataTitleByID(GroupID)
  local contentData = {}
  local tableType = _SP.DataManager.DBConfig.TableType.C_GraphicGuideContentTable
  if not tableType then
    return false
  end
  if contentTable and 0 ~= _SP.SPUtil.CountTableNum(contentTable) then
    for _, t in pairs(contentTable) do
      local data = {}
      data.ID = t.ID
      data.GraphicGuideGroupID = t.GraphicGuideGroupID
      data.GuideIcon = t.GuideIcon
      data.GuideVideo = t.GuideVideo
      data.Page = t.Page
      data.GuideContent = _SP.MultiLanguageManager:GetLanguageTransData(t[self:_GetPlatformContentColumnName()])
      data.GuideTitle = _SP.MultiLanguageManager:GetLanguageTransData(t.GuideTitle)
      table.insert(contentData, data)
    end
  end
  table.sort(contentData, function(a, b)
    return a.Page < b.Page
  end)
  return contentData
end

function s_CSM_GT_GuideData:OnGetGuideDataByID(ID)
  local guideData = {}
  guideData.content = self:OnGetGuideTableDataContentByID(ID)
  return guideData
end

function s_CSM_GT_GuideData:OnTrackGraphicGuidePage(GuideID, GuideStepID, GraphicGuidePageID, bIsStart)
  if not self.GuideModule then
    return
  end
  local guide_dispatcher = self.GuideModule:GetGuideDispatcher()
  if not guide_dispatcher then
    return
  end
  guide_dispatcher:TrackDataReport_GuideGraphicPage(GuideID, GuideStepID, GraphicGuidePageID, bIsStart)
end

function s_CSM_GT_GuideData:OnUpdateGraphicGuidePage(GuideID, GuideStepID, GraphicGuidePageID)
  if not self.GuideModule then
    return
  end
  local guide_dispatcher = self.GuideModule:GetGuideDispatcher()
  if not guide_dispatcher then
    return
  end
  guide_dispatcher:UpdateGuideGraphicPage(GuideID, GuideStepID, GraphicGuidePageID)
end

function s_CSM_GT_GuideData:OnCloseWidget()
  self.OnWidgetCloseEvent:Broadcast()
end

function s_CSM_GT_GuideData:OnSystemExit_ForAutomationTest()
  self:OnSystemExit(false)
end

return s_CSM_GT_GuideData
