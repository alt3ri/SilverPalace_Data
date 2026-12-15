local s_BW_BM_BigMapSideMgr = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_BM_BigMapSideMgr:OnConstruct()
  self.HandleMap = {}
  self.CreatedMap = {}
  self.OpeningControllerID = nil
  self.SidePanelStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bLoading = false
  self.BigMapSys = self:GetSubModuleOtherSystem("BigMap")
end

function s_BW_BM_BigMapSideMgr:OnInitialize()
end

function s_BW_BM_BigMapSideMgr:OnUnInitialize()
  self.NextOpenTagInfo = nil
  for _, Handle in pairs(self.HandleMap) do
    Handle:ReleaseAll()
  end
end

function s_BW_BM_BigMapSideMgr:CreateSideWidgetByTag(TagInfo, LuaObject, CreatedCallBackFunc, ...)
  local TipsType = self.BigMapSys:GetTipsTypeByTag(TagInfo)
  if not TipsType then
    _SP.Logger.LogWarn("s_BW_BM_BigMapSideMgr:CreateSideWidgetByTag TipsType is nil for TagType: %q", TagInfo.TagType)
    return
  end
  if self.bLoading then
    return
  end
  local ControllerID = self.CreatedMap[TipsType]
  if ControllerID then
    CreatedCallBackFunc(LuaObject, ControllerID, TipsType, ...)
    return
  end
  local WidgetName = self.SubModuleConfig.TipsType2WidgetName[TipsType]
  if not WidgetName then
    _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:CreateSideWidgetByTag WidgetName not found for TipsType: %q", TipsType)
    return
  end
  local WidgetInfo = self.SubModuleConfig.WidgetName2PanelData_Side[WidgetName]
  if not WidgetInfo then
    _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:CreateSideWidgetByTag WidgetInfo not found for WidgetName: %q, TipsType: %q", WidgetName, TipsType)
    return
  end
  WidgetInfo.ZOrder = 1
  local WidgetInfoList = {}
  WidgetInfoList[#WidgetInfoList + 1] = WidgetInfo
  local Components = self:GetSideComponents(TipsType)
  if Components and #Components > 0 then
    for _, CompType in ipairs(Components) do
      local CompInfo = self.SubModuleConfig.SideComponentInfoMap[CompType]
      if CompInfo then
        WidgetInfoList[#WidgetInfoList + 1] = CompInfo
      else
        _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:CreateSideWidgetByTag Component Info not found, ComponentType: %q, TipsType: %q", CompType, TipsType)
        return
      end
    end
  end
  local LoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetInfoList, self.ParentSubModule, "BigMapSideMgr")
  self.HandleMap[TipsType] = LoadHandle
  self.bLoading = true
  LoadHandle:BindWidgetCreatedEvent(self, self.OnSideWidgetCreated, TipsType, LuaObject, CreatedCallBackFunc, ...)
  LoadHandle:LoadWidget()
  LoadHandle:CreateWidget()
end

function s_BW_BM_BigMapSideMgr:OnSideWidgetCreated(ControllerIDList, TipsType, LuaObject, CreatedCallBackFunc, ...)
  self.bLoading = false
  if not ControllerIDList or 0 == #ControllerIDList then
    _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:OnSideWidgetCreated ControllerIDList is nil or empty, TipsType: %q", TipsType)
    return
  end
  local Components = self:GetSideComponents(TipsType)
  local MainController
  for Index, ControllerID in ipairs(ControllerIDList) do
    if 1 == Index then
      MainController = self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(ControllerID)
      if not MainController then
        _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:OnSideWidgetCreated, Main Widget load failed, ControllerID: %q, TipsType: %q", ControllerID, TipsType)
        return
      end
    elseif Index > 1 and Components then
      local CompType = Components[Index - 1]
      if not CompType then
        _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:OnSideWidgetCreated, Component Type not found for Index: %d, TipsType: %q", Index, TipsType)
        return
      end
      local InfoMap = self.SubModuleConfig.SideComponentInfoMap[CompType]
      if not InfoMap then
        _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:OnSideWidgetCreated, Component Info not found for ComponentType: %q, TipsType: %q", CompType, TipsType)
        return
      end
      local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(ControllerID)
      if not Controller then
        _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:OnSideWidgetCreated, Component Widget load failed, ControllerID: %q, TipsType: %q, WidgetName: %s", ControllerID, TipsType, InfoMap.WidgetName)
      end
      if InfoMap.AttachSlot then
        if not MainController then
          _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:OnSideWidgetCreated, MainController is nil, ControllerID: %q, TipsType: %q, WidgetName: %s", ControllerID, TipsType, InfoMap.WidgetName)
        elseif not MainController.WidgetBP[InfoMap.AttachSlot] then
          _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:OnSideWidgetCreated, Main Widget AttachSlot not found, ControllerID: %q, TipsType: %q, WidgetName: %s, AttachSlot: %s", ControllerID, TipsType, InfoMap.WidgetName, InfoMap.AttachSlot)
        else
          local Slot = _SP.UIUtil.AddChildToPanel(MainController.WidgetBP[InfoMap.AttachSlot], MainController.WidgetBP, MainController.ControllerID, Controller.WidgetBP, Controller.ControllerID)
          if InfoMap.AttachSlotHorizontalAlignment and Slot.SetHorizontalAlignment then
            Slot:SetHorizontalAlignment(InfoMap.AttachSlotHorizontalAlignment)
          end
          MainController:SetComponentController(CompType, Controller)
          Controller:SetParentController(MainController)
          MainController.WidgetBP[InfoMap.AttachSlot]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        end
      else
        _SP.Logger.LogError("s_BW_BM_BigMapSideMgr:OnSideWidgetCreated, Component Widget AttachSlot is nil, ControllerID: %q, WidgetName: %s", ControllerID, InfoMap.WidgetName)
      end
    end
  end
  local ControllerID = ControllerIDList[1]
  self.CreatedMap[TipsType] = ControllerID
  _SP.Logger.LogWithGFrameNumber("s_BW_BM_BigMapSideMgr:OnSideWidgetCreated, TipsType: %q, ControllerID: %q", TipsType, ControllerID)
  CreatedCallBackFunc(LuaObject, ControllerID, TipsType, ...)
end

function s_BW_BM_BigMapSideMgr:OpenSidePanel(TagInfo)
  if not TagInfo then
    _SP.Logger.LogWarn("s_BW_BM_BigMapSideMgr:OpenSidePanel TagInfo is nil")
    return
  end
  local TipsType = self.BigMapSys:GetTipsTypeByTag(TagInfo)
  if not TipsType then
    _SP.Logger.LogWithGFrameNumber("s_BW_BM_BigMapSideMgr:OpenSidePanel TipsType is nil, TagType: %q", TagInfo.TagType)
    return nil
  end
  local ControllerID = self.CreatedMap[TipsType]
  if not ControllerID then
    _SP.Logger.LogWithGFrameNumber("s_BW_BM_BigMapSideMgr:OpenSidePanel ControllerID is nil, TipsType: %q", TipsType)
    return nil
  end
  if self.NextOpenTagInfo then
    _SP.Logger.LogWithGFrameNumber("s_BW_BM_BigMapSideMgr:OpenSidePanel There is a pending NextOpenTagInfo, TagID: %q", self.NextOpenTagInfo.TagID)
    return
  end
  if self.OpeningControllerID then
    if self.OpeningControllerID == ControllerID then
      return
    end
    self.NextOpenTagInfo = TagInfo
    self:CloseCurrentSidePanel()
  end
  local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(ControllerID)
  self.OpeningControllerID = ControllerID
  self.SidePanelStateChanged:Broadcast(true)
  self.WaitingList_OpenSidePanel = _SP.DeclarationUtil.WaitingList("BigMapOpenSidePanel")
  Controller:OnLoadData(TagInfo, self.WaitingList_OpenSidePanel)
  for CompType, CompController in pairs(Controller.ComponentControllers) do
    if CompController.OnLoadData then
      CompController:OnLoadData(TagInfo, self.WaitingList_OpenSidePanel)
    else
      _SP.Logger.LogWarn("s_BW_BM_BigMapSideMgr:OpenSidePanel Component OnLoadData not found, ComponentType: %q, TipsType: %q", CompType, TipsType)
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_BW_BM_BigMapSideMgr:OpenSidePanel OnLoadData, TipsType: %q, ControllerID: %q", TipsType, ControllerID)
  if self.WaitingList_OpenSidePanel:CheckWaitingListIsEmpty() then
    self.WaitingList_OpenSidePanel = nil
    self:LoadDataFinish(ControllerID)
  end
end

function s_BW_BM_BigMapSideMgr:OnCoreTick(DeltaTime)
  if self.WaitingList_OpenSidePanel and self.WaitingList_OpenSidePanel:CheckWaitingListIsEmpty() then
    local ControllerID = self.OpeningControllerID
    self.WaitingList_OpenSidePanel = nil
    self:LoadDataFinish(ControllerID)
  end
end

function s_BW_BM_BigMapSideMgr:LoadDataFinish(ControllerID)
  _SP.Logger.LogWithGFrameNumber("s_BW_BM_BigMapSideMgr:OpenSidePanel LoadDataFinish, ControllerID: %q", ControllerID)
  if self.OpeningControllerID ~= ControllerID then
    _SP.Logger.LogWarn("s_BW_BM_BigMapSideMgr:LoadDataFinish OpeningControllerID mismatch, OpeningControllerID: %q, ControllerID: %q", self.OpeningControllerID, ControllerID)
    return
  end
  local Widget = self.ParentSubModule:GetViewModel():GetWidgetBlueprintObjectByID(ControllerID)
  if not Widget then
    _SP.Logger.LogWarn("s_BW_BM_BigMapSideMgr:LoadDataFinish Widget is nil for ControllerID: %q", ControllerID)
    return
  end
  local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(ControllerID)
  for _, CompController in pairs(Controller.ComponentControllers) do
    self.ParentSubModule:GetViewModel():OpenWidgetByID(CompController.ControllerID)
  end
  self.ParentSubModule:GetViewModel():OpenWidgetByID(ControllerID)
end

function s_BW_BM_BigMapSideMgr:CloseCurrentSidePanel()
  if not self.OpeningControllerID then
    return
  end
  local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(self.OpeningControllerID)
  if not Controller then
    _SP.Logger.LogWarn("s_BW_BM_BigMapSideMgr:CloseCurrentSidePanel Controller is nil for OpeningControllerID: %q", self.OpeningControllerID)
    self.OpeningControllerID = nil
    self.SidePanelStateChanged:Broadcast(false)
    return
  end
  if self.NextOpenTagInfo then
    self.BindID_CurControllerOutEnd = Controller:RegisterCommonOutAnimationEndDelegate(self, self.OnCloseSidePanelAnimationEnd)
  end
  self.ParentSubModule:GetViewModel():CloseWidgetByID(self.OpeningControllerID)
  self.OpeningControllerID = nil
  self.SidePanelStateChanged:Broadcast(false)
  self.WaitingList_OpenSidePanel = nil
end

function s_BW_BM_BigMapSideMgr:CloseSidePanel(ControllerID)
  if self.OpeningControllerID ~= ControllerID then
    _SP.Logger.LogWarn("s_BW_BM_BigMapSideMgr:OnCloseSidePanel OpeningControllerID mismatch, OpeningControllerID: %q, ControllerID: %q", self.OpeningControllerID, ControllerID)
  end
  self.ParentSubModule:GetViewModel():CloseWidgetByID(ControllerID)
  self.OpeningControllerID = nil
  self.SidePanelStateChanged:Broadcast(false)
  self.WaitingList_OpenSidePanel = nil
end

function s_BW_BM_BigMapSideMgr:OnCloseSidePanelAnimationEnd(Controller)
  if self.BindID_CurControllerOutEnd and Controller then
    Controller:UnRegisterCommonOutAnimationEndDelegate(self.BindID_CurControllerOutEnd)
    self.BindID_CurControllerOutEnd = nil
  end
  if self.NextOpenTagInfo then
    local TagInfo = self.NextOpenTagInfo
    self.NextOpenTagInfo = nil
    self:OpenSidePanel(TagInfo)
  end
end

function s_BW_BM_BigMapSideMgr:HasPendingSidePanel()
  return self.NextOpenTagInfo ~= nil
end

function s_BW_BM_BigMapSideMgr:GetSideComponents(TipsType)
  local WidgetName = self.SubModuleConfig.TipsType2WidgetName[TipsType]
  if not WidgetName then
    return nil
  end
  local WidgetInfo = self.SubModuleConfig.WidgetName2PanelData_Side[WidgetName]
  if not WidgetInfo then
    return nil
  end
  return WidgetInfo.Components
end

return s_BW_BM_BigMapSideMgr
