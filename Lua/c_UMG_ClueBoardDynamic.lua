local c_UMG_ClueBoardDynamic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local LayoutMgrClass = _SP.MakeClass("/Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/lc_ClutBoradLayout")

function c_UMG_ClueBoardDynamic:OnInitialize()
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnInitialize - \229\138\168\230\128\129\230\161\136\228\187\182\230\157\191\229\136\157\229\167\139\229\140\150\229\188\128\229\167\139")
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.CaseSys = self.CaseModule:GetSubModuleSystem("Case")
  self.CaseUISys = self.ParentSubModule:GetSubModuleSystem("CaseUI")
  self.LinePoolHandle = _SP.UIManager:CreateUIPool(self.ParentSubModule.SubModuleConfig.CaseListLinePath, 20, self.ParentSubModule, nil, self, self.OnLinePoolItemCreatedFinish)
  if not self.LinePoolHandle then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] OnInitialize CreateUIPool CaseListLine failed")
  end
  self.DrawLineTable = {}
  self.eNodeDirection = self.ParentSubModule.SubModuleConfig.eNodeDirection
  self.AddBtnMap = {}
  self.AddBtnBindMap = {}
  self.GamepadAddBtnBindMap = {}
  self.LineWidgetBPList = {}
  self.CaseMainStageWidget = nil
  self.bInUIAnimState = false
  self.ZeroVector = UE.FVector2D(0, 0)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.DynamicWidgetLoadHandles = {}
  self.LayoutMgr = LayoutMgrClass.New(self.WidgetBP.Board_ItemCreator_Panel)
end

function c_UMG_ClueBoardDynamic:OnUnInitialize()
  if self.LineWidgetBPList then
    for _, LineWidgetBP in pairs(self.LineWidgetBPList) do
      if LineWidgetBP and self.LinePoolHandle then
        self.LinePoolHandle:Push(LineWidgetBP)
      end
    end
    self.LineWidgetBPList = {}
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, HandleIDList in pairs(self.DynamicWidgetLoadHandles or {}) do
    for _, HandleID in pairs(HandleIDList) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
  end
  self.DynamicWidgetLoadHandles = {}
  if self.LinePoolHandle then
    _SP.UIManager:DestroyUIPool(self.LinePoolHandle)
    self.LinePoolHandle = nil
  end
end

function c_UMG_ClueBoardDynamic:OnShow()
  local CurrentCaseID = self.ParentSubModule:GetCurrentCaseID()
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnShow - \229\138\168\230\128\129\230\161\136\228\187\182\230\157\191\229\188\128\229\167\139\230\152\190\231\164\186,CaseID: %d", CurrentCaseID)
  self.CaseCfg = self.CaseSys:GetCaseConfig_P(self.ParentSubModule:GetCurrentCaseID())
  self.NodeBtnBindIDMap = {}
  self.GamepadNodeBtnBindIDMap = {}
  self.LineActionList = {}
  self:InitCaseUI()
  self.BindID_CaseUIUpdate = self.ParentSubModule.CaseUIUpdate:Register(self, self.OnCaseUIUpdate)
  self.BindID_CluePutOnBoard = self.CaseModule.Delegate_CluePutOnBoard:Register(self, self.OnCluePutOnBoard)
  self.BindID_AddBtnSelected = self.ParentSubModule.Delegate_AddBtnSelected:Register(self, self.OnAddBtnSelected)
  self.BindID_AddBtnDisappear = self.ParentSubModule.AddBtnDisappearEvent:Register(self, self.OnAddBtnDisappear)
  self.BindID_UIAnimStateEnter = self.ParentSubModule.Delegate_UIAnimStateEnter:Register(self, self.OnUIAnimStateEnter)
  self.BindID_UIAnimStateExit = self.ParentSubModule.Delegate_UIAnimStateExit:Register(self, self.OnUIAnimStateExit)
  self.bConclusionTransform = false
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCheckTargetWidgetPosTick)
  self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_ClueBoardDynamic:OnCoreTick(DeltaTime)
  if self.CaseMainStageWidget and self.CaseMainStageWidget.WidgetBP then
    if self.CaseMainStageWidget.WidgetBP.Visibility == UE.ESlateVisibility.Collapsed then
      _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnCoreTick - CaseMainStageWidget Visibility: %s", self.CaseMainStageWidget.WidgetBP.Visibility)
      self.CaseMainStageWidget.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.TickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
      self.TickHandle = nil
    end
  end
end

