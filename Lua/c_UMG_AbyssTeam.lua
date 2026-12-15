local c_UMG_AbyssTeam = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AbyssTeam:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Buff_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Star_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_TeamTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Begin_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Char_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Menu_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_List_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Txt_Lvl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Txt_Lvl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Txt_Adjust_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Txt_CapacityNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Team_Hero_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_UMG_Common_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Txt_Adjust_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_1_Txt_CapacityNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_1_Team_Hero_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_1_UMG_Common_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Team_Hero_4_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_3_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_1_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_2_Team_Hero_2_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_4_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_3_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_1_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Team_Hero_2_Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OverlaySwitchHandle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Team_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Filter_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Delete_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Formation_Team_2_Overlay_handle_RT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Formation_Team_1_Overlay_handle_RT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Btn_Filter_UMG_InputPrompt_WBPText = ""
  self.WidgetBinding.Btn_Delete_UMG_InputPrompt_WBPText = ""
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  self.UISystem = self.ParentSubModule.SubSystems.AbyssTeamUISystem
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_AbyssTeam : PlayerDetailDataModule is nil")
    return
  end
  self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("c_UMG_AbyssTeam : CharacterDataSystem is nil")
    return
  end
  self.RefreshTeamHandle = self.UISystem.OnEventRefreshTeam:Register(self, self.OnRefreshTeam)
  self:RegisterListDelegate()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ShowSortType = false
  self.btnSortBinds = {}
  self.TabSwitchIndex = 1
  self.btnTabSwitchBinds = {}
  self.btnCharacterBinds = {}
  self.btnCharacterDelBinds = {}
  self.btnPresetTeamBinds = {}
  self.SelectedRoomIndex = 0
  self.hasNextSlot = false
  self.NextSlotInfo = {Index = 0, Slot = 0}
  self.bEnteringAbyss = false
  if self.WidgetBP.UMG_Common_Top and self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 0, false)
  end
  if self.WidgetBP.Filter_Group then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.Filter_Group, 3, false)
  end
  if self.WidgetBP.Tab_Switch then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.Tab_Switch, 1, false)
  end
  self:InitButtonsEvent()
end

function c_UMG_AbyssTeam:OnUnInitialize()
  self.UISystem.OnEventRefreshTeam:UnRegister(self.RefreshTeamHandle)
  self:UnRegisterListDelegate()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_AbyssTeam:OnShow()
  self:InitStaticTrans()
  self:InitTabSwitchList()
  self:InitSortList()
  self:InitAbyssLayerInfo()
  self.UISystem:TryReqAbyssTeam()
  self:RefreshCharacterList()
  self:RefreshPresetTeamList()
  self:InitTeamSetBtnShow()
end

function c_UMG_AbyssTeam:OnHidden()
end

function c_UMG_AbyssTeam:OnExitKeyExecute()
  _SP.AudioUtil.PlayAudioAt2DSync(14012)
  self.bExitFromKey = true
  self:Btn_Close_OnButtonClicked()
  return true
end

function c_UMG_AbyssTeam:RegisterListDelegate()
  self.CharacterListSortHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Filter_Menu.List_Option.BP_OnEntryInitialized, self, self.OnEntrySortInitialized)
  self.CharacterListSortReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Filter_Menu.List_Option.BP_OnEntryReleased, self, self.OnEntrySortReleased)
  self.CharacterListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Character.BP_OnEntryInitialized, self, self.OnEntryCharacterInitialized)
  self.CharacterListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Character.BP_OnEntryReleased, self, self.OnEntryCharacterReleased)
  self.PresetTeamListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Team.BP_OnEntryInitialized, self, self.OnEntryPresetTeamInitialized)
  self.PresetTeamListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Team.BP_OnEntryReleased, self, self.OnEntryPresetTeamReleased)
  self.BuffDescListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Buff.BP_OnEntryInitialized, self, self.RefreshBuffDescList)
  self.BuffDescListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Buff.BP_OnEntryReleased, self, self.BuffDescListReleased)
end

function c_UMG_AbyssTeam:UnRegisterListDelegate()
  if self.CharacterListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListHandle)
    self.CharacterListHandle = nil
  end
  if self.CharacterListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListReleasedHandle)
    self.CharacterListReleasedHandle = nil
  end
  if self.CharacterListSortHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListSortHandle)
    self.CharacterListSortHandle = nil
  end
  if self.CharacterListSortReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterListSortReleasedHandle)
    self.CharacterListSortReleasedHandle = nil
  end
  if self.PresetTeamListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PresetTeamListHandle)
    self.PresetTeamListHandle = nil
  end
  if self.PresetTeamListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PresetTeamListReleasedHandle)
    self.PresetTeamListReleasedHandle = nil
  end
  if self.BuffDescListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BuffDescListHandle)
    self.BuffDescListHandle = nil
  end
  if self.BuffDescListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BuffDescListReleasedHandle)
    self.BuffDescListReleasedHandle = nil
  end
  self:ClearBtnBinds()
end

