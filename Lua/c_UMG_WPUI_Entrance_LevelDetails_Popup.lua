local c_UMG_WPUI_Entrance_LevelDetails_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ItemInfo_Text_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self:GetSubModuleSystem("WantedPosterEntranceUISystem")
  self.CurSubIndex = 0
  self.CurSelectMonsterSlotID = 0
  self.BtnClickBindIDList = {}
  self.btnMonsterBinds = {}
  self.EnemyIconInitializedDelegate = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnEnemyIconInitialized)
  self.EnemyIconReleasedDelegate = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.OnEnemyIconlReleased)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnUnInitialize()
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
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.EnemyIconInitializedDelegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EnemyIconInitializedDelegate)
    self.EnemyIconInitializedDelegate = nil
  end
  if self.EnemyIconReleasedDelegate then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EnemyIconReleasedDelegate)
    self.EnemyIconReleasedDelegate = nil
  end
  self.BtnClickBindIDList = {}
  self.btnMonsterBinds = {}
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnShow()
  self.WidgetBP.TabSwitch.List_Tab:SetItemsNum(_SP.SPUtil.CountTableNum(self.ParentSubModule.SubModuleConfig.LevelInfoTabType))
  for k, v in pairs(self.ParentSubModule.SubModuleConfig.LevelInfoTabType) do
    local widget = self.WidgetBP.TabSwitch.List_Tab:GetItemByIndex(v - 1)
    if widget then
      self:OnTabEntryInitialized(v, widget)
    end
  end
  self:InitStaticTrans()
  self:InitSelectTab()
  self:InitEnemyInfo()
  self:InitLevelInfo()
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:InitSelectTab()
  local InfoID = self.UISystem:GetCurSelectLevelInfoBattleGroup()
  local MonsterGroupID = self.UISystem:GetCurSelectLevelInfoMonsterGroup()
  if not InfoID or not MonsterGroupID then
    self:SetWidgetLuaBindingValue("TabSwitch_Visibility", UE.ESlateVisibility.Collapsed)
    if not InfoID then
      self:OnClickTabEvent(nil, self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Enemy)
    else
      self:OnClickTabEvent(nil, self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Mechanis)
    end
  end
  self:OnClickTabEvent(nil, self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Mechanis)
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1910000329)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Key_L_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Key_R_Txt_Key_Text", 1000001008)
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:InitEnemyInfo()
  if not self.UISystem then
    return
  end
  local MonsterGroupID = self.UISystem:GetCurSelectLevelInfoMonsterGroup()
  self.MonsterInfoCfgList = self.UISystem:GetMonsterInfoCfgListByGroupID(MonsterGroupID)
  if not self.MonsterInfoCfgList or not next(self.MonsterInfoCfgList) then
    return
  end
  self.WidgetBP.UniFallView_Item:BP_SetListItems(#self.MonsterInfoCfgList)
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnEnemyIconInitialized(delegate_id, index, widget)
  if not self.MonsterInfoCfgList then
    return
  end
  _SP.UIManager:SetNavigationContextId(widget, 4)
  index = index + 1
  local MonsterInfoCfg = self.MonsterInfoCfgList[index]
  if not MonsterInfoCfg then
    return
  end
  self:InitMonsterIcon(widget, MonsterInfoCfg.Monster, index)
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnEnemyIconlReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnMonsterBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnMonsterBinds[Index])
    self.btnMonsterBinds[Index] = nil
  end
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:InitLevelInfo()
  local InfoID = self.UISystem:GetCurSelectLevelInfoBattleGroup()
  local InfoCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPEntryInfoBattle, InfoID)
  if not InfoCfg then
    return
  end
  local formatStr = self:GetFormattedTransText(InfoCfg.EffectDesc, InfoCfg.DescValue)
  self:SetWidgetLuaBindingLocalizedText("ItemInfo_Text_Text_Description_Text", formatStr)
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:GetFormattedTransText(TransID, Args)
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

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnTabEntryInitialized(Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_LevelDetails_Popup:OnTabEntryInitialized Widget is nil!")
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

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnClickTabEvent(DeleID, LuaIndex)
  _SP.Logger.LogWarn("OnClickTabEvent LuaIndex:" .. LuaIndex .. "  self.CurSubIndex:" .. self.CurSubIndex)
  if self.CurSubIndex == LuaIndex then
    return
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", LuaIndex - 1)
  if LuaIndex == self.ParentSubModule.SubModuleConfig.LevelInfoTabType.Enemy and 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() and self.MonsterInfoCfgList and self.MonsterInfoCfgList[1] then
    self:OnClickMonster(nil, self.MonsterInfoCfgList[1].Monster, 1)
  end
  local TabCount = _SP.SPUtil.CountTableNum(self.ParentSubModule.SubModuleConfig.LevelInfoTabType)
  for i = 1, TabCount do
    local widget = self.WidgetBP.TabSwitch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      widget:WBPSetSelect(i == LuaIndex)
    end
  end
  self.CurSubIndex = LuaIndex
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnHidden()
  self.CurSubIndex = 0
  self.CurSelectMonsterSlotID = 0
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:InitMonsterIcon(WidgetBP, MonsterID, index)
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
  local Level = self.UISystem:GetCurSelectLevelMonsterLevel()
  WidgetBP.ItemContent.Txt_Num:SetText("LV." .. Level)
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

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnLoadedIcon(Texture, Image)
  if not Image then
    return
  end
  Image:SetBrushFromTexture(Texture, true)
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnLoadedBgIcon(Texture, Image)
  if not Image then
    return
  end
  Image:SetBrushFromTexture(Texture, true)
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:OnClickMonster(DelegateID, MonsterID, SlotID)
  if self.CurSelectMonsterSlotID and self.CurSelectMonsterSlotID == MonsterID then
    return
  end
  local MonsterCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable, MonsterID)
  if not MonsterCfg then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("ItemInfo_Text_Description_Text", MonsterCfg.Desc)
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", MonsterCfg.Name)
  self.CurSelectMonsterSlotID = SlotID
  self:UpdateMonsterSelect()
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup:UpdateMonsterSelect()
  local MonsterCount = _SP.SPUtil.CountTableNum(self.MonsterInfoCfgList)
  for i = 1, MonsterCount do
    local widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget:WBPSetSelect(i == self.CurSelectMonsterSlotID)
    end
  end
end

return c_UMG_WPUI_Entrance_LevelDetails_Popup
