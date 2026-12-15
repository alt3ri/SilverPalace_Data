local c_UMG_ClueBoard = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoard:OnInitialize()
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.CaseSys = self.CaseModule:GetSubModuleSystem("Case")
  self.CaseUISys = self.ParentSubModule:GetSubModuleSystem("CaseUI")
  self.LinePoolHandle = _SP.UIManager:CreateUIPool(self.ParentSubModule.SubModuleConfig.CaseListLinePath, 20, self.ParentSubModule, nil, self, self.OnLinePoolItemCreatedFinish)
  if not self.LinePoolHandle then
    _SP.Logger.LogError("[C_Case_UI][ClueBoard] OnInitialize CreateUIPool CaseListLine failed")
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
end

function c_UMG_ClueBoard:OnUnInitialize()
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
  self:UnbindAllAddBtns()
end

function c_UMG_ClueBoard:OnShow()
  local CurrentCaseID = self.ParentSubModule:GetCurrentCaseID()
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoard] OnShow - \230\161\136\228\187\182\230\157\191\229\188\128\229\167\139\230\152\190\231\164\186,CaseID: %d", CurrentCaseID)
  self.CaseCfg = self.CaseSys:GetCaseConfig_P(CurrentCaseID)
  self:InitZoomMgr()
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
  if self.WidgetBP.Btn_ClickArea_Play then
    self.BindID_StoryClick = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_ClickArea_Play.OnClicked, self, self.StoryOnClick)
  end
  self.bConclusionTransform = false
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCheckTargetWidgetPosTick)
  self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_ClueBoard:OnCoreTick(DeltaTime)
  if self.CaseMainStageWidget and self.CaseMainStageWidget.WidgetBP then
    if self.CaseMainStageWidget.WidgetBP.Visibility == UE.ESlateVisibility.Collapsed then
      _SP.Logger.LogFormat("c_UMG_ClueBoard:OnCoreTick - CaseMainStageWidget Visibility: %s", self.CaseMainStageWidget.WidgetBP.Visibility)
      self.CaseMainStageWidget.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.TickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
      self.TickHandle = nil
    end
  end
end

function c_UMG_ClueBoard:OnHidden()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  self:ClearMainBtnBind()
  self:CloseAllAddBtns()
  self:ClearNodeBind()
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
  if self.WidgetBP.Btn_ClickArea_Play then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID_StoryClick)
  end
end

function c_UMG_ClueBoard:OnCaseUIUpdate(DeltaTime)
  self.ZoomMgr:OnTick(DeltaTime)
end

function c_UMG_ClueBoard:OnCheckTargetWidgetPosTick(DeltaTime)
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
      _SP.Logger.LogFormat("c_UMG_ClueBoard:OnCheckTargetWidgetPosTick - Panel_MainStage\228\189\141\231\189\174\229\183\178\230\163\128\230\181\139\229\136\176,TargetWidgetPos=(%f, %f),\229\183\178\232\176\131\231\148\168SetOffsetByTargetWidght\229\185\182\230\179\168\233\148\128Tick", TargetWidgetPos.X, TargetWidgetPos.Y)
    end
  end
end

function c_UMG_ClueBoard:InitZoomMgr()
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

function c_UMG_ClueBoard:InitCaseUI()
  local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
  self.CaseID = CurrentCaseID
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoard] InitCaseUI - \229\188\128\229\167\139\229\136\157\229\167\139\229\140\150\230\161\136\228\187\182UI,CaseID: %d", CurrentCaseID)
  local ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap = self.CaseUISys:GetCaseUIData(CurrentCaseID)
  self.LineNodeMap = {}
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoard] InitCaseUI - \232\142\183\229\143\150\229\136\176\230\149\176\230\141\174: \231\186\191\231\180\162\230\149\176=%d, \231\187\147\232\174\186\230\149\176=%d, \232\191\158\231\186\191\230\149\176=%d", #ClueDataMap, #ConclusionDataMap, #LineList)
  for _, ClueData in pairs(ClueDataMap) do
    local ClueID = ClueData.ClueID
    self:ShowClueNode(ClueID, ClueData.bOnBoard)
  end
  for _, ConclusionData in pairs(ConclusionDataMap) do
    self:ShowConclusionNode(ConclusionData.ConclusionID)
  end
  for _, LineData in pairs(LineList) do
    self:DrawLineFromLineData(LineData)
  end
  self:InitAddBtns(AddBtnNodeMap)
  self:RefreshPlayButton()
  self:LoadCaseMainStageWidget(CurrentCaseID)