function c_UMG_AbyssTeam:ClearBtnBinds()
  for k, v in pairs(self.btnSortBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.btnSortBinds = {}
  for k, v in pairs(self.btnTabSwitchBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.btnTabSwitchBinds = {}
  for k, v in pairs(self.btnCharacterBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.btnCharacterBinds = {}
  for k, v in pairs(self.btnCharacterDelBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.btnCharacterDelBinds = {}
  for k, v in pairs(self.btnPresetTeamBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.btnPresetTeamBinds = {}
end

function c_UMG_AbyssTeam:InitButtonsEvent()
  for i = 1, 2 do
    for j = 1, 4 do
      self[table.concat({
        "BindEvent_Formation_Team_",
        i,
        "_Team_Hero_",
        j,
        "_Btn_ClickArea_OnClicked"
      })] = function()
        self:OnClickRoomSlot(i, j)
      end
      self[table.concat({
        "BindEvent_Formation_Team_",
        i,
        "_Team_Hero_",
        j,
        "_Btn_Reduce_Btn_ClickArea_OnClicked"
      })] = function()
        self:OnClickRoomSlot(i, j)
      end
      self:SetWidgetLuaBindingValue(table.concat({
        "Formation_Team_",
        i,
        "_Team_Hero_",
        j,
        "_Img_Decrease_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_AbyssTeam:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Buff_Text", 1880000125)
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Star_Text", 1880000126)
  self:SetWidgetLuaBindingLocalizedText("Txt_TeamTitle_Text", 1880000127)
  self.WidgetBP.UMG_Common_Rule_Cell:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000120))
  self.WidgetBP.Btn_Team:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000193))
  local abyssID2TitleTrans = {
    [1000] = 1880000118,
    [2000] = 1880000119
  }
  self:SetWidgetLuaBindingLocalizedText("Btn_Char_Text_Info_Text", 1880000184)
  self:SetWidgetLuaBindingLocalizedText("Btn_Begin_Text_Info_Text", 1880000185)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title(_SP.MultiLanguageManager:GetLanguageTransData(1880000171))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_System(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(abyssID2TitleTrans[self.UISystem.AbyssID] or 1880000118), self.UISystem.LayerIndex))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetTitleVisable(true)
end

function c_UMG_AbyssTeam:InitTabSwitchList()
  self.WidgetBP.Tab_Switch.List_Tab:SetItemsNum(2)
  for i = 1, 2 do
    local widget = self.WidgetBP.Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:OnEntryTabSwitchInitialized(i, widget)
    else
      _SP.Logger.LogError("c_UMG_AbyssTeam:InitTabSwitchList widget is nil.")
    end
  end
end

function c_UMG_AbyssTeam:InitSortList()
  self.SortInfo = {
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      transID = 1010700061
    },
    {
      sortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Rare,
      transID = 1010700060
    }
  }
  self.WidgetBP.Filter_Menu.List_Option:BP_SetListItems(#self.SortInfo)
  self:RefreshSortState()
  self:ChangeSortTypeListShowState(false)
end

function c_UMG_AbyssTeam:InitAbyssLayerInfo()
  local BuffDescLen = #self.UISystem.LayerInfo.BuffDesc
  self.WidgetBP.List_Buff:BP_SetListItems(BuffDescLen)
  local TargetTasks = self.UISystem.TargetTaskInfos
  for i = 1, 3 do
    local WidgetHere = self.WidgetBP["Star_State_" .. i]
    if TargetTasks[i] then
      self:SetWidgetLuaBindingValue(table.concat({
        "Star_State_",
        i,
        "_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      local DescStr = _SP.MultiLanguageManager:GetLanguageTransData(TargetTasks[i].Desc)
      DescStr = _SP.RichTextUtil.TryRichTextConversation(DescStr)
      WidgetHere.Txt_Info:SetText(DescStr)
      WidgetHere.Switcher_Info:SetActiveWidgetIndex(1)
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "Star_State_",
        i,
        "_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
  local RoomInfos = self.UISystem.RoomInfos
  local Temp_Btn_Filter_Visibility = #RoomInfos < 2 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("Btn_Filter_Visibility", Temp_Btn_Filter_Visibility)
  self:SetWidgetLuaBindingValue("OverlaySwitchHandle_Visibility", Temp_Btn_Filter_Visibility)
  for i = 1, 2 do
    if RoomInfos[i] then
      self:SetWidgetLuaBindingValue(table.concat({
        "Formation_Team_",
        i,
        "_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      local TeamName = _SP.MultiLanguageManager:GetLanguageTransData(1880000183) .. tostring(i)
      self:SetWidgetLuaBindingValue(table.concat({
        "Formation_Team_",
        i,
        "_Txt_Num_Text"
      }), TeamName)
      if RoomInfos[i].Recommend then
        local Recommend = self:GetElementRichText(RoomInfos[i].Recommend)
        self:SetWidgetLuaBindingValue(table.concat({
          "Formation_Team_",
          i,
          "_Text_Info_Text"
        }), _SP.MultiLanguageManager:GetLanguageTransData(1880000128) .. Recommend)
      else
        self:SetWidgetLuaBindingValue(table.concat({
          "Formation_Team_",
          i,
          "_Text_Info_Text"
        }), "")
      end
      local BossPreview = RoomInfos[i].BossPreview
      if BossPreview and _SP.SPUtil.CountTableNum(BossPreview) > 0 then
        local BattleMonster = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
        if BattleMonster then
          local MonsterInfo = BattleMonster:GetMonsterInfoByInstanceID(BossPreview[1])
          if MonsterInfo then
            local HeadIconConfigIconPath = BattleMonster:GetMonsterIconPathByIconID(MonsterInfo.IconID)
            local TeamWidget = self.WidgetBP["Formation_Team_" .. i]
            if TeamWidget and HeadIconConfigIconPath then
              self.IconLoader:LoadIcon(HeadIconConfigIconPath, self, self.OnLoadIcon, TeamWidget.Img_Boss)
            end
          end
          local bossLevel = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(RoomInfos[i].MonsterLevel)
          self:SetWidgetLuaBindingValue(table.concat({
            "Formation_Team_",
            i,
            "_Txt_Lvl_Text"
          }), bossLevel)
        else
          _SP.Logger.LogWarn("c_UMG_AbyssTeam:InitAbyssLayerInfo BattleMonsterSubModule is nil!")
        end
      end
      local maxCost = self.UISystem:GetGemCostMax()
      self:SetWidgetLuaBindingValue(table.concat({
        "Formation_Team_",
        i,
        "_Txt_CapacityNum_Text"
      }), table.concat({
        _SP.MultiLanguageManager:GetLanguageTransData(1700000035),
        " 0/",
        maxCost
      }))
      self:SetWidgetLuaBindingValue(table.concat({
        "Formation_Team_",
        i,
        "_Txt_Adjust_Text"
      }), _SP.MultiLanguageManager:GetLanguageTransData(1700000031))
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "Formation_Team_",
        i,
        "_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_AbyssTeam:RefreshBuffDescList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local BuffDescStr = self.UISystem.LayerInfo.BuffDesc[IndexNum] or "0"
  BuffDescStr = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(BuffDescStr))
  BuffDescStr = _SP.RichTextUtil.TryRichTextConversation(BuffDescStr)
  ItemListChild.Txt_Info:SetText(BuffDescStr)
  ItemListChild.Switcher_Info:SetActiveWidgetIndex(0)
end

function c_UMG_AbyssTeam:BuffDescListReleased(delegateID, itemIndex, ItemListChild)
end

function c_UMG_AbyssTeam:RefreshSortState()
  for k, v in ipairs(self.SortInfo) do
    if v.sortType == self.UISystem.SortData.sortType then
      self.WidgetBP.Filter_Group.WBP_Common_Sort:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(v.transID))
    end
  end
  if self.UISystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Ascending then
    self.WidgetBP.Filter_Group.WBP_Common_Reverse_Cell:WBPSetState(0)
  elseif self.UISystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending then
    self.WidgetBP.Filter_Group.WBP_Common_Reverse_Cell:WBPSetState(1)
  end
end

function c_UMG_AbyssTeam:RefreshCharacterList()
  local hasFilter, allCharacterInfo = self.UISystem:GetAllCharacterList()
  self.AllCharacterInfo = allCharacterInfo
  self.WidgetBP.Filter_Group.WBP_Common_Filter:WBPSetActive(hasFilter)
  self.WidgetBP.List_Character:BP_SetListItems(#self.AllCharacterInfo)
end

function c_UMG_AbyssTeam:RefreshPresetTeamList()
  local allPresetTeamInfo = self.UISystem:GetAllPresetTeamList()
  self.AllPresetTeamInfo = allPresetTeamInfo
  self.WidgetBP.List_Team:BP_SetListItems(#self.AllPresetTeamInfo)
end

function c_UMG_AbyssTeam:InitTeamSetBtnShow()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
    self:SetWidgetLuaBindingValue("Btn_Team_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Btn_Team_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_AbyssTeam:OnRefreshTeam()
  self.hasNextSlot = false
  self.NextSlotInfo.Index = 0
  self.NextSlotInfo.Slot = 0
  local RoomCharacterInfos = self.UISystem.TeamInfos
  for roomIndex, characterInfos in pairs(RoomCharacterInfos) do
    for roomSlot, characterInstID in pairs(characterInfos) do
      local widget = self.WidgetBP["Formation_Team_" .. roomIndex]["Team_Hero_" .. roomSlot]
      if 0 ~= characterInstID then
        local head_icon_path = self.CharacterDataSystem:GetCharacterHeadIcon(characterInstID)
        if head_icon_path then
          self.IconLoader:LoadIcon(head_icon_path, self, self.OnLoadMaterialIcon, widget.Img_Hero, "BaseTexture")
        end
        widget:WBPSetHeroState(2)
      elseif not self.hasNextSlot then
        if 0 == self.SelectedRoomIndex then
          self:SelectAbyssRoom(roomIndex, false)
        end
        if self.SelectedRoomIndex == roomIndex then
          self.NextSlotInfo.Index = roomIndex
          self.NextSlotInfo.Slot = roomSlot
          self.hasNextSlot = true
          widget:WBPSetHeroState(1)
        else
          widget:WBPSetHeroState(0)
        end
      else
        widget:WBPSetHeroState(0)
      end
    end
    local roomID = self.UISystem.LayerInfo.RoomID[roomIndex]
    local curCocst = self.UISystem:GetAbyssTeamGemCost(roomID)
    local maxCost = self.UISystem:GetGemCostMax()
    self:SetWidgetLuaBindingValue(table.concat({
      "Formation_Team_",
      roomIndex,
      "_Txt_CapacityNum_Text"
    }), table.concat({
      _SP.MultiLanguageManager:GetLanguageTransData(1700000035),
      " ",
      curCocst,
      "/",
      maxCost
    }))
  end
  if 0 == self.SelectedRoomIndex then
    self:SelectAbyssRoom(1, false)
  end
  self:SetCharacterInRoomFlag()
end

function c_UMG_AbyssTeam:RefreshNextSlot()
  if self.hasNextSlot then
    local widget = self.WidgetBP["Formation_Team_" .. self.NextSlotInfo.Index]["Team_Hero_" .. self.NextSlotInfo.Slot]
    if widget then
      widget:WBPSetHeroState(0)
    end
  end
  self.hasNextSlot = false
  self.NextSlotInfo.Index = 0
  self.NextSlotInfo.Slot = 0
  local CharacterInfos = self.UISystem.TeamInfos[self.SelectedRoomIndex]
  for roomSlot, characterInstID in pairs(CharacterInfos) do
    local widget = self.WidgetBP["Formation_Team_" .. self.SelectedRoomIndex]["Team_Hero_" .. roomSlot]
    if 0 == characterInstID then
      self.NextSlotInfo.Index = self.SelectedRoomIndex
      self.NextSlotInfo.Slot = roomSlot
      self.hasNextSlot = true
      widget:WBPSetHeroState(1)
      break
    end
  end
end

function c_UMG_AbyssTeam:SelectAbyssRoom(RoomIndex, bRefresh)
  if self.SelectedRoomIndex == RoomIndex then
    return
  end
  if 0 ~= self.SelectedRoomIndex then
    self:SetWidgetLuaBindingValue(table.concat({
      "Formation_Team_",
      self.SelectedRoomIndex,
      "_UMG_Common_Select_Visibility"
    }), UE.ESlateVisibility.Collapsed)
  end
  self:SetWidgetLuaBindingValue(table.concat({
    "Formation_Team_",
    RoomIndex,
    "_UMG_Common_Select_Visibility"
  }), UE.ESlateVisibility.SelfHitTestInvisible)
  self.SelectedRoomIndex = RoomIndex
  if 1 == self.SelectedRoomIndex then
    self:SetWidgetLuaBindingValue("Formation_Team_1_Overlay_handle_RT_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Formation_Team_2_Overlay_handle_RT_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Formation_Team_1_Overlay_handle_RT_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Formation_Team_2_Overlay_handle_RT_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if bRefresh then
    self:RefreshNextSlot()
  end
end

function c_UMG_AbyssTeam:SetCharacterInRoomFlag()
  local characterID2Slot = self.UISystem.OldCharacterID2Slot
  for characterInstID, slotInfo in pairs(characterID2Slot) do
    if 1 == self.TabSwitchIndex then
      self:SetCharacterListFlag(characterInstID, nil)
    else
      self:SetPresetTeamListFlag(characterInstID, nil)
    end
  end
  characterID2Slot = self.UISystem.CharacterID2Slot
  for characterInstID, slotInfo in pairs(characterID2Slot) do
    if 1 == self.TabSwitchIndex then
      self:SetCharacterListFlag(characterInstID, slotInfo.RoomIndex)
    else
      self:SetPresetTeamListFlag(characterInstID, slotInfo.RoomIndex)
    end
  end
  self:CheckPresetTeamListLaunchFlag()
end

function c_UMG_AbyssTeam:SetCharacterListFlag(characterInstID, roomIndex)
  local characterIndex = self.UISystem.CharacterID2Index[characterInstID]
  if characterIndex then
    local characterWidget = self.WidgetBP.List_Character:GetEntryWidgetFromItem(characterIndex - 1)
    if characterWidget then
      self:SetCharacterWidgetTeamFlag(characterWidget, roomIndex, true)
    end
  end
end

function c_UMG_AbyssTeam:SetPresetTeamListFlag(characterInstID, roomIndex)
  local characterPresetTeamPos = self.UISystem.CharacterID2PresetTeamPos[characterInstID]
  if characterPresetTeamPos then
    for teamIndex, slot in pairs(characterPresetTeamPos) do
      local presetTeamWidget = self.WidgetBP.List_Team:GetEntryWidgetFromItem(teamIndex - 1)
      if presetTeamWidget then
        self:SetCharacterWidgetTeamFlag(presetTeamWidget["PresetHero_" .. slot], roomIndex, false)
      end
    end
  end
end

function c_UMG_AbyssTeam:CheckPresetTeamListLaunchFlag()
  for teamIndex, teamInfo in ipairs(self.AllPresetTeamInfo) do
    local presetTeamWidget = self.WidgetBP.List_Team:GetEntryWidgetFromItem(teamIndex - 1)
    if presetTeamWidget then
      local bLaunch, bHasCharacter = self:_comparePresetTeamWithAbyssRoom(teamInfo.Characters)
      presetTeamWidget:WBPSetSelect(bLaunch)
    end
  end
end

function c_UMG_AbyssTeam:_comparePresetTeamWithAbyssRoom(TeamCharacters)
  local RoomInfos = self.UISystem.TeamInfos
  if not RoomInfos then
    return false, false
  end
  local notNull = false
  for roomIndex, characterInfos in pairs(RoomInfos) do
    local compareCount = 0
    notNull = false
    for slot, characterInstID in pairs(characterInfos) do
      if 0 ~= TeamCharacters[slot] then
        notNull = true
      end
      if characterInstID == TeamCharacters[slot] then
        compareCount = compareCount + 1
      end
    end
    if 4 == compareCount and notNull then
      return true, true
    end
  end
  return false, notNull
end

function c_UMG_AbyssTeam:SetCharacterWidgetTeamFlag(Widget, roomIndex, bShowDecrease)
  if Widget then
    local HeadWidget = Widget.UMG_Common_Item_Large
    if roomIndex then
      HeadWidget.Slot_Reduce:SetVisibility(bShowDecrease and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      Widget.Overlay_Team:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Box_Attribute:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Txt_TeamNum:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000124) .. roomIndex)
      Widget:WBPSetTeamColor(roomIndex - 1)
    else
      HeadWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Overlay_Team:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Box_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_AbyssTeam:OnEntryTabSwitchInitialized(Index, Widget)
  if Widget then
    Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000120 + Index))
    Widget:WBPSetSelect(self.TabSwitchIndex == Index)
    if self.btnTabSwitchBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnTabSwitchBinds[Index])
    end
    self.btnTabSwitchBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedTabSwitchButton, Index)
  end
end

function c_UMG_AbyssTeam:OnEntryTabSwitchReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnTabSwitchBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnTabSwitchBinds[Index])
    self.btnTabSwitchBinds[Index] = nil
  end
end

function c_UMG_AbyssTeam:OnClickedTabSwitchButton(DelegateID, Index)
  if self.TabSwitchIndex == Index then
    return
  end
  local SortList = self.WidgetBP.Tab_Switch.List_Tab
  local widget = SortList:GetItemByIndex(self.TabSwitchIndex - 1)
  widget:WBPSetSelect(false)
  widget = SortList:GetItemByIndex(Index - 1)
  widget:WBPSetSelect(true)
  self.TabSwitchIndex = Index
  self:SetWidgetLuaBindingValue("Switcher_List_ActiveWidgetIndex", Index - 1)
  self:SetCharacterInRoomFlag()
end

function c_UMG_AbyssTeam:OnEntrySortInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    Widget:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.SortInfo[Index].transID))
    Widget:WBPSetState(0)
    Widget.CheckBox_Single:WBPSetActive(self.SortInfo[Index].sortType == self.UISystem.SortData.sortType)
    if self.btnSortBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortBinds[Index])
    end
    self.btnSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedSortTypeButton, Index, self.SortInfo[Index].sortType)
  end
