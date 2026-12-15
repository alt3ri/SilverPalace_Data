local c_UMG_ClueDragMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
c_UMG_ClueDragMain.AddBtnPanelState = {
  Normal = 0,
  Correct = 1,
  Error = 2
}

function c_UMG_ClueDragMain:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    AddBtnName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CluePanelState = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Panel_Stage_Visibilty1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClueListPanelState = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaticText_4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_0 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_7 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_9 = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CaseModule = _SP.ModuleManager.CurrentModule.SubModules.CaseModule
  self.CaseUIModule = _SP.ModuleManager.CurrentModule.SubModules.CaseUIModule
  self.CaseUISys = self.ParentSubModule.SubSystems.CaseUI
  self.CaseSys = self.CaseModule.SubSystems.Case
  self.ScenarioSys = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  self.BindID_ClueUnlock = self.CaseModule.Delegate_ClueUnlock:Register(self, self.OnClueUnlock)
  self.BindID_CluePutOnBoard = self.CaseModule.Delegate_CluePutOnBoard:Register(self, self.OnCluePutOnBoard)
  self.BindID_AddBtnSelected = self.ParentSubModule.Delegate_AddBtnSelected:Register(self, self.OnAddBtnClicked)
  self.BindID_CaseUIUpdate = self.ParentSubModule.CaseUIUpdate:Register(self, self.OnCaseUIUpdate)
  self.BindInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Clue.BP_OnEntryInitialized, self, self.OnSidebarEntryInitialized)
  self.BindInitFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Clue.BP_OnListInitFinished, self, self.OnSidebarEntryInitializedFinished)
  self.BindReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Clue.BP_OnEntryReleased, self, self.OnSidebarEntryReleased)
  self.BindScaleInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Scale.BP_OnEntryInitialized, self, self.OnScaleEntryInitialized)
  self.ClueDragBindIDList = {}
  self.ClueGamepadBtnBindIDList = {}
  self.CurrentAddBtnPanelState = self.AddBtnPanelState.Normal
  self.AddBtnPlacedCount = 0
  self.AddBtnTotalCount = 0
  self.bSidebarIsShow = false
  self.LastSidebarType = nil
  self.LastSidebarID = nil
  self.CurrentSidebarWidgetName = nil
  self.SelectedEntryWidget = nil
  self.AddBtnEntryWidgetMap = {}
  self.DragTimer = nil
  self.DragTimerClueID = nil
  self.DragTimerEntryWidget = nil
  self.DragTimerElapsed = 0
  self.DragTimerTarget = 0.5
  self.RecordedClueID = nil
  self.RecordedType = nil
  self.bInUIAnimState = false
  self.DragWidgetBindID = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(self.WidgetBP.DragWidget.OnDragWidgetDragEnter, self, self.OnDragWidgetDragEnter)
  self.DragWidgetBindID2 = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(self.WidgetBP.DragWidget.OnDragWidgetDragLeave, self, self.OnDragWidgetDragLeave)
  self.DragWidgetBindID3 = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(self.WidgetBP.DragWidget.OnDragWidgetDragDrop, self, self.OnDragWidgetDrop)
  self.BindID_UIAnimStateEnter = self.ParentSubModule.Delegate_UIAnimStateEnter:Register(self, self.OnUIAnimStateEnter)
  self.BindID_UIAnimStateExit = self.ParentSubModule.Delegate_UIAnimStateExit:Register(self, self.OnUIAnimStateExit)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.DynamicWidgetLoadHandles = {}
end

function c_UMG_ClueDragMain:UpdateAddBtnData(AddBtnID)
  local SelectedAddBtn = AddBtnID or self.CaseUISys:GetSelectedAddBtn()
  if not SelectedAddBtn then
    return
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  if not AddButtonTable or not AddButtonTable[SelectedAddBtn] then
    return
  end
  local AddBtnData = AddButtonTable[SelectedAddBtn]
  local PlacedCount, TotalCount = self.CaseUISys:GetAddBtnClueStatus()
  self.AddBtnPlacedCount = PlacedCount or 0
  self.AddBtnTotalCount = TotalCount or 0
end

function c_UMG_ClueDragMain:RefreshAddBtnPanel(State)
  if nil ~= State then
    self.CurrentAddBtnPanelState = State
  end
  local PanelState = self.CurrentAddBtnPanelState or self.AddBtnPanelState.Normal
  self:SetWidgetLuaBindingValue("CluePanelState", PanelState)
  local NameText = _SP.MultiLanguageManager:GetLanguageTransData(1101200011)
  if PanelState == self.AddBtnPanelState.Error then
    self:PlayAnimation("Error_Once")
    NameText = _SP.MultiLanguageManager:GetLanguageTransData(1101200013)
  elseif PanelState == self.AddBtnPanelState.Correct then
    NameText = _SP.MultiLanguageManager:GetLanguageTransData(1101200012)
  else
    NameText = _SP.MultiLanguageManager:GetLanguageTransData(1101200011)
  end
  local StatusText = string.format("%s (%d/%d)", NameText, self.AddBtnPlacedCount or 0, self.AddBtnTotalCount or 0)
  self:SetWidgetLuaBindingValue("AddBtnName", StatusText)
