local c_UMG_CharacterShow_Profile = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")
local instance

function c_UMG_CharacterShow_Profile:OnInitialize()
  instance = self
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self._tab_data_list = {
    {
      title = 1600007003,
      icon_path = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Tab/T_CharShow_Tab_Battle_Positioning.T_CharShow_Tab_Battle_Positioning",
      apply = self._ApplyBattlePositionDataList
    },
    {
      title = 1600007002,
      icon_path = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Tab/icon_tab_property_1.icon_tab_property_1",
      apply = self._ApplyElementDataList
    },
    {
      title = 1600007001,
      icon_path = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Tab/icon_tab_property_2.icon_tab_property_2",
      apply = self._ApplyIdentityDataList
    }
  }
  self.Index = 1
  self._tag_id_set = {}
  self.bindButton = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.tabList = self.WidgetBP.UMG_Common_Tab_Primary_PC.List_Tab
  self.List = self.WidgetBP.UniFallView
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1600007004)
end

function c_UMG_CharacterShow_Profile:OnUnInitialize()
  instance = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterShow_Profile:OnShowIndex(Index)
  self.Index = Index
  self:OnShowItem()
end

function c_UMG_CharacterShow_Profile:OnShow()
  self.bindTabList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.tabList.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
  self.bindTabListInit = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.tabList.BP_OnListInitFinished, self, self.OnTabEntryInitFinished)
  self.tabList:BP_SetListItems(#self._tab_data_list)
  _SP.AudioUtil.PlayAudioAt2DSync(14165)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 1, false)
  if self.WidgetBP.UMG_Common_Tab_Primary_PC and self.WidgetBP.UMG_Common_Tab_Primary_PC.Key_Console_Keyboard_R and self.WidgetBP.UMG_Common_Tab_Primary_PC.Key_Console_Keyboard_L then
    self.WidgetBP.UMG_Common_Tab_Primary_PC.Key_Console_Keyboard_R:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.UMG_Common_Tab_Primary_PC.Key_Console_Keyboard_L:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterShow_Profile:_ApplyIdentityDataList()
  _SP.SPUtil.ResetTable(self._tag_id_set)
  local character_data = self:GetCurrentCharacterData()
  if nil ~= character_data and nil ~= character_data.Identity_Type then
    self._tag_id_set[character_data.Identity_Type] = true
  end
  if nil ~= self._identity_data_list then
    self._data_list = self._identity_data_list
    return
  end
  self._identity_data_list = {}
  self._data_list = self._identity_data_list
  local C_IdentityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable)
  if nil == C_IdentityTable then
    _SP.Logger.LogCfgError("C_IdentityTable", nil, nil, "c_UMG_CharacterShow_Profile:_ApplyIdentityDataList: C_IdentityTable not found")
    return
  end
  for _, row in pairs(C_IdentityTable) do
    local data = {
      id = row.ID,
      name = row.Name,
      desc = row.Desc,
      icon_path = row.WhiteIconPath
    }
    self._identity_data_list[#self._identity_data_list + 1] = data
  end
end

function c_UMG_CharacterShow_Profile:_ApplyElementDataList()
  _SP.SPUtil.ResetTable(self._tag_id_set)
  local character_data = self:GetCurrentCharacterData()
  if nil ~= character_data and nil ~= character_data.Element_Type then
    self._tag_id_set[character_data.Element_Type] = true
  end
  if nil ~= self._element_data_list then
    self._data_list = self._element_data_list
    return
  end
  self._element_data_list = {}
  self._data_list = self._element_data_list
  local C_CharacterElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  if nil == C_CharacterElementTable then
    _SP.Logger.LogCfgError("C_CharacterElementTable", nil, nil, "c_UMG_CharacterShow_Profile:_ApplyElementDataList: C_CharacterElementTable not found")
    return
  end
  for _, row in pairs(C_CharacterElementTable) do
    local data = {
      id = row.ID,
      name = row.ElementName,
      desc = row.Desc,
      icon_path = row.BigElementIcon
    }
    self._element_data_list[#self._element_data_list + 1] = data
  end
end

function c_UMG_CharacterShow_Profile:_ApplyBattlePositionDataList()
  _SP.SPUtil.ResetTable(self._tag_id_set)
  local character_id = self:GetCurrentCharacterTableID()
  if self.PlayerDetailDataModule ~= nil and nil ~= character_id then
    local battle_position_list = self.PlayerDetailDataModule:GetCharacterBattlePositionFromTable(character_id)
    if nil ~= battle_position_list then
      for _, battle_position in pairs(battle_position_list) do
        self._tag_id_set[battle_position] = true
      end
    end
  end
  if nil ~= self._battle_position_data_list then
    self._data_list = self._battle_position_data_list
    return
  end
  self._battle_position_data_list = {}
  self._data_list = self._battle_position_data_list
  local C_CharacterBattlePositionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterBattlePositionTable)
  if nil == C_CharacterBattlePositionTable then
    _SP.Logger.LogCfgError("C_CharacterBattlePositionTable", nil, nil, "c_UMG_CharacterShow_Profile:_ApplyBattlePositionDataList: C_CharacterBattlePositionTable not found")
    return
  end
  for _, row in pairs(C_CharacterBattlePositionTable) do
    local data = {
      id = row.ID,
      name = row.Name,
      desc = row.Desc,
      icon_path = row.IconPath
    }
    self._battle_position_data_list[#self._battle_position_data_list + 1] = data
  end
end

function c_UMG_CharacterShow_Profile._Sorter(left, right)
  if nil ~= instance then
    local is_tag_left = instance._tag_id_set[left.id]
    local is_tag_right = instance._tag_id_set[right.id]
    if is_tag_left ~= is_tag_right then
      return is_tag_left
    end
  end
  return left.id < right.id
end

function c_UMG_CharacterShow_Profile:OnShowItem()
  local tab_data = self._tab_data_list[self.Index]
  if nil == tab_data then
    _SP.Logger.LogError("c_UMG_CharacterShow_Profile:OnShowItem: Tab data not found by index = %s", tostring(self.Index))
    return
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", tab_data.title)
  tab_data.apply(self)
  table.sort(self._data_list, c_UMG_CharacterShow_Profile._Sorter)
  self.List:SetScrollOffset(0)
  local entry_count = self.List:GetEntryListNum()
  if entry_count > 0 then
    if entry_count ~= #self._data_list then
      self.List:BP_ResetItems(#self._data_list)
    else
      self.List:ResetAllItems()
    end
  else
    if self.bindItem then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItem)
      self.bindItem = nil
    end
    self.bindItem = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.List.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
    self.List:BP_SetListItems(#self._data_list)
  end
  self.tabList:BP_SetSelectedItem(self.Index - 1)
end

function c_UMG_CharacterShow_Profile:OnTabEntryInitialized(DeleID, i, Widget)
  i = i + 1
  if not Widget then
    return
  end
  if self.bindButton[i] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindButton[i])
    self.bindButton[i] = nil
  end
  Widget:WBPSetSelect(i == self.Index)
  self.bindButton[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnTabButtonClicked, i, Widget)
  self.IconLoader:LoadIcon(self._tab_data_list[i].icon_path, self, self.OnLoadIcon, i)
end

function c_UMG_CharacterShow_Profile:OnTabEntryInitFinished()
  self.tabList:BP_SetSelectedItem(self.Index - 1)
end

function c_UMG_CharacterShow_Profile:OnTabButtonClicked(DeleID, i, Widget)
  _SP.Logger.LogWithGFrameNumber("c_UMG_CharacterShow_Profile:OnTabButtonClicked: %s", i)
  if self.Index == i then
    return
  end
  local LastWidget = self.tabList:GetEntryWidgetFromItem(self.Index - 1)
  if LastWidget then
    LastWidget:WBPSetSelect(false)
  end
  self.Index = i
  Widget:WBPSetSelect(true)
  self:OnShowItem()
end

function c_UMG_CharacterShow_Profile:OnItemEntryInitialized(DeleID, i, Widget)
  i = i + 1
  if not Widget then
    return
  end
  local data = self._data_list[i]
  if not data then
    return
  end
  Widget.Text_SelectedChar:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900092))
  Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(self._tag_id_set[data.id] and 0 or 1)
  Widget.WidgetSwitcher_Icon:SetActiveWidgetIndex(2 == self.Index and 0 or 1)
  Widget.Text_Attribute:SetText(_SP.MultiLanguageManager:GetLanguageTransData(data.name))
  Widget.Text_AttrDescription:SetText(_SP.MultiLanguageManager:GetLanguageTransData(data.desc))
  self.IconLoader:LoadIcon(data.icon_path, self, self.OnLoadTypeIcon, i, 2 == self.Index and "Icon_Attribute" or "Icon_Identity")
end

function c_UMG_CharacterShow_Profile:OnHidden()
  if self.bindItem then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItem)
    self.bindItem = nil
  end
  if self.bindTabList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindTabList)
    self.bindTabList = nil
  end
  if self.bindTabListInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindTabListInit)
    self.bindTabListInit = nil
  end
  for _, v in pairs(self.bindButton) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindButton = {}
  self.List:ClearItems()
end

function c_UMG_CharacterShow_Profile:OnLoadIcon(Image, index)
  local Widget = self.tabList:GetEntryWidgetFromItem(index - 1)
  if Image and Widget then
    Widget:WBPSetIcon(Image)
  end
end

function c_UMG_CharacterShow_Profile:OnLoadTypeIcon(Image, index, name)
  local Widget = self.List:GetEntryWidgetFromItem(index - 1)
  if Image and Widget then
    Widget[name]:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterShow_Profile:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterShow_Profile:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_CharacterShow_Profile:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if true == bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        _SP.UIUtil.SPScrollBoxNavigationHappened(self.WidgetBP.ItemSPScrollBox, UIInputEvent.AxisValue)
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Q then
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E then
      return true
    end
  end
  return false
end

return c_UMG_CharacterShow_Profile