end

function c_UMG_AbyssTeam:OnEntrySortReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnSortBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnSortBinds[Index])
    self.btnSortBinds[Index] = nil
  end
end

function c_UMG_AbyssTeam:OnClickedSortTypeButton(DelegateID, Index, SortType)
  local SortList = self.WidgetBP.Filter_Menu.List_Option
  local num = SortList:GetListItems()
  for i = 1, num do
    local widget = SortList:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget.CheckBox_Single:WBPSetActive(self.SortInfo[i].sortType == SortType)
    end
  end
  self.UISystem.SortData.sortType = SortType
  self.UISystem:SaveSortInfo()
  self:RefreshCharacterList()
  self:RefreshSortState()
  self:ChangeSortTypeListShowState(false)
  if self.WidgetBP.Switcher_List then
    _SP.UIManager:SwitchFocus(self.WidgetBP.Switcher_List)
  end
end

function c_UMG_AbyssTeam:ChangeSortTypeListShowState(isShow)
  self.ShowSortType = isShow
  local widget = self.WidgetBP.Filter_Menu.List_Option
  if self.ShowSortType then
    self:SetWidgetLuaBindingValue("Filter_Menu_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Filter_Group.WBP_Common_Sort:PlayAnimation(self.WidgetBP.Filter_Group.WBP_Common_Sort.Change)
  else
    self:SetWidgetLuaBindingValue("Filter_Menu_Visibility", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Filter_Group.WBP_Common_Sort:PlayAnimationReverse(self.WidgetBP.Filter_Group.WBP_Common_Sort.Change)
  end
end

function c_UMG_AbyssTeam:OnClickedSortOrderButton()
  self.UISystem.SortData.sortOrder = self.UISystem.SortData.sortOrder % 2 + 1
  self.UISystem:SaveSortInfo()
  self:RefreshCharacterList()
  self:RefreshSortState()
end

function c_UMG_AbyssTeam:SetCharacterCornerTag(HeadWidget)
  local CornerGroup = HeadWidget.Slot_CornerGroup
  if not CornerGroup then
    return nil
  end
  CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  CornerGroup:SetActiveByTag("CharacterIdentity")
  local TagWidget = CornerGroup:GetActiveChildWidget()
  if TagWidget and TagWidget.Img_InFormation then
    TagWidget.Img_InFormation:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  return TagWidget
end

function c_UMG_AbyssTeam:OnEntryCharacterInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local HeadWidget = Widget.UMG_Common_Item_Large
    HeadWidget.Frame_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    HeadWidget.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local CharacterInfo = self.AllCharacterInfo[Index]
    local CharacterBaseInfo = CharacterInfo.data
    HeadWidget.ItemContent.Txt_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(CharacterBaseInfo.level))
    local rareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, tonumber(CharacterBaseInfo.Rare_Type))
    if rareIconPath then
      self.IconLoader:LoadIcon(rareIconPath, self, self.OnListItemLoadIcon, self.WidgetBP.List_Character, Index, nil, "Img_Bg_Quality")
    end
    if HeadWidget.ItemContent.VX_Gold then
      local IsGold = tonumber(CharacterBaseInfo.Rare_Type) == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold
      HeadWidget.ItemContent.VX_Gold:SetVisibility(IsGold and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
    local TagWidget = self:SetCharacterCornerTag(HeadWidget)
    if TagWidget then
      local ElementData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterBaseInfo.Element_Type)
      if ElementData and ElementData.ElementIconColor then
        TagWidget.Overlay_Attribute:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self.IconLoader:LoadIcon(ElementData.ElementIconColor, self, self.OnListTagLoadIcon, self.WidgetBP.List_Character, Index, nil, "Slot_CornerGroup", "Img_Attribute")
      else
        TagWidget.Overlay_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      local IdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, CharacterBaseInfo.Identity_Type)
      if IdentityData and IdentityData.IconPath then
        self.IconLoader:LoadIcon(IdentityData.IconPath, self, self.OnListTagLoadIcon, self.WidgetBP.List_Character, Index, nil, "Slot_CornerGroup", "Img_CharacterGuideBook")
        TagWidget.Img_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        TagWidget.Img_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    local card_icon_path = self.CharacterDataSystem:GetCharacterCardIcon(CharacterInfo.characterID)
    if card_icon_path then
      self.IconLoader:LoadIcon(card_icon_path, self, self.OnListItemLoadIcon, self.WidgetBP.List_Character, Index, nil, "Img_Item")
    end
    if self.btnCharacterBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index])
    end
    self.btnCharacterBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(HeadWidget.Btn_ClickArea.OnClicked, self, self.OnClickCharacter, Index, CharacterInfo.characterID)
    if self.btnCharacterDelBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterDelBinds[Index])
    end
    local FinalWidget = HeadWidget.Slot_Reduce:GetActiveChildWidget()
    if FinalWidget and FinalWidget.UMG_Common_Btn_Reduce then
      self.btnCharacterDelBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(FinalWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnClickCharacterDelBtn, Index, CharacterInfo.characterID)
    end
    local characterID2Slot = self.UISystem.CharacterID2Slot and self.UISystem.CharacterID2Slot[CharacterInfo.characterID] or nil
    self:SetCharacterWidgetTeamFlag(Widget, characterID2Slot and characterID2Slot.RoomIndex or nil, true)
  end
