local c_UMG_Intelligence_Center_Character_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Character_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Character_Panel_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Character_Panel_Text_Choose_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Character_Panel_Btn_Dark_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_IntroductionTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Character_Panel_Btn_Dark_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ScaleBox_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:InitData()
  self:InitEvent()
end

function c_UMG_Intelligence_Center_Character_List:InitData()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.DispatchSystem = self:GetSubModuleSystem("IntelligenceCenterDispatchSystem")
  if not self.DispatchSystem then
    _SP.Logger.LogError("c_UMG_Intelligence_Center_Character_List:OnInitialize DispatchSystem is nil!")
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Character_List:OnInitialize PlayerDetailDataModule is nil")
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList:OnInitialize PopupModule is nil!")
  end
  self.HouseModule = self:GetOtherSubModule("House")
  if not self.HouseModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_CharacterList:OnInitialize HouseModule is nil!")
  end
end

function c_UMG_Intelligence_Center_Character_List:InitEvent()
  self.TabRoleClickBind = {}
  self.TabRoleInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Character.BP_OnEntryInitialized, self, self.OnRoleTabEntryInitialized)
  self.TabRoleReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Character.BP_OnEntryReleased, self, self.OnRoleTabEntryReleased)
  self.SlotClickBind = {}
  self.SlotInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Character_Panel.List_Team.BP_OnEntryInitialized, self, self.OnSlotEntryInitialized)
  self.SlotReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Character_Panel.List_Team.BP_OnEntryReleased, self, self.OnSlotEntryReleased)
end

function c_UMG_Intelligence_Center_Character_List:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for k, v in pairs(self.TabRoleClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabRoleClickBind = nil
  for k, v in pairs(self.SlotClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.SlotClickBind = nil
  if self.TabRoleInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRoleInitHandle)
    self.TabRoleInitHandle = nil
  end
  if self.TabRoleReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRoleReleasedHandle)
    self.TabRoleReleasedHandle = nil
  end
  if self.SlotInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SlotInitHandle)
    self.SlotInitHandle = nil
  end
  if self.SlotReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SlotReleasedHandle)
    self.SlotReleasedHandle = nil
  end
  self.StationTeamSelected = nil
end

