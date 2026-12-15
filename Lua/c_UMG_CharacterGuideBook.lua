local c_UMG_CharacterGuideBook = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterGuideBook:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BtnCancel_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnOk_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_BtnTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SwitchBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Deatil_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NoTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NoTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_NoTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Switch_Scroll_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_RoleAttribute_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RoleName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CustomView_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnOk_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnCancel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnCancel_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnCancel_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnOk_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnOk_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_2_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_1_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.DataSystem = self.ParentSubModule:GetSubModuleSystem("Data")
  local CustomView = self.WidgetBP.CustomView_Left
  self.CustomViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(CustomView.BP_OnEntryInitialized, self, self.OnEntryInitialized_CustomView)
  self.CustomViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(CustomView.BP_OnEntryReleased, self, self.OnEntryReleased_CustomView)
  self.CustomViewListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(CustomView.BP_OnListInitFinished, self, self.OnListInitFinished_CustomView)
  self.TabListWidget = self.WidgetBP.UMG_Common_Tab_Switch_Scroll.List_Tab
  self.TabClickBind = {}
  self.BindTabListInitID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabListWidget.BP_OnEntryInitialized, self, self.RefreshTabList)
  self.CharacterChangeBindID = self.PlayerDetailDataModule:RegisterGuideBookGuidingCharacterChangedDelegate(self, self.OnCharacterChanged)
  self.GuideBookMaterialSwitchStateBindID = self.PlayerDetailDataModule:RegisterGuideBookMaterialSwitchStateChangedDelegate(self, self.UpdateGuideBookMaterialSwitchState)
  self:InitCommonTop()
  self:InitSortList()
  self.PlayerDetailDataModule:ResetCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character)
  self.ElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  self:SetWidgetLuaBindingValue("Text_NoTips_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("Text_NoTips_Text", 1010900169)
  self:SetWidgetLuaBindingLocalizedText("BtnOk_Text_Info_Text", 1010900166)
  self:SetWidgetLuaBindingLocalizedText("BtnCancel_Text_Info_Text", 1010900167)
  self:SetWidgetLuaBindingLocalizedText("Text_Deatil_Text", 1010900160)
  self:SetWidgetLuaBindingLocalizedText("Text_SwitchBtn_Text", 1010900161)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.BtnOk, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.BtnCancel, 1, false)
end

function c_UMG_CharacterGuideBook:OnUnInitialize()
  if self.CustomViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewInitHandle)
    self.CustomViewInitHandle = nil
  end
  if self.CustomViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewReleasedHandle)
    self.CustomViewReleasedHandle = nil
  end
  if self.CustomViewListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewListInitFinishedHandle)
    self.CustomViewListInitFinishedHandle = nil
  end
  if self.BindTabListInitID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindTabListInitID)
    self.BindTabListInitID = nil
  end
  if self.CharacterChangeBindID then
    self.PlayerDetailDataModule:UnRegisterGuideBookGuidingCharacterChangedDelegate(self.CharacterChangeBindID)
    self.CharacterChangeBindID = nil
  end
  if self.GuideBookMaterialSwitchStateBindID then
    self.PlayerDetailDataModule:UnRegisterGuideBookMaterialSwitchStateChangedDelegate(self.GuideBookMaterialSwitchStateBindID)
    self.GuideBookMaterialSwitchStateBindID = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterGuideBook:OnShow()
  self:InitCommonTab()
  self:InitCustomView()
  self:UpdateRightContent()
  self:UpdateRightList()
  self:UpdateGuideBookMaterialSwitchState()
end

function c_UMG_CharacterGuideBook:OnHidden()
  self:UnInitCommonTab()
  self:UnInitCustomView()
end

function c_UMG_CharacterGuideBook:OnCharacterChanged(character_id, old_character_id)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    if nil == character_id or 0 == character_id then
      Popup:ShowToastWidgetByID(1010900174)
    else
      local client_cfg = self.PlayerDetailDataModule:GetCharacterClientConfig(character_id)
      local CharacterNameID = client_cfg and client_cfg.Name
      if not CharacterNameID then
        _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:UpdateCharacterGuideBookMaterial CharacterNameID is nil")
      else
        local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(nil, CharacterNameID, false)
        local CharacterName = bHasTranslated and tostring(TransContent) or _SP.MultiLanguageManager:GetLanguageTransData(CharacterNameID)
        Popup:ShowToastWidgetByID(1010900173, nil, CharacterName)
      end
    end
  end
  self.CurGuideCharacterID = character_id
  self:DoSort()
  self:UpdateCustomViewLeft()
  self:UpdateRightContent()
  self:UpdateCurrentTrainingCharacter()