function c_UMG_ClueBoardDynamic:OnHidden()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  if self.LayoutMgr then
    self.LayoutMgr:OnHidden()
  end
  self:ClearMainBtnBind()
  self:CloseAllAddBtns()
  self:ClearNodeBind()
  self:UnbindAllAddBtns()
  self.LineNodeMap = {}
  if self.CaseMainStageWidget and self.CaseMainStageWidget.WidgetName then
    self.ViewModel:CloseWidget(self.CaseMainStageWidget.WidgetName)
    self.CaseMainStageWidget = nil
  end
  if self.LineWidgetBPList then
    for _, LineWidgetBP in pairs(self.LineWidgetBPList) do
      if LineWidgetBP and self.LinePoolHandle then
        self.LinePoolHandle:Push(LineWidgetBP)
      end
    end
    self.LineWidgetBPList = {}
  end
  self.ParentSubModule.CaseUIUpdate:UnRegister(self.BindID_CaseUIUpdate)
  self.CaseModule.Delegate_CluePutOnBoard:UnRegister(self.BindID_CluePutOnBoard)
  self.ParentSubModule.Delegate_AddBtnSelected:UnRegister(self.BindID_AddBtnSelected)
  self.ParentSubModule.AddBtnDisappearEvent:UnRegister(self.BindID_AddBtnDisappear)
  self.ParentSubModule.Delegate_UIAnimStateEnter:UnRegister(self.BindID_UIAnimStateEnter)
  self.ParentSubModule.Delegate_UIAnimStateExit:UnRegister(self.BindID_UIAnimStateExit)
  if self:GetMainStageWidget().Btn_ClickArea_Play then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_StoryClick)
  end
end

function c_UMG_ClueBoardDynamic:OnCaseUIUpdate(DeltaTime)
end

function c_UMG_ClueBoardDynamic:GetMainStageWidget()
  return self:GetWidget("MainStage")
end

function c_UMG_ClueBoardDynamic:OnCheckTargetWidgetPosTick(DeltaTime)
  if not (self.ZoomMgr and self.WidgetBP) or not self.WidgetBP.Panel_MainStage then
    return
  end
  local TargetGeometry = self.WidgetBP.Panel_MainStage:GetCachedGeometry()
  local TargetWidgetPos = UE.USlateBlueprintLibrary.LocalToAbsolute(TargetGeometry, self.ZeroVector)
  if 0 ~= TargetWidgetPos.X or 0 ~= TargetWidgetPos.Y then
    self.ZoomMgr:SetOffsetByTargetWidght(self.WidgetBP.Panel_MainStage, false)
    if self.FastCoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
      self.FastCoreTickHandle = nil
      _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnCheckTargetWidgetPosTick - Panel_MainStage\228\189\141\231\189\174\229\183\178\230\163\128\230\181\139\229\136\176,TargetWidgetPos=(%f, %f),\229\183\178\232\176\131\231\148\168SetOffsetByTargetWidght\229\185\182\230\179\168\233\148\128Tick", TargetWidgetPos.X, TargetWidgetPos.Y)
    end
  end
end

function c_UMG_ClueBoardDynamic:FocusToWidget(TargetWidget_BP)
  local WidgetPos = TargetWidget_BP.Position
  local TargetGeometry = TargetWidget_BP:GetCachedGeometry()
  local TargetWidgetSize = UE.USlateBlueprintLibrary.GetLocalSize(TargetGeometry)
  local LocalPosition = WidgetPos + TargetWidgetSize / 2
end

function c_UMG_ClueBoardDynamic:InitZoomMgr()
  local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
  local CaseUIConfig = self.CaseUISys:GetCaseUIConfig(CurrentCaseID)
  local ZoomCfg = {
    ScaleMin = CaseUIConfig.ScaleMin,
    ScaleMax = CaseUIConfig.ScaleMax,
    MinOffset = UE.FVector2D(CaseUIConfig.OffsetMin.x, CaseUIConfig.OffsetMin.y),
    MaxOffset = UE.FVector2D(CaseUIConfig.OffsetMax.x, CaseUIConfig.OffsetMax.y),
    Alpha = CaseUIConfig.Alpha,
    ScaleRate = 0.02,
    MoveRate = 1
  }
  local BoardSize = UE.FVector2D(CaseUIConfig.BoardSize.x, CaseUIConfig.BoardSize.y)
  self.ZoomMgr = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ZoomMgrPath).New(self.WidgetBP.Board, self.WidgetBP, BoardSize, ZoomCfg)
end

function c_UMG_ClueBoardDynamic:InitCaseUI()
  self.CaseID = self.CaseUISys:GetCurrentCaseID()
  if self.LayoutMgr then
    self.LayoutMgr:InitCaseLayout(self.CaseID)
    self:OnLayoutFinished()
  end
end

function c_UMG_ClueBoardDynamic:GetNodeObj(NodeType, NodeName)
  local Result
  for _, NodeObj in pairs(self.LayoutMgr.ClueBoardWidgetCache) do
    if NodeObj.WidgetType == NodeType and NodeObj.NodeName == NodeName then
      Result = NodeObj
      break
    end
  end
  return Result
end

function c_UMG_ClueBoardDynamic:OnLayoutFinished()
  local ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap = self.CaseUISys:GetCaseUIData(self.CaseID)
  self.LineNodeMap = {}
  for _, ClueData in pairs(ClueDataMap) do
    local ClueID = ClueData.ClueID
    self:ShowClueNode(ClueID, ClueData.bOnBoard)
  end
  for _, ConclusionData in pairs(ConclusionDataMap) do
    self:ShowConclusionNode(ConclusionData.ConclusionID)
  end
  self:InitMainStageWidget()
  self:InitAddBtns(AddBtnNodeMap)
  self:ShowAllSavePointNodes()
end

function c_UMG_ClueBoardDynamic:InitMainStageWidget()
  self:LoadCaseMainStageWidget(self.CaseID)
end

