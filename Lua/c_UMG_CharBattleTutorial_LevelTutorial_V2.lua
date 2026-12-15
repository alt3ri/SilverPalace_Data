local c_UMG_CharBattleTutorial_LevelTutorial_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CharTutorialController = _SP.MakeClass("Module/CommonSubModule/SubModule_DetectiveGuideCharacterTutorial/ChildWidget/cw_CharTutorialUI_CharInfo")
local TabController = _SP.MakeClass("Module/CommonSubModule/SubModule_DetectiveGuideCharacterTutorial/ChildWidget/cw_CharTutorialUI_Tab")
local BasicTrainingWidgetName = "UMG_BattleTutorialInfo_LevelTutorial"

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.CharTutorialSystem = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideCharacterTutorial")
  self.CharTutorialUIDataSystem = self.ParentSubModule:GetSubModuleSystem("CharTutorialUIData")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.PopupSystem = self.PopupModule:GetSubModuleSystem("PopupSystem")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CharTutorialInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Right.BP_OnEntryInitialized, self, self.OnCharTutorialInitialized)
  self.CharTutorialReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Right.BP_OnEntryReleased, self, self.OnCharTutorialReleased)
  self.InitDataFinishChangedHandle = self.CharTutorialSystem:Bind_Delegate_InitDataFinish(self, self.InitDataFinishCallBack)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.DungeonIDList = {}
  self.CharTutorialChildCtrls = {}
  self.TabChildCtrls = {}
  self.TabIdList = {}
  self.CurrentTabID = nil
  self.CurrentTabIndex = 1
  self.bBasicTrainingShown = false
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnUnInitialize()
  if self.CharTutorialInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharTutorialInitHandle)
    self.CharTutorialInitHandle = nil
  end
  if self.CharTutorialReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharTutorialReleaseHandle)
    self.CharTutorialReleaseHandle = nil
  end
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
  if self.TabReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabReleaseHandle)
    self.TabReleaseHandle = nil
  end
  if self.TabInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabInitFinishedHandle)
    self.TabInitFinishedHandle = nil
  end
  if self.InitDataFinishChangedHandle then
    self.CharTutorialSystem:UnBind_Delegate_InitDataFinish(self.InitDataFinishChangedHandle)
    self.InitDataFinishChangedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for i, ChildCtrl in pairs(self.CharTutorialChildCtrls) do
    ChildCtrl:UnLoadWidget()
  end
  self.CharTutorialChildCtrls = {}
  self:ReleaseTabChildCtrls()
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnShow()
  self.CurrentTabID = self.CharTutorialSystem:GetCurSelectedDungeonTabID()
  if self.CurrentTabID then
    for Index = 1, #self.TabIdList do
      if self.CurrentTabID == self.TabIdList[Index] then
        self.CurrentTabIndex = Index
      end
    end
  else
    self.CurrentTabID = self.TabIdList[self.CurrentTabIndex]
  end
  self:ApplyContentPage()
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnHidden()
  self:ReleaseTabChildCtrls()
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
  if self.TabReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabReleaseHandle)
    self.TabReleaseHandle = nil
  end
  if self.TabInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabInitFinishedHandle)
    self.TabInitFinishedHandle = nil
  end
  if self.bBasicTrainingShown and self.ParentSubModule then
    self.ParentSubModule:CloseWidget(BasicTrainingWidgetName)
    self.bBasicTrainingShown = false
  end
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:InitializeTab(Widget)
  if not Widget then
    return
  end
  self.TabIdList = self.CharTutorialSystem:GetRepeatableDungeonsTutorialSortedTabIdList() or {}
  local TabLength = _SP.SPUtil.CountTableNum(self.TabIdList)
  if 0 == TabLength then
    return
  end
  self.TabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.BP_OnEntryInitialized, self, self.OnTabInitialized)
  self.TabReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.BP_OnEntryReleased, self, self.OnTabReleased)
  self.TabInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.BP_OnListInitFinished, self, self.OnTabInitFinished)
  local EntryList = {}
  for Index = 1, #self.TabIdList do
    table.insert(EntryList, 0)
  end
  Widget:SetEntryList(EntryList)
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnCharTutorialInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local DungeonIDList = self.DungeonIDList[self.CurrentTabID] or {}
  local DungeonID = DungeonIDList[TableIndex]
  if not self.CharTutorialChildCtrls[TableIndex] then
    local Controller = CharTutorialController.New(self)
    self.CharTutorialChildCtrls[TableIndex] = Controller
    self.CharTutorialChildCtrls[TableIndex]:LoadWidget(Widget)
  end
  self.CharTutorialChildCtrls[TableIndex]:SetDungeonID(DungeonID)
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnCharTutorialReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.CharTutorialChildCtrls[TableIndex] then
    self.CharTutorialChildCtrls[TableIndex]:UnLoadWidget(Widget)
    self.CharTutorialChildCtrls[TableIndex] = nil
  end
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnTabInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local ChildCtrl = self.TabChildCtrls[TableIndex]
  if ChildCtrl and ChildCtrl:GetWidget() ~= Widget then
    ChildCtrl:UnLoadWidget()
    self.TabChildCtrls[TableIndex] = nil
    ChildCtrl = nil
  end
  if not ChildCtrl then
    ChildCtrl = TabController.New(self)
    self.TabChildCtrls[TableIndex] = ChildCtrl
    ChildCtrl:LoadWidget(Widget)
  end
  ChildCtrl:SetTabType(self.TabIdList[TableIndex])
  ChildCtrl.TabIndex = TableIndex
  self:SetTabSelectedUI(TableIndex, false)
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:ReleaseTabChildCtrls()
  if not self.TabChildCtrls then
    return
  end
  for _, ChildCtrl in pairs(self.TabChildCtrls) do
    if ChildCtrl then
      ChildCtrl:UnLoadWidget()
    end
  end
  self.TabChildCtrls = {}
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnTabReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.TabChildCtrls[TableIndex] then
    self.TabChildCtrls[TableIndex]:UnLoadWidget(Widget)
    self.TabChildCtrls[TableIndex] = nil
  end
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnTabInitFinished(DelegateID)
  self:SetTabSelectedUI(self.CurrentTabIndex, true)
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:RefreshUniFallViewRight()
  if not self.CurrentTabID then
    self.WidgetBP.UniFallView_Right:BP_SetListItems(0)
    return
  end
  local CurTabDungeonIDList = self.DungeonIDList[self.CurrentTabID] or {}
  local Length = _SP.SPUtil.CountTableNum(CurTabDungeonIDList)
  self.WidgetBP.UniFallView_Right:BP_SetListItems(Length)
  self.WidgetBP.UniFallView_Right:ResetAllItems()
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:OnTabClickedEnter(ClickedTabID, TabIndex)
  if ClickedTabID == self.CurrentTabID then
    return
  end
  local PreTabIndex = self.CurrentTabIndex
  self.CurrentTabIndex = TabIndex
  self.CurrentTabID = ClickedTabID
  self:SetTabSelectedUI(PreTabIndex, false)
  self:SetTabSelectedUI(TabIndex, true)
  self:ApplyContentPage()
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:SetTabSelectedUI(TabIndex, bIsSelected)
  local Widget = self.TabChildCtrls[TabIndex] and self.TabChildCtrls[TabIndex]:GetWidget()
  if not Widget then
    return
  end
  if bIsSelected then
    Widget.Panel_Sel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Panel_NoSel:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Panel_Sel:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_NoSel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:EnterCharTutorialByDungeonID(DungeonID)
  self.CharTutorialSystem:ReqEnterDungeon(DungeonID)
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:InitDataFinishCallBack()
  self.DungeonIDList = self.CharTutorialSystem:GetUnlockedTutorialDungeonListInDungeonTabID()
  if self.bBasicTrainingShown then
    local Page = self.ViewModel and self.ViewModel:GetWidgetLuaObject(BasicTrainingWidgetName)
    if Page then
      Page:ShowDungeonTab(self.CurrentTabID)
    end
  end
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:IsBasicTrainingTab(TabID)
  if not (TabID and self.CharTutorialUIDataSystem) or not self.CharTutorialSystem then
    return false
  end
  local Config = self.CharTutorialUIDataSystem:GetRepeatableDungeonsTabConfigByID(TabID)
  if not Config then
    return false
  end
  return Config.DungeonTypeInst == self.CharTutorialSystem._BattleTutorialDungeonTypeInst
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:GetCharacterGuideBook()
  local DetectiveGuide = self:GetOtherSubModule("DetectiveGuide")
  if not DetectiveGuide or not DetectiveGuide.GetViewModel then
    return nil
  end
  local ViewModel = DetectiveGuide:GetViewModel()
  if not ViewModel then
    return nil
  end
  return ViewModel:GetWidgetLuaObject("UMG_DetectiveGuideUI_CharacterGuideBook")
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:ApplyContentPage()
  if self:IsBasicTrainingTab(self.CurrentTabID) then
    self:ShowBasicTrainingPage()
    return
  end
  self:ShowOriginalTrainingPage()
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:ShowBasicTrainingPage()
  local Page = self.ViewModel and self.ViewModel:GetWidgetLuaObject(BasicTrainingWidgetName)
  if not Page or not Page.WidgetBP then
    _SP.Logger.LogWarn("c_UMG_CharBattleTutorial_LevelTutorial_V2:ShowBasicTrainingPage page is nil")
    self:RefreshUniFallViewRight()
    return
  end
  local Book = self:GetCharacterGuideBook()
  if not Book then
    _SP.Logger.LogWarn("c_UMG_CharBattleTutorial_LevelTutorial_V2:ShowBasicTrainingPage CharacterGuideBook is nil")
    return
  end
  Book:AddContentToSlotPlay(Page.WidgetBP, Page.ControllerID)
  Page:ShowDungeonTab(self.CurrentTabID)
  if self.ParentSubModule then
    self.ParentSubModule:OpenWidget(BasicTrainingWidgetName)
  end
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  _SP.UIManager:SetCurrentNavigationChild(Book.WidgetBP.Slot_Play, Page.WidgetBP, true)
  self.bBasicTrainingShown = true
end

function c_UMG_CharBattleTutorial_LevelTutorial_V2:ShowOriginalTrainingPage()
  if self.bBasicTrainingShown and self.ParentSubModule then
    self.ParentSubModule:CloseWidget(BasicTrainingWidgetName)
    self.bBasicTrainingShown = false
    local Book = self:GetCharacterGuideBook()
    if Book and self.WidgetBP then
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Book:AddContentToSlotPlay(self.WidgetBP, self.ControllerID)
      _SP.UIManager:SetCurrentNavigationChild(Book.WidgetBP.Slot_Play, self.WidgetBP, true)
    end
  end
  self:RefreshUniFallViewRight()
end

return c_UMG_CharBattleTutorial_LevelTutorial_V2
