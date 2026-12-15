local c_UMG_LevelDetailsInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_LevelDetailsInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ItemInfo_Text_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self:GetSubModuleSystem("LevelDetailInfo")
  self.CurSubIndex = 0
  self.CurSelectMonsterSlotID = 0
  self.BtnClickBindIDList = {}
  self.btnMonsterBinds = {}
  self.EnemyIconInitializedDelegate = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnEnemyIconInitialized)
  self.EnemyIconReleasedDelegate = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.OnEnemyIconlReleased)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BattleInfoInitializedDelegate = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_ItemInfoText.BP_OnEntryInitialized, self, self.OnBattleInfoInitialized)
  self.BattleInfoReleasedDelegate = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_ItemInfoText.BP_OnListInitFinished, self, self.OnBattleInfoReleased)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.bShowGamepadRightY = nil
end

function c_UMG_LevelDetailsInfo:OnUnInitialize()
  for _, v in pairs(self.BtnClickBindIDList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  for _, v in pairs(self.btnMonsterBinds) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  if self.EnemyIconInitializedDelegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EnemyIconInitializedDelegate)
    self.EnemyIconInitializedDelegate = nil
  end
  if self.EnemyIconReleasedDelegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EnemyIconReleasedDelegate)
    self.EnemyIconReleasedDelegate = nil
  end
  if self.BattleInfoInitializedDelegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BattleInfoInitializedDelegate)
    self.BattleInfoInitializedDelegate = nil
  end
  if self.BattleInfoReleasedDelegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BattleInfoReleasedDelegate)
    self.BattleInfoReleasedDelegate = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.BtnClickBindIDList = {}
  self.btnMonsterBinds = {}
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  end
  self.CoreTickHandle = nil
end

function c_UMG_LevelDetailsInfo:OnShow()
  self.WidgetBP.TabSwitch.List_Tab:SetItemsNum(_SP.SPUtil.CountTableNum(self.ParentSubModule.SubModuleConfig.LevelInfoTabType))
  for k, v in pairs(self.ParentSubModule.SubModuleConfig.LevelInfoTabType) do
    local widget = self.WidgetBP.TabSwitch.List_Tab:GetItemByIndex(v - 1)
    if widget then
      self:OnTabEntryInitialized(v, widget)
    end
  end
  self:InitStaticTrans()
  self:InitEnemyInfo()
  self:InitSelectTab()
  self:InitLevelInfo()
  self:InitPageShow()
end

function c_UMG_LevelDetailsInfo:OnCoreTick(DeltaTime)
  self.WidgetBP.Overlay_ActionBar:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:SetOperationByScroll()
end

function c_UMG_LevelDetailsInfo:SetOperationByScroll()
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  self.WidgetBP.Overlay_ActionBar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local bNeedShow = false
  if self.CurSubIndex and self.CurSubIndex == self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Enemy and self.WidgetBP.ScrollBox.SPScrollBox:GetScrollOffsetOfEnd() > 0 then
    bNeedShow = true
  end
  if self.bShowGamepadRightY == bNeedShow then
    return
  end
  self.bShowGamepadRightY = bNeedShow
  if self.bShowGamepadRightY then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  end
end

function c_UMG_LevelDetailsInfo:InitPageShow()
  local FixPageIndex = self.UISystem:GetOnlyFixPage()
  if FixPageIndex and 1 == FixPageIndex then
    self:SetWidgetLuaBindingValue("TabSwitch_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 1)
    _SP.UIManager:SwitchFocus(self.WidgetBP.UniFallView_Item)
    local TitleTransId = self.UISystem:GetOnlyFixTitle()
    if TitleTransId then
      self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", TitleTransId)
    end
  end
end

function c_UMG_LevelDetailsInfo:InitSelectTab()
  local InfoList = self.UISystem:GetLevelDetailDescList()
  local MonsterIDList = self.UISystem:GetCurSelectLevelInfoMonsterIDList()
  if not next(InfoList) or not next(MonsterIDList) then
    self:SetWidgetLuaBindingValue("TabSwitch_Visibility", UE.ESlateVisibility.Collapsed)
    if not next(InfoList) then
      self:OnClickTabEvent(nil, self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Enemy)
    else
      self:OnClickTabEvent(nil, self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Mechanis)
    end
  end
  self:OnClickTabEvent(nil, self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Mechanis)
end

function c_UMG_LevelDetailsInfo:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1910000329)
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1910000332)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Key_L_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Key_R_Txt_Key_Text", 1000001008)
end