end

function c_UMG_AbyssTeam:OnClickCharacter(DelegateID, Index, CharacterInstID)
  _SP.Logger.LogFormat("c_UMG_AbyssTeam:OnClickCharacter Index = %s, CharacterID = %s", Index, CharacterInstID)
  local curCharacterID2Slot = self.UISystem.CharacterID2Slot[CharacterInstID]
  if curCharacterID2Slot then
    self.UISystem:RemoveCharacterFromAbyssTeamInfo(curCharacterID2Slot.RoomIndex, curCharacterID2Slot.Slot, true)
  else
    if self.hasNextSlot then
      self.UISystem:InsertCharacterToAbyssTeamInfo(self.NextSlotInfo.Index, self.NextSlotInfo.Slot, CharacterInstID, true)
    else
    end
  end
end

function c_UMG_AbyssTeam:OnClickCharacterDelBtn(DelegateID, Index, CharacterInstID)
  _SP.Logger.LogFormat("c_UMG_AbyssTeam:OnClickCharacterDelBtn Index = %s, CharacterID = %s", Index, CharacterInstID)
  local curCharacterID2Slot = self.UISystem.CharacterID2Slot[CharacterInstID]
  if curCharacterID2Slot then
    self.UISystem:RemoveCharacterFromAbyssTeamInfo(curCharacterID2Slot.RoomIndex, curCharacterID2Slot.Slot, true)
  end
