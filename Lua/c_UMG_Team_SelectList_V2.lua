local c_UMG_Team_SelectList_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_SelectList_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamSelect_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamSelect_NoSelectTip_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamSelect_NoSelectTip_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Team_NameBoard_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Team_NameBoard_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Role_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Filter_Menu_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.bind = {}
  self.btnSortBinds = {}
  self.ClickID = 0
  self.CharacterID = 0
  self.ShowSortType = false
  self.TeamUISystem.OnEventCharacterMultiple:Bind(self, self.OnRefreshCharacterList)
  self.OnCloseSingleUI = self.TeamUISystem.OnCloseSingleUI:Register(self, self.CloseUI)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Team_SelectList_V2 : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_Team_SelectList_V2 : PlayerDetailSystem is nil")
    return
  end
  self._inAnimationHandleID = self:RegisterCommonInAnimationEndDelegate(self, self._OnCommonInAnimationEnd)
end

function c_UMG_Team_SelectList_V2:OnUnInitialize()
  if self.OnCloseSingleUI and self.TeamUISystem.OnCloseSingleUI then
    self.TeamUISystem.OnCloseSingleUI:UnRegister(self.OnCloseSingleUI)
    self.OnCloseSingleUI = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self._inAnimationHandleID then
    self:UnRegisterCommonInAnimationEndDelegate(self._inAnimationHandleID)
    self._inAnimationHandleID = nil
  end
end

function c_UMG_Team_SelectList_V2:_OnCommonInAnimationEnd()
  _SP.UIManager:EnableInput()
end

function c_UMG_Team_SelectList_V2:OnShow()
  self:InitTrans()
  self.TeamUISystem:RefreshSelectedCharacterIDs()
  self:InitSortList()
  self:InitCharacterListInfo()
  self:SetTeamNameBoard()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Team_SelectList_V2:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("TeamSelect_Title", 1010800005)
  self:SetWidgetLuaBindingLocalizedText("TeamSelect_NoSelectTip_1", 1010800023)
  self:SetWidgetLuaBindingLocalizedText("TeamSelect_NoSelectTip_2", 1010800024)
end

function c_UMG_Team_SelectList_V2:OnClickedSortTypeButton(DelegateID, Index, SortType)
  local SortList = self.WidgetBP.Filter_Menu.List_Option
  local num = SortList:GetListItems()
  for i = 1, num do
    local widget = SortList:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget.CheckBox_Single:WBPSetActive(self.SortInfo[i].sortType == SortType)
    end
  end
  self.TeamUISystem.SortData.sortType = SortType
  self.TeamUISystem:SaveSortInfo()
  self:InitCharacterListInfo()
  self:RefreshSortState()
  self:ChangeSortTypeListShowState(false)
  if self.WidgetBP.Switcher_List then
    _SP.UIManager:SwitchFocus(self.WidgetBP.Switcher_List)
  end
  if self.WidgetBP.Filter_Group and self.WidgetBP.Filter_Group.WBP_Common_Sort then
    _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Group.WBP_Common_Sort)
  end
end

function c_UMG_Team_SelectList_V2:OnClickedSortOrderButton()
  self.TeamUISystem.SortData.sortOrder = self.TeamUISystem.SortData.sortOrder % 2 + 1
  self.TeamUISystem:SaveSortInfo()
  self:InitCharacterListInfo()
  self:RefreshSortState()
end

function c_UMG_Team_SelectList_V2:RefreshSortState()
  for k, v in ipairs(self.SortInfo) do
    if v.sortType == self.TeamUISystem.SortData.sortType then
      self.WidgetBP.Filter_Group.WBP_Common_Sort:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(v.transID))
    end
  end
  if self.TeamUISystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Ascending then
    self.WidgetBP.Filter_Group.WBP_Common_Reverse_Cell:WBPSetState(0)
  elseif self.TeamUISystem.SortData.sortOrder == _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending then
    self.WidgetBP.Filter_Group.WBP_Common_Reverse_Cell:WBPSetState(1)
  end
end

function c_UMG_Team_SelectList_V2:OnEntrySortInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    Widget:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.SortInfo[Index].transID))
    Widget:WBPSetState(0)
    Widget.CheckBox_Single:WBPSetActive(self.SortInfo[Index].sortType == self.TeamUISystem.SortData.sortType)
    if self.btnSortBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnSortBinds[Index])
    end
    self.btnSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedSortTypeButton, Index, self.SortInfo[Index].sortType)
  end