end

function c_UMG_ClueBoard:RefreshPlayButton()
  if not self.WidgetBP or not self.WidgetBP.Panel_ClueBoard_Play then
    return
  end
  local CaseData = self.CaseSys:GetCaseData(self.CaseID)
  if not CaseData then
    _SP.Logger.LogWarn("c_UMG_ClueBoard:RefreshPlayButton - CaseData is nil, CaseID: %d", self.CaseID)
    return
  end
  local PerformList = CaseData:GetPerforms()
  if PerformList and #PerformList > 0 then
    self.WidgetBP.Panel_ClueBoard_Play:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Panel_ClueBoard_Play:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoard:OnCluePutOnBoard(CaseID, ClueID)
  _SP.Logger.LogFormat("c_UMG_ClueBoard:OnCluePutOnBoard, CaseID = %d, ClueID = %d", CaseID, ClueID)
  if CaseID == self.CaseID then
    self:SwitchNodeToOnBoardState(ClueID)
    self:RefreshPlayButton()
  end
end

function c_UMG_ClueBoard:SwitchNodeToOnBoardState(ClueID)
  self:ShowClueNode(ClueID, true)
end

function c_UMG_ClueBoard:DrawLineFromLineData(LineData)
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

function c_UMG_ClueBoard:GetStartDotName(StartNodeID)
  return 0 == StartNodeID and "Post_Dot_Main" or "Post_Dot_" .. StartNodeID
end

function c_UMG_ClueBoard:GetEndDotName(EndNodeID)
  return "Pre_Dot_" .. EndNodeID
end

function c_UMG_ClueBoard:ShowDot(DotName)
  local DotWidget = self.WidgetBP[DotName]
  if DotWidget then
    DotWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ClueBoard:StoreNodeLink(StartNodeID, EndNodeID, NodeDirection)
  if not self.LineNodeMap[EndNodeID] or not self.LineNodeMap[EndNodeID][StartNodeID] then
    self.LineNodeMap[StartNodeID] = self.LineNodeMap[StartNodeID] or {}
    self.LineNodeMap[StartNodeID][EndNodeID] = {true, NodeDirection}
  end
end

function c_UMG_ClueBoard:ClueOnClick(DelegateID, ClueID)
  if self.bInUIAnimState then
    _SP.Logger.LogFormat("[ClueBoard] ClueOnClick - \229\164\132\228\186\142UI\229\138\168\231\148\187\231\138\182\230\128\129,\229\191\189\231\149\165\231\130\185\229\135\187,ClueID: %d", ClueID)
    return
  end
  _SP.Logger.LogFormat("[ClueBoard] ClueOnClick - \231\186\191\231\180\162\232\162\171\231\130\185\229\135\187,ClueID: %d", ClueID)
  self.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(ClueID, self.ParentSubModule.SubModuleConfig.DetailsType.Clue)
end

function c_UMG_ClueBoard:ClueOnHovered_Gamepad(DelegateID, ClueID)
  local CurrentFocusedWidget = self.CaseUISys:GetCurrentFocusedWidget()
  if CurrentFocusedWidget then
    self.CaseUISys:SetCurrentFocusedWidget(nil)
    return
  end
  local WidgetBP = self.WidgetBP["Node_" .. ClueID]
  if not WidgetBP then
    return
  end
  local UMG_ClueBoardMain = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardMain")
  if UMG_ClueBoardMain and UMG_ClueBoardMain.bSidebarIsShow then
    UMG_ClueBoardMain:CloseSidebar()
  end
  self.ZoomMgr:SetOffsetByTargetWidght(WidgetBP.Btn_ClickArea, true)