function c_UMG_LevelDetailsInfo:InitEnemyInfo()
  if not self.UISystem then
    return
  end
  self.MonsterInfoIDList = self.UISystem:GetCurSelectLevelInfoMonsterIDList()
  if not self.MonsterInfoIDList or not next(self.MonsterInfoIDList) then
    return
  end
  self.WidgetBP.UniFallView_Item:BP_SetListItems(#self.MonsterInfoIDList)
end

function c_UMG_LevelDetailsInfo:OnEnemyIconInitialized(delegate_id, index, widget)
  if not self.MonsterInfoIDList then
    return
  end
  _SP.UIManager:SetNavigationContextId(widget, 4)
  index = index + 1
  local MonsterInfoID = self.MonsterInfoIDList[index]
  if not MonsterInfoID then
    return
  end
  self:InitMonsterIcon(widget, MonsterInfoID, index)
end

function c_UMG_LevelDetailsInfo:OnEnemyIconlReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnMonsterBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnMonsterBinds[Index])
    self.btnMonsterBinds[Index] = nil
  end
end

function c_UMG_LevelDetailsInfo:OnBattleInfoInitialized(delegate_id, index, widget)
  if 0 == index then
    local InfoID = self.UISystem:GetLevelDetailTitleTransID()
    widget.Img_Point:SetVisibility(UE.ESlateVisibility.Collapsed)
    widget.Text_Description:SetText("\227\128\144" .. _SP.MultiLanguageManager:GetLanguageTransData(InfoID) .. "\227\128\145")
  else
    local DetailDescList = self.UISystem:GetLevelDetailDescList()
    local DescStr = DetailDescList[index]
    widget.Img_Point:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    widget.Text_Description:SetText(DescStr)
  end
end

function c_UMG_LevelDetailsInfo:OnBattleInfoReleased(DelegateID, Index, Widget)
end

function c_UMG_LevelDetailsInfo:InitLevelInfo()
  local DetailDescList = self.UISystem:GetLevelDetailDescList()
  self.WidgetBP.UniFallView_ItemInfoText:BP_SetListItems(#DetailDescList + 1)
end

function c_UMG_LevelDetailsInfo:GetFormattedTransText(TransID, Args)
  local SourceStr = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
  if type(SourceStr) ~= "string" then
    return tostring(TransID)
  end
  if not Args or 0 == #Args then
    return SourceStr
  end
  return (string.gsub(SourceStr, "{(%d+)}", function(Key)
    local Val = Args[tonumber(Key) + 1]
    return nil ~= Val and tostring(Val) or "{" .. Key .. "}"
  end))
end

function c_UMG_LevelDetailsInfo:OnTabEntryInitialized(Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_LevelDetailsInfo:OnTabEntryInitialized Widget is nil!")
    return
  end
  local TranID
  if Index == self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Mechanis then
    TranID = 1910000330
  elseif Index == self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Enemy then
    TranID = 1910000331
  end
  Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TranID))
  if self.BtnClickBindIDList[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnClickBindIDList[Index])
    self.BtnClickBindIDList[Index] = nil
  end
  self.BtnClickBindIDList[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickTabEvent, Index)
end

