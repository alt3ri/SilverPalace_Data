local c_UMG_AffinityUI_Date_Location_Screen = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Date_Location_Screen:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_AffinityUI_Date_List_Sw_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.AffinityModule = self.ParentSubModule:GetOtherSubModule("Affinity")
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.AppointmentRedDotRegIDs = {}
  self.RewardListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_AffinityUI_Date_List.UniFallView_Item.BP_OnEntryInitialized, self, self.OnRewardInitialized)
  self.RewardData = {}
  self.RewardClickBind = {}
  self.InviteBtnClick = {}
  self.InviteAgainBtnClick = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.Stage2Color = self.ParentSubModule.SubModuleConfig.Stage2Color
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 1, false)
end

function c_UMG_AffinityUI_Date_Location_Screen:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.RewardListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListInitHandle)
    self.RewardListInitHandle = nil
  end
  self:UnRegisterAllInviteBtnClick()
  self:UnRegisterAllAppointmentRedDot()
end

function c_UMG_AffinityUI_Date_Location_Screen:OnShow()
  self:RefreshUI()
  self:RefreshCharacterInformation()
end

function c_UMG_AffinityUI_Date_Location_Screen:OnHidden()
end

function c_UMG_AffinityUI_Date_Location_Screen:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_AffinityUI_MainUI")
end

function c_UMG_AffinityUI_Date_Location_Screen:RefreshUI()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen:RefreshUI CurrDetailData is nil.")
    return
  end
  local curCharacterID = CurrDetailData.CharacterID
  local List = self.AffinityModule:GetAppointmentListByCharacterID(curCharacterID)
  self:UnRegisterAllAppointmentRedDot()
  self:UnRegisterAllInviteBtnClick()
  self.RewardData = {}
  local info = List and List[1]
  if not info then
    return
  end
  self.WidgetBP.UMG_AffinityUI_Date_List.Text_Detail:SetText(_SP.MultiLanguageManager:GetLanguageTransData(info.Name))
  self.WidgetBP.UMG_AffinityUI_Date_List.Text_Location:SetText(_SP.MultiLanguageManager:GetLanguageTransData(info.Location))
  self.WidgetBP.UMG_AffinityUI_Date_List.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(info.Desc))
  local RewardList = info.RewardList or {}
  self.WidgetBP.UMG_AffinityUI_Date_List.UniFallView_Item:BP_SetListItems(_SP.CountOfTableValue(RewardList))
  self.WidgetBP.UMG_AffinityUI_Date_List.Text_Reward:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000145))
  for _, v in ipairs(RewardList) do
    local RewardInfo = _SP.SPUtil.split(v, "=")
    table.insert(self.RewardData, {
      ItemID = tonumber(RewardInfo[1]),
      ItemCount = tonumber(RewardInfo[2])
    })
  end
  local CharacterUID = CurrDetailData.UniqueID
  local AppointmentID = info.ID
  self.InviteBtnClick[AppointmentID] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_AffinityUI_Date_List.Btn_Invite.Btn_ClickArea.OnClicked, self, self.OnInviteBtnClicked, CharacterUID, AppointmentID)
  self.InviteAgainBtnClick[AppointmentID] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_AffinityUI_Date_List.Btn_Invite_Again.Btn_ClickArea.OnClicked, self, self.OnInviteBtnClickedCheckCompleted, CharacterUID, AppointmentID)
  if self.RedDotUIModule then
    local RedDotWidget = self.WidgetBP.UMG_AffinityUI_Date_List.Btn_Invite.UMG_Common_RedDot
    if RedDotWidget then
      self.AppointmentRedDotRegIDs[AppointmentID] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_AppointmentItem, RedDotWidget, AppointmentID)
    end
  end
end

function c_UMG_AffinityUI_Date_Location_Screen:UnRegisterAllInviteBtnClick()
  for _, bind in pairs(self.InviteBtnClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bind)
  end
  self.InviteBtnClick = {}
  for _, bind in pairs(self.InviteAgainBtnClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bind)
  end
  self.InviteAgainBtnClick = {}
end

function c_UMG_AffinityUI_Date_Location_Screen:UnRegisterAllAppointmentRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.AppointmentRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.AppointmentRedDotRegIDs = {}
end

function c_UMG_AffinityUI_Date_Location_Screen:RefreshCharacterInformation()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local CharacterName = CurrDetailData.CharacterName
  self.WidgetBP.UMG_AffinityUI_Date_CharacterInformation_Item.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CharacterName))
  local AffinityLevel = CurrDetailData.AffinityLevel
  self.WidgetBP.UMG_AffinityUI_Date_CharacterInformation_Item.Text_Level:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1951000014), AffinityLevel))
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1951000121)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", CharacterName)
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local LinearColor = self.Stage2Color[CurrDetailData.Stage]
  if LinearColor then
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    self.WidgetBP.UMG_AffinityUI_Date_CharacterInformation_Item.Img_Icon:SetBrushTintColor(SlateColor)
  end