end

function c_UMG_ClueBoard:ConclusionOnClick(DelegateID, ConclusionID)
  if self.bInUIAnimState then
    _SP.Logger.LogFormat("[ClueBoard] ConclusionOnClick - \229\164\132\228\186\142UI\229\138\168\231\148\187\231\138\182\230\128\129,\229\191\189\231\149\165\231\130\185\229\135\187,ConclusionID: %d", ConclusionID)
    return
  end
  _SP.Logger.LogFormat("[ClueBoard] ConclusionOnClick - \231\187\147\232\174\186\232\162\171\231\130\185\229\135\187,ConclusionID: %d", ConclusionID)
  self.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(ConclusionID, self.ParentSubModule.SubModuleConfig.DetailsType.Conclusion)
end

function c_UMG_ClueBoard:StoryOnClick(DelegateID)
  if self.bInUIAnimState then
    return
  end
  self.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(nil, self.ParentSubModule.SubModuleConfig.DetailsType.Story)
end

function c_UMG_ClueBoard:StoryOnHover_Gamepad()
  local CurrentFocusedWidget = self.CaseUISys:GetCurrentFocusedWidget()
  if CurrentFocusedWidget then
    self.CaseUISys:SetCurrentFocusedWidget(nil)
    return
  end
  self.ZoomMgr:SetOffsetByTargetWidght(self.WidgetBP.Btn_ClickArea_Play, true)
end

function c_UMG_ClueBoard:ClearMainBtnBind()
  if self.BindID_StoryClickGamepad then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_StoryClickGamepad)
  end
  self.BindID_StoryClickGamepad = nil
  if self.BindID_StoryHoverGamepad then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_StoryHoverGamepad)
  end
  self.BindID_StoryHoverGamepad = nil
end

function c_UMG_ClueBoard:OnLoadBoardImage(Texture, WidgetBP, ImageName)
  if not Texture then
    return
  end
  local Image = WidgetBP[ImageName]
  Image:SetBrushFromTexture(Texture, false)
  if WidgetBP.WidgetSwitcher_Clue then
    WidgetBP.WidgetSwitcher_Clue:SetActiveWidgetIndex(1)
  end
end

function c_UMG_ClueBoard:ClearNodeBind()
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

function c_UMG_ClueBoard:OnLinePoolItemCreatedFinish(UIPoolHandle)
  self.LinePoolHandle = UIPoolHandle
  for _, LineData in ipairs(self.DrawLineTable) do
    self:DrawNodeLine(LineData.StartNodeID, LineData.EndNodeID, LineData.bIsComplete, LineData.NodeDirection)
  end
  self.DrawLineTable = {}
end

function c_UMG_ClueBoard:OnLinePoolExpansion(handleID)
  local pending = self.DrawLineTable
  self.DrawLineTable = {}
  for _, LineData in ipairs(pending) do
    self:DrawNodeLine(LineData.StartNodeID, LineData.EndNodeID, LineData.bIsComplete, LineData.NodeDirection)
  end
end

function c_UMG_ClueBoard:GetWidget(WidgetName)
  return self.WidgetBP[WidgetName]
end

function c_UMG_ClueBoard:DrawNodeLine(StartNodeID, EndNodeID, bIsComplete, NodeDirection)
  _SP.Logger.LogFormat("[ClueBoard] DrawNodeLine - \229\188\128\229\167\139\231\187\152\231\186\191,StartNodeID: %d, EndNodeID: %d, bIsComplete: %s", StartNodeID, EndNodeID, tostring(bIsComplete))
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
    StartNodeWidget = self.WidgetBP.Post_Dot_Main
  else
    StartNodeWidget = self.WidgetBP["Post_Dot_" .. StartNodeID]
  end
  EndNodeWidget = self.WidgetBP["Pre_Dot_" .. EndNodeID]
  if not StartNodeWidget then
    _SP.Logger.LogWarn("UMG_CaseBoard DrawNodeLine Config Failed, StartNodeID: %d", StartNodeID)
    return
  end
  if not EndNodeWidget then
    _SP.Logger.LogWarn("UMG_CaseBoard DrawNodeLine Config Failed, EndNodeID: %d", EndNodeID)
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