function c_UMG_ClueBoardDynamic:RefreshPlayButton()
  if not self.WidgetBP or not self:GetMainStageWidget().Panel_ClueBoard_Play then
    return
  end
  local CaseData = self.CaseSys:GetCaseData(self.CaseID)
  if not CaseData then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardDynamic] RefreshPlayButton - CaseData is nil, CaseID: %d", self.CaseID)
    return
  end
  local PerformList = CaseData:GetPerforms()
  if PerformList and #PerformList > 0 then
    self:GetMainStageWidget().Panel_ClueBoard_Play:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:GetMainStageWidget().Panel_ClueBoard_Play:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardDynamic:OnCluePutOnBoard(CaseID, ClueID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnCluePutOnBoard - CaseID: %d, ClueID: %d", CaseID, ClueID)
  if CaseID == self.CaseID then
    self:SwitchNodeToOnBoardState(ClueID)
    self:RefreshPlayButton()
  end
end

function c_UMG_ClueBoardDynamic:SwitchNodeToOnBoardState(ClueID)
  self:ShowClueNode(ClueID, true)
end

function c_UMG_ClueBoardDynamic:OnShowSavePointNodeDelegate(WidgetBP, NodeName)
  local CaseData = self.CaseSys:GetCaseData(self.CaseID)
  if not CaseData then
    return
  end
  local bCaseLocked = CaseData:IsCaseLocked()
  if bCaseLocked then
    WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardDynamic:ShowAllSavePointNodes()
  local eBoardNodeType = self.ParentSubModule.SubModuleConfig.BoardNodeType
  if not self.LayoutMgr or not self.LayoutMgr.ClueBoardWidgetCache then
    return
  end
  for _, NodeObj in pairs(self.LayoutMgr.ClueBoardWidgetCache) do
    if NodeObj.WidgetType == eBoardNodeType.SavePoint then
      self.LayoutMgr:ShowSavePointNode(NodeObj.NodeName, self, self.OnShowSavePointNodeDelegate)
    end
  end
end

function c_UMG_ClueBoardDynamic:DrawLineFromLineData(LineData)
  local StartNodeID = LineData.StartNodeID
  local EndNodeID = LineData.EndNodeID
  local StartDotName = LineData.StartDotName
  local EndDotName = LineData.EndDotName
  if StartNodeID and EndNodeID then
    self:ShowDot(StartDotName)
    self:ShowDot(EndDotName)
    if not self.LineNodeMap[StartNodeID] then
      self.LineNodeMap[StartNodeID] = {}
    end
    self.LineNodeMap[StartNodeID][EndNodeID] = true
    self:DrawNodeLine(StartNodeID, EndNodeID, true)
  end
end

function c_UMG_ClueBoardDynamic:GetWidgetPreDot(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if WidgetObj then
    return WidgetObj:GetPreDot()
  end
  return nil
end

function c_UMG_ClueBoardDynamic:GetWidgetPostDot(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if WidgetObj then
    return WidgetObj:GetPostDot()
  end
  return nil
end

function c_UMG_ClueBoardDynamic:GetWidgetObj(WidgetName)
  if self.LayoutMgr then
    return self.LayoutMgr:GetWidgetObj(WidgetName)
  end
  return nil
end

function c_UMG_ClueBoardDynamic:GetWidget(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if WidgetObj then
    return WidgetObj.WidgetBP
  end
  return nil
end

function c_UMG_ClueBoardDynamic:ShowDot(WidgetName)
  local DotWidget = self:GetWidget(WidgetName)
  if DotWidget then
    DotWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ClueBoardDynamic:StoreNodeLink(StartNodeID, EndNodeID, NodeDirection)
  if not self.LineNodeMap[EndNodeID] or not self.LineNodeMap[EndNodeID][StartNodeID] then
    self.LineNodeMap[StartNodeID] = self.LineNodeMap[StartNodeID] or {}
    self.LineNodeMap[StartNodeID][EndNodeID] = {true, NodeDirection}
  end
end

function c_UMG_ClueBoardDynamic:ClueOnClick(DelegateID, ClueID)
  if self.bInUIAnimState then
    return
  end
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] ClueOnClick - ClueID: %d", ClueID)
  self.ParentSubModule.Delegate_ClueOrConclusionClick:Broadcast(ClueID, self.ParentSubModule.SubModuleConfig.DetailsType.Clue)
end

function c_UMG_ClueBoardDynamic:ClueOnHovered_Gamepad(DelegateID, ClueID)
  local CurrentFocusedWidget = self.CaseUISys:GetCurrentFocusedWidget()
  if CurrentFocusedWidget then
    self.CaseUISys:SetCurrentFocusedWidget(nil)
    return
  end
  local WidgetBP = self:GetWidget("Node_" .. ClueID)
  if not WidgetBP then
    return
  end
  local UMG_ClueBoardMain = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardMain")
  if UMG_ClueBoardMain and UMG_ClueBoardMain.bSidebarIsShow then
    UMG_ClueBoardMain:CloseSidebar()
  end
  self.ZoomMgr:SetOffsetByTargetWidght(WidgetBP.Btn_ClickArea, true)
end

function c_UMG_ClueBoardDynamic:ConclusionOnClick(DelegateID, ConclusionID)
  if self.bInUIAnimState then
    return
  end
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] ConclusionOnClick - ConclusionID: %d", ConclusionID)
  self.ParentSubModule.Delegate_ClueOrConclusionClick:Broadcast(ConclusionID, self.ParentSubModule.SubModuleConfig.DetailsType.Conclusion)
end

function c_UMG_ClueBoardDynamic:StoryOnClick(DelegateID)
  if self.bInUIAnimState then
    return
  end
  self.ParentSubModule.Delegate_ClueOrConclusionClick:Broadcast(nil, self.ParentSubModule.SubModuleConfig.DetailsType.Story)
end

function c_UMG_ClueBoardDynamic:StoryOnHover_Gamepad()
  local CurrentFocusedWidget = self.CaseUISys:GetCurrentFocusedWidget()
  if CurrentFocusedWidget then
    self.CaseUISys:SetCurrentFocusedWidget(nil)
    return
  end
  self.ZoomMgr:SetOffsetByTargetWidght(self:GetMainStageWidget().Btn_ClickArea_Play, true)
end

function c_UMG_ClueBoardDynamic:ClearMainBtnBind()
  if self.BindID_StoryClickGamepad then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_StoryClickGamepad)
  end
  self.BindID_StoryClickGamepad = nil
  if self.BindID_StoryHoverGamepad then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_StoryHoverGamepad)
  end
  self.BindID_StoryHoverGamepad = nil