end

function c_UMG_ClueDragMain:OnUnInitialize()
  if self.BindID_ClueUnlock then
    self.CaseModule.Delegate_ClueUnlock:UnRegister(self.BindID_ClueUnlock)
  end
  if self.BindID_CluePutOnBoard then
    self.CaseModule.Delegate_CluePutOnBoard:UnRegister(self.BindID_CluePutOnBoard)
  end
  if self.BindID_AddBtnSelected then
    self.ParentSubModule.Delegate_AddBtnSelected:UnRegister(self.BindID_AddBtnSelected)
  end
  if self.BindID_CaseUIUpdate then
    self.ParentSubModule.CaseUIUpdate:UnRegister(self.BindID_CaseUIUpdate)
  end
  if self.BindInitialized then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitialized)
  end
  if self.BindInitFinished then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitFinished)
  end
  if self.BindReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindReleased)
  end
  if self.BindScaleInitialized then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindScaleInitialized)
  end
  if self.DragWidgetBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.DragWidgetBindID)
  end
  if self.DragWidgetBindID2 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.DragWidgetBindID2)
  end
  if self.DragWidgetBindID3 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.DragWidgetBindID3)
  end
  if self.BindID_UIAnimStateEnter then
    self.ParentSubModule.Delegate_UIAnimStateEnter:UnRegister(self.BindID_UIAnimStateEnter)
    self.BindID_UIAnimStateEnter = nil
  end
  if self.BindID_UIAnimStateExit then
    self.ParentSubModule.Delegate_UIAnimStateExit:UnRegister(self.BindID_UIAnimStateExit)
    self.BindID_UIAnimStateExit = nil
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
end

function c_UMG_ClueDragMain:OnShow()
  self.BindID_OpenBoardSidebar = self.ParentSubModule.Delegate_OpenBoardSidebar:Register(self, self.OpenSidebar)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:UpdateAddBtnData(nil)
  self:RefreshUI()
  self:RefreshClueList()
  self:ShowStaticText()
  self:AddOperation()
end

function c_UMG_ClueDragMain:OnHidden()
  self:ClearSidebarBind()
  if self.BindID_OpenBoardSidebar then
    self.ParentSubModule.Delegate_OpenBoardSidebar:UnRegister(self.BindID_OpenBoardSidebar)
    self.BindID_OpenBoardSidebar = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self:RemoveOperation()
end

function c_UMG_ClueDragMain:RefreshUI()
  self:PlayAnimation("Normal_Loop", 0, 0, 0, 1, false)
  self:PlayAnimation("Correct_Loop", 0, 0, 0, 1, false)
  self:InitAddBtnList()
  self:RefreshAddBtnPanel(self.AddBtnPanelState.Normal)
end

function c_UMG_ClueDragMain:Btn_Right_OnButtonClicked()
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:Btn_Right_OnButtonClicked - \229\136\135\230\141\162\229\136\176\228\184\139\228\184\128\228\184\170AddBtn")
  self:SwitchToNextAddBtn()
end

function c_UMG_ClueDragMain:Btn_Left_OnButtonClicked()
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:Btn_Left_OnButtonClicked - \229\136\135\230\141\162\229\136\176\228\184\138\228\184\128\228\184\170AddBtn")
  self:SwitchToPreviousAddBtn()
end

function c_UMG_ClueDragMain:Btn_Close_OnButtonClicked()
  if self.bInUIAnimState then
    return
  end
  if self.bSidebarIsShow then
    self:CloseSidebar()
  end
  self.ParentSubModule.Delegate_ToUIopState:Broadcast()
end

function c_UMG_ClueDragMain:Btn_Close_OnButtonHovered()
end