end

function c_UMG_AbyssTeam:OnEntryCharacterReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnCharacterBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterBinds[Index])
    self.btnCharacterBinds[Index] = nil
  end
  if self.btnCharacterDelBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnCharacterDelBinds[Index])
    self.btnCharacterDelBinds[Index] = nil
  end
end

function c_UMG_AbyssTeam:OnEntryPresetTeamInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    Widget.Txt_Select:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010800004))
    if Widget.UMG_InputPrompt_Text then
      if Widget.UMG_InputPrompt_Text.UMG_InputPrompt then
        Widget.UMG_InputPrompt_Text.UMG_InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
        Widget.UMG_InputPrompt_Text.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      if Widget.UMG_InputPrompt_Text.Text_InputPrompt then
        Widget.UMG_InputPrompt_Text.Text_InputPrompt:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010800003))
      end
    end
    local TeamInfo = self.AllPresetTeamInfo[Index]
    Widget.Txt_Title:SetText(TeamInfo.TeamName)
    for i = 1, 4 do
      self:SetPresetTeamCharacterInfo(Widget["PresetHero_" .. i], TeamInfo.Characters[i], Index, i)
    end
    local bLaunch, hasCharacter = self:_comparePresetTeamWithAbyssRoom(TeamInfo.Characters)
    Widget:WBPSetSelect(bLaunch)
    if self.btnPresetTeamBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnPresetTeamBinds[Index])
    end
    self.btnPresetTeamBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickPresetTeam, Index, hasCharacter)
  end