end

function c_UMG_Team_SelectList_V2:OnEntrySortReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnSortBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnSortBinds[Index])
    self.btnSortBinds[Index] = nil
  end
end

function c_UMG_Team_SelectList_V2:InitSortList()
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
  local SortList = self.WidgetBP.Filter_Menu.List_Option
  if self.SortListEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SortListEntryInitHandle)
  end
  if self.SortListEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SortListEntryReleasedHandle)
  end
  self.SortListEntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(SortList.BP_OnEntryInitialized, self, self.OnEntrySortInitialized)
  self.SortListEntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(SortList.BP_OnEntryReleased, self, self.OnEntrySortReleased)
  SortList:BP_SetListItems(#self.SortInfo)
  self:RefreshSortState()
  self:ChangeSortTypeListShowState(false)
end

function c_UMG_Team_SelectList_V2:OnEntryCharacterListInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local HeadWidget = Widget
    HeadWidget.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local CharacterInfo = self.AllCharacterInfo[Index]
    if not CharacterInfo then
      return
    end
    if Index == self.ClickID or self.CharacterID == CharacterInfo.characterID then
      HeadWidget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      HeadWidget.Frame_Marked:SetRenderOpacity(1)
      HeadWidget.Frame_Marked.Img_Frame:SetRenderOpacity(1)
    else
      HeadWidget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local roleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(CharacterInfo.characterID)
    local level = roleBaseInfo.level
    HeadWidget.ItemContent.Txt_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(level))
    self:LoadCharacterEntryIcons(HeadWidget, Index, CharacterInfo, roleBaseInfo)
    if self.bind[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bind[Index])
    end
    self.bind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(HeadWidget.Btn_ClickArea.OnClicked, self, function()
      self:OnClickCharacter(Index, self.AllCharacterInfo[Index])
    end)
    Widget.Slot_CornerGroup:SetActiveByTag("CharacterIdentity")
    local SingleTagWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
    if SingleTagWidget then
      local ElementData = self.TeamUISystem:OnGetElementTypeData(roleBaseInfo.Element_Type)
      if ElementData and ElementData.ElementIconColor then
        self.IconLoader:LoadIcon(ElementData.ElementIconColor, self, self.OnCharacterListLoadTagIcon, self.WidgetBP.List_Character, Index, "Slot_CornerGroup", "Img_Attribute")
      end
      local IdentityData = self.TeamUISystem:OnGetIdentityTypeData(roleBaseInfo.Identity_Type)
      if IdentityData and IdentityData.IconPath then
        self.IconLoader:LoadIcon(IdentityData.IconPath, self, self.OnCharacterListLoadTagIcon, self.WidgetBP.List_Character, Index, "Slot_CornerGroup", "Img_CharacterGuideBook")
        SingleTagWidget.Img_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      SingleTagWidget.Img_InFormation:SetVisibility(CharacterInfo.inTeam and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Team_SelectList_V2:OnEntryCharacterListReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.bind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bind[Index])
    self.bind[Index] = nil
  end
end