function c_UMG_ClueDragMain:ClearCaseListSelect()
  for i, v in ipairs(self.CaseList) do
    local EntryWidget = self.WidgetBP.UniFallView_CaseList:GetEntryWidgetFromItem(i - 1)
    if EntryWidget then
      EntryWidget.Select_State:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_ClueDragMain:RefreshClueList()
  local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
  local ClueList = self.CaseUISys:GetOnHandClueList(CurrentCaseID)
  table.sort(ClueList, function(a, b)
    return a.ClueID < b.ClueID
  end)
  self.ClueList = ClueList
  self:ClearSidebarBind()
  self.WidgetBP.List_Clue:BP_SetListItems(#ClueList)
  self.WidgetBP.List_Clue:PlayAnimationAndAudioByOrder(0.1, 14324)
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if #ClueList > 0 then
    self:SetWidgetLuaBindingValue("ClueListPanelState", 0)
  else
    self:SetWidgetLuaBindingValue("ClueListPanelState", 1)
  end
end

function c_UMG_ClueDragMain:ClearSidebarBind()
  for i, v in ipairs(self.ClueDragBindIDList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.ClueDragBindIDList = {}
  for key, value in pairs(self.ClueGamepadBtnBindIDList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(value.OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(value.OnHovered)
  end
  self.ClueGamepadBtnBindIDList = {}
end

function c_UMG_ClueDragMain:OnSidebarEntryInitialized(DelegateID, EntryID, EntryWidget)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnSidebarEntryInitialized - \228\190\167\232\190\185\230\160\143Entry\229\136\157\229\167\139\229\140\150 %d", EntryID)
  local index = EntryID + 1
  local ClueID = self.ClueList[index].ClueID
  local IconPath = self.CaseUISys:GetClueCardImagePath(ClueID)
  local ClueConfig = self.CaseUISys.ClueCfgMap[ClueID]
  EntryWidget.Switcher_Clue:SetActiveWidgetIndex(0)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadImage, EntryWidget, "Img_Clue", "BigWorld")
  EntryWidget.Txt_Clue:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ClueConfig.CardNameID))
  self.ClueDragBindIDList[#self.ClueDragBindIDList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetMouseButtonDown, self, self.OnDragWidgetMouseDown, EntryWidget, ClueID)
  self.ClueDragBindIDList[#self.ClueDragBindIDList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetMouseButtonUp, self, self.OnDragWidgetMouseUp, EntryWidget, ClueID)
  self.ClueDragBindIDList[#self.ClueDragBindIDList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetDragDetected, self, self.OnDragWidgetDragDetected, EntryWidget, ClueID)
  self.ClueDragBindIDList[#self.ClueDragBindIDList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetDragDrop, self, self.OnDragWidgetDragCancelled)
  self.ClueDragBindIDList[#self.ClueDragBindIDList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetDragCancelled, self, self.OnDragWidgetDragCancelled)
  self.ClueDragBindIDList[#self.ClueDragBindIDList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetMouseButtonEnter, self, self.OnClueDragHovered, EntryWidget, ClueID)
  self.ClueDragBindIDList[#self.ClueDragBindIDList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragEvent(EntryWidget.DragWidget_Clue.OnDragWidgetMouseButtonLeave, self, self.OnClueDragUnHovered, EntryWidget, ClueID)
  if self.ClueGamepadBtnBindIDList[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ClueGamepadBtnBindIDList[index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ClueGamepadBtnBindIDList[index].OnHovered)
  end
  self.ClueGamepadBtnBindIDList[index] = {}
end

function c_UMG_ClueDragMain:OnSidebarEntryInitializedFinished()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_ClueDragMain:OnSidebarEntryReleased(DelegateID, EntryID, EntryWidget)
  local index = EntryID + 1
  if self.ClueGamepadBtnBindIDList[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ClueGamepadBtnBindIDList[index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ClueGamepadBtnBindIDList[index].OnHovered)
  end
  self.ClueGamepadBtnBindIDList[index] = nil
end

function c_UMG_ClueDragMain:OnScaleEntryInitialized(DelegateID, EntryID, EntryWidget)
  local index = EntryID + 1
  local CurrentAddBtnList = self.CaseUISys:GetCurrentAddBtnList()
  if not CurrentAddBtnList or not CurrentAddBtnList[index] then
    _SP.Logger.LogWarn("c_UMG_ClueDragMain:OnScaleEntryInitialized - \230\156\170\230\137\190\229\136\176AddBtn\230\149\176\230\141\174\239\188\140\231\180\162\229\188\149: %d", index)
    return
  end
  local AddBtnID = CurrentAddBtnList[index]
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  if not AddButtonTable or not AddButtonTable[AddBtnID] then
    _SP.Logger.LogCfgError("C_CaseConclusionAddButton", nil, nil, "c_UMG_ClueDragMain:OnScaleEntryInitialized - \230\156\170\230\137\190\229\136\176AddBtn\233\133\141\231\189\174\239\188\140AddBtnID: %d", AddBtnID)
    return
  end
  local AddBtnData = AddButtonTable[AddBtnID]
  local NameID = AddBtnData.NameID
  local NameText = _SP.MultiLanguageManager:GetLanguageTransData(NameID)
  EntryWidget.Txt_Right:SetText(NameText)
  self.AddBtnEntryWidgetMap[AddBtnID] = EntryWidget
  local SelectedAddBtn = self.CaseUISys:GetSelectedAddBtn()
  if SelectedAddBtn == AddBtnID then
    self.SelectedEntryWidget = EntryWidget
    if EntryWidget.Select then
      EntryWidget:PlayAnimation(EntryWidget.Select)
      EntryWidget.Txt_Right:SetRenderOpacity(1)
    end
  elseif EntryWidget.Select then
    EntryWidget:PlayAnimation(EntryWidget.Select, 0, 1, 1)
    EntryWidget.Txt_Right:SetRenderOpacity(0.7)
  end
  if EntryWidget.Btn_AddBtn then
    self.ClueDragBindIDList[#self.ClueDragBindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Btn_AddBtn.OnClicked, self, self.OnAddBtnSelected, AddBtnID)
  end
end

function c_UMG_ClueDragMain:OnAddBtnSelected(DelegateID, AddBtnID)
  self.ParentSubModule.Delegate_AddBtnSelected:Broadcast(AddBtnID)
end

function c_UMG_ClueDragMain:OnAddBtnClicked(AddBtnID)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnAddBtnClicked - AddBtn\232\162\171\231\130\185\229\135\187: %d", AddBtnID)
  local CurrentSelectedAddBtn = self.CaseUISys:GetSelectedAddBtn()
  if CurrentSelectedAddBtn ~= AddBtnID then
    _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnAddBtnClicked - \233\128\137\228\184\173AddBtn: %d", AddBtnID)
    if self.SelectedEntryWidget and self.SelectedEntryWidget.Select then
      self.SelectedEntryWidget:PlayAnimation(self.SelectedEntryWidget.Select, 0, 1, 1)
      self.SelectedEntryWidget.Txt_Right:SetRenderOpacity(0.7)
    end
    self.CaseUISys:SetSelectedAddBtn(AddBtnID)
    local EntryWidget = self.AddBtnEntryWidgetMap[AddBtnID]
    self:ScrollToAddBtn(AddBtnID)
    if EntryWidget then
      self.SelectedEntryWidget = EntryWidget
      EntryWidget:PlayAnimation(EntryWidget.Select)
      EntryWidget.Txt_Right:SetRenderOpacity(1)
    end
  end
  self:UpdateAddBtnData(AddBtnID)
  self:RefreshAddBtnPanel(self.AddBtnPanelState.Normal)
  local AddBtnNum = #self.CaseUISys:GetCurrentAddBtnList()
  if AddBtnNum > 1 then
    self.WidgetBP.Panel_Scale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Panel_Scale:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueDragMain:ScrollToAddBtn(AddBtnID)
  local CurrentAddBtnList = self.CaseUISys:GetCurrentAddBtnList()
  if not CurrentAddBtnList then
    _SP.Logger.LogWarn("c_UMG_ClueDragMain:ScrollToAddBtn - \230\156\170\230\137\190\229\136\176AddBtn\229\136\151\232\161\168")
    return
  end
  for index, btnID in ipairs(CurrentAddBtnList) do
    if btnID == AddBtnID then
      local ListIndex = index - 1
      _SP.Logger.LogFormat("c_UMG_ClueDragMain:ScrollToAddBtn - \230\187\154\229\138\168\229\136\176AddBtn %d\239\188\140\231\180\162\229\188\149: %d", AddBtnID, ListIndex)
      self.WidgetBP.List_Scale:BP_ScrollItemIntoView(ListIndex)
      return
    end
  end
  _SP.Logger.LogWarn("c_UMG_ClueDragMain:ScrollToAddBtn - \230\156\170\230\137\190\229\136\176AddBtn %d", AddBtnID)
end

function c_UMG_ClueDragMain:SwitchToNextAddBtn()
  local CurrentAddBtnList = self.CaseUISys:GetCurrentAddBtnList()
  if not CurrentAddBtnList or 0 == #CurrentAddBtnList then
    _SP.Logger.LogWarn("c_UMG_ClueDragMain:SwitchToNextAddBtn - \230\178\161\230\156\137\229\143\175\229\136\135\230\141\162\231\154\132AddBtn")
    return
  end
  local CurrentSelectedAddBtn = self.CaseUISys:GetSelectedAddBtn()
  local CurrentIndex = 1
  if CurrentSelectedAddBtn then
    for index, btnID in ipairs(CurrentAddBtnList) do
      if btnID == CurrentSelectedAddBtn then
        CurrentIndex = index
        break
      end
    end
  end
  local NextIndex = CurrentIndex + 1
  if NextIndex > #CurrentAddBtnList then
    NextIndex = 1
  end
  local NextAddBtnID = CurrentAddBtnList[NextIndex]
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:SwitchToNextAddBtn - \228\187\142\231\180\162\229\188\149 %d \229\136\135\230\141\162\229\136\176\231\180\162\229\188\149 %d\239\188\140AddBtnID: %d", CurrentIndex, NextIndex, NextAddBtnID)
  self:OnAddBtnSelected(nil, NextAddBtnID)
end

function c_UMG_ClueDragMain:SwitchToPreviousAddBtn()
  local CurrentAddBtnList = self.CaseUISys:GetCurrentAddBtnList()
  if not CurrentAddBtnList or 0 == #CurrentAddBtnList then
    _SP.Logger.LogWarn("c_UMG_ClueDragMain:SwitchToPreviousAddBtn - \230\178\161\230\156\137\229\143\175\229\136\135\230\141\162\231\154\132AddBtn")
    return
  end
  local CurrentSelectedAddBtn = self.CaseUISys:GetSelectedAddBtn()
  local CurrentIndex = 1
  if CurrentSelectedAddBtn then
    for index, btnID in ipairs(CurrentAddBtnList) do
      if btnID == CurrentSelectedAddBtn then
        CurrentIndex = index
        break
      end
    end
  end
  local PreviousIndex = CurrentIndex - 1
  if PreviousIndex < 1 then
    PreviousIndex = #CurrentAddBtnList
  end
  local PreviousAddBtnID = CurrentAddBtnList[PreviousIndex]
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:SwitchToPreviousAddBtn - \228\187\142\231\180\162\229\188\149 %d \229\136\135\230\141\162\229\136\176\231\180\162\229\188\149 %d\239\188\140AddBtnID: %d", CurrentIndex, PreviousIndex, PreviousAddBtnID)
  self:OnAddBtnSelected(nil, PreviousAddBtnID)
end

function c_UMG_ClueDragMain:OnCaseUIUpdate(DeltaTime)
  if self.DragTimer then
    self.DragTimerElapsed = self.DragTimerElapsed + DeltaTime
    if self.DragTimerElapsed >= self.DragTimerTarget then
      self.DragTimerEntryWidget.DragWidget_Clue:TriggerCursorMove(-5.1, 0)
      self.DragTimer = nil
      self.DragTimerClueID = nil
      self.DragTimerEntryWidget = nil
      self.DragTimerElapsed = 0
    end
  end
end

function c_UMG_ClueDragMain:StartDrag(EntryWidget, ClueID)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:StartDrag - ClueID: %d", ClueID)
  if self.RecordedClueID and self.RecordedType then
    self:OpenSidebar(self.RecordedClueID, self.RecordedType)
  end
  local DropBP = EntryWidget.DragWidget_Clue:CreateDragOperation()
  local DragData = {
    ClueID = ClueID,
    DropBP = DropBP,
    EntryWidget = EntryWidget
  }
  local IconPath = self.CaseUISys:GetClueCardImagePath(ClueID)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadImage, DropBP, "Img_Clue", "BigWorld")
  self.CaseUISys:SetCurClueDragData(DragData)
  DropBP:PlayAnimation(DropBP.Panel_In)
  DropBP:PlayAnimation(DropBP.Correct_Loop, 0, 0, 0, 1, false)
  self:SwitchClueDragState(EntryWidget, true)
end

function c_UMG_ClueDragMain:OnDragWidgetMouseDown(DelegateID, MouseEvent, EntryWidget, ClueID)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnDragWidgetMouseDown - ClueID: %d", ClueID)
  self.RecordedClueID = ClueID
  self.RecordedType = self.ParentSubModule.SubModuleConfig.DetailsType.Clue
  if self.DragTimer then
    self.DragTimer = nil
    self.DragTimerClueID = nil
    self.DragTimerEntryWidget = nil
    self.DragTimerElapsed = 0
  end
  self.DragTimer = true
  self.DragTimerClueID = ClueID
  self.DragTimerEntryWidget = EntryWidget
  self.DragTimerElapsed = 0
end

function c_UMG_ClueDragMain:OnDragWidgetMouseUp(DelegateID, MouseEvent, EntryWidget, ClueID)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnDragWidgetMouseUp - ClueID: %d", ClueID)
  if self.RecordedClueID and self.RecordedType then
    self:OpenSidebar(self.RecordedClueID, self.RecordedType)
  end
  if self.DragTimer then
    self.DragTimer = nil
    self.DragTimerClueID = nil
    self.DragTimerEntryWidget = nil
    self.DragTimerElapsed = 0
  end
  local DragData = self.CaseUISys:GetCurClueDragData()
  if DragData then
    self.CaseUISys:SetCurClueDragData(nil)
    self:SwitchClueDragState(DragData.EntryWidget, false)
  end
end

function c_UMG_ClueDragMain:OnDragWidgetDragDetected(DelegateID, MouseEvent, EntryWidget, ClueID)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnDragWidgetDragDetected")
  local Delta = UE.UKismetInputLibrary.PointerEvent_GetCursorDelta(MouseEvent)
  local CanDrag = Delta.X < 0 and (0 == Delta.Y or math.abs(Delta.X / Delta.Y) >= 1)
  if self.DragTimer then
    self.DragTimer = nil
    self.DragTimerClueID = nil
    self.DragTimerEntryWidget = nil
    self.DragTimerElapsed = 0
  end
  if not CanDrag then
    self:ClearRecordedClueIDAndType()
    return
  end
  self:StartDrag(EntryWidget, ClueID)
end

function c_UMG_ClueDragMain:OnDragWidgetDragCancelled(DelegateID, MouseEvent)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnDragWidgetDragCancelled")
  local DragData = self.CaseUISys:GetCurClueDragData()
  if DragData then
    self.CaseUISys:SetCurClueDragData(nil)
    self:SwitchClueDragState(DragData.EntryWidget, false)
  end
end

function c_UMG_ClueDragMain:SwitchClueDragState(EntryWidget, bIsDrag)
  if bIsDrag then
    EntryWidget.Switcher_Clue:SetActiveWidgetIndex(1)
  else
    EntryWidget.Switcher_Clue:SetActiveWidgetIndex(0)
  end
end

function c_UMG_ClueDragMain:OnClueDragOver(ClueID)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnClueDragOver, ClueID = %d", ClueID)
  local DragData = self.CaseUISys:GetCurClueDragData()
  self.CaseUISys:SetCurClueDragData(nil)
  self:SwitchClueDragState(DragData.EntryWidget, false)
end

function c_UMG_ClueDragMain:OnDragWidgetDragEnter(DelegateID, MouseEvent)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnDragWidgetDragEnter - \231\186\191\231\180\162\230\139\150\230\139\189\232\191\155\229\133\165\231\155\174\230\160\135\229\140\186\229\159\159")
  local DragData = self.ParentSubModule.SubSystems.CaseUI:GetCurClueDragData()
  if not DragData then
    _SP.Logger.LogWarn("c_UMG_ClueDragMain:OnDragWidgetDragEnter - \230\156\170\230\137\190\229\136\176\230\139\150\230\139\189\230\149\176\230\141\174")
    return
  end
  local ClueID = DragData.ClueID
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnDragWidgetDragEnter - \230\139\150\230\139\189\231\186\191\231\180\162ID: %d", ClueID)
  local bIsClueRequired = self.CaseUISys:IsClueRequired(ClueID)
  if bIsClueRequired then
    self:RefreshAddBtnPanel(self.AddBtnPanelState.Correct)
  else
    self:RefreshAddBtnPanel(self.AddBtnPanelState.Error)
  end
end

function c_UMG_ClueDragMain:OnDragWidgetDragLeave(DelegateID, MouseEvent)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnDragWidgetDragLeave - \231\186\191\231\180\162\230\139\150\230\139\189\231\166\187\229\188\128\231\155\174\230\160\135\229\140\186\229\159\159")
  self:RefreshAddBtnPanel(self.AddBtnPanelState.Normal)
end

function c_UMG_ClueDragMain:OnDragWidgetDrop(DelegateID, MouseEvent)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnDragWidgetDrop - \231\186\191\231\180\162\230\139\150\230\139\189\229\136\176\231\155\174\230\160\135\229\140\186\229\159\159")
  local DragData = self.CaseUISys:GetCurClueDragData()
  if not DragData then
    _SP.Logger.LogWarn("c_UMG_ClueDragMain:OnDragWidgetDrop - \230\156\170\230\137\190\229\136\176\230\139\150\230\139\189\230\149\176\230\141\174")
    return
  end
  local ClueID = DragData.ClueID
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnDragWidgetDrop - \230\139\150\230\139\189\231\186\191\231\180\162ID: %d", ClueID)
  local bIsClueRequired = self.CaseUISys:IsClueRequired(ClueID)
  if not bIsClueRequired then
    self:RefreshAddBtnPanel(self.AddBtnPanelState.Normal)
    self.CaseUISys:SetCurClueDragData(nil)
    self:SwitchClueDragState(DragData.EntryWidget, false)
    return
  end
  self:CloseSidebar()
  self.CaseSys:ReqPutClueOnBoard(ClueID, 0)
end

function c_UMG_ClueDragMain:OnClueDragHovered(DelegateID, MouseEvent, EntryWidget, ClueID)
  EntryWidget:PlayAnimation(EntryWidget.Hover)
end

function c_UMG_ClueDragMain:OnClueDragUnHovered(DelegateID, MouseEvent, EntryWidget, ClueID)
  EntryWidget:PlayAnimationReverse(EntryWidget.Hover)
end

function c_UMG_ClueDragMain:OnButtonGamepadClicked(DelegateID, index)
  local ClueID = self.ClueList[index].ClueID
  local bIsClueRequired = self.CaseUISys:IsClueRequired(ClueID)
  if bIsClueRequired then
    self.ParentSubModule:OnGuideAction("Clue_Step5")
    self:RefreshAddBtnPanel(self.AddBtnPanelState.Correct)
    self:CloseSidebar()
    self.CaseSys:ReqPutClueOnBoard(ClueID, 0)
  else
    self:RefreshAddBtnPanel(self.AddBtnPanelState.Error)
  end
end

function c_UMG_ClueDragMain:OnButtonGamepadHovered(DelegateID, index)
  local ClueID = self.ClueList[index].ClueID
  self:OpenSidebar(ClueID, self.ParentSubModule.SubModuleConfig.DetailsType.Clue)
  self:RefreshAddBtnPanel(self.AddBtnPanelState.Normal)
end

function c_UMG_ClueDragMain:OnCluePutOnBoard(CaseID, ClueID)
  _SP.Logger.LogFormat("c_UMG_ClueBoardMain:OnCluePutOnBoard, ClueID = %d", ClueID)
  self:RefreshAddBtnPanel(self.AddBtnPanelState.Normal)
  self.CaseUISys:RefreshSystemAddBtnData(CaseID)
  self:RefreshClueList()
  local ClueCfg = self.CaseUISys.ClueCfgMap[ClueID]
  if not ClueCfg then
    return
  end
  if ClueCfg.ScenarioID then
    local PlayerParams = self.ScenarioSys:GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = {
      ClueCfg.ScenarioID
    }
    PlayerParams.PlayReason = "ClueDragMain:OnCluePutOnBoard"
    self.ScenarioSys:ControllerPlay(PlayerParams)
  end
  self:UpdateAddBtnData(nil)
  self:RefreshAddBtnPanel(self.AddBtnPanelState.Normal)
end

function c_UMG_ClueDragMain:OnClueUnlock(CaseID, ClueID)
  _SP.Logger.LogFormat("c_UMG_ClueBoardMain:OnClueUnlock, CaseID = %d, ClueID = %d", CaseID, ClueID)
  self:RefreshClueList()
end

function c_UMG_ClueDragMain:OnLoadImage(ImageObject, WidgetBP, ImageName)
  local ImageWidget = WidgetBP[ImageName]
  if ImageWidget then
    ImageWidget:SetBrushFromTexture(ImageObject, false)
  else
    _SP.Logger.LogWarn("c_UMG_ClueDragMain:OnLoadImage - \230\156\170\230\137\190\229\136\176\229\155\190\231\137\135\230\142\167\228\187\182: " .. ImageName)
  end
end

function c_UMG_ClueDragMain:OnLoadTexture(ImageObject, ImgWidget, ImgWidgetIconName)
  local ShowImage = ImgWidget[ImgWidgetIconName]
  local imageMaterial = ShowImage:GetDynamicMaterial()
  if imageMaterial then
    imageMaterial:SetTextureParameterValue("BaseTexture", ImageObject)
  end
end

function c_UMG_ClueDragMain:ClearRecordedClueIDAndType()
  self.RecordedClueID = nil
  self.RecordedType = nil
end

function c_UMG_ClueDragMain:OpenSidebar(ID, Type)
  self:ClearRecordedClueIDAndType()
  self.bSidebarIsShow = true
  self:SetWidgetLuaBindingValue("Panel_Stage_Visibilty1", UE.ESlateVisibility.SelfHitTestInvisible)
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if PopupBG then
    PopupBG:StopAnimation(PopupBG._Out)
    PopupBG:PlayAnimation(PopupBG._In)
  end
  local PanelData = self.ParentSubModule.SubModuleConfig.DetailsTypeToPanelData[Type]
  if not PanelData then
    _SP.Logger.LogError("c_UMG_ClueDragMain:OpenSidebar - \230\156\170\230\137\190\229\136\176\231\177\187\229\158\139 %d \229\175\185\229\186\148\231\154\132\233\157\162\230\157\191\230\149\176\230\141\174", Type)
    return
  end
  local WidgetName = PanelData.WidgetName
  local ExistingController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if self.LastSidebarType == Type and ExistingController then
    self:MountSidebarWidget(ExistingController)
    self:UpdateSidebarData(ExistingController, ID, Type)
    self.ViewModel:OpenWidget(WidgetName)
    self.CurrentSidebarWidgetName = WidgetName
    return
  end
  if ExistingController then
    self:ClearSidebarWidget()
    self:MountSidebarWidget(ExistingController)
    self:UpdateSidebarData(ExistingController, ID, Type)
    self.ViewModel:OpenWidget(WidgetName)
    self.LastSidebarType = Type
    self.LastSidebarID = ID
    self.CurrentSidebarWidgetName = WidgetName
    return
  end
  local WidgetList = {PanelData}
  self.DynamicWidgetLoadHandles[WidgetName] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, WidgetList, WidgetName, self, function(_, HandleID, LoadedAssetList)
    self:OnSidebarWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, ID, Type)
  end)
end

function c_UMG_ClueDragMain:ClearSidebarWidget()
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if PopupBG and PopupBG.NameSlot_Content then
    if self.CurrentSidebarWidgetName then
      self.ViewModel:CloseWidget(self.CurrentSidebarWidgetName)
      self.CurrentSidebarWidgetName = nil
    end
    PopupBG.NameSlot_Content:ClearChildren()
  end
end

function c_UMG_ClueDragMain:MountSidebarWidget(Controller)
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if PopupBG and PopupBG.NameSlot_Content then
    PopupBG.NameSlot_Content:AddChild(Controller.WidgetBP)
  else
    _SP.Logger.LogError("c_UMG_ClueDragMain:MountSidebarWidget - \230\156\170\230\137\190\229\136\176UMG_CluBoard_Popup_BG.NameSlot_Content")
  end
end

function c_UMG_ClueDragMain:UpdateSidebarData(Controller, ID, Type)
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if Type == self.ParentSubModule.SubModuleConfig.DetailsType.Clue then
    PopupBG.Txt_Clue:SetText("CLUE")
    local ClueCfg = self.CaseUISys.ClueCfgMap[ID]
    self.IconLoader:LoadIcon(ClueCfg.CardImagePath, self, self.OnLoadTexture, PopupBG, "Img_Clue_Icon_1", "ClueBoardMain")
    PopupBG.Switcher_Clue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    PopupBG.Switcher_Clue:SetActiveWidgetIndex(1)
    if Controller.SetClueID then
      Controller:SetClueID(ID)
    end
  elseif Type == self.ParentSubModule.SubModuleConfig.DetailsType.Conclusion then
    PopupBG.Switcher_Clue:SetVisibility(UE.ESlateVisibility.Collapsed)
    PopupBG.Txt_Clue:SetText("CONCLUSION")
    if Controller.SetConclusionID then
      Controller:SetConclusionID(ID)
    end
  elseif Type == self.ParentSubModule.SubModuleConfig.DetailsType.Story then
    local CaseID = self.CaseUISys:GetCurrentCaseID()
    local CaseCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CaseID)
    self.IconLoader:LoadIcon(CaseCfg.CaseListIcon, self, self.OnLoadTexture, PopupBG, "Img_Clue_Icon", "ClueBoardMain")
    PopupBG.Switcher_Clue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    PopupBG.Switcher_Clue:SetActiveWidgetIndex(0)
    PopupBG.Txt_Clue:SetText("STORY")
  end
end

function c_UMG_ClueDragMain:OnSidebarWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, ID, Type)
  _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ParentSubModule:GetViewModel().ViewModelID, self, function()
    self:OnSidebarWidgetCreated(WidgetList, ID, Type)
  end)
end

function c_UMG_ClueDragMain:OnSidebarWidgetCreated(WidgetList, ID, Type)
  local PanelData = WidgetList[1]
  local WidgetName = PanelData.WidgetName
  local Controller = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if not Controller then
    _SP.Logger.LogError("c_UMG_ClueDragMain:OnSidebarWidgetCreated - \230\156\170\230\137\190\229\136\176\230\142\167\229\136\182\229\153\168 %s", WidgetName)
    return
  end
  self:ClearSidebarWidget()
  self:MountSidebarWidget(Controller)
  self.ViewModel:OpenWidget(WidgetName)
  self:UpdateSidebarData(Controller, ID, Type)
  self.LastSidebarType = Type
  self.LastSidebarID = ID
  self.CurrentSidebarWidgetName = WidgetName
end

function c_UMG_ClueDragMain:CloseSidebar()
  self.bSidebarIsShow = false
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if PopupBG then
    PopupBG:StopAnimation(PopupBG._In)
    PopupBG:PlayAnimation(PopupBG._Out)
  end
  if self.CurrentSidebarWidgetName then
    self.ViewModel:CloseWidget(self.CurrentSidebarWidgetName)
    self.CurrentSidebarWidgetName = nil
  end
end

function c_UMG_ClueDragMain:InitAddBtnList()
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:InitAddBtnList - \229\188\128\229\167\139\229\136\157\229\167\139\229\140\150AddBtn\229\136\151\232\161\168")
  self.AddBtnEntryWidgetMap = {}
  self.SelectedEntryWidget = nil
  local CurrentAddBtnList = self.CaseUISys:GetCurrentAddBtnList()
  if not CurrentAddBtnList or 0 == #CurrentAddBtnList then
    _SP.Logger.LogWarn("c_UMG_ClueDragMain:InitAddBtnList - \230\178\161\230\156\137\229\143\175\230\152\190\231\164\186\231\154\132AddBtn")
    self.CaseUISys:RefreshSystemAddBtnData(self.CaseUISys:GetCurrentCaseID())
    local CaseObj = self.CaseSys:GetCaseData(self.CaseUISys:GetCurrentCaseID())
    local AddBtnNodeMap = self.CaseUISys:RefreshAddBtn(CaseObj)
    CurrentAddBtnList = {}
    for AddBtnID, _ in pairs(AddBtnNodeMap) do
      CurrentAddBtnList[#CurrentAddBtnList + 1] = AddBtnID
    end
    self.CaseUISys:SetCurrentAddBtnList(CurrentAddBtnList)
  end
  self.WidgetBP.List_Scale:BP_SetListItems(#CurrentAddBtnList)
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:InitAddBtnList - \229\136\157\229\167\139\229\140\150\228\186\134 %d \228\184\170AddBtn", #CurrentAddBtnList)
  local SelectedAddBtn = self.CaseUISys:GetSelectedAddBtn()
  if SelectedAddBtn then
    self:ScrollToAddBtn(SelectedAddBtn)
  end
end

function c_UMG_ClueDragMain:ShowStaticText()
  self:SetWidgetLuaBindingLocalizedText("StaticText_4", 1101200004)
  self:SetWidgetLuaBindingLocalizedText("StaticText_5", 1101200005)
  self:SetWidgetLuaBindingLocalizedText("StaticText_6", 1101200006)
  self:SetWidgetLuaBindingLocalizedText("StaticText_7", 1101200002)
  self:SetWidgetLuaBindingLocalizedText("StaticText_9", 1101200015)
end

function c_UMG_ClueDragMain:OnUIAnimStateEnter()
  self.bInUIAnimState = true
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnUIAnimStateEnter - \232\191\155\229\133\165UI\229\138\168\231\148\187\231\138\182\230\128\129\239\188\140\229\133\179\233\151\173\230\140\137\233\146\174\229\176\134\228\184\141\229\147\141\229\186\148")
end

function c_UMG_ClueDragMain:OnUIAnimStateExit()
  self.bInUIAnimState = false
  _SP.Logger.LogFormat("c_UMG_ClueDragMain:OnUIAnimStateExit - \233\128\128\229\135\186UI\229\138\168\231\148\187\231\138\182\230\128\129\239\188\140\229\133\179\233\151\173\230\140\137\233\146\174\230\129\162\229\164\141\230\173\163\229\184\184\229\147\141\229\186\148")
end

function c_UMG_ClueDragMain:OnExitKeyExecute()
  self:Btn_Close_OnButtonClicked()
end

function c_UMG_ClueDragMain:AddOperation()
end

function c_UMG_ClueDragMain:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1101200022},
    {DescID = 1080100011}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_ClueDragMain:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_ClueDragMain:OnInputDeviceChanged(deviceType)
  if 2 == deviceType then
    _SP.UIManager:ResetCurrentNavigationView(true)
    self.WidgetBP.List_Clue:ScrollToTop()
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Clue, 0)
  end
end

function c_UMG_ClueDragMain:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
      self:SwitchToPreviousAddBtn()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
      self:SwitchToNextAddBtn()
      return true
    end
  end
  return false
end

return c_UMG_ClueDragMain
