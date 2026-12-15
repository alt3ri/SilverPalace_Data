local c_UMG_WP_TalentTree_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TalentNodeTypeEnum = {
  StartNode = 0,
  SmallNode = 1,
  BigNode = 2,
  Line = 3
}
local SmallNodeController = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_SmallNode")
local BigNodeController = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_BigNode")
local StartNodeController = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_StartNode")
local LineController = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_Line")

function c_UMG_WP_TalentTree_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WPTalentModule = self.ParentSubModule:GetOtherSubModule("WantedPosterTalent")
  if not self.WPTalentModule then
    _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Main : WPTalentModule is nil")
    return
  end
  self.WPTalentUISystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterTalentUI")
  if not self.WPTalentUISystem then
    _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Main:OnInitialize() WPTalentUISystem is nil")
    return
  end
  self.NodeStateChangeHandle = self.WPTalentModule:RegisterTalentNodeStateDelegate(self, self.NodeStateChangeCallBack)
  self.TalentResetHandle = self.WPTalentModule:RegisterTalentResetDelegate(self, self.TalentResetCallBack)
  self.TalentNodePointHandle = self.WPTalentModule:RegisterTalentNodePointDelegate(self, self.TalentNodePointCallBack)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.OnItemShownHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.ItemCreatorPanel_Main.OnItemShown, self, self.OnItemWidgetShown)
  self.OnItemHiddenHandle = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.ItemCreatorPanel_Main.OnItemHidden, self, self.OnItemWidgetHidden)
  self.OnScaleChangedHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragPanel_Main.OnScaleChanged, self, self.OnDragPanelScaleChanged)
  self.OnMouseDragStartedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragPanel_Main.OnMouseDragStarted, self, self.OnDragPanelDragStarted)
  self.OnMouseClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragPanel_Main.OnMouseClick, self, self.BindEvent_Button_Area_OnClicked)
  self.TalentID = nil
  self.TalentRootNodeID = nil
  self.TalentNodeList = {}
  self.ButtonBinds = {}
  self.CreateLineData = {}
  self.LineInfoList = {}
  self.CreateNodeInfoList = {}
  self.bActivateAnimPlaying = false
  self.ActivateAnimRemainTime = 0
  self.ActivateLockTickHandle = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CommonTop = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  self.TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  local CurrencyListView = self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group.UniFallView_Currency
  self.CurrencyListInitHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(CurrencyListView.BP_OnListInitFinished, self, self.RefreshTalentPointCount)
end

function c_UMG_WP_TalentTree_Main:OnUnInitialize()
  if self.OnItemShownHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnItemShownHandle)
    self.OnItemShownHandle = nil
  end
  if self.OnItemHiddenHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnItemHiddenHandle)
    self.OnItemHiddenHandle = nil
  end
  if self.OnScaleChangedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnScaleChangedHandle)
    self.OnScaleChangedHandle = nil
  end
  if self.OnMouseDragStartedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMouseDragStartedHandle)
    self.OnMouseDragStartedHandle = nil
  end
  if self.OnMouseClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMouseClickHandle)
    self.OnMouseClickHandle = nil
  end
  if self.NodeStateChangeHandle then
    self.WPTalentModule:UnRegisterTalentNodeStateDelegate(self.NodeStateChangeHandle)
    self.NodeStateChangeHandle = nil
  end
  if self.TalentResetHandle then
    self.WPTalentModule:UnRegisterTalentResetDelegate(self.TalentResetHandle)
    self.TalentResetHandle = nil
  end
  if self.TalentNodePointHandle then
    self.WPTalentModule:UnRegisterTalentNodePointDelegate(self.TalentNodePointHandle)
    self.TalentNodePointHandle = nil
  end
  if self.CurrencyListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CurrencyListInitHandle)
    self.CurrencyListInitHandle = nil
  end
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
  self.HandleInputDeviceChanged = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for WidgetIndex, _ in pairs(self.CreateNodeInfoList) do
    self.WidgetBP.ItemCreatorPanel_Main:RemoveLogicalItem(WidgetIndex)
  end
  for WidgetIndex, _ in pairs(self.LineInfoList) do
    self.WidgetBP.ItemCreatorPanel_Main:RemoveLogicalItem(WidgetIndex)
  end
  for Index, _ in pairs(self.ButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self.ButtonBinds = {}
  if self.ActivateLockTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ActivateLockTickHandle)
    self.ActivateLockTickHandle = nil
  end