end

function c_UMG_ClueBoardDynamic:OnLoadBoardImage(Texture, WidgetBP, ImageName)
  if not Texture then
    return
  end
  local Image = WidgetBP[ImageName]
  Image:SetBrushFromTexture(Texture, false)
  if WidgetBP.WidgetSwitcher_Clue then
    WidgetBP.WidgetSwitcher_Clue:SetActiveWidgetIndex(1)
  end
end

function c_UMG_ClueBoardDynamic:ClearNodeBind()
  self.NodeBtnBindIDMap = self.NodeBtnBindIDMap or {}
  for _, BindID in pairs(self.NodeBtnBindIDMap) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.NodeBtnBindIDMap = {}
  for NodeID, BindInfo in pairs(self.GamepadNodeBtnBindIDMap) do
    if BindInfo.OnClicked then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindInfo.OnClicked)
    end
    if BindInfo.OnHovered then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindInfo.OnHovered)
    end
  end
  self.GamepadNodeBtnBindIDMap = {}
end

function c_UMG_ClueBoardDynamic:OnLinePoolItemCreatedFinish(UIPoolHandle)
  self.LinePoolHandle = UIPoolHandle
  for _, LineData in ipairs(self.DrawLineTable) do
    self:DrawNodeLine(LineData.StartNodeID, LineData.EndNodeID, LineData.bIsComplete, LineData.NodeDirection)
  end
  self.DrawLineTable = {}
end

function c_UMG_ClueBoardDynamic:OnLinePoolExpansion(handleID)
  local pending = self.DrawLineTable
  self.DrawLineTable = {}
  for _, LineData in ipairs(pending) do
    self:DrawNodeLine(LineData.StartNodeID, LineData.EndNodeID, LineData.bIsComplete, LineData.NodeDirection)
  end
end

function c_UMG_ClueBoardDynamic:DrawNodeLine(StartNodeID, EndNodeID, bIsComplete, NodeDirection)
  if not self.LinePoolHandle or not self.LinePoolHandle.bCreateFinished then
    self.DrawLineTable[#self.DrawLineTable + 1] = {
      StartNodeID = StartNodeID,
      EndNodeID = EndNodeID,
      bIsComplete = bIsComplete,
      NodeDirection = NodeDirection
    }
    return
  end
  local LineWidgetBP = self.LinePoolHandle:Pick(self.ParentSubModule, self)
  if not LineWidgetBP then
    self.DrawLineTable[#self.DrawLineTable + 1] = {
      StartNodeID = StartNodeID,
      EndNodeID = EndNodeID,
      bIsComplete = bIsComplete,
      NodeDirection = NodeDirection
    }
    if self.LinePoolHandle:IsCreateFinishedAndIdle() then
      _SP.UIManager:ExpandUIPoolAsync(self.LinePoolHandle, 5, self, self.OnLinePoolExpansion)
    end
    return
  end
  self.LineWidgetBPList[#self.LineWidgetBPList + 1] = LineWidgetBP
  local StartNodeWidget, EndNodeWidget
  if 0 == StartNodeID then
    StartNodeWidget = self:GetWidgetPostDot("MainStage")
  else
    StartNodeWidget = self:GetWidgetPostDot("Node_" .. StartNodeID)
  end
  EndNodeWidget = self:GetWidgetPreDot("Node_" .. EndNodeID)
  if not StartNodeWidget then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardDynamic] DrawNodeLine - Config Failed, StartNodeID: %d", StartNodeID)
    return
  end
  if not EndNodeWidget then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardDynamic] DrawNodeLine - Config Failed, EndNodeID: %d", EndNodeID)
    return
  end
  local StartSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(StartNodeWidget)
  local StartNodePos = StartSlot:GetPosition()
  local EndSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(EndNodeWidget)
  local EndNodePos = EndSlot:GetPosition()
  self.WidgetBP.LineFrame:AddChild(LineWidgetBP)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(LineWidgetBP)
  local anchor = Slot:GetAnchors()
  anchor.Minimum = UE.FVector2D(0, 0.5)
  anchor.Maximum = UE.FVector2D(0, 0.5)
  Slot:SetAnchors(anchor)
  Slot:SetPosition(StartNodePos)
  local Direction = EndNodePos - StartNodePos
  local AngleInRadians = UE.UKismetMathLibrary.Atan2(Direction.Y, Direction.X)
  local AngleInDegrees = UE.UKismetMathLibrary.RadiansToDegrees(AngleInRadians)
  LineWidgetBP:SetRenderTransformAngle(AngleInDegrees)
  self:StoreNodeLink(StartNodeID, EndNodeID, NodeDirection)
  if bIsComplete then
    local LineLength = UE.UKismetMathLibrary.VSize2D(EndNodePos - StartNodePos)
    Slot:SetSize(UE.FVector2D(LineLength, 20))
  else
    local index = #self.LineActionList + 1
    self.LineActionList[index] = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.LineActionPath).New(self.CaseUISys.LineExtendTime, LineWidgetBP, StartNodePos, EndNodePos)
    return self.LineActionList[index]
  end