function c_UMG_ClueBoard:SetTouchable(bIsTouchable)
  self.WidgetBP.Board:SetVisibility(bIsTouchable and UE.ESlateVisibility.Visible or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ClueBoard:GetLineName(StartNodeID, EndNodeID)
  return "Line_" .. StartNodeID .. "_" .. EndNodeID
end

function c_UMG_ClueBoard:ShowClueNode(ClueID, bOnBoard)
  local NodeID = self.CaseUISys:GetNodeByClueID(ClueID)
  if not NodeID then
    _SP.Logger.LogError("c_UMG_ClueBoard:ShowClueNode - \230\156\170\230\137\190\229\136\176ClueID\229\175\185\229\186\148\231\154\132NodeID,ClueID: %d", ClueID)
    return
  end
  local WidgetBP = self.WidgetBP["Node_" .. NodeID]
  if not WidgetBP then
    _SP.Logger.LogError("c_UMG_ClueBoard:ShowClueNode - \230\156\170\230\137\190\229\136\176WidgetBP,NodeID: %d", NodeID)
    return
  end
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
      _SP.Logger.LogCfgError("C_CaseUITable", CurrentCaseID, nil, "c_UMG_ClueBoard:ShowClueNode - CaseCfg is nil, CaseID = %d", CurrentCaseID)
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

function c_UMG_ClueBoard:ShowConclusionNode(ConclusionID)
  local NodeID = self.CaseUISys:GetNodeByConclusionID(ConclusionID)
  local WidgetBP = self.WidgetBP["Node_" .. NodeID]
  if not WidgetBP then
    _SP.Logger.LogError("UMG_CaseBoard ShowNode Failed, NodeID: %d", ConclusionID)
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
  self.GamepadNodeBtnBindIDMap[NodeID] = {}
  local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
  local CaseCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CurrentCaseID)
  if not CaseCfg then
    _SP.Logger.LogCfgError("C_CaseUITable", CurrentCaseID, nil, "UMG_ClueBoard ShowConclusionNode CaseCfg is nil, CaseID = %d", CurrentCaseID)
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

function c_UMG_ClueBoard:ShowNode(NodeID)
  local WidgetBP = self.WidgetBP["Node_" .. NodeID]
  if not WidgetBP then
    _SP.Logger.LogError("UMG_CaseBoard ShowNode Config Failed, NodeID: %d", NodeID)
    return
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ClueBoard:ClueFocusTest(_, NodeID)
  _SP.Logger.Log("c_UMG_ClueBoard:ClueFocusTest", NodeID)
  local WidgetBP = self.WidgetBP["Node_" .. NodeID]
  if not WidgetBP then
    _SP.Logger.LogError("UMG_CaseBoard ShowNode Config Failed, NodeID: %d", NodeID)
    return
  end
  self.ZoomMgr:SetOffsetByTargetWidght(WidgetBP.Btn_ClickArea, true)
end

function c_UMG_ClueBoard:InitAddBtns(AddBtnNodeMap)
  AddBtnNodeMap = AddBtnNodeMap or {}
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  if not AddButtonTable then
    _SP.Logger.LogCfgError("C_CaseConclusionAddButton", nil, nil, "c_UMG_ClueBoard:InitAddBtns - \230\156\170\230\137\190\229\136\176C_CaseConclusionAddButton\232\161\168")
    return
  end
  for AddBtnID, _ in pairs(AddButtonTable) do
    if AddBtnNodeMap[AddBtnID] then
      self:InitSingleAddBtn(AddBtnID)
    else
      self:CloseAddBtnNoAnim(AddBtnID)
    end
  end