end

function c_UMG_WP_TalentTree_Main:OnShow()
  self.TalentNodeList = {}
  self.CreateLineData = {}
  self.LineInfoList = {}
  self.DragCanvasPanelSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.CanvasPanel_Drag)
  self.TalentScale = self.WPTalentUISystem:GetTalentDefaultScale()
  self.FirstScaleState = true
  local TalentTreeName = self.WPTalentUISystem:GetTalentTreeName()
  self:SetWidgetLuaBindingLocalizedText("System_Text", TalentTreeName)
  self.TalentID = self.WPTalentUISystem:GetTalentID()
  self.TalentRootNodeID = self.WPTalentModule:GetTalentRootNode(self.TalentID)
  self.TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  self.NeedFocusNodeID = self.WPTalentUISystem:GetDefaultSelectNodeID()
  self.CommonTop:BindCloseBtnClick(self, self.BindEvent_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  self.TopInfoController:SetFeatureKey("WPTalent")
  self.TopInfoController:SetCurrencyInfoList({
    {
      ItemID = self.WPTalentUISystem:GetActiveNodeItemID()
    }
  })
  self:RefreshTalentPointCount()
  self:CreateTalentNode()
  self:CreateTalentNodeLine()
  self.WPTalentUISystem:RebuildNodeNeighborMap()
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_WP_TalentTree_Info, self.WidgetBP, self.ControllerID, self.ViewModel:GetWidgetLuaObject("UMG_WP_TalentTree_Info").WidgetBP, self.ViewModel:GetWidgetLuaObject("UMG_WP_TalentTree_Info").ControllerID)
  local Widget = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(self.ViewModel:GetWidgetBlueprintObject("UMG_WP_TalentTree_Info"))
  Widget:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  Widget:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self.ViewModel:OpenWidget("UMG_WP_TalentTree_Info")
end

function c_UMG_WP_TalentTree_Main:OnHidden()
  self.CommonTop:UnBindCloseBtnClick()
end

function c_UMG_WP_TalentTree_Main:RefreshTalentPointCount()
  if not self.TalentID then
    return
  end
  local CountWidget = self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group.UniFallView_Currency:GetEntryWidgetFromItem(0)
  if not CountWidget then
    return
  end
  local _, OwnedItemCount = self.WPTalentModule:GetTalentPointsNum(self.TalentID)
  CountWidget:WBPSetText(OwnedItemCount)
end

function c_UMG_WP_TalentTree_Main:ClearButtonEvent(Index)
  local BindInfo = self.ButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
  self.ButtonBinds[Index] = nil
end

function c_UMG_WP_TalentTree_Main:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_WP_TalentTree_Main:LoadChildWidgetImage(ImagePath, Widget)
  self.IconLoader:LoadIcon(ImagePath, self, self.OnLoadIcon, Widget)
end

function c_UMG_WP_TalentTree_Main:UpdateScaleInfo(ScaleValue)
  self.WidgetBP.DragPanel_Main:SetTargetScale(ScaleValue, false)
end

function c_UMG_WP_TalentTree_Main:BuildNodeUIData(WidgetIndex)
  local CreateNodeInfo = self.CreateNodeInfoList[WidgetIndex]
  local NodeID = CreateNodeInfo.NodeID
  local Controller = CreateNodeInfo.Controller
  local NodeInfo = self.TalentNodeList[NodeID]
  local UIData = {}
  UIData.ShowCircle = true
  UIData.NodeState = NodeInfo.NodeState
  UIData.TalentNodeIcon = NodeInfo.IconPath
  UIData.MoneyEnough = self.WPTalentUISystem:CheckUnlockNodeNeedPointState(NodeID)
  UIData.UnlockType = NodeInfo.UnlockType
  UIData.NeedPreCount = #(NodeInfo.DependencyNodeID or {})
  UIData.UnlockPreCount = self.WPTalentUISystem:CalcNodeUnlockPreCount(self.TalentNodeList, NodeInfo)
  Controller:SetNodeUIData(UIData)