function c_UMG_LevelDetailsInfo:OnClickTabEvent(DeleID, LuaIndex)
  _SP.Logger.LogWarn("OnClickTabEvent LuaIndex:" .. LuaIndex .. "  self.CurSubIndex:" .. self.CurSubIndex)
  if self.CurSubIndex == LuaIndex then
    return
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", LuaIndex - 1)
  if LuaIndex == self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Enemy and 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() and self.MonsterInfoIDList and self.MonsterInfoIDList[1] then
    self:OnClickMonster(nil, self.MonsterInfoIDList[1], 1)
  end
  local TabCount = _SP.SPUtil.CountTableNum(self.ParentSubModule.SubModuleConfig.LevelInfoTabType)
  for i = 1, TabCount do
    local widget = self.WidgetBP.TabSwitch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      widget:WBPSetSelect(i == LuaIndex)
    end
  end
  self.CurSubIndex = LuaIndex
  local event_data = {}
  event_data.action_id = self.ParentSubModule.SwitcherHandle:GetTrackActionID()
  event_data.entry_id = self.UISystem.WPEntryID
  event_data.button_name = LuaIndex == self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Mechanis and "1" or "2"
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.wantedposterNormal, config.SubCategoryType.WantedPoster_Main_Click, event_data)
end

function c_UMG_LevelDetailsInfo:OnHidden()
  self.CurSubIndex = 0
  self.CurSelectMonsterSlotID = 0
end

function c_UMG_LevelDetailsInfo:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  local ParentModule = self:GetParentSubModule()
  if ParentModule then
    ParentModule:TryExitSystem()
  end
end

function c_UMG_LevelDetailsInfo:InitMonsterIcon(WidgetBP, MonsterID, index)
  if not WidgetBP then
    return
  end
  local MonsterCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable, MonsterID)
  if not MonsterCfg then
    return
  end
  if WidgetBP.Slot_CornerGroup then
    WidgetBP.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  WidgetBP.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Btn_ClickArea:SetIsEnabled(true)
  if WidgetBP.Slot_Empty then
    WidgetBP.Slot_Empty:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  WidgetBP.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local Level = self.UISystem:GetMonsterLevel(index)
  if Level and Level > 0 then
    WidgetBP.ItemContent.Overlay_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    WidgetBP.ItemContent.Txt_Num:SetText("LV." .. Level)
  else
    WidgetBP.ItemContent.Overlay_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  _SP.UIManager.UIIconManager:LoadMonsterHeadIcon(MonsterID, self, self.OnLoadedIcon, WidgetBP.ItemContent.Img_Item)
  local ItemRare = self.UISystem:GetItemRareByMonsterID(MonsterID)
  local ItemBGName = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemRare)
  if ItemBGName then
    self.IconLoader:LoadIcon(ItemBGName, self, self.OnLoadedBgIcon, WidgetBP.ItemContent.Img_Bg_Quality)
  end
  if self.btnMonsterBinds[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnMonsterBinds[index])
  end
  self.btnMonsterBinds[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnClicked, self, self.OnClickMonster, MonsterID, index)
  WidgetBP:WBPSetSelect(index == self.CurSelectMonsterSlotID)
end

function c_UMG_LevelDetailsInfo:OnLoadedIcon(Texture, Image)
  if not Image then
    return
  end
  Image:SetBrushFromTexture(Texture, true)
end

function c_UMG_LevelDetailsInfo:OnLoadedBgIcon(Texture, Image)
  if not Image then
    return
  end
  Image:SetBrushFromTexture(Texture, true)
end

function c_UMG_LevelDetailsInfo:OnClickMonster(DelegateID, MonsterID, SlotID)
  if self.CurSelectMonsterSlotID and self.CurSelectMonsterSlotID == MonsterID then
    return
  end
  local MonsterCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable, MonsterID)
  if not MonsterCfg then
    return
  end
  if MonsterCfg.Desc and MonsterCfg.Desc > 0 then
    self:SetWidgetLuaBindingValue("ScrollBox_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("ItemInfo_Text_Description_Text", MonsterCfg.Desc)
  else
    self:SetWidgetLuaBindingValue("ScrollBox_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", MonsterCfg.Name)
  self.CurSelectMonsterSlotID = SlotID
  self:UpdateMonsterSelect()
end

function c_UMG_LevelDetailsInfo:UpdateMonsterSelect()
  local MonsterCount = _SP.SPUtil.CountTableNum(self.MonsterInfoIDList)
  for i = 1, MonsterCount do
    local widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget:WBPSetSelect(i == self.CurSelectMonsterSlotID)
    end
  end
end

return c_UMG_LevelDetailsInfo