end

function c_UMG_AbyssTeam:SetPresetTeamCharacterInfo(Widget, characterInstID, teamIndex, teamSlot)
  local HeadWidget = Widget.UMG_Common_Item_Large
  if nil ~= characterInstID and 0 ~= characterInstID then
    HeadWidget.Frame_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    HeadWidget.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    HeadWidget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    HeadWidget.Slot_Empty:SetVisibility(UE.ESlateVisibility.Collapsed)
    local CharacterBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(characterInstID)
    HeadWidget.ItemContent.Txt_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(CharacterBaseInfo.level))
    local rareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, tonumber(CharacterBaseInfo.Rare_Type))
    if rareIconPath then
      self.IconLoader:LoadIcon(rareIconPath, self, self.OnListItemLoadIcon, self.WidgetBP.List_Team, teamIndex, teamSlot, "Img_Bg_Quality")
    end
    if HeadWidget.ItemContent.VX_Gold then
      local IsGold = tonumber(CharacterBaseInfo.Rare_Type) == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold
      HeadWidget.ItemContent.VX_Gold:SetVisibility(IsGold and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
    local TagWidget = self:SetCharacterCornerTag(HeadWidget)
    if TagWidget then
      local ElementData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterBaseInfo.Element_Type)
      if ElementData and ElementData.ElementIconColor then
        TagWidget.Overlay_Attribute:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self.IconLoader:LoadIcon(ElementData.ElementIconColor, self, self.OnListTagLoadIcon, self.WidgetBP.List_Team, teamIndex, teamSlot, "Slot_CornerGroup", "Img_Attribute")
      else
        TagWidget.Overlay_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      local IdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, CharacterBaseInfo.Identity_Type)
      if IdentityData and IdentityData.IconPath then
        self.IconLoader:LoadIcon(IdentityData.IconPath, self, self.OnListTagLoadIcon, self.WidgetBP.List_Team, teamIndex, teamSlot, "Slot_CornerGroup", "Img_CharacterGuideBook")
        TagWidget.Img_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        TagWidget.Img_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    local card_icon_path = self.CharacterDataSystem:GetCharacterCardIcon(characterInstID)
    if card_icon_path then
      self.IconLoader:LoadIcon(card_icon_path, self, self.OnListItemLoadIcon, self.WidgetBP.List_Team, teamIndex, teamSlot, "Img_Item")
    end
    local characterID2Slot = self.UISystem.CharacterID2Slot and self.UISystem.CharacterID2Slot[characterInstID] or nil
    self:SetCharacterWidgetTeamFlag(Widget, characterID2Slot and characterID2Slot.RoomIndex or nil, false)
  else
    HeadWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    HeadWidget.ItemContent:SetVisibility(UE.ESlateVisibility.Collapsed)
    HeadWidget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.Collapsed)
    HeadWidget.Slot_Empty:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    HeadWidget.Slot_Empty:SetActiveByTag("Empty")
    Widget.Overlay_Team:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Box_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AbyssTeam:OnClickPresetTeam(DelegateID, Index, hasCharacter)
  _SP.Logger.LogFormat("c_UMG_AbyssTeam:OnClickPresetTeam Index = %s", Index)
  if not hasCharacter then
    return
  end
  if 0 ~= self.SelectedRoomIndex then
    if self.UISystem:CheckPresetTeamIsUsed(Index, self.SelectedRoomIndex) then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1880000195)
    else
      self.UISystem:SetPresetTeamToAbyssRoom(Index, self.SelectedRoomIndex)
    end
  end