end

function c_UMG_WP_TalentTree_Main:BuildLineUIData(WidgetIndex)
  local LineInfo = self.LineInfoList[WidgetIndex]
  local FromNodeID = LineInfo.FromNodeID
  local ToNodeID = LineInfo.ToNodeID
  local Controller = LineInfo.Controller
  local FromNodeState = self.TalentNodeList[FromNodeID].NodeState
  local ToNodeState = self.TalentNodeList[ToNodeID].NodeState
  local UIData = {}
  UIData.UnLockState = self.WPTalentUISystem:CalcLineUnlockState(FromNodeState, ToNodeState)
  Controller:SetLineUIData(UIData)
end

function c_UMG_WP_TalentTree_Main:Common_In_OnAnimationEnd()
  local Object_UMG_WP_TalentTree_Info = self.ViewModel:GetWidgetLuaObject("UMG_WP_TalentTree_Info")
  if Object_UMG_WP_TalentTree_Info then
    Object_UMG_WP_TalentTree_Info:PlayFadeInAnim()
  end
end

function c_UMG_WP_TalentTree_Main:CreateTalentNode()
  local IconTypeEnum = self.WPTalentUISystem.TalentNodeIconType
  for NodeID, TalentNodeInfo in pairs(self.TalentNodeList) do
    local IconType = TalentNodeInfo.IconType
    local Position, WidgetIndex, Controller
    if IconType == IconTypeEnum.Small then
      Position = self.WPTalentUISystem:CalculateCommonNodePos(TalentNodeInfo.CoordX, TalentNodeInfo.CoordY)
      WidgetIndex = self.WidgetBP.ItemCreatorPanel_Main:AddLogicalItem(TalentNodeTypeEnum.SmallNode, Position)
      Controller = SmallNodeController.New(self)
    elseif IconType == IconTypeEnum.Big then
      Position = self.WPTalentUISystem:CalculateCommonNodePos(TalentNodeInfo.CoordX, TalentNodeInfo.CoordY)
      WidgetIndex = self.WidgetBP.ItemCreatorPanel_Main:AddLogicalItem(TalentNodeTypeEnum.BigNode, Position)
      Controller = BigNodeController.New(self)
    elseif IconType == IconTypeEnum.Start then
      Position = self.WPTalentUISystem:CalculateCoreNodePos()
      WidgetIndex = self.WidgetBP.ItemCreatorPanel_Main:AddLogicalItem(TalentNodeTypeEnum.StartNode, Position)
      Controller = StartNodeController.New(self)
    end
    if WidgetIndex then
      self.CreateNodeInfoList[WidgetIndex] = {}
      self.CreateNodeInfoList[WidgetIndex].NodeID = NodeID
      self.CreateNodeInfoList[WidgetIndex].Controller = Controller
      self:BuildNodeUIData(WidgetIndex)
      self.CreateLineData[NodeID] = {}
      self.CreateLineData[NodeID].Position = Position
    end
    if NodeID == self.NeedFocusNodeID then
      self.WidgetBP.ItemCreatorPanel_Main:FocusContentAt(Position, false, 0)
    end
  end
end