function c_UMG_Intelligence_Center_Character_List:OnShow()
  self:InitTrans()
  local bHideBg = self.DispatchSystem and self.DispatchSystem:IsHideBg()
  if self.WidgetBP.ScaleBox_Bg then
    self.WidgetBP.ScaleBox_Bg:SetVisibility(bHideBg and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.HouseID = self.DispatchSystem:GetHouseID()
  self.SlotNum = self.DispatchSystem:GetSlotNum()
  self.UnlockSlotNum = 0
  self.DisplaySlotIndexList = {}
  self.HouseInfo = nil
  self.StationTeamSelected = {}
  self.CharacterInstIDList = {}
  self.LastSelectCharacterWidget = nil
  if not self.HouseModule then
    _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Character_List:OnShow HouseModule is nil!")
    if self.DispatchSystem then
      self.DispatchSystem:CloseDepatchFrame()
    end
    return
  end
  self.HouseFinishChangeBindID = self.HouseModule:RegisterOnDispatchChanged(self, self.OnHouseFinishStateChange)
  self:BuildDisplaySlotIndexList()
  if self.HouseID and self.HouseID > 0 then
    self.HouseInfo = self.HouseModule:GetDispatchInfoConst(self.HouseID)
  end
  self.HouseBaseOutput = self.DispatchSystem:GetCurHouseBaseOutput()
  if self.HouseInfo then
    for _, CharacterInstID in ipairs(self.HouseInfo.DispatchedCharacterList or {}) do
      self.StationTeamSelected[#self.StationTeamSelected + 1] = CharacterInstID
    end
  end
  self.CharacterInstIDList = self.DispatchSystem:GetAllCharacterList() or {}
  self.WidgetBP.List_Character:BP_SetListItems(#self.CharacterInstIDList)
  self.WidgetBP.Character_Panel.List_Team:BP_SetListItems(self:GetDisplaySlotCount())
  self:UpdateCharacterListSelectState()
end

function c_UMG_Intelligence_Center_Character_List:OnHidden()
  self.StationTeamSelected = {}
  self.DisplaySlotIndexList = {}
  if self.HouseFinishChangeBindID then
    self.HouseModule:UnRegisterOnDispatchChanged(self.HouseFinishChangeBindID)
    self.HouseFinishChangeBindID = nil
  end
  for i = 1, #self.CharacterInstIDList do
    local RoleWidget = self.WidgetBP.List_Character:GetEntryWidgetFromItem(i - 1)
    if RoleWidget then
      RoleWidget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Intelligence_Center_Character_List:InitTrans()
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(1)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_IntroductionTitle_Text_Introduction_Text", self.ParentSubModule.SubModuleConfig.LocID.CharacterList_Title)
  self:SetWidgetLuaBindingLocalizedText("Character_Panel_Text_Choose_Text", 1920100130)
  self:SetWidgetLuaBindingLocalizedText("Character_Panel_Text_Title_Text", 1920100126)
  self:SetWidgetLuaBindingLocalizedText("Character_Panel_Btn_Dark_Text_Info_Text", 1920100137)
end

function c_UMG_Intelligence_Center_Character_List:BuildDisplaySlotIndexList()
  self.DisplaySlotIndexList = {}
  self.UnlockSlotNum = 0
  if not self.HouseModule then
    return
  end
  for SlotIndex = 1, self.SlotNum do
    if self.HouseModule:IsDispatchSlotUnlocked(self.HouseID, SlotIndex) then
      self.DisplaySlotIndexList[#self.DisplaySlotIndexList + 1] = SlotIndex
    end
  end
  self.UnlockSlotNum = #self.DisplaySlotIndexList
end

function c_UMG_Intelligence_Center_Character_List:GetDisplaySlotCount()
  return self.DisplaySlotIndexList and #self.DisplaySlotIndexList or 0
end

function c_UMG_Intelligence_Center_Character_List:GetRealSlotIndexByDisplayIndex(DisplaySlotIndex)
  if not self.DisplaySlotIndexList then
    return DisplaySlotIndex
  end
  return self.DisplaySlotIndexList[DisplaySlotIndex] or DisplaySlotIndex
end

function c_UMG_Intelligence_Center_Character_List:OnRoleTabEntryInitialized(DelegateID, Index, Widget)
  local CharacterIndex = Index + 1
  local CharacterInstID = self.CharacterInstIDList[CharacterIndex]
  if not CharacterInstID then
    return
  end
  local CharacterData = self.PlayerDetailDataModule:GetCharacterData(CharacterInstID)
  if not CharacterData then
    return
  end
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Character_List:OnRoleTabEntryInitialized Widget is nil!")
    return
  end
  if self.TabRoleClickBind[CharacterIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRoleClickBind[CharacterIndex])
  end
  self.TabRoleClickBind[CharacterIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTabClick, CharacterInstID, Widget)
  local CharacterName = "UnKnown"
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  local CharacterNameID = self.PlayerDetailDataModule:GetCharacterNameTransIDFromTable(CharacterData.character_id)
  if CharacterData.character_id == self.PlayerDetailDataModule:GetCurrentMainCharacterID() and PlayerInfo and PlayerInfo.role_name and PlayerInfo.role_name ~= "" then
    CharacterName = PlayerInfo.role_name
  else
    local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(Widget.Text_Name, CharacterNameID)
    if bHasTranslated then
      CharacterName = TransContent
    elseif self.PlayerDetailDataModule then
      CharacterName = self.PlayerDetailDataModule:GetCharacterName(CharacterData.character_id) or "ErrorCharacterID"
    end
  end
  local ItemID = 0
  local C_CharacterClientTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterData.character_id)
  if C_CharacterClientTableRow then
    if C_CharacterClientTableRow.ItemID then
      ItemID = C_CharacterClientTableRow.ItemID
    else
      _SP.Logger.LogCfgError("C_CharacterClientTable", CharacterData.character_id, "ItemID", "c_UMG_Intelligence_Center_Character_List:OnRoleTabEntryInitialized: C_CharacterClientTableRow.ItemID is nil! CharacterID:%s", CharacterData.character_id)
    end
  else
    _SP.Logger.LogCfgError("C_CharacterClientTable", CharacterData.character_id, nil, "c_UMG_Intelligence_Center_Character_List:OnRoleTabEntryInitialized: C_CharacterClientTableRow.ItemID is nil! CharacterID:%s", CharacterData.character_id)
  end
  local LanguageTransData = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.RoleItemLevel)
  local ContentText = UE.USPFunctionLibrary.FormatText_CPP(LanguageTransData, CharacterData.level)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.UMG_Common_Item_Large, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, ContentText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.RealtySystem, true)
  local FinalWidget = Widget.UMG_Common_Item_Large.Slot_CornerGroup:GetActiveChildWidget()
  if FinalWidget then
    FinalWidget.Img_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
    FinalWidget.Img_Identity:SetVisibility(UE.ESlateVisibility.Collapsed)
    local Img_Attribute_IconPath = self:GetElementIconColor(CharacterData.Element_Type)
    local Img_Identity_IconPath = self:GetIdentity_IconPath(CharacterData.Identity_Type)
    if Img_Attribute_IconPath then
      self.IconLoader:LoadIcon(Img_Attribute_IconPath, self, self.SetTextureAsset, FinalWidget.Img_Attribute)
    end
    if Img_Identity_IconPath then
      self.IconLoader:LoadIcon(Img_Identity_IconPath, self, self.SetTextureAsset, FinalWidget.Img_Identity)
    end
  else
    _SP.Logger.LogError("c_UMG_Intelligence_Center_Character_List:OnRoleTabEntryInitialized: FinalWidget is nil!")
  end
  Widget.Text_Name:SetText(CharacterName)
  local HasEffectiveSkill = self.DispatchSystem and self.DispatchSystem:HasCharacterEffectiveSkill(CharacterInstID)
  Widget:SetCharacterDark(not HasEffectiveSkill)
  local SkillName, SkillEffectDesc = "", ""
  if HasEffectiveSkill then
    if self.HouseModule then
      SkillName, SkillEffectDesc = self.HouseModule:GetCharacterEffectDisplayByInstID(CharacterInstID, self.HouseID)
    end
  else
    SkillEffectDesc = _SP.MultiLanguageManager:GetLanguageTransData(1890000089)
  end
  Widget.Text_Skill:SetText(SkillName)
  Widget.Text_SkillEffect:SetText(SkillEffectDesc)
  local bIsDispatching = false
  local DispatchingHouseID = -1
  if self.HouseModule then
    bIsDispatching, DispatchingHouseID = self.HouseModule:IsCharacterDispatching(CharacterInstID)
  end
  local StationingTextID
  if bIsDispatching then
    local HouseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, DispatchingHouseID)
    local DispatchingHouseType = HouseTableRow and HouseTableRow.HouseType
    StationingTextID = self.ParentSubModule.SubModuleConfig.StationingTextIDByHouseType[DispatchingHouseType]
  end
  if StationingTextID then
    Widget.Text_Stationng:SetText(_SP.MultiLanguageManager:GetLanguageTransData(StationingTextID))
  end
  Widget.WidgetSwitcher:SetActiveWidgetIndex(StationingTextID and 0 or 1)
  self:UpdateCharacterSelectByID(Widget, CharacterInstID)