end

function c_UMG_AbyssTeam:OnEntryPresetTeamReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnPresetTeamBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnPresetTeamBinds[Index])
    self.btnPresetTeamBinds[Index] = nil
  end
end

function c_UMG_AbyssTeam:Btn_OpenSortList_OnButtonClicked()
  self:ChangeSortTypeListShowState(not self.ShowSortType)
  if self.ShowSortType and self.WidgetBP.Filter_Menu then
    _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Menu)
  elseif not self.ShowSortType and self.WidgetBP.Filter_Group and self.WidgetBP.Filter_Group.WBP_Common_Sort then
    _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Group.WBP_Common_Sort)
  end
end

function c_UMG_AbyssTeam:Btn_Order_OnButtonClicked()
  self:OnClickedSortOrderButton()
end

function c_UMG_AbyssTeam:CharFilter_CallBack()
  self.UISystem:OnCharFilterChange()
  self:RefreshCharacterList()
end

function c_UMG_AbyssTeam:Btn_Filter_OnButtonClicked()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_AbyssTeam:OnClickRoomSlot(RoomIndex, Slot)
  _SP.Logger.LogFormat("c_UMG_AbyssTeam:OnClickRoomSlot RoomIndex = %s, Slot = %s", RoomIndex, Slot)
  self:SelectAbyssRoom(RoomIndex, false)
  self.UISystem:RemoveCharacterFromAbyssTeamInfo(RoomIndex, Slot, true)
end

function c_UMG_AbyssTeam:Btn_FeatureInfo_OnButtonClicked()
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo("Abyss")
  end
end

function c_UMG_AbyssTeam:Btn_TeamExchange_OnButtonClicked()
  self.UISystem:ExchangeCharacterFromAbyssTeamInfo(true)
end

function c_UMG_AbyssTeam:Btn_TeamClear_OnButtonClicked()
  self.UISystem:ClearCharacterFromAbyssTeamInfo(true)
end

function c_UMG_AbyssTeam:Btn_AbyssRoom_1_OnButtonClicked()
  self:SelectAbyssRoom(1, true)
end

function c_UMG_AbyssTeam:Btn_AbyssRoom_2_OnButtonClicked()
  self:SelectAbyssRoom(2, true)
end

function c_UMG_AbyssTeam:Btn_MonsterDetail_1_OnButtonClicked()
  self:SelectAbyssRoom(1, true)
end

function c_UMG_AbyssTeam:Btn_MonsterDetail_2_OnButtonClicked()
  self:SelectAbyssRoom(2, true)
end

function c_UMG_AbyssTeam:CallBack_Gem(index)
  _SP.Logger.LogFormat("c_UMG_AbyssTeam:CallBack_Gem excute!!!")
  self.UISystem:JumpToGemUI(index)