function c_UMG_WP_TalentTree_Main:CreateTalentNodeLine()
  self.CreatedLinePairs = {}
  for NodeID, TalentNodeInfo in pairs(self.TalentNodeList) do
    local Position = self.CreateLineData[NodeID].Position
    local DependencyNodeIDs = TalentNodeInfo.DependencyNodeID
    if DependencyNodeIDs and #DependencyNodeIDs > 0 then
      for _, PreNodeID in ipairs(DependencyNodeIDs) do
        local PrePosition = self.CreateLineData[PreNodeID] and self.CreateLineData[PreNodeID].Position
        local MinNodeID = math.min(NodeID, PreNodeID)
        local MaxNodeID = math.max(NodeID, PreNodeID)
        local LineKey = MinNodeID .. "_" .. MaxNodeID
        if not self.CreatedLinePairs[LineKey] then
          local WidgetIndex = self.WidgetBP.ItemCreatorPanel_Main:AddLogicalConnection(TalentNodeTypeEnum.Line, Position, PrePosition)
          local Controller = LineController.New(self)
          self.LineInfoList[WidgetIndex] = {
            FromNodeID = PreNodeID,
            ToNodeID = NodeID,
            Controller = Controller
          }
          self:BuildLineUIData(WidgetIndex)
          self.CreatedLinePairs[LineKey] = true
        end
      end
    end
  end
end

function c_UMG_WP_TalentTree_Main:OnItemWidgetShown(_, WidgetIndex, WidgetBP)
  local CreateNodeInfo = self.CreateNodeInfoList[WidgetIndex]
  if CreateNodeInfo then
    local NodeID = CreateNodeInfo.NodeID
    CreateNodeInfo.Controller:SetNodeWidget(WidgetBP)
    CreateNodeInfo.Controller:UpdateNodeUIInfo(true)
    if NodeID == self.WPTalentUISystem:GetSelectNodeID() then
      CreateNodeInfo.Controller:PlaySelectAnim(true)
    end
    if self.ButtonBinds[WidgetIndex] == nil then
      self.ButtonBinds[WidgetIndex] = {}
      self.ButtonBinds[WidgetIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnClicked, self, function()
        self:Node_ButtonClickedEvent(NodeID)
      end)
    end
  elseif self.LineInfoList[WidgetIndex] then
    local LineInfo = self.LineInfoList[WidgetIndex]
    LineInfo.Controller:SetLineWidget(WidgetBP)
    LineInfo.Controller:UpdateLineUIInfo(true)
  end
end

function c_UMG_WP_TalentTree_Main:OnItemWidgetHidden(_, WidgetIndex)
  self:ClearButtonEvent(WidgetIndex)
  local CreateNodeInfo = self.CreateNodeInfoList[WidgetIndex]
  if CreateNodeInfo then
    CreateNodeInfo.Controller:ResetNodeWidget()
  elseif self.LineInfoList[WidgetIndex] then
    self.LineInfoList[WidgetIndex].Controller:ResetLineWidget()
  end
end

function c_UMG_WP_TalentTree_Main:OnDragPanelScaleChanged(DelegateID, CurrentScale, ScaleRatio)
  if self.TalentScale == CurrentScale then
    return
  end
  if self.FirstScaleState == true then
    self.FirstScaleState = false
    self.WidgetBP.DragPanel_Main:SetTargetScale(self.TalentScale, false)
  else
    self.TalentScale = CurrentScale
  end
  self:ShowAllAndHideDetail()
end

function c_UMG_WP_TalentTree_Main:OnDragPanelDragStarted()
  if self.IsShowAll then
    return
  end
  self:ShowAllAndHideDetail()
end

function c_UMG_WP_TalentTree_Main:ShowAllAndHideDetail()
  self.WPTalentUISystem:SetScaleValue(self.TalentScale)
  self:SetDragPanelSize(true)
end

function c_UMG_WP_TalentTree_Main:SetDragPanelSize(IsShowAll)
  if IsShowAll then
    self.DragCanvasPanelSlot:SetOffsets(UE.FMargin(0, 0, 0, 0))
    for WidgetIndex, CreateNodeInfo in pairs(self.CreateNodeInfoList) do
      local NodeID = CreateNodeInfo.NodeID
      local Controller = CreateNodeInfo.Controller
      local SelectNodeID = self.WPTalentUISystem:GetSelectNodeID()
      if Controller and NodeID == SelectNodeID then
        Controller:PlaySelectAnim(false)
      end
    end
    self.WPTalentUISystem:SetSelectNodeID(nil)
  else
    local Padding = UE.FMargin()
    Padding.Left = 0
    Padding.Right = 900
    Padding.Top = 0
    Padding.Bottom = 0
    self.DragCanvasPanelSlot:SetOffsets(Padding)
  end
  self.IsShowAll = IsShowAll