end

function c_UMG_Intelligence_Center_Character_List:OnRoleTabEntryReleased(DelegateID, Index, Widget)
  local CharacterIndex = Index + 1
  if self.TabRoleClickBind[CharacterIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRoleClickBind[CharacterIndex])
    self.TabRoleClickBind[CharacterIndex] = nil
  end
end

function c_UMG_Intelligence_Center_Character_List:GetElementIconColor(CharacterElement_Type)
  local ElementIconColor
  local C_CharacterElementTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterElement_Type)
  if C_CharacterElementTableRow then
    if C_CharacterElementTableRow.ElementIconColor then
      ElementIconColor = C_CharacterElementTableRow.ElementIconColor
    else
      _SP.Logger.LogCfgError("C_CharacterElementTable", CharacterElement_Type, "ElementIconColor", "c_UMG_RealtySystem_CharacterList:GetElementIconColor: C_CharacterElementTableRow is nil! CharacterElement_Type:%s", CharacterElement_Type)
    end
  else
    _SP.Logger.LogCfgError("C_CharacterElementTable", CharacterElement_Type, nil, "c_UMG_RealtySystem_CharacterList:GetElementIconColor: C_CharacterElementTableRow is nil! CharacterElement_Type:%s", CharacterElement_Type)
  end
  return ElementIconColor
end