function c_UMG_Team_SelectList_V2:OnEntryCharacterListMultipleInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local HeadWidget = Widget
    HeadWidget.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local CharacterInfo = self.AllCharacterInfo[Index]
    if not CharacterInfo then
      return
    end
    local inTeamIndex = 0
    if self.TeamUISystem.selectedInstIDs[CharacterInfo.characterID] then
      HeadWidget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      HeadWidget.Frame_Marked:SetRenderOpacity(1)
      HeadWidget.Frame_Marked.Img_Frame:SetRenderOpacity(1)
      inTeamIndex = self.TeamUISystem.selectedInstIDs[CharacterInfo.characterID]
    else
      HeadWidget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local roleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(CharacterInfo.characterID)
    local level = roleBaseInfo.level
    HeadWidget.ItemContent.Txt_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(level))
    self:LoadCharacterEntryIcons(HeadWidget, Index, CharacterInfo, roleBaseInfo)
    if self.bind[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bind[Index])
    end
    self.bind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(HeadWidget.Btn_ClickArea.OnClicked, self, function()
      self:OnClickCharacterMultiple(Index, self.AllCharacterInfo[Index])
    end)
    Widget.Slot_CornerGroup:SetActiveByTag("TeamNum")
    local MultipleTagWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
    if MultipleTagWidget then
      local ElementData = self.TeamUISystem:OnGetElementTypeData(roleBaseInfo.Element_Type)
      if ElementData and ElementData.ElementIconColor then
        self.IconLoader:LoadIcon(ElementData.ElementIconColor, self, self.OnCharacterListLoadTagIcon, self.WidgetBP.List_Character, Index, "Slot_CornerGroup", "Img_Attribute")
      end
      local IdentityData = self.TeamUISystem:OnGetIdentityTypeData(roleBaseInfo.Identity_Type)
      if IdentityData and IdentityData.IconPath then
        self.IconLoader:LoadIcon(IdentityData.IconPath, self, self.OnCharacterListLoadTagIcon, self.WidgetBP.List_Character, Index, "Slot_CornerGroup", "Img_CharacterGuideBook")
        MultipleTagWidget.Img_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      MultipleTagWidget.Panel_Team:SetVisibility(0 ~= inTeamIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      MultipleTagWidget.Text_Multiple:SetText(inTeamIndex)
    end
  end
end

function c_UMG_Team_SelectList_V2:OnEntryCharacterListMultipleReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.bind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bind[Index])
    self.bind[Index] = nil
  end
end