end

function c_UMG_ClueBoardDynamic:SetTouchable(bIsTouchable)
  self.WidgetBP.Board:SetVisibility(bIsTouchable and UE.ESlateVisibility.Visible or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ClueBoardDynamic:GetLineName(StartNodeID, EndNodeID)
  return "Line_" .. StartNodeID .. "_" .. EndNodeID
end

function c_UMG_ClueBoardDynamic:OnShowClueNodeDelegate(WidgetBP, ClueID, bOnBoard, NodeID)
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.GamepadNodeBtnBindIDMap[NodeID] then
    if self.GamepadNodeBtnBindIDMap[NodeID].OnClicked then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.GamepadNodeBtnBindIDMap[NodeID].OnClicked)
    end
    if self.GamepadNodeBtnBindIDMap[NodeID].OnHovered then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.GamepadNodeBtnBindIDMap[NodeID].OnHovered)
    end
  end
  if bOnBoard then
    local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
    local CaseCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CurrentCaseID)
    if not CaseCfg then
      _SP.Logger.LogCfgError("C_CaseUITable", CurrentCaseID, nil, "c_UMG_ClueBoardDynamic:ShowClueNode - CaseCfg is nil, CaseID = %d", CurrentCaseID)
      return
    end
    local IsMainCase = CaseCfg and CaseCfg.ChapterID and 0 ~= CaseCfg.ChapterID
    if IsMainCase then
      WidgetBP.Switch_State:SetActiveWidgetIndex(0)
    else
      WidgetBP.Switch_State:SetActiveWidgetIndex(1)
    end
    WidgetBP:PlayAnimation(WidgetBP.Common_In)
    local BoardImagePath = self.CaseUISys:GetClueBoardImagePath(ClueID)
    if BoardImagePath then
      if IsMainCase then
        self.IconLoader:LoadIcon(BoardImagePath, self, self.OnLoadBoardImage, WidgetBP, "Img_ClueBoard_Icon", "ClueBoard")
      else
        self.IconLoader:LoadIcon(BoardImagePath, self, self.OnLoadBoardImage, WidgetBP, "Img_Lauren_mind_Icon", "ClueBoard")
      end
    end
    if self.NodeBtnBindIDMap[NodeID] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.NodeBtnBindIDMap[NodeID])
    end
    local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnClicked, self, self.ClueOnClick, ClueID)
    self.NodeBtnBindIDMap[NodeID] = BindID
  else
    WidgetBP.Switch_State:SetActiveWidgetIndex(2)
  end
end

function c_UMG_ClueBoardDynamic:ShowClueNode(ClueID, bOnBoard)
  local NodeID = self.CaseUISys:GetNodeByClueID(ClueID)
  if not NodeID then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] ShowClueNode - \230\156\170\230\137\190\229\136\176ClueID\229\175\185\229\186\148\231\154\132NodeID,ClueID: %d", ClueID)
    return
  end
  self.LayoutMgr:ShowClueNode(ClueID, NodeID, bOnBoard, self, self.OnShowClueNodeDelegate)
end

function c_UMG_ClueBoardDynamic:OnShowConclusionNodeDelegate(WidgetBP, ConclusionID, NodeID)
  if not WidgetBP then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] ShowConclusionNode - \230\156\170\230\137\190\229\136\176WidgetBP,NodeID: %d", ConclusionID)
    return
  end
  if self.NodeBtnBindIDMap[NodeID] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.NodeBtnBindIDMap[NodeID])
  end
  local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnClicked, self, self.ConclusionOnClick, ConclusionID)
  self.NodeBtnBindIDMap[NodeID] = BindID
  if self.GamepadNodeBtnBindIDMap[NodeID] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.GamepadNodeBtnBindIDMap[NodeID].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.GamepadNodeBtnBindIDMap[NodeID].OnHovered)
  end
  local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
  local CaseCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CurrentCaseID)
  if not CaseCfg then
    _SP.Logger.LogCfgError("C_CaseUITable", CurrentCaseID, nil, "[C_Case_UI][ClueBoardDynamic] ShowConclusionNode - CaseCfg is nil, CaseID: %d", CurrentCaseID)
    return
  end
  local IsMainCase = CaseCfg and CaseCfg.ChapterID and 0 ~= CaseCfg.ChapterID
  local ConclusionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable, ConclusionID)
  if IsMainCase then
    WidgetBP.Switch_State:SetActiveWidgetIndex(0)
    WidgetBP.RH_Txt_ClueBoard_Play:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ConclusionCfg.CardNameID))
  else
    WidgetBP.Switch_State:SetActiveWidgetIndex(1)
    WidgetBP.RH_Txt_ClueBoard_Play1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ConclusionCfg.CardNameID))
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ClueBoardDynamic:ShowConclusionNode(ConclusionID)
  local NodeID = self.CaseUISys:GetNodeByConclusionID(ConclusionID)
  self.LayoutMgr:ShowConclusionNode(ConclusionID, NodeID, self, self.OnShowConclusionNodeDelegate)