end

function c_UMG_WP_TalentTree_Main:RefreshAllNodeAndLineUI()
  for WidgetIndex, NodeInfo in pairs(self.CreateNodeInfoList) do
    self:BuildNodeUIData(WidgetIndex)
    NodeInfo.Controller:RefreshNodeState()
  end
  for WidgetIndex, LineInfo in pairs(self.LineInfoList) do
    self:BuildLineUIData(WidgetIndex)
    LineInfo.Controller:UpdateLineUIInfo(false)
  end
end

function c_UMG_WP_TalentTree_Main:RefreshAffectedNodeAndLineUI(ActiveNodeID)
  local AffectedNodeIDs = {}
  for NodeID, TalentNodeInfo in pairs(self.TalentNodeList) do
    if NodeID == ActiveNodeID then
      AffectedNodeIDs[NodeID] = true
    else
      local DependencyNodeIDs = TalentNodeInfo.DependencyNodeID
      for _, PreNodeID in ipairs(DependencyNodeIDs or {}) do
        if PreNodeID == ActiveNodeID then
          AffectedNodeIDs[NodeID] = true
          break
        end
      end
    end
  end
  for WidgetIndex, CreateNodeInfo in pairs(self.CreateNodeInfoList) do
    if AffectedNodeIDs[CreateNodeInfo.NodeID] then
      self:BuildNodeUIData(WidgetIndex)
      CreateNodeInfo.Controller:RefreshNodeState()
    end
  end
  for WidgetIndex, LineInfo in pairs(self.LineInfoList) do
    if AffectedNodeIDs[LineInfo.FromNodeID] or AffectedNodeIDs[LineInfo.ToNodeID] then
      self:BuildLineUIData(WidgetIndex)
      LineInfo.Controller:UpdateLineUIInfo(false)
    end
  end
end

function c_UMG_WP_TalentTree_Main:NodeStateChangeCallBack(TalentTreeID, ActiveNodeID)
  self.TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  self.WPTalentUISystem:RebuildNodeNeighborMap()
  self:RefreshAffectedNodeAndLineUI(ActiveNodeID)
  self:StartActivateLock(ActiveNodeID)
end

function c_UMG_WP_TalentTree_Main:StartActivateLock(ActiveNodeID)
  local Controller
  for _, CreateNodeInfo in pairs(self.CreateNodeInfoList) do
    if CreateNodeInfo.NodeID == ActiveNodeID then
      Controller = CreateNodeInfo.Controller
      break
    end
  end
  local Duration = Controller and Controller:GetStateAnimDuration() or 0
  self.bActivateAnimPlaying = Duration > 0
  if not self.bActivateAnimPlaying then
    return
  end
  self.ActivateAnimRemainTime = Duration
  if not self.ActivateLockTickHandle then
    self.ActivateLockTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnActivateLockTick)
  end
end

function c_UMG_WP_TalentTree_Main:OnActivateLockTick(DeltaTime)
  self.ActivateAnimRemainTime = self.ActivateAnimRemainTime - DeltaTime
  if self.ActivateAnimRemainTime <= 0 then
    self.bActivateAnimPlaying = false
    if self.ActivateLockTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ActivateLockTickHandle)
      self.ActivateLockTickHandle = nil
    end
  end
end

function c_UMG_WP_TalentTree_Main:TalentResetCallBack(TalentTreeID)
  self.TalentNodeList = self.WPTalentModule:GetTalentAllNode(self.TalentID)
  self.WPTalentUISystem:RebuildNodeNeighborMap()
  self:RefreshAllNodeAndLineUI()
  self:RefreshTalentPointCount()
end

function c_UMG_WP_TalentTree_Main:TalentNodePointCallBack(TalentTreeID, Points)
  self:RefreshTalentPointCount()
end