function c_UMG_Team_SelectList_V2:InitCharacterListInfo()
  local hasFilter, allCharacterInfo = self.TeamUISystem:GetAllCharacterList()
  self.AllCharacterInfo = allCharacterInfo
  self.WidgetBP.Filter_Group.WBP_Common_Filter:WBPSetActive(hasFilter)
  if self.CharacterListEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterListEntryInitHandle)
  end
  if self.CharacterListEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterListEntryReleasedHandle)
  end
  for k, v in pairs(self.bind) do
    if v then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
      v = nil
    end
  end
  self.bind = {}
  if self.TeamUISystem.bIsSingle then
    self.ClickID = 0
    self.CharacterID = self.TeamUISystem.InstID
    self.CharacterListEntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Character.BP_OnEntryInitialized, self, self.OnEntryCharacterListInitialized)
    self.CharacterListEntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Character.BP_OnEntryReleased, self, self.OnEntryCharacterListReleased)
  else
    self.CharacterListEntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Character.BP_OnEntryInitialized, self, self.OnEntryCharacterListMultipleInitialized)
    self.CharacterListEntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Character.BP_OnEntryReleased, self, self.OnEntryCharacterListMultipleReleased)
  end
  _SP.Logger.LogFormat("c_UMG_Team_SelectList_V2 : InitCharacterListInfo Character Num %s", self.AllCharacterInfo)
  self.WidgetBP.List_Character:BP_SetListItems(#self.AllCharacterInfo)
end

function c_UMG_Team_SelectList_V2:OnRefreshCharacterList()
  local ItemsNum = self.WidgetBP.List_Character:GetListItems()
  if self.TeamUISystem.bIsSingle then
    for j = 1, ItemsNum do
      local Widget = self.WidgetBP.List_Character:GetEntryWidgetFromItem(j - 1)
      if Widget then
        self:OnEntryCharacterListInitialized(nil, j - 1, Widget)
      end
    end
  else
    for j = 1, ItemsNum do
      local Widget = self.WidgetBP.List_Character:GetEntryWidgetFromItem(j - 1)
      if Widget then
        self:OnEntryCharacterListMultipleInitialized(nil, j - 1, Widget)
      end
    end
  end
end

function c_UMG_Team_SelectList_V2:OnHidden()
  if self.CharacterListEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterListEntryInitHandle)
    self.CharacterListEntryInitHandle = nil
  end
  if self.CharacterListEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterListEntryReleasedHandle)
    self.CharacterListEntryReleasedHandle = nil
  end
  if self.SortListEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SortListEntryInitHandle)
    self.SortListEntryInitHandle = nil
  end
  if self.SortListEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SortListEntryReleasedHandle)
    self.SortListEntryReleasedHandle = nil
  end
  if self.GemListEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GemListEntryInitHandle)
    self.GemListEntryInitHandle = nil
  end
  if self.GemListEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GemListEntryReleasedHandle)
    self.GemListEntryReleasedHandle = nil
  end
  self:ClearBtnBinds()
  self.TeamUISystem:RefreshSelectedCharacterIDs()
  self.ShowSortType = false
  self:SetWidgetLuaBindingValue("Filter_Menu_Visibility", UE.ESlateVisibility.Collapsed)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_Team_SelectList_V2:ClearBtnBinds()
  for k, v in pairs(self.bind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    v = nil
  end
  self.bind = {}
  for k, v in pairs(self.btnSortBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    v = nil
  end
  self.btnSortBinds = {}
end

function c_UMG_Team_SelectList_V2:OnClickCharacter(index, CharacterInfo)
  if not CharacterInfo then
    _SP.Logger.LogFormat("c_UMG_Team_SelectList_V2:OnClickCharacter index = %s  characterInfo is nil")
    return
  end
  _SP.Logger.LogFormat("c_UMG_Team_SelectList_V2:OnClickCharacter index = %s  characterID = %s", index, CharacterInfo.characterID)
  if self.ClickID == index then
    return
  end
  self.TeamUISystem:OnClickCharacter(CharacterInfo.characterID)
  self.ClickID = index
  self.CharacterID = CharacterInfo.characterID
  self:OnRefreshCharacterList()
  self:SetTeamNameBoard()
end

function c_UMG_Team_SelectList_V2:OnClickCharacterMultiple(index, CharacterInfo)
  if not CharacterInfo then
    _SP.Logger.LogFormat("c_UMG_Team_SelectList_V2:OnClickCharacterMultiple index = %s  characterInfo is nil")
    return
  end
  _SP.Logger.LogFormat("c_UMG_Team_SelectList_V2:OnClickCharacterMultiple index = %s  characterID = %s", index, CharacterInfo.characterID)
  self.TeamUISystem:OnClickCharacter(CharacterInfo.characterID)
  self:SetTeamNameBoard()
end

function c_UMG_Team_SelectList_V2:OnGemEntryInitialized(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Team_SelectList_V2 : OnGemEntryInitialized init " .. curCharacterIndex .. " " .. Index)
  if Widget then
    local teamGemInfo = self.TeamUISystem:GetPresetTeamGemInfo()
    local characterGemInfo = teamGemInfo[curCharacterIndex]
    if not characterGemInfo then
      Widget.Image_JeweledIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
      return
    end
    local CharacterID = characterGemInfo.CharacterID
    local gemSlotInfo = characterGemInfo.GemSlotInfo[Index]
    local hasCharacter = true
    if 0 == CharacterID then
      hasCharacter = false
    end
    local gemIconM = Widget.Image_JeweledIcon:GetDynamicMaterial()
    Widget.Image_JeweledIcon:SetVisibility(gemSlotInfo.hasGem and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if gemSlotInfo.hasGem then
      local gemIconPath = self.TeamUISystem:GetGemIconPath(gemSlotInfo.GemData.ID)
      if gemIconPath and self.WidgetBP.Team_NameBoard then
        self.IconLoader:LoadIcon(gemIconPath.Icon, self, self.OnListLoadMaterialIcon, self.WidgetBP.Team_NameBoard.UniFallView_JeweledList, Index, "Image_JeweledIcon", "BaseTexture")
      end
    end
    if gemSlotInfo.canUse then
      gemIconM:SetScalarParameterValue("Desaturation", 0)
    else
      gemIconM:SetScalarParameterValue("Desaturation", 1)
    end
    _SP.Logger.Log("c_UMG_Team_SelectList_V2 : OnGemEntryInitialized finish " .. curCharacterIndex .. " " .. Index)
  end
end

function c_UMG_Team_SelectList_V2:OnGemEntryReleased(DelegateID, Index, Widget, curCharacterIndex)
  Index = Index + 1
end

function c_UMG_Team_SelectList_V2:SetTeamNameBoard()
  if self.TeamUISystem.bIsSingle then
    if 0 ~= self.CharacterID and self.CharacterID ~= nil then
      self:SetWidgetLuaBindingValue("Switcher_Role_ActiveWidgetIndex", 0)
    else
      self:SetWidgetLuaBindingValue("Switcher_Role_ActiveWidgetIndex", 1)
      return
    end
  else
    self:SetWidgetLuaBindingValue("Switcher_Role_ActiveWidgetIndex", 2)
    return
  end
  local name = self.TeamUISystem:GetPlayerCustomCharacterName(self.CharacterID) or self.PlayerDetailSystem:GetCharacterName(self.CharacterID)
  local roleBaseInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(self.CharacterID)
  local level = roleBaseInfo.level
  local identityType = roleBaseInfo.Identity_Type
  local elementType = roleBaseInfo.Element_Type
  local Widget = self.WidgetBP.Team_NameBoard
  if Widget then
    Widget:PlayAnimation(Widget.Common_In)
    self:SetWidgetLuaBindingValue("Team_NameBoard_Text_Level_Text", tostring(level))
    self:SetWidgetLuaBindingValue("Team_NameBoard_Text_Name_Text", tostring(name))
    local ElementData = self.TeamUISystem:OnGetElementTypeData(elementType)
    if ElementData and ElementData.ElementIconColor then
      self.IconLoader:LoadIcon(ElementData.ElementIconColor, self, self.OnLoadIcon, Widget.Image_Attribute)
    end
    local IdentityData = self.TeamUISystem:OnGetIdentityTypeData(identityType)
    if IdentityData and IdentityData.IconPath then
      self.IconLoader:LoadIcon(IdentityData.IconPath, self, self.OnLoadIcon, Widget.Image_Type)
    end
    if self.GemListEntryInitHandle then
      self:RefreshGemListInfo()
    else
      self.GemListEntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_JeweledList.BP_OnEntryInitialized, self, self.OnGemEntryInitialized, self.TeamUISystem.PositionID)
      self.GemListEntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_JeweledList.BP_OnEntryReleased, self, self.OnGemEntryReleased, self.TeamUISystem.PositionID)
      Widget.UniFallView_JeweledList:BP_SetListItems(3)
    end
  end
end

function c_UMG_Team_SelectList_V2:RefreshGemListInfo()
  local Widget = self.WidgetBP.Team_NameBoard
  local ItemsNum = Widget.UniFallView_JeweledList:GetListItems()
  for j = 1, ItemsNum do
    local Widget = Widget.UniFallView_JeweledList:GetEntryWidgetFromItem(j - 1)
    if Widget then
      self:OnGemEntryInitialized(nil, j - 1, Widget, self.TeamUISystem.PositionID)
    end
  end
end

function c_UMG_Team_SelectList_V2:Btn_Details_OnButtonClicked()
  if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
    self.TeamUISystem:ActiveCharacterShow()
  end
end

function c_UMG_Team_SelectList_V2:Btn_Join_OnButtonClicked()
  local GemIsInvalidList = self.TeamUISystem:GetGemIsInvalidList()
  if #GemIsInvalidList > 0 and #GemIsInvalidList <= 3 then
    self:PopGemLimitTips(GemIsInvalidList, function()
      self.TeamUISystem:OnClickSingleSave()
      self.ViewModel:CloseWidget(self.WidgetName)
    end)
  else
    self.TeamUISystem:OnClickSingleSave()
  end
end

function c_UMG_Team_SelectList_V2:Btn_OK_OnButtonClicked()
  local GemIsInvalidList = self.TeamUISystem:GetGemIsInvalidList()
  if #GemIsInvalidList > 0 and #GemIsInvalidList <= 3 then
    self:PopGemLimitTips(GemIsInvalidList, function()
      if self.TeamUISystem:OnClickMultiSave() then
        self.ViewModel:CloseWidget(self.WidgetName)
      end
    end)
  elseif self.TeamUISystem:OnClickMultiSave() then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Team_SelectList_V2:BindEvent_Filter_Group_WBP_Common_Sort_ButtonClickedEvent()
  self:ChangeSortTypeListShowState(not self.ShowSortType)
  if self.ShowSortType and self.WidgetBP.Filter_Menu then
    _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Menu)
  elseif not self.ShowSortType and self.WidgetBP.Filter_Group and self.WidgetBP.Filter_Group.WBP_Common_Sort then
    _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Group.WBP_Common_Sort)
  end