end

function c_UMG_ClueBoardDynamic:ShowNode(NodeID)
  local WidgetBP = self:GetWidget("Node_" .. NodeID)
  if not WidgetBP then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] ShowNode - Config Failed, NodeID: %d", NodeID)
    return
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Button_Clue.OnClicked, self, self.ClueFocusTest, NodeID)
end

function c_UMG_ClueBoardDynamic:ClueFocusTest(_, NodeID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] ClueFocusTest - NodeID: %d", NodeID)
  local WidgetBP = self:GetWidget("Node_" .. NodeID)
  if not WidgetBP then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] ClueFocusTest - \230\156\170\230\137\190\229\136\176WidgetBP,NodeID: %d", NodeID)
    return
  end
  self:FocusToWidget(WidgetBP)
end

function c_UMG_ClueBoardDynamic:InitAddBtns(AddBtnNodeMap)
  for AddBtnID, bShouldShow in pairs(AddBtnNodeMap) do
    if bShouldShow then
      self:InitSingleAddBtn(AddBtnID)
    else
      self:CloseAddBtnNoAnim(AddBtnID)
    end
  end
end

function c_UMG_ClueBoardDynamic:OnAddBtnHovered(DelegateID, AddBtnWidget, AddBtnID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnAddBtnHovered - AddBtn\230\130\172\230\181\174: %d", AddBtnID)
  AddBtnWidget:PlayAnimation(AddBtnWidget.Hover)
end

function c_UMG_ClueBoardDynamic:OnGamepadAddBtnHovered(DelegateID, AddBtnID)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local CurrentFocusedWidget = self.CaseUISys:GetCurrentFocusedWidget()
  if CurrentFocusedWidget then
    self.CaseUISys:SetCurrentFocusedWidget(nil)
    return
  end
  local UMG_ClueBoardMain = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardMain")
  if UMG_ClueBoardMain and UMG_ClueBoardMain.bSidebarIsShow then
    UMG_ClueBoardMain:CloseSidebar()
  end
  self:FocusOnAddBtn(AddBtnID)
end

function c_UMG_ClueBoardDynamic:OnAddBtnUnHovered(DelegateID, AddBtnWidget, AddBtnID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnAddBtnUnHovered - AddBtn\233\157\158\230\130\172\230\181\174: %d", AddBtnID)
  AddBtnWidget:PlayAnimation(AddBtnWidget.Hover, 0, 1, 1)
end

function c_UMG_ClueBoardDynamic:OnAddBtnClicked(DelegateID, AddBtnID)
  if self.bInUIAnimState then
    return
  end
  if AddBtnID then
    _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnAddBtnClicked - AddBtn\232\162\171\231\130\185\229\135\187: %d", AddBtnID)
    self.CaseUISys:SetSelectedAddBtn(AddBtnID)
    self.ParentSubModule.Delegate_AddBtnSelected:Broadcast(AddBtnID)
  end
end

function c_UMG_ClueBoardDynamic:OnAddBtnPressed(DelegateID, AddBtnWidget)
  AddBtnWidget:PlayAnimation(AddBtnWidget.Click)
end

function c_UMG_ClueBoardDynamic:OnAddBtnReleased(DelegateID, AddBtnWidget)
  AddBtnWidget:PlayAnimationReverse(AddBtnWidget.Click)
end

function c_UMG_ClueBoardDynamic:OnAddBtnSelected(AddBtnID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnAddBtnSelected - AddBtn\232\162\171\233\128\137\228\184\173: %d", AddBtnID)
  self:FocusOnAddBtn(AddBtnID)
end

function c_UMG_ClueBoardDynamic:OnAddBtnDisappear(AddBtnID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnAddBtnDisappear - AddBtn\230\182\136\229\164\177: %d", AddBtnID)
  self:CloseAddBtn(AddBtnID)
end

function c_UMG_ClueBoardDynamic:FocusOnAddBtn(AddBtnID)
end

function c_UMG_ClueBoardDynamic:OnInitSingleAddBtnDelegate(AddBtnWidget, AddBtnID)
  if AddBtnWidget then
    AddBtnWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.AddBtnMap[AddBtnID] = AddBtnWidget
    if not self.AddBtnBindMap[AddBtnID] then
      self.AddBtnBindMap[AddBtnID] = {}
      local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnClicked, self, self.OnAddBtnClicked, AddBtnID)
      self.AddBtnBindMap[AddBtnID].OnClicked = BindID
      local HoveredBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnHovered, self, self.OnAddBtnHovered, AddBtnWidget, AddBtnID)
      self.AddBtnBindMap[AddBtnID].Hovered = HoveredBindID
      local UnHoveredBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnUnhovered, self, self.OnAddBtnUnHovered, AddBtnWidget, AddBtnID)
      self.AddBtnBindMap[AddBtnID].UnHovered = UnHoveredBindID
      local PressedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnPressed, self, self.OnAddBtnPressed, AddBtnWidget, AddBtnID)
      self.AddBtnBindMap[AddBtnID].Pressed = PressedBindID
      local ReleasedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnReleased, self, self.OnAddBtnReleased, AddBtnWidget)
      self.AddBtnBindMap[AddBtnID].Released = ReleasedBindID
      if not self.CaseUISys:GetSelectedAddBtn() then
        self.CaseUISys:SetSelectedAddBtn(AddBtnID)
      end
    end
    _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] InitSingleAddBtn - \229\136\157\229\167\139\229\140\150AddBtn: %d", AddBtnID)
  else
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardDynamic] InitSingleAddBtn - \230\156\170\230\137\190\229\136\176AddBtn\231\187\132\228\187\182: %s", ComponentName)
  end