end

function c_UMG_AffinityUI_Date_Location_Screen:OnRewardInitialized(DelegateID, Index, Widget)
  local IndexNum = Index + 1
  local RewardInfo = self.RewardData[IndexNum]
  if not RewardInfo then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Date_Location_Screen : OnRewardInitialized RewardInfo is nil")
    return
  end
  local ItemID = tonumber(RewardInfo.ItemID)
  local ItemNum = tonumber(RewardInfo.ItemCount)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, ItemNum > 1 and ItemNum or nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  local state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen:OnRewardInitialized CurrDetailData is nil.")
    return
  end
  local CharacterUID = CurrDetailData.UniqueID
  local curCharacterID = CurrDetailData.CharacterID
  local List = self.AffinityModule:GetAppointmentListByCharacterID(curCharacterID)
  local info = List and List[1]
  if not info then
    return
  end
  local AppointmentID = info.ID
  local IsCompleted = self.AffinityModule:IsAppointmentCompleted(CharacterUID, AppointmentID)
  if IsCompleted then
    state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
    self.WidgetBinding.UMG_AffinityUI_Date_List_Sw_Btn_ActiveWidgetIndex = 1
    self.WidgetBP.UMG_AffinityUI_Date_List.Btn_Invite_Again.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000147))
  else
    self.WidgetBinding.UMG_AffinityUI_Date_List_Sw_Btn_ActiveWidgetIndex = 0
    self.WidgetBP.UMG_AffinityUI_Date_List.Btn_Invite.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000146))
  end
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, state)
  if self.RewardClickBind[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[Widget])
  end
  self.RewardClickBind[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClicked_RewardListChild, IndexNum)
end

function c_UMG_AffinityUI_Date_Location_Screen:OnClicked_RewardListChild(DelegateID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Content : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {}
  if not self.RewardData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Date_Location_Screen>>>OnClicked_RewardListChild : self.RewardData\228\184\186nil")
    return
  end
  for i, v in pairs(self.RewardData) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = Index}
  PopupSystem:OnShowPropsTips(args, "WantedPosterEnterUI")
end

function c_UMG_AffinityUI_Date_Location_Screen:OnInviteBtnClickedCheckCompleted(DelegateID, CharacterUID, AppointmentID)
  local IsCompleted = self.AffinityModule:IsAppointmentCompleted(CharacterUID, AppointmentID)
  if IsCompleted then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil == PopupModule then
      return
    end
    local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
    local args = {}
    local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
    local Name = CurrDetailData.CharacterName
    local NameStr = _SP.MultiLanguageManager:GetLanguageTransData(Name)
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1880000115)
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1951000148), NameStr)
    
    function args.confirmCallBack()
      self:OnInviteBtnClicked(DelegateID, CharacterUID, AppointmentID)
    end
    
    args.cancelCallBack = self.OnClickCancel
    args.luaObject = self
    if nil ~= Popup then
      Popup:OnOpenDialog(args)
    end
  end
end

function c_UMG_AffinityUI_Date_Location_Screen:OnInviteBtnClicked(DelegateID, CharacterUID, AppointmentID)
  local AffinityData = self.AffinityModule:GetAffinityData(CharacterUID)
  if not AffinityData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Date_Location_Screen:OnInviteBtnClicked AffinityData is nil")
    return
  end
  local isUnlock = false
  local CharacterID = AffinityData and AffinityData.CharacterID or 0
  local UnlockMap = self.AffinityModule:GetUnlockAppointmentLevelMap(CharacterID)
  local UnlockLevel = UnlockMap and UnlockMap[AppointmentID] or false
  if UnlockLevel and UnlockLevel <= AffinityData.Level then
    isUnlock = true
  end
  self.AffinityModule:TrackDataReport_Affinity_Engagement({
    button_name = "2",
    fav_character_id = AffinityData and AffinityData.CharacterID or 0,
    is_unlock = isUnlock and "1" or "0",
    location_id = AppointmentID
  })
  if not isUnlock then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1951000136, nil, UnlockLevel)
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen:OnInviteBtnClicked \230\137\190\228\184\141\229\136\176Popup\230\168\161\229\157\151")
    end
    return
  end
  self.AffinityModule:EnterAppointment(CharacterUID, AppointmentID)
end

function c_UMG_AffinityUI_Date_Location_Screen:OnClickCancel()
end

function c_UMG_AffinityUI_Date_Location_Screen:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
    self:OnClicked_RewardListChild(nil, 1)
    return true
  end
  return false
end

function c_UMG_AffinityUI_Date_Location_Screen:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

return c_UMG_AffinityUI_Date_Location_Screen