end

function c_UMG_AbyssTeam:Btn_Gem_1_OnButtonClicked()
  self:SelectAbyssRoom(1, true)
  self.UISystem:SaveAbyssTeamData(function()
    self:CallBack_Gem(1)
  end)
end

function c_UMG_AbyssTeam:Btn_Gem_2_OnButtonClicked()
  self:SelectAbyssRoom(2, true)
  self.UISystem:SaveAbyssTeamData(function()
    self:CallBack_Gem(2)
  end)
end

function c_UMG_AbyssTeam:Btn_CharacterDetail_OnButtonClicked()
  self.UISystem:SaveAbyssTeamData(function()
    self:CallBack_CharacterDetail()
  end)
end

function c_UMG_AbyssTeam:CallBack_CharacterDetail()
  _SP.Logger.LogFormat("c_UMG_AbyssTeam:CallBack_CharacterDetail excute!!!")
  self.UISystem:JumpToCharacterShow()
end

function c_UMG_AbyssTeam:BindEvent_Btn_Team_ButtonClickedEvent()
  _SP.Logger.LogFormat("c_UMG_AbyssTeam:BindEvent_Btn_Team_ButtonClickedEvent excute!!!")
  self.UISystem:JumpToTeamSet()
end

function c_UMG_AbyssTeam:Btn_EnterAbyssRoom_OnButtonClicked()
  if not self.UISystem:CheckTeamValid() then
    return
  end
  self.UISystem:SaveAbyssTeamData(function()
    self:CallBack_EnterAbyssRoom()
  end)
end

function c_UMG_AbyssTeam:CallBack_EnterAbyssRoom()
  _SP.Logger.LogFormat("c_UMG_AbyssTeam:CallBack_EnterAbyssRoom excute!!!")
  self.UISystem:TryEnterAbyss()
end

function c_UMG_AbyssTeam:Btn_Close_OnButtonClicked()
  self.UISystem:SaveAbyssTeamData(function()
    self:CallBack_Close()
  end)
end

function c_UMG_AbyssTeam:CallBack_Close()
  _SP.Logger.LogFormat("c_UMG_AbyssTeam:CallBack_Close excute!!!")
  self.ParentSubModule:TryExitSystem()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
    _SP.SystemFunctionController:SwitchMutexGroup("AbyssEntrance", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Entrance", {
      AbyssID = self.UISystem.AbyssID
    })
  end
end

function c_UMG_AbyssTeam:BindEvent_BtnLT_OnClicked()
  if self.UISystem.TeamLenth <= 1 then
    return
  end
  if 1 == self.SelectedRoomIndex then
    self:SelectAbyssRoom(2, true)
  else
    self:SelectAbyssRoom(1, true)
  end
end

function c_UMG_AbyssTeam:BindEvent_BtnRT_OnClicked()
  self.UISystem:SaveAbyssTeamData(function()
    self:CallBack_Gem(self.SelectedRoomIndex)
  end)
end

function c_UMG_AbyssTeam:BindEvent_BtnView_OnClicked()
  if 1 == self.SelectedRoomIndex then
    self:Btn_MonsterDetail_1_OnButtonClicked()
  else
    self:Btn_MonsterDetail_2_OnButtonClicked()
  end
end

function c_UMG_AbyssTeam:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_AbyssTeam:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_AbyssTeam:GetListHeadWidget(ListWidget, Index, Slot)
  local EntryWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not EntryWidget then
    return nil
  end
  if not Slot then
    return EntryWidget.UMG_Common_Item_Large
  end
  local SlotWidget = EntryWidget["PresetHero_" .. Slot]
  return SlotWidget and SlotWidget.UMG_Common_Item_Large
end

function c_UMG_AbyssTeam:OnListItemLoadIcon(Texture, ListWidget, Index, Slot, WidgetName)
  local HeadWidget = self:GetListHeadWidget(ListWidget, Index, Slot)
  local ItemContent = HeadWidget and HeadWidget.ItemContent
  local ImgWidget = ItemContent and ItemContent[WidgetName]
  if ImgWidget then
    ImgWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_AbyssTeam:OnListTagLoadIcon(Texture, ListWidget, Index, Slot, SlotName, WidgetName)
  local HeadWidget = self:GetListHeadWidget(ListWidget, Index, Slot)
  local CornerGroup = HeadWidget and HeadWidget[SlotName]
  local TagWidget = CornerGroup and CornerGroup:GetActiveChildWidget()
  if TagWidget and TagWidget[WidgetName] then
    TagWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

local Type2RichText = {
  [1] = "<img id=\"icon_attribute_fire_0\"/>",
  [2] = "<img id=\"icon_attribute_ice_0\"/>",
  [3] = "<img id=\"icon_attribute_thunder_0\"/>",
  [4] = "<img id=\"icon_attribute_gravity_0\"/>",
  [5] = "<img id=\"icon_attribute_radiation_0\"/>",
  [6] = "<img id=\"icon_attribute_corrosion_0\"/>",
  [7] = "<img id=\"icon_attribute_burst_0\"/>"
}

function c_UMG_AbyssTeam:GetElementRichText(ElementTypes)
  if not ElementTypes then
    return ""
  end
  local ElementRichTexts = {}
  for _, ElementType in ipairs(ElementTypes) do
    ElementRichTexts[#ElementRichTexts + 1] = Type2RichText[ElementType]
  end
  return table.concat(ElementRichTexts)
end

return c_UMG_AbyssTeam