end

function c_UMG_CharacterGuideBook:InitCommonTop()
  self.UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.UMG_Common_Top then
    self.UMG_Common_Top:BindCloseBtnClick(self, function()
      if self.ParentSubModule then
        self.ParentSubModule:TryExitSystem()
      end
    end)
    self.UMG_Common_Top:SetCommonTitle(nil, nil, 1010900159)
  end
end

function c_UMG_CharacterGuideBook:OnExitKeyExecute()
  _SP.AudioUtil.PlayAudioAt2DSync(14012)
  if self.ParentSubModule then
    self.ParentSubModule:TryExitSystem()
  end
end

function c_UMG_CharacterGuideBook:InitCommonTab()
  self.TabList = self.ParentSubModule.SubModuleConfig.TabDataList
  self.TabIndex = self.ParentSubModule:GetTabIndex() or 1
  local TabNum = 1
  self.TabListWidget:BP_SetListItems(TabNum)
end

function c_UMG_CharacterGuideBook:RefreshTabList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local TabData = self.TabList[LuaIndex]
  if not TabData then
    _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:RefreshTabList TabData is nil.")
    return
  end
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  local Title = TabData.Title
  Widget.Txt_Title:SetText(Title)
  Widget:WBPSetSelect(self.TabIndex == LuaIndex)
  if self.TabClickBind[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabClickBind[LuaIndex])
  end
  self.TabClickBind[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickTabEvent, LuaIndex)
end

function c_UMG_CharacterGuideBook:OnClickTabEvent(DelegateID, LuaIndex)
  if self.TabIndex == LuaIndex then
    return
  end
  local OldTab = self.TabListWidget:GetItemByIndex(LuaIndex - 1)
  if OldTab then
    OldTab:WBPSetSelect(false)
  end
  self.ParentSubModule:SetTabIndex(LuaIndex)
  self.TabIndex = LuaIndex
  local NewTab = self.TabListWidget:GetItemByIndex(self.TabIndex - 1)
  if NewTab then
    NewTab:WBPSetSelect(true)
  end
  self:PlayAnimation("Switch_In")
  self:UpdateRightList()
end

function c_UMG_CharacterGuideBook:UnInitCommonTab()
  for _, value in pairs(self.TabClickBind) do
    if value then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
end

function c_UMG_CharacterGuideBook:InitSortList()
  self.FilterGroupController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Filter_Group)
  if not self.FilterGroupController then
    return
  end
  self.SortDataList = {
    {
      ID = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      Name = 1010700061
    },
    {
      ID = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Rare,
      Name = 1010700060
    }
  }
  self.CurSortID = _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level
  self.CurOrder = _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending
  self.FilterGroupController:SetShowData({
    OptionList = self.SortDataList,
    SelectedID = self.CurSortID,
    SortOrder = self.CurOrder,
    bShowFilter = true,
    bShowReverse = true,
    bFilterActive = false,
    OnClickFilter = function()
      self:FilterGroup_WBP_Common_Filter_ButtonClickedEvent()
    end,
    OnFilterRuleChanged = function(Rule)
      self:OnFilterGroupRuleChanged(Rule)
    end
  })
end

function c_UMG_CharacterGuideBook:OnFilterGroupRuleChanged(Rule)
  if type(Rule) ~= "table" then
    return
  end
  self.CurSortID = Rule.SelectedID or self.CurSortID
  self.CurOrder = Rule.SortOrder or self.CurOrder or _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Ascending
  self:DoSort()
  self:UpdateCustomViewLeft()
end

function c_UMG_CharacterGuideBook:DoSort()
  self.DataSystem:SortCharacterDataList(self.CurSortID, self.CurOrder, self.ShowOwnedCharacterDataList)
  self.DataSystem:SortCharacterDataList(self.CurSortID, self.CurOrder, self.ShowUnownedCharacterDataList)
end