end

function c_UMG_ClueBoardDynamic:InitSingleAddBtn(AddBtnID)
  self.LayoutMgr:InitSingleAddBtn(AddBtnID, self, self.OnInitSingleAddBtnDelegate)
end

function c_UMG_ClueBoardDynamic:CloseAddBtnNoAnim(AddBtnID)
  local AddBtnWidget = self.AddBtnMap[AddBtnID]
  if AddBtnWidget then
    AddBtnWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] CloseAddBtnNoAnim - \233\154\144\232\151\143AddBtn: %d", AddBtnID)
  end
end

function c_UMG_ClueBoardDynamic:CloseAddBtn(AddBtnID)
  local AddBtnWidget = self.AddBtnMap[AddBtnID]
  if AddBtnWidget then
    AddBtnWidget:PlayAnimation(AddBtnWidget._Out)
    _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] CloseAddBtn - \233\154\144\232\151\143AddBtn: %d", AddBtnID)
    AddBtnWidget.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardDynamic:UnbindSingleAddBtn(AddBtnID)
  local BindMap = self.AddBtnBindMap[AddBtnID]
  if BindMap then
    for EventType, BindID in pairs(BindMap) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
        _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] UnbindSingleAddBtn - \232\167\163\231\187\145AddBtn\228\186\139\228\187\182: %d, %s", AddBtnID, EventType)
      end
    end
    self.AddBtnBindMap[AddBtnID] = nil
    _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] UnbindSingleAddBtn - \232\167\163\231\187\145AddBtn: %d", AddBtnID)
  end
  local BindMap = self.GamepadAddBtnBindMap[AddBtnID]
  if BindMap then
    for EventType, BindID in pairs(BindMap) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
      end
    end
    self.GamepadAddBtnBindMap[AddBtnID] = nil
  end
end

function c_UMG_ClueBoardDynamic:UnbindAllAddBtns()
  for AddBtnID, BindMap in pairs(self.AddBtnBindMap) do
    if BindMap then
      for EventType, BindID in pairs(BindMap) do
        if BindID then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
          _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] UnbindAllAddBtns - \232\167\163\231\187\145AddBtn\228\186\139\228\187\182: %d, %s", AddBtnID, EventType)
        end
      end
    end
  end
  self.AddBtnBindMap = {}
  for GamepadAddBtnID, BindMap in pairs(self.GamepadAddBtnBindMap) do
    if BindMap then
      for EventType, BindID in pairs(BindMap) do
        if BindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
        end
      end
    end
  end
  self.GamepadAddBtnBindMap = {}
  self.AddBtnMap = {}
end

function c_UMG_ClueBoardDynamic:CloseAllAddBtns()
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] CloseAllAddBtns - \229\188\128\229\167\139\229\133\179\233\151\173\230\137\128\230\156\137AddBtn")
  for AddBtnID, AddBtnWidget in pairs(self.AddBtnMap) do
    if AddBtnWidget then
      AddBtnWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] CloseAllAddBtns - \229\133\179\233\151\173AddBtn: %d", AddBtnID)
    end
  end
end

function c_UMG_ClueBoardDynamic:OnLoadCaseMainStageWidget(MainStageWidgetBP, CaseID)
  local CaseCfg = self.CaseUISys:GetCaseUIConfig(CaseID)
  if not CaseCfg or not CaseCfg.CasePath then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardDynamic] LoadCaseMainStageWidget - \230\156\170\230\137\190\229\136\176\230\161\136\228\187\182\233\133\141\231\189\174\230\136\150CasePath,CaseID: %d", CaseID)
    return
  end
  if MainStageWidgetBP.Btn_ClickArea_Play then
    if self.BindID_StoryClick then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_StoryClick)
    end
    self.BindID_StoryClick = _SP.DelegateEntry:RegisterMulticastCPPDelegate(MainStageWidgetBP.Btn_ClickArea_Play.OnClicked, self, self.StoryOnClick)
  end
  local WidgetName = string.format("UMG_CaseMainStage_%d", CaseID)
  local ExistingController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if ExistingController then
    self:MountMainStageWidget(ExistingController, MainStageWidgetBP)
    self.CaseMainStageWidget = ExistingController
    return
  end
  local WidgetList = {
    {
      WidgetName = WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = CaseCfg.CasePath,
      ZOrder = 0,
      LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_MainStage"
    }
  }
  self.DynamicWidgetLoadHandles[WidgetName] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, WidgetList, WidgetName, self, self.OnLoadMainStageAssetDynamic, WidgetList, CaseID, MainStageWidgetBP)
