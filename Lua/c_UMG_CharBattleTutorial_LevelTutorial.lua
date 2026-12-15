local c_UMG_CharBattleTutorial_LevelTutorial = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CharTutorialController = _SP.MakeClass("Module/CommonSubModule/SubModule_DetectiveGuideCharacterTutorial/ChildWidget/cw_CharTutorialUI_CharInfo")
local TabController = _SP.MakeClass("Module/CommonSubModule/SubModule_DetectiveGuideCharacterTutorial/ChildWidget/cw_CharTutorialUI_Tab")

function c_UMG_CharBattleTutorial_LevelTutorial:OnInitialize()
  self.CharTutorialSystem = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideCharacterTutorial")
  self.CharTutorialUIDataSystem = self.ParentSubModule:GetSubModuleSystem("CharTutorialUIData")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.PopupSystem = self.PopupModule:GetSubModuleSystem("PopupSystem")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CharTutorialInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Task.BP_OnEntryInitialized, self, self.OnCharTutorialInitialized)
  self.CharTutorialReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Task.BP_OnEntryReleased, self, self.OnCharTutorialReleased)
  self.TabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.TaskTab.UniFallView_Tab.BP_OnEntryInitialized, self, self.OnTabInitialized)
  self.TabReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.TaskTab.UniFallView_Tab.BP_OnEntryReleased, self, self.OnTabReleased)
  self.InitDataFinishChangedHandle = self.CharTutorialSystem:Bind_Delegate_InitDataFinish(self, self.InitDataFinishCallBack)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.DungeonIDListByTabId = {}
  self.CharTutorialChildCtrls = {}
  self.TabChildCtrls = {}
  self.CurrentTabID = nil
end

function c_UMG_CharBattleTutorial_LevelTutorial:OnUnInitialize()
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
  for i, ChildCtrl in pairs(self.TabChildCtrls) do
    ChildCtrl:UnLoadWidget()
  end
  self.TabChildCtrls = {}
end

function c_UMG_CharBattleTutorial_LevelTutorial:OnShow()
  self.TabIdList = self.CharTutorialSystem:GetRepeatableDungeonsTutorialSortedTabIdList() or {}
  local TabLength = _SP.SPUtil.CountTableNum(self.TabIdList)
  self.WidgetBP.TaskTab.UniFallView_Tab:BP_SetListItems(TabLength)
  if TabLength > 0 then
    local FirstTabIndex = next(self.TabIdList)
    self.CurrentTabID = self.TabIdList[FirstTabIndex]
    local CurTabDungeonIDList = self.DungeonIDListByTabId[self.CurrentTabID] or {}
    local Length = _SP.SPUtil.CountTableNum(CurTabDungeonIDList)
    self.WidgetBP.UniFallView_Task:BP_SetListItems(Length)
  end
end

function c_UMG_CharBattleTutorial_LevelTutorial:OnHidden()
end

function c_UMG_CharBattleTutorial_LevelTutorial:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_CharBattleTutorial_LevelTutorial:OnCharTutorialInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local DungeonIDList = self.DungeonIDListByTabId[self.CurrentTabID] or {}
  local DungeonID = DungeonIDList[TableIndex]
  if not self.CharTutorialChildCtrls[TableIndex] then
    local Controller = CharTutorialController.New(self)
    self.CharTutorialChildCtrls[TableIndex] = Controller
    self.CharTutorialChildCtrls[TableIndex]:LoadWidget(Widget)
  end
  self.CharTutorialChildCtrls[TableIndex]:SetDungeonID(DungeonID)
end

function c_UMG_CharBattleTutorial_LevelTutorial:OnCharTutorialReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.CharTutorialChildCtrls[TableIndex] then
    self.CharTutorialChildCtrls[TableIndex]:UnLoadWidget(Widget)
    self.CharTutorialChildCtrls[TableIndex] = nil
  end
end

function c_UMG_CharBattleTutorial_LevelTutorial:OnTabInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if not self.TabChildCtrls[TableIndex] then
    local Controller = TabController.New(self)
    self.TabChildCtrls[TableIndex] = Controller
    self.TabChildCtrls[TableIndex]:LoadWidget(Widget)
  end
  self.TabChildCtrls[TableIndex]:SetTabType(self.TabIdList[TableIndex])
  Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget:PlayAnimation(Widget.Select_In)
end

function c_UMG_CharBattleTutorial_LevelTutorial:OnTabReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.TabChildCtrls[TableIndex] then
    self.TabChildCtrls[TableIndex]:UnLoadWidget(Widget)
    self.TabChildCtrls[TableIndex] = nil
  end
end

function c_UMG_CharBattleTutorial_LevelTutorial:EnterCharTutorialByDungeonID(DungeonID)
  self.CharTutorialSystem:ReqEnterDungeon(DungeonID)
end

function c_UMG_CharBattleTutorial_LevelTutorial:InitDataFinishCallBack()
  self.DungeonIDListByTabId = self.CharTutorialSystem:GetUnlockedTutorialDungeonListInDungeonTabID()
end

return c_UMG_CharBattleTutorial_LevelTutorial