end

function c_UMG_ClueBoard:OnAddBtnHovered(DelegateID, AddBtnWidget, AddBtnID)
  _SP.Logger.LogFormat("c_UMG_ClueBoard:OnAddBtnHovered - AddBtn\230\130\172\230\181\174: %d", AddBtnID)
  AddBtnWidget:PlayAnimation(AddBtnWidget.Hover)
end

function c_UMG_ClueBoard:OnGamepadAddBtnHovered(DelegateID, AddBtnID)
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

function c_UMG_ClueBoard:OnAddBtnUnHovered(DelegateID, AddBtnWidget, AddBtnID)
  _SP.Logger.LogFormat("c_UMG_ClueBoard:OnAddBtnUnHovered - AddBtn\233\157\158\230\130\172\230\181\174: %d", AddBtnID)
  AddBtnWidget:PlayAnimation(AddBtnWidget.Hover, 0, 1, 1)
end

function c_UMG_ClueBoard:OnAddBtnClicked(DelegateID, AddBtnID)
  if self.bInUIAnimState then
    return
  end
  if AddBtnID then
    _SP.Logger.LogFormat("c_UMG_ClueBoard:OnAddBtnClicked - AddBtn\232\162\171\231\130\185\229\135\187: %d", AddBtnID)
    self.CaseUISys:SetSelectedAddBtn(AddBtnID)
    self.ParentSubModule.Delegate_AddBtnSelected:Broadcast(AddBtnID)
  end
end

function c_UMG_ClueBoard:OnAddBtnPressed(DelegateID, AddBtnWidget)
  AddBtnWidget:PlayAnimation(AddBtnWidget.Click)
end

function c_UMG_ClueBoard:OnAddBtnReleased(DelegateID, AddBtnWidget)
  AddBtnWidget:PlayAnimationReverse(AddBtnWidget.Click)
end

function c_UMG_ClueBoard:OnAddBtnSelected(AddBtnID)
  _SP.Logger.LogFormat("c_UMG_ClueBoard:OnAddBtnSelected - AddBtn\232\162\171\233\128\137\228\184\173: %d", AddBtnID)
  self:FocusOnAddBtn(AddBtnID)
end

function c_UMG_ClueBoard:OnAddBtnDisappear(AddBtnID)
  _SP.Logger.LogFormat("c_UMG_ClueBoard:OnAddBtnDisappear - AddBtn\230\182\136\229\164\177: %d", AddBtnID)
  self:CloseAddBtn(AddBtnID)
end

function c_UMG_ClueBoard:FocusOnAddBtn(AddBtnID)
  local AddBtnWidget = self.AddBtnMap[AddBtnID]
  if AddBtnWidget then
    local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(AddBtnWidget)
    local Pos = Slot:GetPosition()
    _SP.Logger.LogFormat("c_UMG_ClueBoard:FocusOnAddBtn - \232\129\154\231\132\166\229\136\176AddBtn: %d", AddBtnID)
    self.ZoomMgr:SetOffsetByTargetWidghtByLocalPos(AddBtnWidget, Pos, true)
  else
    _SP.Logger.LogWarn("c_UMG_ClueBoard:FocusOnAddBtn - \230\156\170\230\137\190\229\136\176AddBtn: %d", AddBtnID)
  end
end

function c_UMG_ClueBoard:InitSingleAddBtn(AddBtnID)
  local ComponentName = "Node_" .. AddBtnID
  local AddBtnWidget = self.WidgetBP[ComponentName]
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
      self.GamepadAddBtnBindMap[AddBtnID] = {}
      if not self.CaseUISys:GetSelectedAddBtn() then
        self.CaseUISys:SetSelectedAddBtn(AddBtnID)
      end
    end
    _SP.Logger.LogFormat("c_UMG_ClueBoard:InitSingleAddBtn - \229\136\157\229\167\139\229\140\150AddBtn: %d", AddBtnID)
  else
    _SP.Logger.LogWarn("c_UMG_ClueBoard:InitSingleAddBtn - \230\156\170\230\137\190\229\136\176AddBtn\231\187\132\228\187\182: %s", ComponentName)
  end