end

function c_UMG_Team_SelectList_V2:ChangeSortTypeListShowState(isShow)
  self.ShowSortType = isShow
  if self.ShowSortType then
    self:SetWidgetLuaBindingValue("Filter_Menu_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Filter_Group.WBP_Common_Sort:PlayAnimation(self.WidgetBP.Filter_Group.WBP_Common_Sort.Change)
  else
    self:SetWidgetLuaBindingValue("Filter_Menu_Visibility", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Filter_Group.WBP_Common_Sort:PlayAnimationReverse(self.WidgetBP.Filter_Group.WBP_Common_Sort.Change)
  end
end

function c_UMG_Team_SelectList_V2:BindEvent_Filter_Group_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  self:OnClickedSortOrderButton()
end

function c_UMG_Team_SelectList_V2:CharFilter_CallBack()
  self.TeamUISystem:OnCharFilterChange()
  self:InitCharacterListInfo()
  self:SetTeamNameBoard()
end

function c_UMG_Team_SelectList_V2:BindEvent_Filter_Group_WBP_Common_Filter_ButtonClickedEvent()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_Team_SelectList_V2:PopGemLimitTips(CharacterIDList, callback)
  local characterNameList = {}
  for _, CharacterID in pairs(CharacterIDList) do
    local name = self.TeamUISystem:GetPlayerCustomCharacterName(CharacterID) or self.PlayerDetailSystem:GetCharacterName(CharacterID)
    characterNameList[#characterNameList + 1] = table.concat({
      "<S_Yellow24>",
      name,
      "</>"
    })
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1700000025)
  if 1 == #characterNameList then
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1700000028), characterNameList[1])
  elseif 2 == #characterNameList then
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1700000027), characterNameList[1], characterNameList[2])
  elseif 3 == #characterNameList then
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1700000026), characterNameList[1], characterNameList[2], characterNameList[3])
  end
  args.isNotShowClose = true
  args.confirmCallBack = callback
  
  function args.cancelCallBack()
  end
  
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
end

