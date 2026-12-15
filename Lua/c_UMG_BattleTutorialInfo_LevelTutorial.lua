local c_UMG_BattleTutorialInfo_LevelTutorial = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SlotController = _SP.MakeClass("Module/CommonSubModule/SubModule_DetectiveGuideUI/BattleTutorialInfo/ChildWidget/cw_BattleTutorialInfo_LevelTutorialSlot")

function c_UMG_BattleTutorialInfo_LevelTutorial:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UniFallView_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.CharTutorialSystem = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideCharacterTutorial")
  self.CharTutorialUIDataSystem = self.ParentSubModule:GetSubModuleSystem("CharTutorialUIData")
  local PopupModule = self:GetOtherSubModule("Popup")
  self.PopupSystem = PopupModule and PopupModule:GetSubModuleSystem("PopupSystem") or nil
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CurrentDungeonIDList = {}
  self.SlotChildCtrls = {}
  self.CurrentTabID = nil
end

function c_UMG_BattleTutorialInfo_LevelTutorial:OnShow()
  self:RefreshList()
end

function c_UMG_BattleTutorialInfo_LevelTutorial:OnHidden()
  for _, ChildCtrl in pairs(self.SlotChildCtrls) do
    ChildCtrl:UnLoadWidget()
  end
  self.SlotChildCtrls = {}
end

function c_UMG_BattleTutorialInfo_LevelTutorial:OnUnInitialize()
  for _, ChildCtrl in pairs(self.SlotChildCtrls) do
    ChildCtrl:UnLoadWidget()
  end
  self.SlotChildCtrls = {}
end

function c_UMG_BattleTutorialInfo_LevelTutorial:ShowDungeonTab(TabID)
  self.CurrentTabID = TabID
  self:RefreshList()
end

function c_UMG_BattleTutorialInfo_LevelTutorial:RefreshList()
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Right then
    _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_LevelTutorial:RefreshList UniFallView_Right is nil")
    return
  end
  self.CurrentDungeonIDList = {}
  if self.CurrentTabID and self.CharTutorialSystem then
    local DungeonIDListByTab = self.CharTutorialSystem:GetUnlockedTutorialDungeonListInDungeonTabID()
    if DungeonIDListByTab and DungeonIDListByTab[self.CurrentTabID] then
      self.CurrentDungeonIDList = DungeonIDListByTab[self.CurrentTabID]
    end
  end
  local Length = _SP.SPUtil.CountTableNum(self.CurrentDungeonIDList)
  self.WidgetBP.UniFallView_Right:BP_SetListItems(Length)
  self.WidgetBP.UniFallView_Right:ResetAllItems()
end

function c_UMG_BattleTutorialInfo_LevelTutorial:EnterCharTutorialByDungeonID(DungeonID)
  if self.CharTutorialSystem then
    self.CharTutorialSystem:ReqEnterDungeon(DungeonID)
  end
end

function c_UMG_BattleTutorialInfo_LevelTutorial:BindEvent_UniFallView_Right_BP_OnEntryInitialized(Index, Widget)
  if not Widget then
    return
  end
  local TableIndex = Index + 1
  local DungeonID = self.CurrentDungeonIDList[TableIndex]
  if not self.SlotChildCtrls[TableIndex] then
    local Controller = SlotController.New(self)
    self.SlotChildCtrls[TableIndex] = Controller
    Controller:LoadWidget(Widget)
  end
  self.SlotChildCtrls[TableIndex]:SetDungeonID(DungeonID)
end

function c_UMG_BattleTutorialInfo_LevelTutorial:BindEvent_UniFallView_Right_BP_OnEntryReleased(Index, Widget)
  local TableIndex = Index + 1
  local ChildCtrl = self.SlotChildCtrls[TableIndex]
  if ChildCtrl then
    ChildCtrl:UnLoadWidget()
    self.SlotChildCtrls[TableIndex] = nil
  end
end

function c_UMG_BattleTutorialInfo_LevelTutorial:BindEvent_UniFallView_Right_BP_OnListInitFinished()
end

return c_UMG_BattleTutorialInfo_LevelTutorial