function c_UMG_WP_TalentTree_Main:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    local SelectNodeID = self.WPTalentUISystem:GetSelectNodeID()
    if SelectNodeID then
      local TargetNodeData = self.TalentNodeList[SelectNodeID]
      local TargetPos = self.WPTalentUISystem:CalculateCommonNodePos(TargetNodeData.CoordX, TargetNodeData.CoordY)
      self.WidgetBP.ItemCreatorPanel_Main:FocusContentAt(TargetPos, true, 0)
    else
      self:Node_ButtonClickedEvent(self:GetDefaultFocusNodeID())
    end
  end
end

function c_UMG_WP_TalentTree_Main:Node_ButtonClickedEvent(ClickNodeID)
  if not ClickNodeID then
    return
  end
  if self.bActivateAnimPlaying then
    return
  end
  local SelectNodeID = self.WPTalentUISystem:GetSelectNodeID()
  local ClickNodePos = self.CreateLineData[ClickNodeID] and self.CreateLineData[ClickNodeID].Position
  if ClickNodePos then
    self.WidgetBP.ItemCreatorPanel_Main:FocusContentAt(ClickNodePos, true, 0)
  end
  if SelectNodeID == ClickNodeID then
    return
  end
  for WidgetIndex, CreateNodeInfo in pairs(self.CreateNodeInfoList) do
    local NodeID = CreateNodeInfo.NodeID
    local Controller = CreateNodeInfo.Controller
    if NodeID == ClickNodeID then
      Controller:PlaySelectAnim(true)
      self.WidgetBP.ItemCreatorPanel_Main:SetItemExcludeFromAutoDestroy(WidgetIndex, true)
    elseif NodeID == SelectNodeID then
      Controller:PlaySelectAnim(false)
      self.WidgetBP.ItemCreatorPanel_Main:SetItemExcludeFromAutoDestroy(WidgetIndex, false)
    end
  end
  self.WPTalentUISystem:SetSelectNodeID(ClickNodeID)
  self:SetDragPanelSize(false)
end

function c_UMG_WP_TalentTree_Main:BindEvent_Button_Area_OnClicked()
  self:ShowAllAndHideDetail()
end

function c_UMG_WP_TalentTree_Main:BindEvent_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_WP_TalentTree_Main:GetDefaultFocusNodeID()
  return self.NeedFocusNodeID or self.TalentRootNodeID
end

function c_UMG_WP_TalentTree_Main:NavToNeighborNode(NavDir)
  local CurSelectID = self.WPTalentUISystem:GetSelectNodeID()
  if not CurSelectID then
    self:Node_ButtonClickedEvent(self:GetDefaultFocusNodeID())
    return
  end
  local TargetNodeID = self.WPTalentUISystem:GetNavTargetNodeID(CurSelectID, NavDir)
  if not TargetNodeID then
    return
  end
  self:Node_ButtonClickedEvent(TargetNodeID)
end

function c_UMG_WP_TalentTree_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.NavInputKey then
    local NavDir
    local Enum = UE.EUINavigationInputKey
    local TalentNavDir = self.WPTalentUISystem.TalentNavDir
    if UIInputEvent.NavInputKey == Enum.LThumbstick_Left or UIInputEvent.NavInputKey == Enum.DPad_Left then
      NavDir = TalentNavDir.Left
    elseif UIInputEvent.NavInputKey == Enum.LThumbstick_Right or UIInputEvent.NavInputKey == Enum.DPad_Right then
      NavDir = TalentNavDir.Right
    elseif UIInputEvent.NavInputKey == Enum.LThumbstick_Top or UIInputEvent.NavInputKey == Enum.DPad_Top then
      NavDir = TalentNavDir.Up
    elseif UIInputEvent.NavInputKey == Enum.LThumbstick_Bottom or UIInputEvent.NavInputKey == Enum.DPad_Bottom then
      NavDir = TalentNavDir.Down
    end
    if NavDir then
      self:NavToNeighborNode(NavDir)
      return true
    end
  end
  return false
end

return c_UMG_WP_TalentTree_Main