end

function c_UMG_ClueBoard:CloseAddBtnNoAnim(AddBtnID)
  local AddBtnWidget = self.AddBtnMap[AddBtnID]
  if AddBtnWidget then
    AddBtnWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogFormat("c_UMG_ClueBoard:CloseAddBtnNoAnim - \233\154\144\232\151\143AddBtn: %d", AddBtnID)
  end
end

function c_UMG_ClueBoard:CloseAddBtn(AddBtnID)
  local AddBtnWidget = self.AddBtnMap[AddBtnID]
  if AddBtnWidget then
    AddBtnWidget:PlayAnimation(AddBtnWidget._Out)
    _SP.Logger.LogFormat("c_UMG_ClueBoard:CloseAddBtn - \233\154\144\232\151\143AddBtn: %d", AddBtnID)
    AddBtnWidget.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoard:UnbindSingleAddBtn(AddBtnID)
  local BindMap = self.AddBtnBindMap[AddBtnID]
  if BindMap then
    for EventType, BindID in pairs(BindMap) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCPPDelegate(BindID)
        _SP.Logger.LogFormat("c_UMG_ClueBoard:UnbindSingleAddBtn - \232\167\163\231\187\145AddBtn\228\186\139\228\187\182: %d, %s", AddBtnID, EventType)
      end
    end
    self.AddBtnBindMap[AddBtnID] = nil
    _SP.Logger.LogFormat("c_UMG_ClueBoard:UnbindSingleAddBtn - \232\167\163\231\187\145AddBtn: %d", AddBtnID)
  end
  local BindMap = self.GamepadAddBtnBindMap[AddBtnID]
  if BindMap then
    for EventType, BindID in pairs(BindMap) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCPPDelegate(BindID)
      end
    end
    self.GamepadAddBtnBindMap[AddBtnID] = nil
  end
end

function c_UMG_ClueBoard:UnbindAllAddBtns()
  for AddBtnID, BindMap in pairs(self.AddBtnBindMap) do
    if BindMap then
      for EventType, BindID in pairs(BindMap) do
        if BindID then
          _SP.DelegateEntry:UnRegisterCPPDelegate(BindID)
          _SP.Logger.LogFormat("c_UMG_ClueBoard:UnbindAllAddBtns - \232\167\163\231\187\145AddBtn\228\186\139\228\187\182: %d, %s", AddBtnID, EventType)
        end
      end
    end
  end
  self.AddBtnBindMap = {}
  for GamepadAddBtnID, BindMap in pairs(self.GamepadAddBtnBindMap) do
    if BindMap then
      for EventType, BindID in pairs(BindMap) do
        if BindID then
          _SP.DelegateEntry:UnRegisterCPPDelegate(BindID)
        end
      end
    end
  end
  self.GamepadAddBtnBindMap = {}
  self.AddBtnMap = {}
end

function c_UMG_ClueBoard:CloseAllAddBtns()
  _SP.Logger.LogFormat("c_UMG_ClueBoard:CloseAllAddBtns - \229\188\128\229\167\139\229\133\179\233\151\173\230\137\128\230\156\137AddBtn")
  for AddBtnID, AddBtnWidget in pairs(self.AddBtnMap) do
    if AddBtnWidget then
      AddBtnWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      _SP.Logger.LogFormat("c_UMG_ClueBoard:CloseAllAddBtns - \229\133\179\233\151\173AddBtn: %d", AddBtnID)
    end
  end
end

