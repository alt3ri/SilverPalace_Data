local c_UMG_AffinityUI_Date_Location_Screen_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnInitialize()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ItemList_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Sw_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Panel_OverTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_OverTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Role_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Name_Text_Lv_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Text_RoleName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Text_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_AreaList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Invite_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Invite_Again_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Invite_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Invite_Again_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_OverTips_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._LocationSelected = false
  self.PendingUnlockTaskID = 0
  self.AffinityModule = self.ParentSubModule:GetOtherSubModule("Affinity")
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.AreaAppointmentRedDotRegIDs = {}
  self.InviteBtnRedDotRegID = nil
  self.RewardListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnRewardInitialized)
  self.RewardData = {}
  self.RewardClickBind = {}
  self.InviteBtnClick = {}
  self.InviteAgainBtnClick = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.Stage2Color = self.ParentSubModule.SubModuleConfig.Stage2Color
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 1, false)
  self.AreaListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_AreaList.BP_OnEntryInitialized, self, self.OnAreaInitialized)
  self.AreaListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_AreaList.BP_OnEntryReleased, self, self.OnAreaReleased)
  self.AreaList = {}
  self.AreaWidgetList = {}
  self.AreaClickBind = {}
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1951000121)
  self:SetWidgetLuaBindingLocalizedText("Btn_Invite_Again_Text_Info_Text", 1951000147)
  self:SetWidgetLuaBindingLocalizedText("Btn_Invite_Text_Info_Text", 1951000146)
  self:SetWidgetLuaBindingLocalizedText("Text_ItemList_Text", 1951000145)
  self:SetWidgetLuaBindingLocalizedText("Text_OverTips_Text", 1951000149)
  self:SetWidgetLuaBindingLocalizedText("Btn_Invite_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Invite_Again_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_OverTips_WBPText", 1000001026)
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnUnInitialize()
  if self.AreaListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaListInitHandle)
    self.AreaListInitHandle = nil
  end
  if self.AreaListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaListReleaseHandle)
    self.AreaListReleaseHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.RewardListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListInitHandle)
    self.RewardListInitHandle = nil
  end
  self:UnRegisterAllInviteBtnClick()
  self.PendingUnlockTaskID = 0
  for Widget, BindID in pairs(self.AreaClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    self.AreaClickBind[Widget] = nil
  end
  self:UnRegisterAllAppointmentRedDot()
  for w, h in pairs(self.RewardClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(h)
  end
  self.RewardClickBind = {}
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnShow()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 0)
  self._LocationSelected = false
  self._AnimationPlaying = false
  self:RefreshCharacterInformation()
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnHidden()
  self._AnimationPlaying = false
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self._AnimationPlaying then
    return
  end
  self.WidgetBP:StopAllAnimations()
  if self._LocationSelected then
    self._LocationSelected = false
    self._AnimationPlaying = true
    self:SetWidgetLuaBindingValue("UniFallView_AreaList_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:PlayUserWidgetAnimation({
      WidgetBP = self.WidgetBP,
      AnimationName = "Switch_2to1",
      LuaObject = self,
      Callback = function()
        self._AnimationPlaying = false
      end
    })
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  else
    self._AnimationPlaying = true
    self.ViewModel:OpenWidget("UMG_AffinityUI_MainUI")
    self:PlayUserWidgetAnimation({
      WidgetBP = self.WidgetBP,
      AnimationName = "1_Move_Out",
      LuaObject = self,
      Callback = function()
        self._AnimationPlaying = false
        self.ViewModel:CloseWidget(self.WidgetName)
      end
    })
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:UnRegisterAllInviteBtnClick()
  for _, bind in pairs(self.InviteBtnClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bind)
  end
  self.InviteBtnClick = {}
  for _, bind in pairs(self.InviteAgainBtnClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bind)
  end
  self.InviteAgainBtnClick = {}
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:UnRegisterAllAppointmentRedDot()
  for Widget in pairs(self.AreaAppointmentRedDotRegIDs) do
    self:UnRegisterAreaAppointmentRedDot(Widget)
  end
  self:UnRegisterInviteBtnRedDot()
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:UnRegisterAreaAppointmentRedDot(Widget)
  local RegID = self.AreaAppointmentRedDotRegIDs[Widget]
  if RegID then
    if self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
    self.AreaAppointmentRedDotRegIDs[Widget] = nil
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:UnRegisterInviteBtnRedDot()
  if self.InviteBtnRedDotRegID then
    if self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.InviteBtnRedDotRegID)
    end
    self.InviteBtnRedDotRegID = nil
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:RefreshCharacterInformation()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if nil ~= CurrDetailData then
    local nameTrans = self.AffinityModule:GetAffinityCharacterName(CurrDetailData.CharacterID)
    local name = _SP.MultiLanguageManager:GetLanguageTransData(nameTrans)
    self:SetWidgetLuaBindingLocalizedText("Text_Title_1_Text", 1951000229, nil, name)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", nameTrans)
    self:SetWidgetLuaBindingLocalizedText("Name_Text_RoleName_Text", nameTrans)
    self:SetWidgetLuaBindingValue("Name_Text_Lv_Text", "Lv.")
    self:SetWidgetLuaBindingValue("Name_Text_Lv_Num_Text", tostring(CurrDetailData.AffinityLevel))
  end
  local LinearColor = self.Stage2Color[CurrDetailData.Stage]
  if LinearColor then
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    self.WidgetBP.Name.Image_IconColor:SetBrushTintColor(SlateColor)
  end
  local imgPath = nil ~= self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetCharacterTrialImgFromTable(CurrDetailData.CharacterID) or nil
  self.IconLoader:LoadIcon(imgPath, self, function(s, t)
    if not t then
      return
    end
    s:SetWidgetLuaBindingValue("Img_Role_SetBrushFromTexture", t)
  end)
  self.AreaList = self.AffinityModule:GetAppointmentListByCharacterID(CurrDetailData.CharacterID)
  local SpotNonePath = self.ParentSubModule.SubModuleConfig.SpotNonePath or ""
  if #self.AreaList < 2 then
    self.AreaList[2] = {
      IconPath = SpotNonePath[1] or "",
      IsNone = true
    }
  end
  if #self.AreaList < 3 then
    self.AreaList[3] = {
      IconPath = SpotNonePath[2] or "",
      IsNone = true
    }
  end
  self.WidgetBP.UniFallView_AreaList:BP_SetListItems(#self.AreaList)
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:RefreshLocationInfo(info)
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen_V2:RefreshLocationInfo CurrDetailData is nil.")
    return
  end
  if not info then
    local curCharacterID = CurrDetailData.CharacterID
    local List = self.AffinityModule:GetAppointmentListByCharacterID(curCharacterID)
    if List and List[1] then
      info = List and List[1]
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen_V2:RefreshLocationInfo info is nil.")
      return
    end
  end
  self:_MarkDisplayedAppointmentRead(info)
  self:UnRegisterInviteBtnRedDot()
  self:UnRegisterAllInviteBtnClick()
  self.RewardData = {}
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", info.Name)
  self:SetWidgetLuaBindingLocalizedText("Text_Title2_Text", info.Location)
  self:SetWidgetLuaBindingLocalizedText("Text_Detail_Text", info.Desc)
  local InProgressTaskID = self.AffinityModule:GetAppointmentInProgressTaskID(CurrDetailData.CharacterID)
  self:SetWidgetLuaBindingValue("Panel_OverTips_Visibility", InProgressTaskID > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local RewardList = info.RewardList or {}
  self.WidgetBP.UniFallView_Item:BP_SetListItems(_SP.CountOfTableValue(RewardList))
  for _, v in ipairs(RewardList) do
    local RewardInfo = _SP.SPUtil.split(v, "=")
    table.insert(self.RewardData, {
      ItemID = tonumber(RewardInfo[1]),
      ItemCount = tonumber(RewardInfo[2])
    })
  end
  local CharacterUID = CurrDetailData.UniqueID
  local AppointmentID = info.ID
  self.InviteBtnClick[AppointmentID] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Invite.Btn_ClickArea.OnClicked, self, self.OnInviteBtnClickedCheckCompleted, CharacterUID, AppointmentID)
  self.InviteAgainBtnClick[AppointmentID] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Invite_Again.Btn_ClickArea.OnClicked, self, self.OnInviteBtnClickedCheckCompleted, CharacterUID, AppointmentID)
  local IsCompleted = self.AffinityModule:IsAppointmentCompleted(CharacterUID, AppointmentID)
  if self.RedDotUIModule and not IsCompleted then
    local RedDotWidget = self.WidgetBP.Btn_Invite.UMG_Common_RedDot
    local AppointmentItem = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_AppointmentItem
    if RedDotWidget then
      self.InviteBtnRedDotRegID = self.RedDotUIModule:RegisterRedDotWidget(AppointmentItem, RedDotWidget, AppointmentID)
    end
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnRewardInitialized(DelegateID, Index, Widget)
  local IndexNum = Index + 1
  local RewardInfo = self.RewardData[IndexNum]
  if not RewardInfo then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Date_Location_Screen_V2 : OnRewardInitialized RewardInfo is nil")
    return
  end
  local ItemID = tonumber(RewardInfo.ItemID)
  local ItemNum = tonumber(RewardInfo.ItemCount)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, ItemNum, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen_V2:OnRewardInitialized CurrDetailData is nil.")
    return
  end
  local info = self.ParentSubModule:GetSelectedDateInfo()
  if not info then
    local curCharacterID = CurrDetailData.CharacterID
    local List = self.AffinityModule:GetAppointmentListByCharacterID(curCharacterID)
    if List and List[1] then
      info = List and List[1]
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen_V2:RefreshLocationInfo info is nil.")
      return
    end
  end
  local AppointmentID = info.ID
  local IsCompleted = self.AffinityModule:IsAppointmentCompleted(CurrDetailData.UniqueID, AppointmentID)
  local InProgressTaskID = self.AffinityModule:GetAppointmentInProgressTaskID(CurrDetailData.CharacterID)
  if InProgressTaskID and InProgressTaskID > 0 then
    self:SetWidgetLuaBindingValue("Sw_Btn_ActiveWidgetIndex", 2)
  elseif IsCompleted then
    self:SetWidgetLuaBindingValue("Sw_Btn_ActiveWidgetIndex", 1)
  else
    self:SetWidgetLuaBindingValue("Sw_Btn_ActiveWidgetIndex", 0)
  end
  if IsCompleted then
    _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received)
  else
    _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None)
  end
  if self.RewardClickBind[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[Widget])
    self.RewardClickBind[Widget] = nil
  end
  self.RewardClickBind[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClicked_RewardListChild, IndexNum)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnAreaInitialized(DelegateID, Index, Widget)
  self.AreaWidgetList[Index + 1] = Widget
  self:UnRegisterAreaAppointmentRedDot(Widget)
  if self.AreaClickBind[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaClickBind[Widget])
    self.AreaClickBind[Widget] = nil
  end
  local areaData = self.AreaList[Index + 1]
  if areaData then
    Widget:SetVisibility(UE.ESlateVisibility.Visible)
    if areaData.IsNone then
      self.IconLoader:LoadIcon(areaData.IconPath, self, function(s, t)
        if not t then
          return
        end
        local Material = Widget.MI_AffinityUI_Date_Area_Item_3:GetDynamicMaterial()
        if Material then
          Material:SetTextureParameterValue("BaseColorTexture", t)
        end
      end)
      Widget.Img_NameBg:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Text_Name:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Panel_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Text_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Panel_Over:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_Reward_Get:SetVisibility(UE.ESlateVisibility.Visible)
      Widget.Btn_Click:SetIsEnabled(false)
      return
    end
    Widget.Btn_Click:SetIsEnabled(true)
    Widget.Text_Num:SetText("0" .. tostring(Index + 1))
    local NameText = _SP.MultiLanguageManager:TryGetLocalizedText(areaData.Location)
    Widget.Text_Name:SetText(NameText)
    if areaData.bDisplayOnly then
      Widget.Text_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      local UnlockTaskID = areaData and areaData.UnlockTaskID or 0
      local task_config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, UnlockTaskID)
      local UnlockText_Task = _SP.MultiLanguageManager:TryGetLocalizedText(1951000243)
      if task_config then
        local task_title = _SP.MultiLanguageManager:TryGetLocalizedText(task_config.task_name)
        UnlockText_Task = _SP.MultiLanguageManager:TryGetLocalizedText(1951000244, nil, task_title)
        Widget.Text_Lock:SetText(UnlockText_Task)
      end
      local UnlockText_Level = _SP.MultiLanguageManager:TryGetLocalizedText(1951000136, false, areaData.UnlockAffinityLevel)
      Widget.Text_Lock:SetText(UnlockText_Task .. "\n" .. UnlockText_Level)
    end
    local bDisplayOnly = areaData.bDisplayOnly == true
    Widget.Panel_Over:SetVisibility(not bDisplayOnly and areaData.bComplete and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    Widget.Img_Reward_Get:SetVisibility((bDisplayOnly or areaData.bComplete) and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    Widget.Panel_Lock:SetVisibility(not (bDisplayOnly or areaData.bUnlock) and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    self.AreaClickBind[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClicked_AreaListChild, Index + 1)
    if self.RedDotUIModule and areaData.ID and Widget.UMG_Common_RedDot then
      local AppointmentItem = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_AppointmentItem
      self.AreaAppointmentRedDotRegIDs[Widget] = self.RedDotUIModule:RegisterRedDotWidget(AppointmentItem, Widget.UMG_Common_RedDot, areaData.ID)
    end
    self.IconLoader:LoadIcon(areaData.IconPath, self, function(s, t)
      if not t then
        return
      end
      local Material = Widget.MI_AffinityUI_Date_Area_Item_3:GetDynamicMaterial()
      if Material then
        Material:SetTextureParameterValue("BaseColorTexture", t)
      end
    end)
  else
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnAreaReleased(DelegateID, Index, Widget)
  self:UnRegisterAreaAppointmentRedDot(Widget)
  if self.AreaClickBind[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaClickBind[Widget])
    self.AreaClickBind[Widget] = nil
  end
  if self.AreaWidgetList[Index + 1] == Widget then
    self.AreaWidgetList[Index + 1] = nil
  end
  if Widget.Img_Focus then
    Widget.Img_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:_MarkDisplayedAppointmentRead(AppointmentData)
  if not (self.AffinityModule and AppointmentData and AppointmentData.ID) or AppointmentData.ID <= 0 then
    return
  end
  if not AppointmentData.bUnlock then
    return
  end
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if type(CharUID) ~= "number" or CharUID <= 0 then
    return
  end
  local AffinityData = self.AffinityModule:GetAffinityData(CharUID)
  local CharacterID = AffinityData and AffinityData.CharacterID or 0
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityUI] Date_Location_Screen_V2:_MarkDisplayedAppointmentRead character not found CharUID:%d", CharUID)
    return
  end
  if self.AffinityModule:MarkAppointmentRead(CharacterID, AppointmentData.ID) then
    _SP.Logger.LogFormat("[AffinityUI] Date_Location_Screen_V2:_MarkDisplayedAppointmentRead CharUID:%d CharacterID:%d AppointmentID:%d", CharUID, CharacterID, AppointmentData.ID)
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnClicked_AreaListChild(DelegateID, Index)
  if self._AnimationPlaying then
    return
  end
  for _, w in pairs(self.AreaWidgetList) do
    w.Img_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local widget = self.AreaWidgetList[Index]
  if widget then
    widget.Img_Focus:SetVisibility(UE.ESlateVisibility.Visible)
  end
  local areaData = self.AreaList[Index]
  if not areaData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen_V2:OnClicked_AreaListChild areaData is nil. Index:%s", tostring(Index))
    return
  end
  if areaData.bDisplayOnly then
    self:_ShowAppointmentLockToast(areaData)
    return
  end
  if areaData.bUnlock then
    self._LocationSelected = true
    self._AnimationPlaying = true
    self.ParentSubModule:SetSelectedDateInfo(areaData)
    self:RefreshLocationInfo(areaData)
    self.WidgetBP:StopAllAnimations()
    self:PlayUserWidgetAnimation({
      WidgetBP = self.WidgetBP,
      AnimationName = "Switch_1to2",
      LuaObject = self,
      Callback = function()
        self._AnimationPlaying = false
        self:SetWidgetLuaBindingValue("UniFallView_AreaList_Visibility", UE.ESlateVisibility.Hidden)
      end
    })
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  else
    self:_ShowAppointmentLockToast(areaData)
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnClicked_RewardListChild(DelegateID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Content : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {}
  if not self.RewardData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Date_Location_Screen_V2>>>OnClicked_RewardListChild : self.RewardData\228\184\186nil")
    return
  end
  for i, v in pairs(self.RewardData) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = Index}
  PopupSystem:OnShowPropsTips(args, "WantedPosterEnterUI")
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnInviteBtnClickedCheckCompleted(DelegateID, CharacterUID, AppointmentID)
  local AffinityData = self.AffinityModule:GetAffinityData(CharacterUID)
  local AppointmentData = AffinityData and self.AffinityModule:GetAppointmentData(AffinityData.CharacterID, AppointmentID)
  if AppointmentData and AppointmentData.bDisplayOnly then
    self:_ShowAppointmentLockToast(AppointmentData)
    return
  end
  local IsCompleted = self.AffinityModule:IsAppointmentCompleted(CharacterUID, AppointmentID)
  if IsCompleted then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil == PopupModule then
      return
    end
    local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
    local args = {}
    local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
    local Name = self.AffinityModule:GetAffinityCharacterName(CurrDetailData.CharacterID)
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
  else
    self:OnInviteBtnClicked(DelegateID, CharacterUID, AppointmentID)
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnInviteBtnClicked(DelegateID, CharacterUID, AppointmentID)
  if self._AnimationPlaying then
    return
  end
  local AffinityData = self.AffinityModule:GetAffinityData(CharacterUID)
  if not AffinityData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Date_Location_Screen_V2:OnInviteBtnClicked AffinityData is nil")
    return
  end
  local CharacterID = AffinityData and AffinityData.CharacterID or 0
  local AppointmentData = self.AffinityModule:GetAppointmentData(CharacterID, AppointmentID)
  if AppointmentData and AppointmentData.bDisplayOnly then
    self:_ShowAppointmentLockToast(AppointmentData)
    return
  end
  local isUnlock = nil ~= AppointmentData and AppointmentData.bUnlock == true
  self.AffinityModule:TrackDataReport_Affinity_Engagement({
    button_name = "2",
    fav_character_id = AffinityData and AffinityData.CharacterID or 0,
    is_unlock = isUnlock and "1" or "0",
    location_id = AppointmentID
  })
  if not isUnlock then
    self:_ShowAppointmentLockToast(AppointmentData)
    return
  end
  self._AnimationPlaying = true
  if self.AffinityModule:EnterAppointment(CharacterUID, AppointmentID) then
    self:PlayUserWidgetAnimation({
      WidgetBP = self.WidgetBP,
      AnimationName = "2_Move_Out",
      LuaObject = self,
      Callback = function()
        self._AnimationPlaying = false
      end
    })
    self:OnExitBackToHud_ControllerBase()
  else
    self._AnimationPlaying = false
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:_ShowAppointmentLockToast(AppointmentData)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen_V2:_ShowAppointmentLockToast \230\137\190\228\184\141\229\136\176Popup\230\168\161\229\157\151")
    return
  end
  local LockReason = AppointmentData and AppointmentData.LockReason or "Config"
  if AppointmentData and AppointmentData.bDisplayOnly then
    Popup:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocIDs.DisplayOnlyAppointmentComingSoon)
    return
  end
  if AppointmentData and not AppointmentData.bUnlock then
    local task_config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, AppointmentData.UnlockTaskID)
    if task_config then
      local task_title = _SP.MultiLanguageManager:TryGetLocalizedText(task_config.task_name)
      Popup:ShowToastWidgetByID(1951000192, nil, AppointmentData.UnlockAffinityLevel, task_title)
      return
    end
  end
  _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen_V2:_ShowAppointmentLockToast config error AppointmentID:%s", tostring(AppointmentData and AppointmentData.ID or 0))
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:BindEvent_UMG_Common_Btn_CircleL_ButtonClickedEvent()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if CurrDetailData and CurrDetailData.CharacterID then
    local InProgressTaskID = self.AffinityModule:GetAppointmentInProgressTaskID(CurrDetailData.CharacterID)
    if InProgressTaskID > 0 then
      _SP.SystemFunctionController:SwitchMutexGroup("TaskPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TaskID", InProgressTaskID)
    end
  end
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:BindEvent_BtnShowReward_OnClicked()
  self:OnClicked_RewardListChild(nil, 1)
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnClickCancel()
  self.PendingUnlockTaskID = 0
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnConfirmTrackUnlockTask()
  local UnlockTaskID = self.PendingUnlockTaskID or 0
  self.PendingUnlockTaskID = 0
  if UnlockTaskID <= 0 then
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("TaskPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TaskID", UnlockTaskID)
end

function c_UMG_AffinityUI_Date_Location_Screen_V2:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

return c_UMG_AffinityUI_Date_Location_Screen_V2