end

function c_UMG_ClueBoardDynamic:LoadCaseMainStageWidget(CaseID)
  self.LayoutMgr:LoadCaseMainStageWidget(CaseID, self, self.OnLoadCaseMainStageWidget)
end

function c_UMG_ClueBoardDynamic:OnLoadMainStageAssetDynamic(HandleID, LoadedAssetList, WidgetList, CaseID, MainStageWidgetBP)
  self:OnCaseMainStageWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, CaseID, MainStageWidgetBP)
end

function c_UMG_ClueBoardDynamic:OnCaseMainStageWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, CaseID, MainStageWidgetBP)
  _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ParentSubModule:GetViewModel().ViewModelID, self, function()
    self:OnCaseMainStageWidgetCreated(WidgetList, CaseID, MainStageWidgetBP)
  end)
end

function c_UMG_ClueBoardDynamic:OnCaseMainStageWidgetCreated(WidgetList, CaseID, MainStageWidgetBP)
  local WidgetData = WidgetList[1]
  local WidgetName = WidgetData.WidgetName
  local MainStageController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if not MainStageController then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] OnCaseMainStageWidgetCreated - \230\156\170\230\137\190\229\136\176\230\142\167\229\136\182\229\153\168 %s", WidgetName)
    return
  end
  MainStageController:SetCaseID(CaseID)
  self.CaseMainStageWidget = MainStageController
  self:MountMainStageWidget(MainStageController, MainStageWidgetBP)
end

function c_UMG_ClueBoardDynamic:MountMainStageWidget(MainStageController, MainStageWidgetBP)
  if not MainStageWidgetBP or not MainStageWidgetBP.Panel_Theatre then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardDynamic] MountMainStageWidget - WidgetBP.Panel_Theatre is nil")
    return
  end
  MainStageWidgetBP.Panel_Theatre:ClearChildren()
  _SP.UIUtil.AddFullChildToCanvas(MainStageController.WidgetBP, MainStageWidgetBP.Panel_Theatre)
  MainStageController.ViewModel:OpenWidget(MainStageController.WidgetName)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] MountMainStageWidget - \230\140\130\232\189\189\230\161\136\228\187\182UMG\229\136\176Panel_Theatre\228\184\139 %s", MainStageController.WidgetName)
end

function c_UMG_ClueBoardDynamic:OnUIAnimStateEnter()
  self.bInUIAnimState = true
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnUIAnimStateEnter - \232\191\155\229\133\165UI\229\138\168\231\148\187\231\138\182\230\128\129,\230\137\128\230\156\137OnClicked\229\176\134\228\184\141\229\147\141\229\186\148")
end

function c_UMG_ClueBoardDynamic:OnUIAnimStateExit()
  self.bInUIAnimState = false
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardDynamic] OnUIAnimStateExit - \233\128\128\229\135\186UI\229\138\168\231\148\187\231\138\182\230\128\129,OnClicked\230\129\162\229\164\141\230\173\163\229\184\184\229\147\141\229\186\148")
end

function c_UMG_ClueBoardDynamic:TransformUnlockedClueNodes(bTransform)
  self.bConclusionTransform = bTransform
  local CaseData = self.CaseSys:GetCaseData(self.CaseID)
  local ConclusionList = CaseData:GetConclusionListByStage()
  local NodeList = {}
  local isMainCase = CaseData.CaseUICfg.ChapterID and 0 ~= CaseData.CaseUICfg.ChapterID
  for _, ConclusionID in ipairs(ConclusionList) do
    local NodeID = self.CaseUISys:GetNodeByConclusionID(ConclusionID)
    local WidgetBP = self:GetWidget("Node_" .. NodeID)
    if WidgetBP then
      NodeList[#NodeList + 1] = WidgetBP
    end
  end
  if bTransform then
    if isMainCase then
      for _, WidgetBP in ipairs(NodeList) do
        WidgetBP.RH_Txt_ClueBoard_Play:SetVisibility(UE.ESlateVisibility.Collapsed)
        WidgetBP.Img_MartianLanguage:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    else
      for _, WidgetBP in ipairs(NodeList) do
        WidgetBP.RH_Txt_ClueBoard_Play1:SetVisibility(UE.ESlateVisibility.Collapsed)
        WidgetBP.Img_MartianLanguage:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  elseif isMainCase then
    for _, WidgetBP in ipairs(NodeList) do
      WidgetBP.RH_Txt_ClueBoard_Play:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      WidgetBP.Img_MartianLanguage:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    for _, WidgetBP in ipairs(NodeList) do
      WidgetBP.RH_Txt_ClueBoard_Play1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      WidgetBP.Img_MartianLanguage:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

return c_UMG_ClueBoardDynamic