function c_UMG_Team_SelectList_V2:CloseUI()
  if self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.SelectList then
    self.TeamUISystem:ReturnToPreLayer()
  end
end

function c_UMG_Team_SelectList_V2:LoadCharacterEntryIcons(HeadWidget, Index, CharacterInfo, roleBaseInfo)
  if not HeadWidget or not roleBaseInfo then
    return
  end
  local rareBgPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, tonumber(roleBaseInfo.Rare_Type))
  if rareBgPath then
    self.IconLoader:LoadIcon(rareBgPath, self, self.OnCharacterListLoadIcon, self.WidgetBP.List_Character, Index, "Img_Bg_Quality", true)
  end
  local HeadIconPath = self.PlayerDetailSystem:GetCharacterCardIcon(CharacterInfo.characterID)
  HeadWidget.ItemContent.Img_Item:SetVisibility(HeadIconPath and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if HeadIconPath then
    self.IconLoader:LoadIcon(HeadIconPath, self, self.OnCharacterListLoadIcon, self.WidgetBP.List_Character, Index, "Img_Item", true)
  end
  if HeadWidget.ItemContent.VX_Gold then
    if tonumber(roleBaseInfo.Rare_Type) == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
      HeadWidget.ItemContent.VX_Gold:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      HeadWidget.ItemContent.VX_Gold:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Team_SelectList_V2:OnInputDeviceChanged(DeviceType)
  if self.WidgetBP.List_Character then
    _SP.UIManager:SwitchFocus(self.WidgetBP.List_Character)
  end
  self:ChangeSortTypeListShowState(false)
end

function c_UMG_Team_SelectList_V2:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Team_SelectList_V2:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Team_SelectList_V2:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_Team_SelectList_V2:OnListLoadMaterialIcon(Texture, ListWidget, Index, WidgetName, MaterialName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget[WidgetName]:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Team_SelectList_V2:OnCharacterListLoadIcon(Texture, ListWidget, Index, WidgetName, IsInItemContent)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local TargetWidget
  if not IsInItemContent then
    TargetWidget = ImgWidget[WidgetName]
  else
    TargetWidget = ImgWidget.ItemContent[WidgetName]
  end
  if TargetWidget then
    TargetWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Team_SelectList_V2:OnCharacterListLoadTagIcon(Texture, ListWidget, Index, SlotName, WidgetName)
  local Widget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  local TagWidget = Widget[SlotName]:GetActiveChildWidget()
  if TagWidget and TagWidget[WidgetName] then
    TagWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

return c_UMG_Team_SelectList_V2