function c_UMG_Intelligence_Center_Character_List:GetIdentity_IconPath(CharacterIdentity_Type)
  local Identity_IconPath
  local C_IdentityTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, CharacterIdentity_Type)
  if C_IdentityTableRow then
    if C_IdentityTableRow.IconPath then
      Identity_IconPath = C_IdentityTableRow.IconPath
    else
      _SP.Logger.LogCfgError("C_IdentityTable", CharacterIdentity_Type, "IconPath", "c_UMG_RealtySystem_CharacterList:GetIdentity_IconPath: C_IdentityTableRow is nil! CharacterIdentity_Type:%s", CharacterIdentity_Type)
    end
  else
    _SP.Logger.LogCfgError("C_IdentityTable", CharacterIdentity_Type, nil, "c_UMG_RealtySystem_CharacterList:GetIdentity_IconPath: C_IdentityTableRow is nil! CharacterIdentity_Type:%s", CharacterIdentity_Type)
  end
  return Identity_IconPath
end

function c_UMG_Intelligence_Center_Character_List:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture)
  WidgetBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Intelligence_Center_Character_List:BindEvent_Character_Panel_Btn_Dark_ButtonClickedEvent()
  if not self.StationTeamSelected or #self.StationTeamSelected <= 0 then
    if self.HouseModule then
      self.HouseModule:CancelDispatch(self.HouseID)
    end
    if self.DispatchSystem then
      self.DispatchSystem:CloseDepatchFrame()
    end
    return
  end
  self.bWaitServerDispatch = true
  self.HouseModule:StartDispatch(self.HouseID, self.StationTeamSelected)
end

function c_UMG_Intelligence_Center_Character_List:ConfirmPatrol()
  if not self.StationTeamSelected or #self.StationTeamSelected <= 0 then
    return
  end
  self.bWaitServerDispatch = true
  self.HouseModule:StartDispatch(self.HouseID, self.StationTeamSelected)
end

function c_UMG_Intelligence_Center_Character_List:Cancel()
  if self.LastSelectCharacterWidget then
    _SP.UIManager:SwitchFocus(self.LastSelectCharacterWidget)
  end
end

function c_UMG_Intelligence_Center_Character_List:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if not self.DispatchSystem then
    return
  end
  self.DispatchSystem:CloseDepatchFrame()
end

function c_UMG_Intelligence_Center_Character_List:OnTabClick(DelegateID, CharacterInstID, CharacterWidget)
  self.LastSelectCharacterWidget = CharacterWidget
  local NeedRemoveKey
  for k, v in pairs(self.StationTeamSelected or {}) do
    if v == CharacterInstID then
      NeedRemoveKey = k
      break
    end
  end
  if NeedRemoveKey then
    table.remove(self.StationTeamSelected, NeedRemoveKey)
    self:UpdateStationTeamList()
    self:UpdateCharacterListSelectState()
  else
    if not self.DispatchSystem or not self.DispatchSystem:HasCharacterEffectiveSkill(CharacterInstID) then
      return
    end
    if #self.StationTeamSelected >= self.SlotNum then
      self.PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.PatrolTeamFull)
      return
    end
    if #self.StationTeamSelected >= self.UnlockSlotNum then
      self.PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.PatrolTeamFull)
      return
    end
    if self.HouseModule then
      local bIsDispatching, HouseID = self.HouseModule:IsCharacterDispatching(CharacterInstID)
      if bIsDispatching and HouseID and HouseID > 0 and HouseID ~= self.HouseID then
        local Popup = self:GetOtherSubModule("Popup")
        if Popup then
          Popup:ShowToastWidgetByID(1920100132)
          return
        end
      end
    end
    self:OnConfirmSelectCharacter(CharacterInstID)
  end
end