function c_UMG_CharacterGuideBook:FilterGroup_WBP_Common_Filter_ButtonClickedEvent()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_CharacterGuideBook:CharFilter_CallBack()
  self:DoFilter()
  self:DoSort()
  self:UpdateCustomViewLeft()
  self:UpdateRightContent()
  self:UpdateRightList()
end

function c_UMG_CharacterGuideBook:DoFilter()
  local ShowOwnedCharacterDataList = self.ParentSubModule:GetOwnedCharacterDataList() or {}
  local ShowUnownedCharacterDataList = self.ParentSubModule:GetUnownedCharacterDataList() or {}
  if self.PlayerDetailDataModule:HasCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character) then
    local filterFunc = self.PlayerDetailDataModule:MakeCharacterFilter(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character, math.huge)
    local NewShowOwnedCharacterDataList = {}
    local NewShowUnownedCharacterDataList = {}
    for _, characterData in pairs(ShowOwnedCharacterDataList) do
      if filterFunc and filterFunc(characterData) or self.CurGuideCharacterID == characterData.character_id then
        NewShowOwnedCharacterDataList[#NewShowOwnedCharacterDataList + 1] = characterData
      end
    end
    for _, characterData in pairs(ShowUnownedCharacterDataList) do
      if filterFunc and filterFunc(characterData) or self.CurGuideCharacterID == characterData.character_id then
        NewShowUnownedCharacterDataList[#NewShowUnownedCharacterDataList + 1] = characterData
      end
    end
    self.ShowOwnedCharacterDataList = NewShowOwnedCharacterDataList
    self.ShowUnownedCharacterDataList = NewShowUnownedCharacterDataList
    self.FilterGroupController:SetFilterActive(true)
  else
    self.ShowOwnedCharacterDataList = ShowOwnedCharacterDataList
    self.ShowUnownedCharacterDataList = ShowUnownedCharacterDataList
    self.FilterGroupController:SetFilterActive(false)
  end
end

function c_UMG_CharacterGuideBook:InitCustomView()
  self.CurGuideCharacterID = self.PlayerDetailDataModule:GetGuideBookGuidingCharacterID()
  self.CustomViewBtnBindList = {}
  self:DoFilter()
  self:DoSort()
  self:UpdateCustomViewLeft()
end

function c_UMG_CharacterGuideBook:UnInitCustomView()
  for _, CustomViewBtnBind in pairs(self.CustomViewBtnBindList) do
    if CustomViewBtnBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(CustomViewBtnBind)
    end
  end
  self.CustomViewBtnBindList = {}
end

function c_UMG_CharacterGuideBook:UpdateCustomViewLeft()
  local InfoList, WidgetTypeList = self:BuildFlatListData()
  if 0 == #InfoList then
    self:SetWidgetLuaBindingValue("CustomView_Left_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("CustomView_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.CustomViewInfoList = InfoList
  self.SelectIndex = self:GetSelectIndexByCharacterID(self.ParentSubModule:GetCurrentCharacterID()) or 2
  self.ParentSubModule:SetCurrentCharacterID(self:GetCharacterIDBySelectIndex(self.SelectIndex))
  self.WidgetBP.CustomView_Left:SetEntryList(WidgetTypeList)
end

function c_UMG_CharacterGuideBook:OnEntryInitialized_CustomView(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local CustomViewInfo = self.CustomViewInfoList[LuaIndex]
  if not CustomViewInfo then
    _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:OnEntryInitialized_CustomView CustomViewInfo is nil, LuaIndex = ", LuaIndex)
    return
  end
  if CustomViewInfo.TitleID then
    _SP.UIManager:SetNavigationContextId(Widget, 1, false, false)
    Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CustomViewInfo.TitleID))
  else
    Widget.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Visible)
    Widget:WBPSetDisable(false)
    Widget.Btn_ClickArea:SetIsEnabled(true)
    Widget.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:SetNavigationContextId(Widget, 2, false, false)
    local CharacterData = CustomViewInfo.CharacterData
    local IsOwned = CustomViewInfo.IsOwned
    if self.CustomViewBtnBindList[LuaIndex] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomViewBtnBindList[LuaIndex])
      self.CustomViewBtnBindList[LuaIndex] = nil
    end
    self.CustomViewBtnBindList[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickCharacter, LuaIndex, Widget)
    local HeadIcon = CharacterData:GetCardIcon()
    if HeadIcon then
      self.IconLoader:LoadIcon(HeadIcon, self, self.LoadEntryIcon, LuaIndex, "Img_Item")
    end
    local BgPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, tonumber(CharacterData.Rare_Type))
    if BgPath then
      self.IconLoader:LoadIcon(BgPath, self, self.LoadEntryIcon, LuaIndex, "Img_Bg_Quality")
    end
    Widget.ItemContent.Txt_Num:SetText(IsOwned and _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. CharacterData.level or _SP.MultiLanguageManager:GetLanguageTransData(1010700195))
    Widget.Slot_State:SetActiveByTag("Mask")
    if not IsOwned then
      Widget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_CornerGroup:SetActiveByTag("CharacterIdentity")
    local CharacterTypeWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
    CharacterTypeWidget.Img_InFormation:SetVisibility(UE.ESlateVisibility.Collapsed)
    local ElementData = self.ElementTable[CharacterData.Element_Type]
    if ElementData and ElementData.ElementIconColor then
      self.IconLoader:LoadIcon(ElementData.ElementIconColor, self, self.OnLoadElementIcon, LuaIndex)
    end
    Widget:WBPSetSelect(self.SelectIndex == LuaIndex)
    CharacterTypeWidget.Img_CharacterGuideBook:SetVisibility(self.CurGuideCharacterID == CharacterData.character_id and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterGuideBook:OnClickCharacter(DelegateID, LuaIndex, Widget)
  if self.SelectIndex == LuaIndex then
    return
  end
  if self.SelectIndex then
    local OldWidget = self.WidgetBP.CustomView_Left:GetEntryWidgetFromItem(self.SelectIndex - 1)
    if OldWidget then
      OldWidget:WBPSetSelect(false)
    end
  end
  local NewWidget = self.WidgetBP.CustomView_Left:GetEntryWidgetFromItem(LuaIndex - 1)
  if NewWidget then
    NewWidget:WBPSetSelect(true)
  end
  self.SelectIndex = LuaIndex
  self.WidgetBP.CustomView_Left:BP_SetSelectedItem(LuaIndex - 1)
  self.ParentSubModule:SetCurrentCharacterID(self:GetCharacterIDBySelectIndex(LuaIndex))
  self:UpdateRightContent()
  self:UpdateRightList()
end

function c_UMG_CharacterGuideBook:OnEntryReleased_CustomView(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.CustomViewBtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomViewBtnBindList[LuaIndex])
    self.CustomViewBtnBindList[LuaIndex] = nil
  end
end

function c_UMG_CharacterGuideBook:OnListInitFinished_CustomView()
  if self.SelectIndex then
    self.WidgetBP.CustomView_Left:BP_SetSelectedItem(self.SelectIndex - 1)
  end
end

function c_UMG_CharacterGuideBook:UpdateCurrentTrainingCharacter()
  for LuaIndex, CustomViewInfo in pairs(self.CustomViewInfoList) do
    if CustomViewInfo.CharacterData then
      local CharacterData = CustomViewInfo.CharacterData
      local Widget = self.WidgetBP.CustomView_Left:GetEntryWidgetFromItem(LuaIndex - 1)
      if Widget then
        local CharacterTypeWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
        CharacterTypeWidget.Img_CharacterGuideBook:SetVisibility(self.CurGuideCharacterID == CharacterData.character_id and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_CharacterGuideBook:UpdateRightContent()
  if not self.PlayerDetailDataModule then
    return
  end
  local SelectCharacterID = self:GetCharacterIDBySelectIndex(self.SelectIndex)
  if not SelectCharacterID then
    _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:UpdateCharacterGuideBookMaterial CharacterID is nil")
    return
  end
  local CharacterData = self.CustomViewInfoList[self.SelectIndex].CharacterData
  if self.CurGuideCharacterID == SelectCharacterID then
    self:SetWidgetLuaBindingValue("BtnCancel_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("BtnOk_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("BtnCancel_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("BtnOk_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local client_cfg = self.PlayerDetailDataModule:GetCharacterClientConfig(SelectCharacterID)
  local CharacterNameID = client_cfg and client_cfg.Name
  if not CharacterNameID then
    _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:UpdateCharacterGuideBookMaterial CharacterNameID is nil")
  else
    local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(self.WidgetBP.Text_RoleName, CharacterNameID, false)
    local CharacterName = bHasTranslated and tostring(TransContent) or _SP.MultiLanguageManager:GetLanguageTransData(CharacterNameID)
    self:SetWidgetLuaBindingValue("Text_RoleName_Text", CharacterName)
  end
  local HeadIcon = self.PlayerDetailDataModule:GetCharacterHeadIconFromTable(SelectCharacterID)
  self.IconLoader:LoadIcon(HeadIcon, self, self.OnIconLoaded, self.WidgetBP.RoleHead.Icon_Head)
  local HeadBg = self.ParentSubModule.SubModuleConfig.HeadBgIcons[CharacterData.Rare_Type]
  self.IconLoader:LoadIcon(HeadBg, self, self.OnIconLoaded, self.WidgetBP.RoleHead.Img_Quality)
  local ElementID = self.PlayerDetailDataModule:GetCharacterElementFromTable(SelectCharacterID)
  local ElementConfig = self.ElementTable[ElementID]
  if ElementConfig then
    self.IconLoader:LoadIcon(ElementConfig.ElementIconColor, self, self.OnIconLoaded, self.WidgetBP.Image_Attribute)
    self:SetWidgetLuaBindingLocalizedText("Text_RoleAttribute_Text", ElementConfig.ElementName or 0)
  end
  local IsExistCharacter = self.PlayerDetailDataModule:IsCharacterUnlockByCharacterID(SelectCharacterID)
  self:SetWidgetLuaBindingValue("UMG_Common_Tab_Switch_Scroll_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Panel_NoTips_Visibility", IsExistCharacter and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterGuideBook:UpdateRightList()
  if 1 == self.TabIndex then
    self:UpdateCharacterGuideBookMaterial()
  end
end

function c_UMG_CharacterGuideBook:UpdateCharacterGuideBookMaterial()
  local CharacterID = self:GetCharacterIDBySelectIndex(self.SelectIndex)
  if not CharacterID then
    _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:UpdateCharacterGuideBookMaterial CharacterID is nil")
    return
  end
  local IsMaxWorldLv = not self.PlayerDetailDataModule:GetGuideBookMaterialSwitchState()
  local NeedMaterialList = self.PlayerDetailDataModule:GetCharacterGuideBookMaterialRequirement(CharacterID, true, IsMaxWorldLv)
  if 0 == _SP.CountOfTableValue(NeedMaterialList) then
    self.MaterialDataList = {
      {IsCompleted = true}
    }
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  else
    self.MaterialDataList = {}
    for CharacterGuideBookMaterialGroup, CharacterGuideBookMaterialCostData in pairs(NeedMaterialList) do
      local Title = self.ParentSubModule.SubModuleConfig.CharacterGuideBookMaterialGroupText[CharacterGuideBookMaterialGroup]
      self.MaterialDataList[#self.MaterialDataList + 1] = {Title = Title, ItemDataList = CharacterGuideBookMaterialCostData}
    end
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  end
  self.WidgetBP.UniFallView_Right:BP_ResetItems(#self.MaterialDataList)
end

function c_UMG_CharacterGuideBook:BindEvent_UniFallView_Right_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:BindEvent_UniFallView_Right_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:BindEvent_UniFallView_Right_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  local MaterialData = self.MaterialDataList[LuaIndex]
  if not MaterialData then
    _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:BindEvent_UniFallView_Right_BP_OnEntryInitialized MaterialData is nil")
    return
  end
  local IsCompleted = MaterialData.IsCompleted
  if IsCompleted then
    EntryController:SetDevelopmentMaterial(IsCompleted)
  else
    EntryController:SetDevelopmentMaterial(IsCompleted, MaterialData.ItemDataList, MaterialData.Title)
  end
end

function c_UMG_CharacterGuideBook:BindEvent_UMG_Common_Btn_Switch_ButtonClickedEvent()
  local MaterialSwitchState = self.PlayerDetailDataModule:GetGuideBookMaterialSwitchState()
  self.PlayerDetailDataModule:Request_ChangeGuideBookMaterialSwitchState(not MaterialSwitchState)
end

function c_UMG_CharacterGuideBook:UpdateGuideBookMaterialSwitchState(state, old_state)
  local MaterialSwitchState = self.PlayerDetailDataModule:GetGuideBookMaterialSwitchState()
  self.WidgetBP.UMG_Common_Btn_Switch:WBPSetActive(MaterialSwitchState)
  if nil ~= state then
    self:UpdateRightList()
  end
end

function c_UMG_CharacterGuideBook:BindEvent_BtnCancel_ButtonClickedEvent()
  self.PlayerDetailDataModule:Request_ChangeGuideBookGuidingCharacter(0)
end

function c_UMG_CharacterGuideBook:BindEvent_BtnOk_ButtonClickedEvent()
  local CharacterID = self:GetCharacterIDBySelectIndex(self.SelectIndex)
  if CharacterID then
    self.PlayerDetailDataModule:Request_ChangeGuideBookGuidingCharacter(CharacterID)
  end
end

function c_UMG_CharacterGuideBook:BindEvent_UMG_Common_Btn_Information_ButtonClickedEvent()
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo("Mail")
  end
end

function c_UMG_CharacterGuideBook:OnIconLoaded(IconTexture, Widget)
  if not IconTexture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(IconTexture)
end

function c_UMG_CharacterGuideBook:LoadEntryIcon(IconTexture, LuaIndex, IconName)
  local Widget = self.WidgetBP.CustomView_Left:GetEntryWidgetFromItem(LuaIndex - 1)
  if not Widget or not IconTexture then
    return
  end
  local ItemWidget = Widget.ItemContent
  if ItemWidget[IconName] then
    ItemWidget[IconName]:SetBrushFromTexture(IconTexture)
  end
end

function c_UMG_CharacterGuideBook:OnLoadElementIcon(IconTexture, LuaIndex)
  local Widget = self.WidgetBP.CustomView_Left:GetEntryWidgetFromItem(LuaIndex - 1)
  if not Widget or not IconTexture then
    return
  end
  local CharacterTypeWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  CharacterTypeWidget.Img_Attribute:SetBrushFromTexture(IconTexture)
end

function c_UMG_CharacterGuideBook:BuildFlatListData()
  self:ResetCharacterList(self.ShowOwnedCharacterDataList)
  self:ResetCharacterList(self.ShowUnownedCharacterDataList)
  local InfoList = {}
  local WidgetTypeList = {}
  if self.ShowOwnedCharacterDataList and #self.ShowOwnedCharacterDataList > 0 then
    InfoList[#InfoList + 1] = {TitleID = 1010700229}
    WidgetTypeList[#WidgetTypeList + 1] = 0
    for _, CharacterData in ipairs(self.ShowOwnedCharacterDataList) do
      InfoList[#InfoList + 1] = {CharacterData = CharacterData, IsOwned = true}
      WidgetTypeList[#WidgetTypeList + 1] = 1
    end
  end
  if self.ShowUnownedCharacterDataList and #self.ShowUnownedCharacterDataList > 0 then
    InfoList[#InfoList + 1] = {TitleID = 1010700195}
    WidgetTypeList[#WidgetTypeList + 1] = 0
    for _, CharacterData in ipairs(self.ShowUnownedCharacterDataList) do
      InfoList[#InfoList + 1] = {CharacterData = CharacterData, IsOwned = false}
      WidgetTypeList[#WidgetTypeList + 1] = 1
    end
  end
  return InfoList, WidgetTypeList
end

function c_UMG_CharacterGuideBook:GetSelectIndexByCharacterID(character_id)
  if not character_id then
    return nil
  end
  for Index, Info in ipairs(self.CustomViewInfoList) do
    if Info.CharacterData and Info.CharacterData.character_id == character_id then
      return Index
    end
  end
  return nil
end

function c_UMG_CharacterGuideBook:GetCharacterIDBySelectIndex(SelectIndex)
  local CustomViewInfo = self.CustomViewInfoList[SelectIndex]
  local CharacterData = CustomViewInfo and CustomViewInfo.CharacterData
  if not CharacterData then
    _SP.Logger.LogWarn("c_UMG_CharacterGuideBook:BindEvent_BtnCancel_ButtonClickedEvent CharacterData is nil")
    return
  end
  return CharacterData.character_id
end

function c_UMG_CharacterGuideBook:ResetCharacterList(CharacterDataList)
  for Index = 1, #CharacterDataList do
    local CharacterData = CharacterDataList[Index]
    if CharacterData.character_id == self.CurGuideCharacterID then
      if Index > 1 then
        table.remove(CharacterDataList, Index)
        table.insert(CharacterDataList, 1, CharacterData)
      end
      break
    end
  end
end

return c_UMG_CharacterGuideBook
