local c_UMG_VehicleTalTreeUI_InfoPlane = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TalentNodeTypeEnum = {
  StartNode = 0,
  SmallNode = 1,
  BigNode = 2,
  Line = 3
}
local SmallNodeController = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseSkillTreeUI/ChildWidget/cw_HorseSkillTreeUI_SmallNode")
local BigNodeController = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseSkillTreeUI/ChildWidget/cw_HorseSkillTreeUI_BigNode")
local StartNodeController = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseSkillTreeUI/ChildWidget/cw_HorseSkillTreeUI_StartNode")
local LineController = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseSkillTreeUI/ChildWidget/cw_HorseSkillTreeUI_Line")

function c_UMG_VehicleTalTreeUI_InfoPlane:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TalentInfo_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TalentInfo_Text_Value_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TalentInfo_Text_TalentInfo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Info_Plane_Text_Skill_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Text_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Info_Plane_Btn_Activated_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Btn_Activated_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Btn_Activate_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Switcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Info_Plane_Btn_Activate_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Info_Plane_Label_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Info_Plane_Label_Reward_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Label_Reward_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Text_Content_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Info_Plane_Text_Content_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Text_Content_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Info_Plane_Text_Content_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Label_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Info_Plane_Label_Content_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Plane_Img_Photo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Info_Plane_Movie_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Info_Plane_Ol_Photo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Info_Plane_Text_Lv_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_VehicleTalTreeUI_Cursor_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_InitializeValues()
  self.TreeType = _SP.DataManager.DataEnumTypeConfig.WorldSkillTreeType.HorseMountSkill
  self.TalentNodeList = {}
  self.CreateNodeInfoList = {}
  self.CreateLineData = {}
  self.LineInfoList = {}
  self.ButtonBinds = {}
  self.CreatedLinePairs = {}
  self.CostItemDelegateList = {}
  self._item_click_delegatemap = {}
  self.TreeDataChangedHandle = nil
  self.UpgradeResultHandle = nil
  self.OnItemShownHandle = nil
  self.OnItemHiddenHandle = nil
  self.OnMouseDragStartedHandle = nil
  self.OnDragHandle = nil
  self.OnAnimMoveHandle = nil
  self.HandleInputDeviceChanged = nil
  self.CurNodeController = nil
  self.UpgradeRequestPending = false
  self.bLeftAxisInitialFocus = false
  self.bWaitForLeftAxisRelease = false
  self.bFreeCursorMode = false
  self.FreeCursorSnapNode = nil
  self.NodeSnapDistance = self.WidgetBP.NodeSnapDistance or 90
  self.NodeSnapDistanceOut = self.WidgetBP.NodeSnapDistanceOut or 90
  self.NodeSnapMoveValueThreshold = self.WidgetBP.MoveValueLimit or 0
  self.bFirstDrag = false
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Label_Reward_UMG_InputPrompt_Txt_Key_Text", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Btn_Activate_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Btn_Activated_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("TalentInfo_Text_TalentInfo_Text", 1671000121)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_InitializeDependencies()
  self.WorldSkillTreeModule = self:GetOtherSubModule("WorldSkillTree")
  self.SkillTreeSystem = self:GetSubModuleSystem("SkillTreeSystem")
  self.PopupModule = self:GetOtherSubModule("Popup")
  if self.SkillTreeSystem == nil then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:_InitializeDependencies: SkillTreeSystem is nil")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_RegisterDelegates()
  if self.WorldSkillTreeModule then
    self.TreeDataChangedHandle = self.WorldSkillTreeModule:RegisterTreeDataChangedDelegate(self, self.OnTreeDataChanged)
    self.UpgradeResultHandle = self.WorldSkillTreeModule:RegisterUpgradeResultDelegate(self, self.OnUpgradeResult)
  else
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:_RegisterDelegates: WorldSkillTreeModule is nil")
  end
  if _SP.GameSettingSystem == nil or nil == _SP.DelegateEntry then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:_RegisterDelegates: delegate dependency is nil")
    return
  end
  local ItemCreatorPanel = self.WidgetBP and self.WidgetBP.ItemCreatorPanel_Main
  if nil == ItemCreatorPanel then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:_RegisterDelegates: required widget is nil")
    return
  end
  local DragPanel = self.WidgetBP.DragPanel_Main
  if DragPanel and DragPanel.OnDrag and DragPanel.OnAnimMove then
    self.OnDragHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(DragPanel.OnDrag, self, self.OnDrag)
    self.OnMouseClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(DragPanel.OnMouseClick, self, self.DragMouseClick)
    self.OnMouseDragStartedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(DragPanel.OnMouseDragStarted, self, self.OnDragPanelMouseDragStarted)
    self.OnAnimMoveHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(DragPanel.OnAnimMove, self, self.OnAnimMove)
    self.OnPanStartedHandle = _SP.DelegateEntry:RegisterCPPDelegate_FireWorksBool(DragPanel.OnPanMovementStarted, self, self.OnDragPanelStarted)
    self.OnPanEndHandle = _SP.DelegateEntry:RegisterCPPDelegate_FireWorksBool(DragPanel.OnPanMovementEnded, self, self.OnDragPanelPanEnd)
  end
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.OnItemShownHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(ItemCreatorPanel.OnItemShown, self, self.OnItemWidgetShown)
  self.OnItemHiddenHandle = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(ItemCreatorPanel.OnItemHidden, self, self.OnItemWidgetHidden)
  self.OnItemWidgetRecycledHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(ItemCreatorPanel.OnItemWidgetRecycled, self, self.OnItemCreatorWidgetRecycled)
  self.BindIDMovieLoadFinish = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Info_Plane.Movie.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_UnregisterDelegates()
  if self.OnDragHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragHandle)
    self.OnDragHandle = nil
  end
  if self.OnMouseClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMouseClickHandle)
    self.OnMouseClickHandle = nil
  end
  if self.OnMouseDragStartedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMouseDragStartedHandle)
    self.OnMouseDragStartedHandle = nil
  end
  if self.OnAnimMoveHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnAnimMoveHandle)
    self.OnAnimMoveHandle = nil
  end
  if self.OnItemShownHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnItemShownHandle)
    self.OnItemShownHandle = nil
  end
  if self.OnItemHiddenHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnItemHiddenHandle)
    self.OnItemHiddenHandle = nil
  end
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  if self.TreeDataChangedHandle and self.WorldSkillTreeModule then
    self.WorldSkillTreeModule:UnRegisterTreeDataChangedDelegate(self.TreeDataChangedHandle)
    self.TreeDataChangedHandle = nil
  end
  if self.UpgradeResultHandle and self.WorldSkillTreeModule then
    self.WorldSkillTreeModule:UnRegisterUpgradeResultDelegate(self.UpgradeResultHandle)
    self.UpgradeResultHandle = nil
  end
  if self.BindIDMovieLoadFinish then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinish)
    self.BindIDMovieLoadFinish = nil
  end
  if self.OnItemWidgetRecycledHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnItemWidgetRecycledHandle)
    self.OnItemWidgetRecycledHandle = nil
  end
  if self.OnPanStartedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnPanStartedHandle)
    self.OnPanStartedHandle = nil
  end
  if self.OnPanEndHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnPanEndHandle)
    self.OnPanEndHandle = nil
  end
  if type(self._item_click_delegatemap) == "table" then
    for k, v in pairs(self._item_click_delegatemap) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
    self._item_click_delegatemap = {}
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_ClearButtonDelegates()
  for Index, BindInfo in pairs(self.ButtonBinds or {}) do
    if BindInfo.OnClicked then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
    end
    self.ButtonBinds[Index] = nil
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_ReleaseIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_ReleaseCostItemLoads()
  for Index, DelegateID in pairs(self.CostItemDelegateList or {}) do
    if DelegateID then
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(DelegateID)
    end
    self.CostItemDelegateList[Index] = nil
  end
  self.CostItemDelegateList = {}
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_ClearRuntimeData()
  self:_ClearButtonDelegates()
  self:_RemoveDynamicItems()
  self:_ReleaseCostItemLoads()
  self.TalentNodeList = {}
  self.CurNodeController = nil
  self.UpgradeRequestPending = false
  self.bLeftAxisInitialFocus = false
  self.bWaitForLeftAxisRelease = false
  self.bFreeCursorMode = false
  self.FreeCursorSnapNode = nil
  self.bFirstIn = false
  self.bFirstDrag = false
  self:_SetFocusCursorVisible(false)
  if self.SkillTreeSystem then
    self.SkillTreeSystem:SetSelectNodeID(nil)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnUnInitialize()
  self:_UnregisterDelegates()
  self:_ReleaseIconLoader()
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_RemoveDynamicItems()
  local ItemCreatorPanel = self.WidgetBP and self.WidgetBP.ItemCreatorPanel_Main
  if ItemCreatorPanel then
    for Index, Value in pairs(self.CreateNodeInfoList or {}) do
      local Controller = Value.Controller
      if Controller and Controller.ResetNodeWidget then
        Controller:ResetNodeWidget()
      end
      ItemCreatorPanel:SetItemExcludeFromAutoDestroy(Index, false)
      ItemCreatorPanel:RemoveLogicalItem(Index)
    end
    for Index, Value in pairs(self.LineInfoList or {}) do
      local Controller = Value.Controller
      if Controller and Controller.ResetNodeWidget then
        Controller:ResetNodeWidget()
      end
      ItemCreatorPanel:SetItemExcludeFromAutoDestroy(Index, false)
      ItemCreatorPanel:RemoveLogicalItem(Index)
    end
  end
  self.CreateNodeInfoList = {}
  self.LineInfoList = {}
  self.CreateLineData = {}
  self.CreatedLinePairs = {}
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnShow()
  if self.WidgetBP == nil then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:OnShow: required widget or WidgetBP is nil")
    return
  end
  self:_InitializeValues()
  self:_InitializeDependencies()
  self:_RegisterDelegates()
  self.MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  if nil ~= self.MainFrameModule then
    self.MainFrameModule:PlayBGAnim(true)
    self.MainFrameModule:ChangeSkillBG(false)
    self.MainFrameModule:RegisterMainFrameContent(self)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Info_Plane.Label_Reward, 1)
  self.bFirstIn = false
  self:_RefreshTreeData()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetInfoVisibility(false)
  self:SetWidgetLuaBindingValue("Info_Plane_Visibility", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.DragPanel_Main:SetTargetOffset(UE.FVector2D(-1200, 0), true)
  local TalentInfoAnim = self.WidgetBP.TalentInfo.Common_In
  self.WidgetBP.TalentInfo:PlayAnimation(TalentInfoAnim)
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnHidden()
  self:_ClearRuntimeData()
  self.UpgradeRequestPending = false
  if self.SkillTreeSystem then
    self.SkillTreeSystem:SetSelectNodeID(nil)
  end
  if self.MainFrameModule ~= nil then
    self.MainFrameModule:PlayBGAnim(false)
  end
  local TalentInfoAnim = self.WidgetBP.TalentInfo.Common_In
  self.WidgetBP.TalentInfo:PlayAnimation(TalentInfoAnim, 0, 1, 1)
  self:_UnregisterDelegates()
  self:_ReleaseIconLoader()
end

function c_UMG_VehicleTalTreeUI_InfoPlane:Common_Out_OnAnimationEnd()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:UnRegisterMainFrameContent(self)
  end
  c_UMG_VehicleTalTreeUI_InfoPlane.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_BuildTreeData()
  if self.SkillTreeSystem == nil then
    return
  end
  self.TalentNodeList = self.SkillTreeSystem:_RefreshTreeData() or {}
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_RefreshTreeData()
  if self.SkillTreeSystem == nil then
    return
  end
  self:_BuildTreeData()
  self:_UpdateSummary()
  self:CreateTalentNode()
  self:CreateTalentNodeLine()
end

function c_UMG_VehicleTalTreeUI_InfoPlane:IsAnyNodeActivatable()
  for _, CreateInfo in pairs(self.CreateNodeInfoList or {}) do
    local NodeInfo = self.TalentNodeList and self.TalentNodeList[CreateInfo.NodeID]
    if NodeInfo and (3 == NodeInfo.NodeState or 4 == NodeInfo.NodeState) then
      return true
    end
  end
  return false
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_UpdateSummary()
  local Activated = 0
  local Total = 0
  for _, NodeInfo in pairs(self.TalentNodeList or {}) do
    Total = Total + 1
    if NodeInfo.IsActivated then
      Activated = Activated + 1
    end
  end
  self:SetWidgetLuaBindingValue("TalentInfo_Text_Num_Text", tostring(Activated))
  self:SetWidgetLuaBindingValue("TalentInfo_Text_Value_Text", tostring(Total))
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:LoadChildWidgetImage(ImagePath, Widget)
  if self.IconLoader and ImagePath and Widget then
    self.IconLoader:LoadIcon(ImagePath, self, self.OnLoadIcon, Widget)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:BuildNodeUIData(WidgetIndex)
  local CreateInfo = self.CreateNodeInfoList[WidgetIndex]
  if nil == CreateInfo then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:BuildNodeUIData: WidgetIndex is invalid")
    return
  end
  local NodeInfo = self.TalentNodeList[CreateInfo.NodeID]
  if not NodeInfo or not CreateInfo.Controller then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:BuildNodeUIData: node data or controller is nil")
    return
  end
  CreateInfo.Controller:SetNodeUIData({
    NodeState = NodeInfo.NodeState,
    TalentNodeIcon_Active = NodeInfo.NodeIcon_Active,
    TalentNodeIcon_Inactive = NodeInfo.NodeIcon_Inactive,
    TalentNodeIcon_Pending = NodeInfo.NodeIcon_Pending,
    IsActivated = NodeInfo.IsActivated,
    CurLevel = NodeInfo.CurrentLevel,
    MaxLevel = NodeInfo.MaxLevel
  })
end

function c_UMG_VehicleTalTreeUI_InfoPlane:BuildLineUIData(WidgetIndex)
  local Info = self.LineInfoList[WidgetIndex]
  if nil == Info then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:BuildLineUIData: WidgetIndex is invalid")
    return
  end
  if not Info.Controller or not self.SkillTreeSystem then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:BuildLineUIData: controller or SkillTreeSystem is nil")
    return
  end
  Info.Controller:SetLineUIData({
    UnLockState = self.SkillTreeSystem:GetLineUnlockState(Info.FromNodeID, Info.ToNodeID)
  })
end

function c_UMG_VehicleTalTreeUI_InfoPlane:CreateTalentNode()
  local ItemCreatorPanel = self.WidgetBP and self.WidgetBP.ItemCreatorPanel_Main
  if nil == ItemCreatorPanel or nil == self.SkillTreeSystem then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:CreateTalentNode: widget or SkillTreeSystem is nil")
    return
  end
  local NodeIDList = {}
  for NodeID in pairs(self.TalentNodeList) do
    table.insert(NodeIDList, NodeID)
  end
  table.sort(NodeIDList, function(A, B)
    return tonumber(A) < tonumber(B)
  end)
  for _, NodeID in ipairs(NodeIDList) do
    local NodeInfo = self.TalentNodeList[NodeID]
    local Position = self.SkillTreeSystem:GetNodePosition(NodeInfo)
    local ItemType, Controller
    if 1 == NodeInfo.NodeDisplayType then
      ItemType, Controller = TalentNodeTypeEnum.StartNode, StartNodeController.New(self)
    elseif 2 == NodeInfo.NodeDisplayType then
      ItemType, Controller = TalentNodeTypeEnum.BigNode, BigNodeController.New(self)
    else
      ItemType, Controller = TalentNodeTypeEnum.SmallNode, SmallNodeController.New(self)
    end
    local Index = ItemCreatorPanel:AddLogicalItem(ItemType, Position)
    if Index then
      self.CreateNodeInfoList[Index] = {NodeID = NodeID, Controller = Controller}
      self.CreateLineData[NodeID] = {Position = Position}
    else
      _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:CreateTalentNode: AddLogicalItem failed")
    end
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:CreateTalentNodeLine()
  local ItemCreatorPanel = self.WidgetBP and self.WidgetBP.ItemCreatorPanel_Main
  if nil == ItemCreatorPanel or nil == self.SkillTreeSystem then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:CreateTalentNodeLine: widget or SkillTreeSystem is nil")
    return
  end
  self.CreatedLinePairs = {}
  local NodeIDList = {}
  for NodeID in pairs(self.TalentNodeList) do
    table.insert(NodeIDList, NodeID)
  end
  table.sort(NodeIDList, function(A, B)
    return tonumber(A) < tonumber(B)
  end)
  for _, NodeID in ipairs(NodeIDList) do
    local NodeInfo = self.TalentNodeList[NodeID]
    local PositionInfo = self.CreateLineData[NodeID]
    local DependencyIDs = NodeInfo.DependencyNodeIDs or {}
    for _, PreNodeID in ipairs(DependencyIDs) do
      local PreInfo = self.CreateLineData[PreNodeID]
      if PositionInfo and PreInfo then
        local A, B = tostring(NodeID), tostring(PreNodeID)
        if A > B then
          A, B = B, A
        end
        local Key = A .. "_" .. B
        if not self.CreatedLinePairs[Key] then
          local Index = ItemCreatorPanel:AddLogicalConnection(TalentNodeTypeEnum.Line, PositionInfo.Position, PreInfo.Position)
          if Index then
            self.LineInfoList[Index] = {
              FromNodeID = PreNodeID,
              ToNodeID = NodeID,
              Controller = LineController.New(self)
            }
            self:BuildLineUIData(Index)
            self.CreatedLinePairs[Key] = true
          else
            _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:CreateTalentNodeLine: AddLogicalConnection failed")
          end
        end
      end
    end
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:ClearButtonEvent(Index)
  local Info = self.ButtonBinds[Index]
  if nil == Info then
    return
  end
  if Info.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Info.OnClicked)
  end
  self.ButtonBinds[Index] = nil
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnItemWidgetShown(_, WidgetIndex, WidgetBP)
  if nil == WidgetBP then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:OnItemWidgetShown: WidgetBP is nil")
    return
  end
  local NodeInfo = self.CreateNodeInfoList[WidgetIndex]
  if NodeInfo then
    self:BuildNodeUIData(WidgetIndex)
    NodeInfo.Controller:SetNodeWidget(WidgetBP)
    if NodeInfo.Controller.InitNodeUIInfo then
      NodeInfo.Controller:InitNodeUIInfo()
    end
    NodeInfo.Controller:UpdateNodeUIInfo(false)
    if not self.ButtonBinds[WidgetIndex] and WidgetBP.Button_Click then
      self.ButtonBinds[WidgetIndex] = {
        OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Button_Click.OnClicked, self, self.Node_ButtonClickedEvent, NodeInfo.NodeID)
      }
    end
    if self.SkillTreeSystem and self.SkillTreeSystem:GetSelectNodeID() == NodeInfo.NodeID then
      NodeInfo.Controller:PlaySelectAnim(true, false)
      self.CurNodeController = NodeInfo.Controller
    end
  elseif self.LineInfoList[WidgetIndex] then
    local Info = self.LineInfoList[WidgetIndex]
    Info.Controller:SetLineWidget(WidgetBP)
    Info.Controller:UpdateLineUIInfo(false)
  end
  self.WidgetBP.ItemCreatorPanel_Main:SetItemExcludeFromAutoDestroy(WidgetIndex, true)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnItemWidgetHidden(_, WidgetIndex)
  self:ClearButtonEvent(WidgetIndex)
  local NodeInfo = self.CreateNodeInfoList and self.CreateNodeInfoList[WidgetIndex]
  if NodeInfo and NodeInfo.Controller and NodeInfo.Controller.ResetNodeWidget then
    NodeInfo.Controller:ResetNodeWidget()
    if self.CurNodeController == NodeInfo.Controller then
      self.CurNodeController = nil
    end
  end
  local LineInfo = self.LineInfoList and self.LineInfoList[WidgetIndex]
  if LineInfo and LineInfo.Controller and LineInfo.Controller.ResetLineWidget then
    LineInfo.Controller:ResetLineWidget()
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnItemCreatorWidgetRecycled(_, ItemId, _WidgetBP)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:GetNodeControllerByID(NodeID)
  for _, Info in pairs(self.CreateNodeInfoList) do
    if Info.NodeID == NodeID then
      return Info.Controller
    end
  end
  return nil
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_FocusNode(NodeID, bPcClick)
  if nil == NodeID or nil == self.SkillTreeSystem then
    return
  end
  local NodeInfo = self.TalentNodeList[NodeID]
  local ItemCreatorPanel = self.WidgetBP and self.WidgetBP.ItemCreatorPanel_Main
  if nil == NodeInfo or nil == ItemCreatorPanel then
    return
  end
  local Position = self.SkillTreeSystem:GetNodePosition(NodeInfo)
  if nil ~= Position then
    ItemCreatorPanel:FocusContentAt(Position, false, 0.2)
  end
  local controller = self:GetNodeControllerByID(NodeID)
  if nil == controller then
    return
  end
  controller:PlaySelectAnim(true, bPcClick)
  if self.CurNodeController and self.CurNodeController ~= controller then
    self.CurNodeController:PlaySelectAnim(false)
  end
  self.CurNodeController = controller
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnInputDeviceChanged(DeviceType)
  self.bFreeCursorMode = false
  self:_SetFocusCursorVisible(false)
  if 2 ~= DeviceType then
    return
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:NavToNeighborNode(NavDir, bDirectionalKeyRule)
  if self.SkillTreeSystem == nil then
    return
  end
  local CurrentNodeID = self.SkillTreeSystem:GetSelectNodeID()
  if nil == CurrentNodeID then
    CurrentNodeID = self:_GetNearestNodeByCursorDirection(NavDir)
    if type(CurrentNodeID) == "number" then
      local NodeInfo = self.TalentNodeList[CurrentNodeID]
      if nil == NodeInfo then
        return
      end
      self:Node_ButtonClickedEvent(nil, CurrentNodeID)
      return
    end
  end
  local TargetNodeID = self.SkillTreeSystem:GetNavTargetNodeID(CurrentNodeID, NavDir, bDirectionalKeyRule)
  if nil == TargetNodeID then
    return
  end
  self:Node_ButtonClickedEvent(nil, TargetNodeID)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:GetGuideWidgetByID(NodeID)
  local TargetWidget = self:_GetNodeWidgetByID(NodeID)
  if not TargetWidget then
    return nil
  end
  if TargetWidget.Button_Click then
    return TargetWidget.Button_Click
  end
  return TargetWidget
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_GetInitialFocusNodeID()
  local StartNodeID
  local NodeIDList = {}
  for NodeID, NodeInfo in pairs(self.TalentNodeList or {}) do
    table.insert(NodeIDList, NodeID)
    if "table" == type(NodeInfo) and 1 == NodeInfo.NodeDisplayType then
      StartNodeID = NodeID
    end
  end
  if nil ~= StartNodeID then
    return StartNodeID
  end
  table.sort(NodeIDList, function(A, B)
    return tonumber(A) < tonumber(B)
  end)
  return NodeIDList[1]
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_EnsureInitialFocus()
  if self.SkillTreeSystem:GetSelectNodeID() ~= nil then
    return true
  end
  local StartNodeID = self:_GetInitialFocusNodeID()
  if nil == StartNodeID then
    return false
  end
  self:Node_ButtonClickedEvent(nil, StartNodeID)
  return true
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_SetFocusCursorVisible(bVisible)
  local Visibility = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("UMG_VehicleTalTreeUI_Cursor_Visibility", Visibility)
  local CursorWidget = self.WidgetBP and self.WidgetBP.UMG_VehicleTalTreeUI_Cursor
  if not CursorWidget then
    return
  end
  local CursorAnim = bVisible and CursorWidget.Common_In or CursorWidget.Common_Out
  CursorWidget:PlayAnimation(CursorAnim)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_CancelNodeFocus()
  if self.SkillTreeSystem == nil then
    return
  end
  local Previous = self.SkillTreeSystem:GetSelectNodeID()
  if nil == Previous then
    return
  end
  for Index, Info in pairs(self.CreateNodeInfoList or {}) do
    if Info.NodeID == Previous then
      if Info.Controller and Info.Controller.PlaySelectAnim then
        Info.Controller:PlaySelectAnim(false)
      end
      break
    end
  end
  self.CurNodeController = nil
  self.SkillTreeSystem:SetSelectNodeID(nil)
  self:SetInfoVisibility(false)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_EnterFreeCursorMode()
  if self.bFreeCursorMode then
    return
  end
  self.bFreeCursorMode = true
  self.bWaitForLeftAxisRelease = false
  self.FreeCursorSnapNode = self.SkillTreeSystem and self.SkillTreeSystem:GetSelectNodeID() or nil
  self:_CancelNodeFocus()
  self:_SetFocusCursorVisible(true)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_CanResnapFreeCursor()
  if self.FreeCursorSnapNode ~= nil and nil ~= self.WidgetBP then
    local SnapNodeCenter = self:_GetNodeCenterByID(self.FreeCursorSnapNode)
    local FocusCenter = self:_GetWidgetCenter(self.WidgetBP.UMG_VehicleTalTreeUI_Cursor)
    if nil ~= SnapNodeCenter and nil ~= FocusCenter then
      local DeltaX = SnapNodeCenter.X - FocusCenter.X
      local DeltaY = SnapNodeCenter.Y - FocusCenter.Y
      local Distance = math.sqrt(DeltaX * DeltaX + DeltaY * DeltaY)
      if Distance > self.NodeSnapDistanceOut then
        self.FreeCursorSnapNode = nil
      end
      return Distance > self.NodeSnapDistanceOut
    end
  end
  return true
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_GetNodeCenterByID(NodeID)
  return self:_GetWidgetCenter(self:_GetNodeWidgetByID(NodeID))
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_GetNodeWidgetByID(NodeID)
  local Controller = self:GetNodeControllerByID(NodeID)
  return Controller and Controller.GetNodeWidget and Controller:GetNodeWidget()
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_GetWidgetCenter(Widget)
  if nil == Widget or type(Widget.GetCachedGeometry) ~= "function" then
    return nil
  end
  local Geometry = Widget:GetCachedGeometry()
  local Size = UE.USlateBlueprintLibrary.GetLocalSize(Geometry)
  return UE.USlateBlueprintLibrary.LocalToAbsolute(Geometry, UE.FVector2D(Size.X * 0.5, Size.Y * 0.5))
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_GetNearestNodeByCursorDirection(NavDir)
  if self.WidgetBP == nil or nil == self.SkillTreeSystem then
    return nil
  end
  local FocusCenter = self:_GetWidgetCenter(self.WidgetBP.UMG_VehicleTalTreeUI_Cursor)
  if nil == FocusCenter then
    return nil
  end
  local BestNodeID, BestDistance
  for _, Info in pairs(self.CreateNodeInfoList or {}) do
    local Widget = Info.Controller and Info.Controller.GetNodeWidget and Info.Controller:GetNodeWidget()
    local NodeCenter = self:_GetWidgetCenter(Widget)
    if nil ~= NodeCenter then
      local DeltaX = NodeCenter.X - FocusCenter.X
      local DeltaY = NodeCenter.Y - FocusCenter.Y
      local bInDirection = false
      local Distance
      if NavDir == self.SkillTreeSystem.TalentNavDir.Left and DeltaX < 0 then
        bInDirection = true
        Distance = -DeltaX + math.abs(DeltaY) * 2
      elseif NavDir == self.SkillTreeSystem.TalentNavDir.Right and DeltaX > 0 then
        bInDirection = true
        Distance = DeltaX + math.abs(DeltaY) * 2
      elseif NavDir == self.SkillTreeSystem.TalentNavDir.Up and DeltaY < 0 then
        bInDirection = true
        Distance = -DeltaY + math.abs(DeltaX) * 2
      elseif NavDir == self.SkillTreeSystem.TalentNavDir.Down and DeltaY > 0 then
        bInDirection = true
        Distance = DeltaY + math.abs(DeltaX) * 2
      end
      if bInDirection and (nil == BestDistance or BestDistance > Distance or Distance == BestDistance and tostring(Info.NodeID) < tostring(BestNodeID)) then
        BestNodeID = Info.NodeID
        BestDistance = Distance
      end
    end
  end
  return BestNodeID
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_TrySnapFocusNode()
  if not (self.bFreeCursorMode and self:_CanResnapFreeCursor()) or self.WidgetBP == nil then
    return false
  end
  local FocusCenter = self:_GetWidgetCenter(self.WidgetBP.UMG_VehicleTalTreeUI_Cursor)
  if nil == FocusCenter then
    return false
  end
  local SnapDistanceSquared = self.NodeSnapDistance * self.NodeSnapDistance
  local TargetNodeID
  for _, Info in pairs(self.CreateNodeInfoList or {}) do
    local Widget = Info.Controller and Info.Controller:GetNodeWidget()
    local NodeCenter = self:_GetWidgetCenter(Widget)
    if nil ~= NodeCenter then
      local DeltaX = NodeCenter.X - FocusCenter.X
      local DeltaY = NodeCenter.Y - FocusCenter.Y
      local DistanceSquared = DeltaX * DeltaX + DeltaY * DeltaY
      if SnapDistanceSquared >= DistanceSquared then
        TargetNodeID = Info.NodeID
        break
      end
    end
  end
  if nil == TargetNodeID then
    return false
  end
  self.bFreeCursorMode = false
  self.bWaitForLeftAxisRelease = true
  self:Node_ButtonClickedEvent(nil, TargetNodeID)
  self.FreeCursorSnapNode = nil
  return true
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnDragPanelStarted(DelegateID, bFromPlayer)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() or not bFromPlayer then
    return
  end
  self:_EnterFreeCursorMode()
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnDragPanelPanEnd(DelegateID, bFromPlayer)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() or not bFromPlayer then
    return
  end
  self:_TrySnapFocusNode()
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == nil or nil == self.SkillTreeSystem then
    return true
  end
  local Enum = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local TalentNavDir = self.SkillTreeSystem.TalentNavDir
  local bNoFocus = nil == self.SkillTreeSystem:GetSelectNodeID()
  if UIInputEvent.InputLogicKey == Enum.LK_Move then
    if not bIsTrigger then
      self.bLeftAxisInitialFocus = false
      return true
    end
    if self.bLeftAxisInitialFocus then
      return false
    end
    if self.bFreeCursorMode then
      return false
    end
    if bNoFocus and not self.bFirstDrag then
      self.bLeftAxisInitialFocus = true
      if not self:_EnsureInitialFocus() then
        return true
      end
      return true
    end
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2)
    return false
  end
  local NavDir
  if UIInputEvent.InputLogicKey == Enum.LK_Gamepad_D_Left then
    NavDir = TalentNavDir.Left
  elseif UIInputEvent.InputLogicKey == Enum.LK_Gamepad_D_Right then
    NavDir = TalentNavDir.Right
  elseif UIInputEvent.InputLogicKey == Enum.LK_Gamepad_D_Up then
    NavDir = TalentNavDir.Up
  elseif UIInputEvent.InputLogicKey == Enum.LK_Gamepad_D_Down then
    NavDir = TalentNavDir.Down
  end
  if nil ~= NavDir and bIsTrigger then
    if self.bFreeCursorMode then
      local TargetNodeID = self:_GetNearestNodeByCursorDirection(NavDir)
      if nil ~= TargetNodeID then
        self.bFreeCursorMode = false
        self:Node_ButtonClickedEvent(nil, TargetNodeID)
      end
      return true
    end
    if bNoFocus and not self.bFirstDrag then
      if not self:_EnsureInitialFocus() then
        return true
      end
      return true
    end
    self:NavToNeighborNode(NavDir, true)
    return true
  end
  return false
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnDrag(DelegateID, OffsetX, OffsetY, DragReason)
  if self.bNodeSnapEnabled then
  end
  if not self.bFirstDrag then
    self.bFirstDrag = true
  end
  if self.MainFrameModule ~= nil then
    self.MainFrameModule:PlayBGScrollAnim(OffsetX)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnDragPanelMouseDragStarted()
  self:_CancelNodeFocus()
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnAnimMove(DelegateID, OffsetX, OffsetY, DragReason)
  if not self.bFirstDrag then
    self.bFirstDrag = true
  end
  if self.MainFrameModule ~= nil then
    self.MainFrameModule:PlayBGScrollAnim(OffsetX)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:Node_ButtonClickedEvent(DelegateID, NodeID)
  if self.SkillTreeSystem == nil or nil == self.WidgetBP or nil == self.WidgetBP.ItemCreatorPanel_Main then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:Node_ButtonClickedEvent: required dependency is nil")
    return
  end
  local Previous = self.SkillTreeSystem:GetSelectNodeID()
  if Previous == NodeID then
    return
  end
  for Index, Info in pairs(self.CreateNodeInfoList) do
    if Info.NodeID == NodeID then
    elseif Info.NodeID == Previous then
    end
  end
  self.bFreeCursorMode = false
  self:_SetFocusCursorVisible(false)
  self.FreeCursorSnapNode = nil
  self.SkillTreeSystem:SetSelectNodeID(NodeID)
  self:UpdateSelectNodeInfo(false)
  self:_FocusNode(NodeID, true)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.AudioUtil.PlayAudioAt2DSync(250597)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:RefreshAllNodeAndLineUI(bUpgrade)
  if self.SkillTreeSystem == nil then
    return
  end
  self:_BuildTreeData()
  for Index, Info in pairs(self.CreateNodeInfoList) do
    self:BuildNodeUIData(Index)
    Info.Controller:UpdateNodeUIInfo(bUpgrade)
  end
  for Index, Info in pairs(self.LineInfoList) do
    self:BuildLineUIData(Index)
    Info.Controller:UpdateLineUIInfo(bUpgrade)
  end
  self:_UpdateSummary()
  self:UpdateSelectNodeInfo(true)
  self.SkillTreeSystem:SetTabRedDot()
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnTreeDataChanged(TreeType, Reason)
  if "FullData" == Reason and (nil == TreeType or TreeType == self.TreeType) then
    if nil == next(self.CreateNodeInfoList or {}) then
      self:_RefreshTreeData()
    else
      self:RefreshAllNodeAndLineUI(false)
    end
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnUpgradeResult(ResultCode, TreeType)
  self.UpgradeRequestPending = false
  if 0 == ResultCode and TreeType == self.TreeType then
    self:RefreshAllNodeAndLineUI(true)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_IsValidStringPath(Value)
  return type(Value) == "string" and string.len(Value) > 0
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_StopNodeMovie()
  local Movie = self.WidgetBP and self.WidgetBP.Info_Plane and self.WidgetBP.Info_Plane.Movie
  if Movie and type(Movie.Close) == "function" then
    Movie:Close()
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_UpdateNodeMedia(Info)
  local HasVideo = self:_IsValidStringPath(Info and Info.VideoPath)
  local HasIcon = self:_IsValidStringPath(Info and Info.IconPath)
  local Movie = self.WidgetBP and self.WidgetBP.Info_Plane and self.WidgetBP.Info_Plane.Movie
  self:SetWidgetLuaBindingValue("Info_Plane_Ol_Photo_Visibility", (HasVideo or HasIcon) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Info_Plane_Movie_Visibility", HasVideo and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  self:SetWidgetLuaBindingValue("Info_Plane_Img_Photo_Visibility", not HasVideo and HasIcon and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  self:_StopNodeMovie()
  if HasVideo and Movie and type(Movie.OpenSourceByPath) == "function" then
    if _SP.PathUtil and "function" == type(_SP.PathUtil.GetMoviePath) then
      local FullMoviePath = _SP.PathUtil.GetMoviePath(Info.VideoPath)
      Movie:OpenSourceByPath(FullMoviePath, false)
    end
  elseif HasIcon then
    self:LoadChildWidgetImage(Info.IconPath, self.WidgetBP and self.WidgetBP.Info_Plane and self.WidgetBP.Info_Plane.Img_Photo)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnMovieLoadFinish()
  self.WidgetBP.Info_Plane.Movie:SetLooping(true)
  self.WidgetBP.Info_Plane.Movie:Play()
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_UpdateNodeActionState(Info)
  if type(Info) ~= "table" then
    return
  end
  local StateIndex = 0
  local ContextID = 0
  local LimitedIndex = 0
  local LimitedText = ""
  local LimitedTextParams, BtnText
  local bSufficient = Info.ItemsSufficient and Info.CurrencySufficient
  if Info.CurrentLevel > 0 then
    StateIndex, LimitedIndex = 2, 1
    if Info.MaxLevel <= 1 then
      LimitedText = 1671000036
    elseif Info.CurrentLevel >= Info.MaxLevel or Info.NextLevelRow == nil then
      LimitedText = 1671000037
    else
      LimitedIndex = 0
      StateIndex = bSufficient and 0 or 1
      ContextID = bSufficient and 0 or 1
      BtnText = 1671000035
      self:SetWidgetLuaBindingValue("Info_Plane_Label_Content_Visibility", bSufficient and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("Info_Plane_Text_Content_1_Visibility", bSufficient and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  elseif not Info.UnlockConditionReached then
    StateIndex, LimitedIndex = 2, 0
    LimitedText = Info.UnlockConditionDesc
    LimitedTextParams = Info.UnlockConditionDescParams
  elseif Info.HasPrerequisite and not Info.PrerequisiteSatisfied then
    StateIndex, LimitedIndex = 2, 0
    LimitedText = 1 == Info.PrerequisiteRelation and 1671000039 or 1671000038
  else
    StateIndex = bSufficient and 0 or 1
    ContextID = bSufficient and 0 or 1
    BtnText = 1671000034
  end
  self:SetWidgetLuaBindingValue("Info_Plane_Switcher_Btn_ActiveWidgetIndex", StateIndex)
  self:SetWidgetLuaBindingValue("Info_Plane_LimitedText_WidgetSwitcher_ActiveWidgetIndex", LimitedIndex)
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Btn_Activate_Text_Info_Text", BtnText)
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Btn_Activated_Text_Info_Text", BtnText)
  if type(LimitedTextParams) == "table" and #LimitedTextParams > 0 then
    self:SetWidgetLuaBindingLocalizedText("Info_Plane_LimitedText_Text_Limited_Text", LimitedText, nil, table.unpack(LimitedTextParams))
  else
    self:SetWidgetLuaBindingLocalizedText("Info_Plane_LimitedText_Text_Limited_Text", LimitedText)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextID)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_FormatCostCountText(OwnCount, NeedCount)
  local OwnText = tostring(OwnCount or 0)
  if (OwnCount or 0) < (NeedCount or 0) then
    OwnText = "<CommonItemSmallWarn>" .. OwnText .. "</>"
  end
  return OwnText .. "/" .. tostring(NeedCount or 0)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_FormatCurrencyCostText(Info)
  local CurrencyCost = Info and Info.CurrencyCost
  if nil == CurrencyCost or nil == CurrencyCost.ItemID then
    return ""
  end
  local IconTag = string.format("<img id=\"Currency_%s\"/>", tostring(CurrencyCost.ItemID))
  local NeedCount = CurrencyCost.NeedCount or 0
  local OwnCount = CurrencyCost.OwnCount or 0
  local CountText = tostring(NeedCount)
  if NeedCount > OwnCount then
    CountText = "<CommonItemSmallWarn>" .. CountText .. "</>"
  end
  return IconTag .. CountText
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_SetLocalizedDescText(KeyName, DescID, DescParams)
  if type(DescParams) == "string" and "" ~= DescParams then
    DescParams = _SP.SPUtil.split(DescParams, "#", true)
  end
  if type(DescParams) == "table" and #DescParams > 0 then
    self:SetWidgetLuaBindingLocalizedText(KeyName, DescID, nil, table.unpack(DescParams))
  else
    self:SetWidgetLuaBindingLocalizedText(KeyName, DescID)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:UpdateSelectNodeInfo(bRefresh)
  if self.SkillTreeSystem == nil then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:UpdateSelectNodeInfo: SkillTreeSystem is nil")
    return
  end
  if not self.WidgetBP or not self.WidgetBP.Info_Plane then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:UpdateSelectNodeInfo: WidgetBP or Info_Plane is nil")
    return
  end
  local InfoPlane = self.WidgetBP.Info_Plane
  local NodeID = self.SkillTreeSystem:GetSelectNodeID()
  local Info = NodeID and self.TalentNodeList[NodeID]
  if not Info then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:UpdateSelectNodeInfo: Info is nil")
    return
  end
  self:SetInfoVisibility(true)
  self:_ReleaseCostItemLoads()
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Text_Title_Text", Info.NodeName or "")
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Text_Skill_Text", Info.NodeTypeName or "")
  self:SetWidgetLuaBindingValue("Info_Plane_Text_Lv_Visibility", type(Info.MaxLevel) == "number" and Info.MaxLevel > 1 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local CurLevel = Info.CurrentLevel or 0
  if not bRefresh then
    InfoPlane.Text_Lv:SetText("Lv." .. tostring(0 == CurLevel and 1 or CurLevel))
  end
  self:_SetLocalizedDescText("Info_Plane_Text_Content_Text", Info.EffectDescription or "", Info.EffectDescriptionParams)
  self:SetWidgetLuaBindingValue("Info_Plane_Label_Content_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Info_Plane_Text_Content_1_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Label_Content_Text_Effect_Text", 1671000032)
  self:_SetLocalizedDescText("Info_Plane_Text_Content_1_Text", Info.NextLevelRow and Info.NextLevelRow.EffectDescription or "", Info.NextLevelRow and Info.NextLevelRow.DescParams or nil)
  self:SetWidgetLuaBindingValue("Info_Plane_Text_Content_2_Visibility", Info.WorldDescription and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Text_Content_2_Text", Info.WorldDescription or "")
  self:SetWidgetLuaBindingValue("Info_Plane_Label_Reward_Visibility", #Info.CostItems > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Info_Plane_Label_Reward_Text_Effect_Text", 1671000033)
  self:SetWidgetLuaBindingValue("Info_Plane_CurrencyCost_Visibility", Info.CurrencyCost and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Info_Plane_CurrencyCost_Text_Cost_Text", self:_FormatCurrencyCostText(Info))
  if nil ~= self.MainFrameModule then
    self.MainFrameModule:UpdateCurrency(Info.CurrencyCost and Info.CurrencyCost.ItemID or nil)
  end
  self:_UpdateNodeMedia(Info)
  local ItemListWidget = InfoPlane.UniFallView_Item
  local CostItems = Info.CostItems or {}
  if ItemListWidget then
    ItemListWidget:BP_ResetItems(#CostItems)
  end
  self:_UpdateNodeActionState(Info)
  InfoPlane.bRefresh = bRefresh
  InfoPlane.LevelText = 0 == CurLevel and 1 or CurLevel
  local NodeInfoAnim = bRefresh and InfoPlane.RefreshAnim or InfoPlane.SwitchAnim
  InfoPlane:PlayAnimation(NodeInfoAnim)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:SetInfoVisibility(bShow)
  if self.WidgetBP and self.WidgetBP.Info_Plane and self.WidgetBP.Info_Plane.Common_Out and self.WidgetBP.Info_Plane.TalentTree_Bg and self.WidgetBP.Info_Plane.TalentTree_Bg.Common_Out and self.WidgetBP.Info_Plane.TalentTree_Bg.Common_In then
    if bShow then
      self:SetWidgetLuaBindingValue("Info_Plane_Visibility", UE.ESlateVisibility.Visible)
      if not self.bFirstIn then
        self.WidgetBP.Info_Plane.TalentTree_Bg:StopAnimation(self.WidgetBP.Info_Plane.TalentTree_Bg.Common_Out)
        self.WidgetBP.Info_Plane.TalentTree_Bg:PlayAnimation(self.WidgetBP.Info_Plane.TalentTree_Bg.Common_In)
      end
      self.bFirstIn = true
    else
      self:PlayUserWidgetAnimation({
        WidgetBP = self.WidgetBP.Info_Plane.TalentTree_Bg,
        AnimationName = "Common_Out",
        LuaObject = self,
        Callback = self.OnTalentTreeBgAnimEnd,
        CallbackParams = {},
        AnimationParams = {
          StartAtTime = 0,
          NumLoopsToPlay = 1,
          PlayMode = 0,
          RestoreState = false,
          PlaybackSpeed = 1
        }
      })
      self.WidgetBP.Info_Plane:PlayAnimation(self.WidgetBP.Info_Plane.Common_Out)
      self.bFirstIn = false
    end
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:OnTalentTreeBgAnimEnd()
  if not self.bFirstIn then
    self:SetWidgetLuaBindingValue("Info_Plane_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:BindEvent_Info_Plane_UniFallView_Item_BP_OnEntryReleased(EngineIndex, Widget)
  local Index = (EngineIndex or 0) + 1
  local DelegateID = self.CostItemDelegateList[Index]
  if DelegateID then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(DelegateID)
    self.CostItemDelegateList[Index] = nil
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:BindEvent_Info_Plane_UniFallView_Item_BP_OnEntryInitialized(EngineIndex, Widget)
  if not Widget then
    return
  end
  local Index = (EngineIndex or 0) + 1
  local OldDelegateID = self.CostItemDelegateList[Index]
  if OldDelegateID then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(OldDelegateID)
    self.CostItemDelegateList[Index] = nil
  end
  local NodeID = self.SkillTreeSystem and self.SkillTreeSystem:GetSelectNodeID()
  local Info = NodeID and self.TalentNodeList[NodeID]
  local CostItem = Info and Info.CostItems and Info.CostItems[EngineIndex + 1]
  if not CostItem or not CostItem.ItemID then
    return
  end
  local DelegateID = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, CostItem.ItemID, self:_FormatCostCountText(CostItem.OwnCount or 0, CostItem.NeedCount or 0), nil, true)
  self.CostItemDelegateList[Index] = DelegateID
  if self._item_click_delegatemap[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._item_click_delegatemap[Index])
  end
  self._item_click_delegatemap[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self._OnEntryClicked, Index)
end

function c_UMG_VehicleTalTreeUI_InfoPlane:_OnEntryClicked(delegate_id, index)
  local NodeID = self.SkillTreeSystem:GetSelectNodeID()
  local Info = NodeID and self.TalentNodeList[NodeID]
  if not Info then
    return
  end
  local CostItems = Info.CostItems or {}
  local ItemIDList = {}
  for Index, Info in ipairs(CostItems) do
    table.insert(ItemIDList, Info.ItemID)
  end
  if #ItemIDList <= 0 then
    return
  end
  local args = {ItemListIds = ItemIDList, CurClickIndex = index}
  if self.PopupModule then
    self.PopupModule:OnShowPropsTips(args)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:BindEvent_Info_Plane_Btn_Activate_ButtonClickedEvent()
  if self.UpgradeRequestPending then
    return
  end
  if not self.SkillTreeSystem or not self.WorldSkillTreeModule then
    _SP.Logger.LogWarn("c_UMG_VehicleTalTreeUI_InfoPlane:Info_Plane_Btn_Activate_ButtonClickedEvent: upgrade dependency is nil")
    return
  end
  local NodeID = self.SkillTreeSystem:GetSelectNodeID()
  if nil == NodeID or not self.SkillTreeSystem:CanUpgradeNode(NodeID) then
    return
  end
  local Sent = self.WorldSkillTreeModule:Request_WorldSkillTreeUpgradeNode(NodeID, self.TreeType)
  if Sent then
    self.UpgradeRequestPending = true
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:BindEvent_Info_Plane_Btn_Activated_ButtonClickedEvent()
  if self.PopupModule then
    self.PopupModule:ShowToastWidgetByID(1671000040)
  end
end

function c_UMG_VehicleTalTreeUI_InfoPlane:DragMouseClick()
  self:_CancelNodeFocus()
end

return c_UMG_VehicleTalTreeUI_InfoPlane