function c_UMG_Intelligence_Center_Character_List:OnConfirmSelectCharacter(CharacterInstID)
  self.StationTeamSelected = self.StationTeamSelected or {}
  if #self.StationTeamSelected >= self.UnlockSlotNum then
    return
  end
  for k, v in pairs(self.StationTeamSelected) do
    if v == CharacterInstID then
      table.remove(self.StationTeamSelected, k)
      break
    end
  end
  self.StationTeamSelected[#self.StationTeamSelected + 1] = CharacterInstID
  self:UpdateStationTeamList()
  self:UpdateCharacterListSelectState()
  if self.LastSelectCharacterWidget then
    _SP.UIManager:SwitchFocus(self.LastSelectCharacterWidget)
  end
end

function c_UMG_Intelligence_Center_Character_List:UpdateCharacterListSelectState()
  for i = 1, #self.CharacterInstIDList do
    local RoleWidget = self.WidgetBP.List_Character:GetEntryWidgetFromItem(i - 1)
    self:UpdateCharacterSelectByID(RoleWidget, self.CharacterInstIDList[i])
  end
end

function c_UMG_Intelligence_Center_Character_List:UpdateCharacterSelectByID(RoleWidget, CharacterInstID)
  if RoleWidget then
    local key
    for k, v in ipairs(self.StationTeamSelected or {}) do
      if v == CharacterInstID then
        key = k
        break
      end
    end
    if key and key > 0 then
      RoleWidget.Registration:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      RoleWidget.Overlay:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      RoleWidget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      RoleWidget.Text_Registration:SetText(tostring(key))
    else
      RoleWidget.Registration:SetVisibility(UE.ESlateVisibility.Collapsed)
      RoleWidget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Intelligence_Center_Character_List:UpdateStationTeamList()
  for i = 1, self:GetDisplaySlotCount() do
    local Widget = self.WidgetBP.Character_Panel.List_Team:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:UpdateSlotWidgetByIndex(Widget, i)
    else
      _SP.Logger.LogError("c_UMG_Intelligence_Center_Character_List:UpdateStationTeamList: Widget is nil! Index:%s", i - 1)
    end
  end
end

function c_UMG_Intelligence_Center_Character_List:UpdateSlotWidgetByIndex(Widget, SlotIndex)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Intelligence_Center_Character_List:UpdateStationTeamList: Widget is nil! Index:%s", SlotIndex - 1)
    return
  end
  local RealSlotIndex = self:GetRealSlotIndexByDisplayIndex(SlotIndex)
  if self.SlotClickBind[SlotIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SlotClickBind[SlotIndex])
  end
  self.SlotClickBind[SlotIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnSlotClicked, SlotIndex)
  local CharacterInstID = self.StationTeamSelected[SlotIndex]
  if CharacterInstID then
    local CharacterData = self.PlayerDetailDataModule:GetCharacterData(CharacterInstID)
    if CharacterData then
      Widget.Switche_Type:SetActiveWidgetIndex(0)
      local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(CharacterData.character_id)
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.SetTextureAsset, Widget.Icon_Avatar)
      end
    else
      _SP.Logger.LogError("c_UMG_Intelligence_Center_Character_List:UpdateStationTeamList: CharacterData is nil! CharacterInstID:%s RealSlotIndex:%s", CharacterInstID, RealSlotIndex)
    end
  elseif self.HouseModule and self.HouseModule:IsDispatchSlotUnlocked(self.HouseID, RealSlotIndex) then
    Widget.Switche_Type:SetActiveWidgetIndex(1)
  else
    Widget.Switche_Type:SetActiveWidgetIndex(2)
  end
end

function c_UMG_Intelligence_Center_Character_List:OnSlotEntryInitialized(DelegateID, Index, Widget)
  local SlotIndex = Index + 1
  self:UpdateSlotWidgetByIndex(Widget, SlotIndex)
end

function c_UMG_Intelligence_Center_Character_List:OnSlotEntryReleased(DelegateID, Index, Widget)
  local SlotIndex = Index + 1
  if self.SlotClickBind[SlotIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SlotClickBind[SlotIndex])
    self.SlotClickBind[SlotIndex] = nil
  end
end

function c_UMG_Intelligence_Center_Character_List:OnSlotClicked(DelegateID, SlotIndex)
  local CharacterInstID = self.StationTeamSelected[SlotIndex]
  if CharacterInstID then
    self:OnTabClick(nil, CharacterInstID)
  end
end

function c_UMG_Intelligence_Center_Character_List:OnHouseFinishStateChange()
  if not self.bWaitServerDispatch then
    return
  end
  if self.DispatchSystem then
    self.DispatchSystem:OpenCommonPopup(self.ParentSubModule.SubModuleConfig.ECommonPopupType.EmployeeStationed)
  end
end

function c_UMG_Intelligence_Center_Character_List:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.WidgetBP.Character_Panel.Btn_Confirm.Key_Console:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Character_Panel.Btn_Confirm.Key_Console:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_Intelligence_Center_Character_List
