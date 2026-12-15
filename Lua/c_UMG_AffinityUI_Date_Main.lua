local c_UMG_AffinityUI_Date_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Date_Main:OnInitialize()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Img_Role_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Name_Text_Lv_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Text_RoleName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.AffinityModule = self.ParentSubModule:GetOtherSubModule("Affinity")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 1, false)
  self.AreaListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_AreaList.BP_OnEntryInitialized, self, self.OnAreaInitialized)
  self.AreaList = {}
  self.AreaWidgetList = {}
  self.AreaClickBind = {}
end

function c_UMG_AffinityUI_Date_Main:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.AreaListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaListInitHandle)
    self.AreaListInitHandle = nil
  end
end

function c_UMG_AffinityUI_Date_Main:OnShow()
  self:RefreshUI()
  self:RefreshCharacterInformation()
end

function c_UMG_AffinityUI_Date_Main:OnHidden()
end

function c_UMG_AffinityUI_Date_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_AffinityUI_MainUI")
end

function c_UMG_AffinityUI_Date_Main:RefreshUI()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 0)
end

function c_UMG_AffinityUI_Date_Main:RefreshCharacterInformation()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  self:SetWidgetLuaBindingLocalizedText("Name_Text_RoleName_Text", CurrDetailData.CharacterName)
  self:SetWidgetLuaBindingLocalizedText("Name_Text_Lv_Num_Text", tostring(CurrDetailData.AffinityLevel))
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1951000121)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", CurrDetailData.CharacterName)
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local imgPath = self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:GetCharacterTrialImgFromTable(CurrDetailData.CharacterID) or nil
  self.IconLoader:LoadIcon(imgPath, self, function(s, t)
    if not t then
      return
    end
    s:SetWidgetLuaBindingValue("Img_Role_SetBrushFromTexture", t)
  end)
  self.AreaList = self.AffinityModule:GetAppointmentListByCharacterID(CurrDetailData.CharacterID)
  self.WidgetBP.UniFallView_AreaList:BP_SetListItems(#self.AreaList)
end

function c_UMG_AffinityUI_Date_Main:OnAreaInitialized(DelegateID, Index, Widget)
  self.AreaWidgetList[Index + 1] = Widget
  local areaData = self.AreaList[Index + 1]
  if areaData then
    Widget:SetVisibility(UE.ESlateVisibility.Visible)
    Widget.Text_Num:SetText("0" .. tostring(Index + 1))
    local NameText = _SP.MultiLanguageManager:TryGetLocalizedText(areaData.Name)
    Widget.Text_Name:SetText(NameText)
    if areaData.bDisplayOnly then
      Widget.Text_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      local UnlockText = _SP.MultiLanguageManager:TryGetLocalizedText(1951000136, false, areaData.UnlockAffinityLevel)
      Widget.Text_Lock:SetText(UnlockText)
    end
    local bDisplayOnly = areaData.bDisplayOnly == true
    Widget.Panel_Over:SetVisibility(not bDisplayOnly and areaData.bComplete and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    Widget.Img_Reward_Get:SetVisibility(bDisplayOnly or areaData.bComplete and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    Widget.Panel_Lock:SetVisibility(not (not bDisplayOnly and areaData.bUnlock) and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    if self.AreaClickBind[Widget] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaClickBind[Widget])
    end
    self.AreaClickBind[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClicked_AreaListChild, Index + 1)
    self.IconLoader:LoadIcon(areaData.IconPath, self, function(s, t)
      if not t then
        return
      end
      local Material = Widget.Img_Icon:GetDynamicMaterial()
      if Material then
        Material:SetTextureParameterValue("BaseTexture", t)
      end
    end)
  else
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_Date_Main:OnClicked_AreaListChild(DelegateID, Index)
  for i, w in ipairs(self.AreaWidgetList) do
    w.Img_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local widget = self.AreaWidgetList[Index]
  if widget then
    widget.Img_Focus:SetVisibility(UE.ESlateVisibility.Visible)
  end
  local areaData = self.AreaList[Index]
  if areaData.bDisplayOnly then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocIDs.DisplayOnlyAppointmentComingSoon)
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_Date_Main:OnClicked_AreaListChild Popup module is unavailable")
    end
    return
  end
  if areaData.bUnlock then
    self.ParentSubModule:OpenWidget("UMG_AffinityUI_Date_Location_Screen_V2")
    self.ParentSubModule:CloseWidget(self.WidgetName)
    self.ParentSubModule:SetSelectedDateInfo(areaData)
  else
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1951000136, nil, areaData.UnlockAffinityLevel)
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_Date_Location_Screen_V2:OnInviteBtnClicked Popup module is unavailable")
    end
  end
end

function c_UMG_AffinityUI_Date_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
    return true
  end
  return false
end

function c_UMG_AffinityUI_Date_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

return c_UMG_AffinityUI_Date_Main