function c_UMG_ClueBoard:LoadCaseMainStageWidget(CaseID)
  local CaseCfg = self.CaseUISys:GetCaseUIConfig(CaseID)
  if not CaseCfg or not CaseCfg.CasePath then
    _SP.Logger.LogWarn("c_UMG_ClueBoard:LoadCaseMainStageWidget - \230\156\170\230\137\190\229\136\176\230\161\136\228\187\182\233\133\141\231\189\174\230\136\150CasePath,CaseID: %d", CaseID)
    return
  end
  local WidgetName = string.format("UMG_CaseMainStage_%d", CaseID)
  local ExistingController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if ExistingController then
    self:MountMainStageWidget(ExistingController)
    self.CaseMainStageWidget = ExistingController
    return
  end
  if not self.WidgetBP.Panel_Theatre then
    _SP.Logger.LogError("c_UMG_ClueBoard:LoadCaseMainStageWidget - WidgetBP.Panel_Theatre is nil")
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
  self.DynamicWidgetLoadHandles[WidgetName] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, WidgetList, WidgetName, self, function(_, HandleID, LoadedAssetList)
    self:OnCaseMainStageWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, CaseID)
  end)
end

function c_UMG_ClueBoard:OnCaseMainStageWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, CaseID)
  _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ParentSubModule:GetViewModel().ViewModelID, self, function()
    self:OnCaseMainStageWidgetCreated(WidgetList, CaseID)
  end)
end

function c_UMG_ClueBoard:OnCaseMainStageWidgetCreated(WidgetList, CaseID)
  local WidgetData = WidgetList[1]
  local WidgetName = WidgetData.WidgetName
  local MainStageController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if not MainStageController then
    _SP.Logger.LogError("c_UMG_ClueBoard:OnCaseMainStageWidgetCreated - \230\156\170\230\137\190\229\136\176\230\142\167\229\136\182\229\153\168 %s", WidgetName)
    return
  end
  MainStageController:SetCaseID(CaseID)
  self.CaseMainStageWidget = MainStageController
  self:MountMainStageWidget(MainStageController)
end

function c_UMG_ClueBoard:MountMainStageWidget(MainStageController)
  if not self.WidgetBP.Panel_Theatre then
    _SP.Logger.LogError("c_UMG_ClueBoard:MountMainStageWidget - WidgetBP.Panel_Theatre is nil")
    return
  end
  self.WidgetBP.Panel_Theatre:ClearChildren()
  _SP.UIUtil.AddFullChildToCanvas(MainStageController.WidgetBP, self.WidgetBP.Panel_Theatre)
  MainStageController.ViewModel:OpenWidget(MainStageController.WidgetName)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoard] MountMainStageWidget - \230\140\130\232\189\189\230\161\136\228\187\182UMG\229\136\176Panel_Theatre\228\184\139 %s", MainStageController.WidgetName)
end

function c_UMG_ClueBoard:OnUIAnimStateEnter()
  self.bInUIAnimState = true
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoard] OnUIAnimStateEnter - \232\191\155\229\133\165UI\229\138\168\231\148\187\231\138\182\230\128\129,\230\137\128\230\156\137OnClicked\229\176\134\228\184\141\229\147\141\229\186\148")
end

function c_UMG_ClueBoard:OnUIAnimStateExit()
  self.bInUIAnimState = false
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoard] OnUIAnimStateExit - \233\128\128\229\135\186UI\229\138\168\231\148\187\231\138\182\230\128\129,OnClicked\230\129\162\229\164\141\230\173\163\229\184\184\229\147\141\229\186\148")
end

function c_UMG_ClueBoard:TransformUnlockedClueNodes(bTransform)
  self.bConclusionTransform = bTransform
  local CaseData = self.CaseSys:GetCaseData(self.CaseID)
  local ConclusionList = CaseData:GetConclusionListByStage()
  local NodeList = {}
  local isMainCase = CaseData.CaseUICfg.ChapterID and 0 ~= CaseData.CaseUICfg.ChapterID
  for _, ConclusionID in ipairs(ConclusionList) do
    local NodeID = self.CaseUISys:GetNodeByConclusionID(ConclusionID)
    local WidgetBP = self.WidgetBP["Node_" .. NodeID]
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

return c_UMG_ClueBoard
