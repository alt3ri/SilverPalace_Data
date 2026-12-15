local Test_HandChipJoker_ParamDriven = require("Module.CommonSubModule.SubModule_Balatro.UnitTest.lc_B_Joker_Test").Test_HandChipJoker_ParamDriven
local c_UMG_AffinityUI_OutDoor_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_OutDoor_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Pop_Top_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SidePopup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CountAll_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CountNow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Coords_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BuildName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Suggest_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Suggest_Deco_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Name_Text_RoleName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Text_Lv_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Text_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Char_WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Btngo_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BuildName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Img_NameBg_Normal_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_NameBg_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Role_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Char_WBP_Common_Sort_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Go_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.InviteModule = self.ParentSubModule:GetOtherSubModule("AffinityInvite")
  self.RedDotUIModule = self.ParentSubModule:GetOtherSubModule("RedDotUI")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.CharacterDataSystem = nil
  self.MotiveCharacterUniFallViewBindings = {}
  self.LocationBindings = {}
  self.LocationRedDotRegIDs = {}
  self.DisplayLocationList = {}
  self.CurCharacterUID = 0
  self.PrevCharacterUID = 0
  self.CurCharacterID = 0
  self.CurLocationID = 0
  self.PreLocationIndex = -1
  self.LocationInfo = {}
  self.FilterAndSortedCharacterDataList = {}
  self.FilterMenuOptionUniFallViewBindings = {}
  self._PendingInviteLocationRead = nil
  self._CommonOutReadHandle = self:RegisterCommonOutAnimationEndDelegate(self, self._OnCloseAnimationFinished)
end

function c_UMG_AffinityUI_OutDoor_Main:OnUnInitialize()
  self:_FlushPendingInviteLocationRead()
  self:UnRegisterAllLocationRedDots()
  self:_CleanLocationRedDotIndicator()
  if self._CommonOutReadHandle then
    self:UnRegisterCommonOutAnimationEndDelegate(self._CommonOutReadHandle)
    self._CommonOutReadHandle = nil
  end
  for _, BindID in pairs(self.LocationBindings) do
    if BindID then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    end
  end
  self.LocationBindings = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for key, bind in pairs(self.FilterMenuOptionUniFallViewBindings) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bind.OnClicked)
  end
  self.FilterMenuOptionUniFallViewBindings = {}
end

function c_UMG_AffinityUI_OutDoor_Main:OnShow()
  self:SetWidgetLuaBindingValue("SidePopup_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Close_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Panel_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Btn_Home_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.bSidePopupOpen = false
  self:SetWidgetLuaBindingLocalizedText("Text_Pop_Top_Text", 1951000211)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_Right_2to1)
  self.WidgetBP:StopAnimation(self.WidgetBP.Switch_Right_2to1)
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_OutDoor_Main:RefreshDateInfo CurrDetailData is nil")
    return
  end
  self.CurCharacterUID = CurrDetailData.UniqueID
  self.CurCharacterID = CurrDetailData.CharacterID
  self:RefreshDateInfo()
  self:RefreshUniFallView()
end

function c_UMG_AffinityUI_OutDoor_Main:OnHidden()
  for key, bind in pairs(self.MotiveCharacterUniFallViewBindings) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bind.OnClicked)
  end
  self.MotiveCharacterUniFallViewBindings = {}
  for _, value in pairs(self.LocationBindings) do
    if value then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.LocationBindings = {}
end

function c_UMG_AffinityUI_OutDoor_Main:_OnCloseAnimationFinished()
  if self.bIsShow then
    return
  end
  self:_FlushPendingInviteLocationRead()
  self:UnRegisterAllLocationRedDots()
  self:_CleanLocationRedDotIndicator()
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_AffinityUI_MainUI")
  self.AffinityMainUI:SetCurrentCharacterUID(self.CurCharacterUID)
end

function c_UMG_AffinityUI_OutDoor_Main:RefreshDateInfo()
  local CurrDetailData = self.AffinityMainUI:GetAffinityCharacterDetailData(self.CurCharacterUID)
  if not CurrDetailData then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_OutDoor_Main:RefreshDateInfo CurrDetailData is nil")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Name_Text_RoleName_Text", CurrDetailData.CharacterName)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1951000187)
  self:SetWidgetLuaBindingLocalizedText("Name_Text_Lv_Text", 1920100081)
  self:SetWidgetLuaBindingValue("Name_Text_Lv_Num_Text", CurrDetailData.AffinityLevel)
  local MissingInviteAPI
  if not self.InviteModule then
    MissingInviteAPI = "AffinityInvite SubModule is nil"
  elseif type(self.InviteModule.GetDailyInviteRemainingCount) ~= "function" then
    MissingInviteAPI = "GetDailyInviteRemainingCount is unavailable"
  elseif "function" ~= type(self.InviteModule.GetInviteDailyCount) then
    MissingInviteAPI = "GetInviteDailyCount is unavailable"
  end
  if MissingInviteAPI then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RefreshDateInfo %s, CharacterID:%s", MissingInviteAPI, tostring(self.CurCharacterID))
    self:SetWidgetLuaBindingValue("Text_CountNow_Text", 0)
    self:SetWidgetLuaBindingLocalizedText("Text_CountAll_Text", 1951000210, nil, 0)
  else
    local InviteRemainingCount = self.InviteModule:GetDailyInviteRemainingCount()
    self:SetWidgetLuaBindingValue("Text_CountNow_Text", InviteRemainingCount)
    local InviteDailyCount = self.InviteModule:GetInviteDailyCount()
    self:SetWidgetLuaBindingLocalizedText("Text_CountAll_Text", 1951000210, nil, InviteDailyCount)
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Count_Text", 1951000209)
  local CharacterTrialImg = self.PlayerDetailDataModule:GetCharacterTrialImg(CurrDetailData.UniqueID)
  self.IconLoader:LoadIcon(CharacterTrialImg, self, self.OnLoadIcon, self.WidgetBP, "Img_Role")
  local AffinityUIIcon = self.ParentSubModule.SubModuleConfig.AffinityUIIcon
  local rawColorIndex = CurrDetailData.Stage
  local AffinityUIIconImg = AffinityUIIcon[rawColorIndex]
  self.IconLoader:LoadIcon(AffinityUIIconImg, self, self.OnLoadIcon, self.WidgetBP.Name, "Image_IconColor")
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if nil == CurrencyController then
    _SP.Logger.Log("c_UMG_AffinityUI_OutDoor_Main:RefreshDateInfo  CurrencyController  is null")
    return
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 3, false, false)
  CurrencyController:SetFeatureKey("AffinityInvite")
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_UniFallView_Item_BP_OnEntryInitialized(Index, Widget)
  Index = Index + 1
  local LocationInfo = self.DisplayLocationList[Index]
  if not Widget or not LocationInfo then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:BindEvent_UniFallView_Item_BP_OnEntryInitialized invalid entry, Index:%s, Widget:%s, LocationInfo:%s", tostring(Index), tostring(nil ~= Widget), tostring(nil ~= LocationInfo))
    return
  end
  local IconPath = LocationInfo.IconPath
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadTextureIcon, Widget.Img_Normal_Icon)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget, "Img_Sel_Icon_XXX")
  if LocationInfo.IsUnlocked then
    Widget.Panel_Normal_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Sel_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Panel_Normal_Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Panel_Sel_Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local LockText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1951000014), LocationInfo.UnlockLevel)
    Widget.Text_Lv_Lock:SetText(LockText)
  end
  if 0 == LocationInfo.Recommend then
    Widget.Panel_Normal_Deco:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Sel_Deco:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Panel_Normal_Deco:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Panel_Sel_Deco:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.LocationBindings[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickedLocation, Index)
  self:RegisterLocationRedDot(Index, Widget, LocationInfo)
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_UniFallView_Item_BP_OnEntryReleased(Index)
  local ItemIndex = Index + 1
  if self.LocationBindings[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LocationBindings[ItemIndex])
    self.LocationBindings[ItemIndex] = nil
  end
  self:UnRegisterLocationRedDot(ItemIndex)
end

function c_UMG_AffinityUI_OutDoor_Main:RefreshUniFallView()
  local CurrDetailData = self.AffinityMainUI:GetAffinityCharacterDetailData(self.CurCharacterUID)
  self:UnRegisterAllLocationRedDots()
  self:_CleanLocationRedDotIndicator()
  for _, value in pairs(self.LocationBindings) do
    if value then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.LocationBindings = {}
  if not self.InviteModule or type(self.InviteModule.GetInviteLocationList) ~= "function" then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RefreshUniFallView InviteModule.GetInviteLocationList unavailable, CharacterID:%s", tostring(self.CurCharacterID))
    self.DisplayLocationList = {}
    if self.WidgetBP and self.WidgetBP.UniFallView_Item then
      self.WidgetBP.UniFallView_Item:BP_ResetItems(0)
    else
      _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RefreshUniFallView WidgetBP.UniFallView_Item is nil")
    end
    return
  end
  local DisplayLocationList = self.InviteModule:GetInviteLocationList(CurrDetailData.CharacterID)
  if type(DisplayLocationList) ~= "table" then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RefreshUniFallView location list is invalid, CharacterID:%s", tostring(self.CurCharacterID))
    DisplayLocationList = {}
  end
  self.DisplayLocationList = DisplayLocationList
  self.WidgetBP.UniFallView_Item:BP_ResetItems(_SP.SPUtil.CountTableNum(self.DisplayLocationList))
  self:_UpdateLocationRedDotIndicator()
end

function c_UMG_AffinityUI_OutDoor_Main:RegisterLocationRedDot(Index, Widget, LocationInfo)
  self:UnRegisterLocationRedDot(Index)
  if not self.RedDotUIModule or type(self.RedDotUIModule.RegisterRedDotWidget) ~= "function" then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RegisterLocationRedDot RedDotUIModule.RegisterRedDotWidget unavailable, Index:%s", tostring(Index))
    return
  end
  if not self.InviteModule or "function" ~= type(self.InviteModule.GetInviteLocationRedDotDynamicID) then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RegisterLocationRedDot InviteModule.GetInviteLocationRedDotDynamicID unavailable, CharacterID:%s, Index:%s", tostring(self.CurCharacterID), tostring(Index))
    return
  end
  if not (Widget and LocationInfo) or not LocationInfo.LocationID then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RegisterLocationRedDot invalid entry data, CharacterID:%s, Index:%s, LocationID:%s", tostring(self.CurCharacterID), tostring(Index), tostring(LocationInfo and LocationInfo.LocationID))
    return
  end
  local DataEnumTypeConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local RedDotClientConfigType = DataEnumTypeConfig and DataEnumTypeConfig.RedDotClientConfigType
  local RedDotType = RedDotClientConfigType and RedDotClientConfigType.Affinity_InviteLocation
  if not RedDotType then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RegisterLocationRedDot Affinity_InviteLocation RedDotType is nil, CharacterID:%s, LocationID:%s", tostring(self.CurCharacterID), tostring(LocationInfo.LocationID))
    return
  end
  local RedDotWidget = Widget.RedDot
  local DynamicID = self.InviteModule:GetInviteLocationRedDotDynamicID(self.CurCharacterID, LocationInfo.LocationID)
  if not RedDotWidget then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RegisterLocationRedDot Entry.RedDot is nil, CharacterID:%s, LocationID:%s, Index:%s", tostring(self.CurCharacterID), tostring(LocationInfo.LocationID), tostring(Index))
    return
  end
  if type(DynamicID) ~= "number" or DynamicID <= 0 then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RegisterLocationRedDot invalid DynamicID, CharacterID:%s, LocationID:%s, DynamicID:%s", tostring(self.CurCharacterID), tostring(LocationInfo.LocationID), tostring(DynamicID))
    return
  end
  local RegID = self.RedDotUIModule:RegisterRedDotWidget(RedDotType, RedDotWidget, DynamicID)
  if not RegID then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RegisterLocationRedDot RegisterRedDotWidget failed, CharacterID:%s, LocationID:%s, Index:%s", tostring(self.CurCharacterID), tostring(LocationInfo.LocationID), tostring(Index))
    return
  end
  self.LocationRedDotRegIDs[Index] = RegID
end

function c_UMG_AffinityUI_OutDoor_Main:UnRegisterLocationRedDot(Index)
  local RegID = self.LocationRedDotRegIDs[Index]
  if RegID then
    if not self.RedDotUIModule or type(self.RedDotUIModule.UnRegisterRedDotWidgetByRegisterID) ~= "function" then
      _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:UnRegisterLocationRedDot RedDotUI unregister API unavailable, Index:%s, RegID:%s", tostring(Index), tostring(RegID))
    else
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.LocationRedDotRegIDs[Index] = nil
end

function c_UMG_AffinityUI_OutDoor_Main:UnRegisterAllLocationRedDots()
  for Index in pairs(self.LocationRedDotRegIDs or {}) do
    self:UnRegisterLocationRedDot(Index)
  end
  self.LocationRedDotRegIDs = {}
end

function c_UMG_AffinityUI_OutDoor_Main:_GetLocationRedDotIndicatorController()
  if not self.ViewModel then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_GetLocationRedDotIndicatorController ViewModel is nil")
    return nil
  end
  if type(self.ViewModel.GetWidgetLuaObjectByUserWidget) ~= "function" then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_GetLocationRedDotIndicatorController ViewModel.GetWidgetLuaObjectByUserWidget is unavailable")
    return nil
  end
  local IndicatorWidget = self.WidgetBP and self.WidgetBP.RedDot_ListTips
  if not IndicatorWidget then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_GetLocationRedDotIndicatorController WidgetBP.RedDot_ListTips is nil")
    return nil
  end
  local Controller = self.ViewModel:GetWidgetLuaObjectByUserWidget(IndicatorWidget)
  if not Controller then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_GetLocationRedDotIndicatorController Indicator Controller is nil, Widget:RedDot_ListTips")
    return nil
  end
  return Controller
end

function c_UMG_AffinityUI_OutDoor_Main:_CleanLocationRedDotIndicator()
  local Controller = self:_GetLocationRedDotIndicatorController()
  if Controller and type(Controller.CleanRedDot) == "function" then
    Controller:CleanRedDot()
  elseif Controller then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_CleanLocationRedDotIndicator Indicator.CleanRedDot is unavailable")
  end
end

function c_UMG_AffinityUI_OutDoor_Main:_UpdateLocationRedDotIndicator()
  if not self.InviteModule or type(self.InviteModule.GetInviteLocationRedDotDynamicID) ~= "function" then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_UpdateLocationRedDotIndicator InviteModule.GetInviteLocationRedDotDynamicID unavailable, CharacterID:%s", tostring(self.CurCharacterID))
    return
  end
  local Controller = self:_GetLocationRedDotIndicatorController()
  if not Controller then
    return
  end
  if "function" ~= type(Controller.CleanRedDot) or "function" ~= type(Controller.AddEntryRedDotInfo) or "function" ~= type(Controller.UpdateRedDot) then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_UpdateLocationRedDotIndicator Indicator API unavailable, CharacterID:%s, Clean:%s, AddEntry:%s, Update:%s", tostring(self.CurCharacterID), tostring("function" == type(Controller.CleanRedDot)), tostring("function" == type(Controller.AddEntryRedDotInfo)), tostring("function" == type(Controller.UpdateRedDot)))
    return
  end
  local DataEnumTypeConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local RedDotClientConfigType = DataEnumTypeConfig and DataEnumTypeConfig.RedDotClientConfigType
  local RedDotType = RedDotClientConfigType and RedDotClientConfigType.Affinity_InviteLocation
  if not RedDotType then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_UpdateLocationRedDotIndicator Affinity_InviteLocation RedDotType is nil, CharacterID:%s", tostring(self.CurCharacterID))
    return
  end
  local DisplayLocationList = self.DisplayLocationList
  if type(DisplayLocationList) ~= "table" then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_UpdateLocationRedDotIndicator DisplayLocationList is invalid, CharacterID:%s", tostring(self.CurCharacterID))
    DisplayLocationList = {}
  end
  Controller:CleanRedDot()
  for Index, LocationInfo in ipairs(DisplayLocationList) do
    if not LocationInfo or not LocationInfo.LocationID then
      _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_UpdateLocationRedDotIndicator invalid location data, CharacterID:%s, Index:%s", tostring(self.CurCharacterID), tostring(Index))
    else
      local DynamicID = self.InviteModule:GetInviteLocationRedDotDynamicID(self.CurCharacterID, LocationInfo.LocationID)
      if type(DynamicID) == "number" and DynamicID > 0 then
        Controller:AddEntryRedDotInfo(RedDotType, Index - 1, DynamicID)
      else
        _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_UpdateLocationRedDotIndicator invalid DynamicID, CharacterID:%s, LocationID:%s, DynamicID:%s", tostring(self.CurCharacterID), tostring(LocationInfo.LocationID), tostring(DynamicID))
      end
    end
  end
  Controller:UpdateRedDot()
end

function c_UMG_AffinityUI_OutDoor_Main:_FlushPendingInviteLocationRead()
  local PendingRead = self._PendingInviteLocationRead
  if not PendingRead then
    return false
  end
  if not self.InviteModule or type(self.InviteModule.MarkInviteLocationRead) ~= "function" then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:_FlushPendingInviteLocationRead MarkInviteLocationRead unavailable, CharacterID:%s, LocationID:%s", tostring(PendingRead.CharacterID), tostring(PendingRead.LocationID))
    return false
  end
  local bMarkedRead = self.InviteModule:MarkInviteLocationRead(PendingRead.CharacterID, PendingRead.LocationID)
  if bMarkedRead and self._PendingInviteLocationRead == PendingRead then
    self._PendingInviteLocationRead = nil
  end
  return bMarkedRead
end

function c_UMG_AffinityUI_OutDoor_Main:OnClickedLocation(DelegateID, Index)
  local LocationInfo = self.DisplayLocationList[Index]
  if not LocationInfo then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:OnClickedLocation location data is nil, CharacterID:%s, Index:%s", tostring(self.CurCharacterID), tostring(Index))
    return
  end
  if not self.InviteModule then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:OnClickedLocation InviteModule is nil, CharacterID:%s, LocationID:%s", tostring(self.CurCharacterID), tostring(LocationInfo.LocationID))
    return
  end
  if LocationInfo.IsUnlocked and type(self.InviteModule.MarkInviteLocationRead) ~= "function" then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:OnClickedLocation InviteModule.MarkInviteLocationRead unavailable, CharacterID:%s, LocationID:%s", tostring(self.CurCharacterID), tostring(LocationInfo.LocationID))
    return
  end
  if "function" ~= type(self.InviteModule.CanStartInvite) then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:OnClickedLocation InviteModule.CanStartInvite unavailable, CharacterID:%s, LocationID:%s", tostring(self.CurCharacterID), tostring(LocationInfo.LocationID))
    return
  end
  local bMarkedRead = self:_FlushPendingInviteLocationRead()
  if LocationInfo.IsUnlocked then
    local bLocationMarkedRead = self.InviteModule:MarkInviteLocationRead(self.CurCharacterID, LocationInfo.LocationID)
    bMarkedRead = bLocationMarkedRead or bMarkedRead
    if bLocationMarkedRead and self._PendingInviteLocationRead and self._PendingInviteLocationRead.CharacterID == self.CurCharacterID and self._PendingInviteLocationRead.LocationID == LocationInfo.LocationID then
      self._PendingInviteLocationRead = nil
    end
  end
  if self.CurLocationID == LocationInfo.LocationID then
    if bMarkedRead then
      self:_UpdateLocationRedDotIndicator()
    end
    return
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_Map_In)
  self:RefreshLocationUI(Index)
  if bMarkedRead then
    self:_UpdateLocationRedDotIndicator()
  end
end

function c_UMG_AffinityUI_OutDoor_Main:RefreshLocationUI(Index)
  local LocationInfo = self.DisplayLocationList[Index]
  if not LocationInfo then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RefreshLocationUI location data is nil, CharacterID:%s, Index:%s", tostring(self.CurCharacterID), tostring(Index))
    return
  end
  local widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(Index - 1)
  if widget then
    widget:PlayAnimation(widget.Select_In)
  end
  if self.PreLocationIndex ~= Index then
    local widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(self.PreLocationIndex - 1)
    if widget then
      widget:PlayAnimation(widget.Select_Out)
    end
  end
  self.PreLocationIndex = Index
  self.CurLocationID = LocationInfo.LocationID
  self.LocationInfo = LocationInfo
  self:SetWidgetLuaBindingLocalizedText("Text_BuildName_Text", LocationInfo.Name)
  local BuildNameColorTable = self.WidgetBP.Text_BuildName_Color:ToTable()
  local ColorIndex = LocationInfo.IsUnlocked and 2 or 1
  local Text_BuildName_Color = BuildNameColorTable[ColorIndex]
  self:SetWidgetLuaBindingValue("Text_BuildName_ColorAndOpacity", Text_BuildName_Color)
  self:SetWidgetLuaBindingLocalizedText("Text_Coords_Text", LocationInfo.Disctrict)
  self:SetWidgetLuaBindingLocalizedText("Text_Suggest_Text", 1951000212)
  local BGPath = LocationInfo.BGPath
  self.IconLoader:LoadIcon(BGPath, self, self.OnLoadIcon, self.WidgetBP, "Img_Area")
  if 0 == LocationInfo.Recommend then
    self:SetWidgetLuaBindingValue("Panel_Suggest_Deco_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Panel_Suggest_Deco_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if not self.InviteModule or type(self.InviteModule.CanStartInvite) ~= "function" then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:RefreshLocationUI InviteModule.CanStartInvite unavailable, CharacterID:%s, LocationID:%s", tostring(self.CurCharacterID), tostring(self.CurLocationID))
    return
  end
  local bCanStart, Reason = self.InviteModule:CanStartInvite(self.CurCharacterUID, self.CurLocationID)
  if bCanStart then
    self:SetWidgetLuaBindingValue("Img_Btngo_Lock_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Img_Btngo_Lock_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local BtnGoText = _SP.MultiLanguageManager:GetLanguageTransData(1951000030)
  self.WidgetBP.Btn_Go.Text_Info:SetText(BtnGoText)
  if LocationInfo.IsUnlocked then
    self:SetWidgetLuaBindingValue("Img_NameBg_Lock_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_NameBg_Normal_Group_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Img_NameBg_Lock_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Img_NameBg_Normal_Group_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_OutDoor_Main:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not IconObject then
    return
  end
  if ImgWidget[ImgWidgetIconName] then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

function c_UMG_AffinityUI_OutDoor_Main:OnLoadTextureIcon(IconObject, ImgWidget)
  if nil == ImgWidget or nil == IconObject or nil == ImgWidget.GetDynamicMaterial then
    return
  end
  local Material = ImgWidget:GetDynamicMaterial()
  if Material then
    Material:SetTextureParameterValue("BaseColorTexture", IconObject)
  end
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_UniFallView_Role_BP_OnEntryInitialized(Index, Widget)
  local ItemIndex = Index + 1
  self:BindMotiveCharacterUniFallViewEvents(ItemIndex, Widget)
  local CharacterDataSystem = self:GetCharacterDataSystem()
  local CharacterData = self.FilterAndSortedCharacterDataList[ItemIndex]
  local CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  local ElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  local Stage2RichText = self.ParentSubModule.SubModuleConfig.Stage2RichText
  if CharacterDataSystem then
    if not CharacterData then
      _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI CharacterData is nil, ItemIndex:%s", tostring(ItemIndex))
      return
    end
    local CharacterDetailData = self.AffinityMainUI:GetAffinityCharacterDetailData(CharacterData.UniqueID) or {}
    local RoleBaseInfo = CharacterDataSystem:GetCharacterBaseInfo(CharacterData.UniqueID)
    local Level = CharacterData.AffinityLevel
    local ElementType = RoleBaseInfo.Element_Type
    local ItemID = CharacterTable[CharacterData.CharacterID].ItemID
    local Stage = CharacterDetailData.Stage or 1
    local LevelText = string.format("<img id=\"%s\"/>%s%s", Stage2RichText[Stage], _SP.MultiLanguageManager:GetLanguageTransData(1000012134), Level)
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, LevelText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
    local IconPath = self.PlayerDetailDataModule:GetCharacterCardIcon(CharacterData.UniqueID)
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.ItemContent, "Img_Item")
    local ElementPath = ElementTable[ElementType].ElementIconColor
    self.IconLoader:LoadIcon(ElementPath, self, self.LoadElementIcon, Widget)
    local CornerGroup = Widget.Slot_CornerGroup:GetActiveChildWidget()
    if CornerGroup then
      CornerGroup.Img_InFormation:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    Widget:NativeSetSelect(self.CurCharacterUID == CharacterData.UniqueID)
  else
    _SP.Logger.LogWarn("c_UMG_AffinityUI_MainUI CharacterDataSystem is nil")
  end
end

function c_UMG_AffinityUI_OutDoor_Main:BindMotiveCharacterUniFallViewEvents(ItemIndex, Widget)
  self:UnBindMotiveCharacterUniFallViewEvents(ItemIndex)
  self.MotiveCharacterUniFallViewBindings[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnMotiveCharacterClicked, ItemIndex)
  }
end

function c_UMG_AffinityUI_OutDoor_Main:UnBindMotiveCharacterUniFallViewEvents(ItemIndex)
  local MotiveCharacterBinding = self.MotiveCharacterUniFallViewBindings[ItemIndex]
  if _SP.SPUtil.CountTableNum(MotiveCharacterBinding) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(MotiveCharacterBinding.OnClicked)
  end
  self.MotiveCharacterUniFallViewBindings[ItemIndex] = nil
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_UniFallView_Role_BP_OnEntryReleased(Index)
  self:UnBindMotiveCharacterUniFallViewEvents(Index + 1)
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_Btn_Close_OnClicked()
  self.bSidePopupOpen = false
  self:SetWidgetLuaBindingValue("Btn_Close_Visibility", UE.ESlateVisibility.Collapsed)
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Switch_Right_2to1",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false
    },
    LuaObject = self,
    Callback = self.CloseSidePopup
  }
  self:RefreshUniFallView()
  self:SetWidgetLuaBindingValue("Panel_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Btn_Home_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  _SP.UIManager:SwitchFocus(self.WidgetBP.UniFallView_Item, false)
end

function c_UMG_AffinityUI_OutDoor_Main:CloseSidePopup()
  if not self.bSidePopupOpen then
    self:SetWidgetLuaBindingValue("SidePopup_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_Btn_Switcher_ButtonClickedEvent()
  self:SetWidgetLuaBindingValue("Panel_Right_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Btn_Home_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("SidePopup_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Close_Visibility", UE.ESlateVisibility.Visible)
  self.bSidePopupOpen = true
  self:OnOpenCharacterList()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_Right_1to2)
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_Btn_Go_ButtonClickedEvent(Index)
  local LocationInfo = self.LocationInfo
  if not LocationInfo then
    return
  end
  local MissingInviteAPI
  if not self.InviteModule then
    MissingInviteAPI = "AffinityInvite SubModule is nil"
  elseif type(self.InviteModule.CanStartInvite) ~= "function" then
    MissingInviteAPI = "CanStartInvite is unavailable"
  elseif "function" ~= type(self.InviteModule.ReqStartInvite) then
    MissingInviteAPI = "ReqStartInvite is unavailable"
  end
  if MissingInviteAPI then
    _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:BindEvent_Btn_Go_ButtonClickedEvent %s, CharacterID:%s, LocationID:%s", MissingInviteAPI, tostring(self.CurCharacterID), tostring(self.CurLocationID))
    return
  end
  local Result = self.InviteModule.SubModuleConfig.AffinityInviteCheckResult
  local bCanStart, Reason = self.InviteModule:CanStartInvite(self.CurCharacterUID, self.CurLocationID)
  if bCanStart then
    local Args = {
      WidgetBP = self.WidgetBP,
      AnimationName = "Common_Out_2",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward,
        RestoreState = false
      },
      LuaObject = self,
      Callback = function()
        self.InviteModule:ReqStartInvite(self.CurCharacterUID, self.CurLocationID)
      end
    }
    self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  else
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      _SP.Logger.LogWarn("[AffinityUI] OutDoor_Main:BindEvent_Btn_Go_ButtonClickedEvent Popup SubModule is nil, CharacterID:%s, LocationID:%s", tostring(self.CurCharacterID), tostring(self.CurLocationID))
      return
    end
    if Reason == Result.RomanticDateInProgress then
      Popup:ShowToastWidgetByID(1951000175)
    elseif Reason == Result.LocationLocked then
      Popup:ShowToastWidgetByID(1951000136, nil, LocationInfo.UnlockLevel)
    end
  end
end

function c_UMG_AffinityUI_OutDoor_Main:GetCharacterDataSystem()
  if not self.CharacterDataSystem and self.PlayerDetailDataModule then
    self.CharacterDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  end
  return self.CharacterDataSystem
end

function c_UMG_AffinityUI_OutDoor_Main:OnMotiveCharacterClicked(DelegateID, ItemIndex)
  local CurrItem = self.WidgetBP.UniFallView_Role:GetEntryWidgetFromItem(ItemIndex - 1)
  local FilterAndSortedCharacterDataList = self.FilterAndSortedCharacterDataList
  local UniqueID2IndexMap = self.UniqueID2IndexMap
  local CharacterData = FilterAndSortedCharacterDataList[ItemIndex]
  self.PrevCharacterUID = self.CurCharacterUID
  if CharacterData then
    if self.CurCharacterUID == CharacterData.UniqueID then
      return
    end
    self:_FlushPendingInviteLocationRead()
    local PrevItemIndex = UniqueID2IndexMap[self.PrevCharacterUID] or -1
    local PrevItem = self.WidgetBP.UniFallView_Role:GetEntryWidgetFromItem(PrevItemIndex - 1)
    if PrevItem then
      PrevItem:WBPSetSelect(false)
    end
    if CurrItem then
      CurrItem:WBPSetSelect(true)
    end
    self.CurCharacterUID = CharacterData.UniqueID
    self.CurCharacterID = CharacterData.CharacterID
    self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_Role)
    self:RefreshDateInfo()
    self:RefreshUniFallView()
  end
end

function c_UMG_AffinityUI_OutDoor_Main:OnOpenCharacterList()
  local sortType, _ = self.AffinityMainUI:GetCharacterSortInfo()
  local sortTransList = self.ParentSubModule.SubModuleConfig.SortTransList
  self:SetWidgetLuaBindingLocalizedText("Filter_Char_WBP_Common_Sort_Txt_Option_Text", sortTransList[sortType])
  self.bSortOpen = false
  self:SwitchSortPanel()
  self:RefreshCharacterList()
  self:RefreshSortBtn()
  _SP.UIManager:SwitchFocus(self.WidgetBP.UniFallView_Role, false)
end

function c_UMG_AffinityUI_OutDoor_Main:RefreshCharacterList()
  local _, FilterAndSortedCharacterDataList, UniqueID2IndexMap = self.AffinityMainUI:GetFilterAndSortedCharacterDataList()
  self.FilterAndSortedCharacterDataList = {}
  for k, v in pairs(FilterAndSortedCharacterDataList) do
    local curCharacterID = v.CharacterID
    local IsUnlocked = self.AffinityModule:IsCharacterAffinityUnlocked(curCharacterID)
    local IsRevealed = self.AffinityModule:IsCharacterAffinityRevealed(curCharacterID)
    if IsRevealed or IsUnlocked then
      table.insert(self.FilterAndSortedCharacterDataList, v)
    end
  end
  self.UniqueID2IndexMap = UniqueID2IndexMap
  local DataNum = _SP.SPUtil.CountTableNum(self.FilterAndSortedCharacterDataList)
  self.WidgetBinding.UniFallView_Role_Visibility = 0 == DataNum and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBP.UniFallView_Role:BP_ResetItems(_SP.SPUtil.CountTableNum(self.FilterAndSortedCharacterDataList))
end

function c_UMG_AffinityUI_OutDoor_Main:RefreshSortBtn()
  local _, SortOrder = self.AffinityMainUI:GetCharacterSortInfo()
  local Filter_Char = self.WidgetBP.Filter_Char
  if Filter_Char then
    if SortOrder == self.AffinityMainUI.ECharacterSortOrder.Ascending then
      Filter_Char.WBP_Common_Reverse_Cell:WBPSetState(0)
    elseif SortOrder == self.AffinityMainUI.ECharacterSortOrder.Descending then
      Filter_Char.WBP_Common_Reverse_Cell:WBPSetState(1)
    end
  end
end

function c_UMG_AffinityUI_OutDoor_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_Filter_Char_WBP_Common_Sort_ButtonClickedEvent()
  self.bSortOpen = not self.bSortOpen
  self:SwitchSortPanel()
end

function c_UMG_AffinityUI_OutDoor_Main:SwitchSortPanel()
  local Filter_Menu_Group = self.WidgetBP.Filter_Menu_Group
  local Filter_Char = self.WidgetBP.Filter_Char
  if self.bSortOpen then
    Filter_Menu_Group:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Filter_Menu_Group.List_Option:BP_ResetItems(3)
    self.WidgetBinding.Filter_Char_WBP_Common_Sort_bActive = true
    _SP.UIManager:SwitchFocus(Filter_Menu_Group)
  else
    Filter_Menu_Group:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBinding.Filter_Char_WBP_Common_Sort_bActive = false
    _SP.UIManager:SwitchFocus(Filter_Char.WBP_Common_Sort)
  end
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_Filter_Menu_Group_List_Option_BP_OnEntryInitialized(Index, Widget)
  local ItemIndex = Index + 1
  local TypeTextIDMap = self.ParentSubModule.SubModuleConfig.SortTransList
  self:BindFilterMenuOptionUniFallViewEvents(ItemIndex, Widget)
  local TypeText = TypeTextIDMap[ItemIndex]
  if TypeText then
    if type(TypeText) == "string" then
      Widget.Txt_Option:SetText(TypeText)
    elseif type(TypeText) == "number" then
      Widget.Txt_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TypeText))
    end
  end
  Widget:NativeSetState(0)
  local sortType, _ = self.AffinityMainUI:GetCharacterSortInfo()
  Widget.CheckBox_Single:NativeSetActive(ItemIndex == sortType)
end

function c_UMG_AffinityUI_OutDoor_Main:BindFilterMenuOptionUniFallViewEvents(ItemIndex, Widget)
  self:UnBindFilterMenuOptionUniFallViewEvents(ItemIndex)
  self.FilterMenuOptionUniFallViewBindings[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnFilterMenuOptionClicked, ItemIndex)
  }
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_Filter_Menu_Group_List_Option_BP_OnEntryReleased(Index)
  self:UnBindFilterMenuOptionUniFallViewEvents(Index + 1)
end

function c_UMG_AffinityUI_OutDoor_Main:UnBindFilterMenuOptionUniFallViewEvents(ItemIndex)
  local FilterMenuOptionBinding = self.FilterMenuOptionUniFallViewBindings[ItemIndex]
  if _SP.SPUtil.CountTableNum(FilterMenuOptionBinding) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(FilterMenuOptionBinding.OnClicked)
  end
  self.FilterMenuOptionUniFallViewBindings[ItemIndex] = nil
end

function c_UMG_AffinityUI_OutDoor_Main:OnFilterMenuOptionClicked(DelegateID, Index)
  local sortType, _ = self.AffinityMainUI:GetCharacterSortInfo()
  if sortType == Index then
    return
  end
  self.AffinityMainUI:SetCharacterSortType(Index)
  self.bSortOpen = not self.bSortOpen
  self:SwitchSortPanel()
  local sortTransList = self.ParentSubModule.SubModuleConfig.SortTransList
  self:SetWidgetLuaBindingLocalizedText("Filter_Char_WBP_Common_Sort_Txt_Option_Text", sortTransList[Index])
  self:RefreshCharacterList()
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_Filter_Char_WBP_Common_Filter_ButtonClickedEvent()
  local ParamData = {
    EntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Affinity,
    LuaObject = self,
    Function = self.CharFilter_CallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterFilterUI", ParamData)
end

function c_UMG_AffinityUI_OutDoor_Main:CharFilter_CallBack()
  self:RefreshCharacterList()
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_Filter_Char_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  local _, CurrSortOrder = self.AffinityMainUI:GetCharacterSortInfo()
  local TargetSortOrder = CurrSortOrder % 2 + 1
  self.AffinityMainUI:SetCharacterSortOrder(TargetSortOrder)
  self:RefreshCharacterList()
  self:RefreshSortBtn()
end

function c_UMG_AffinityUI_OutDoor_Main:BindEvent_UniFallView_Item_BP_OnListInitFinished()
  if not self.bIsShow then
    return
  end
  self:RefreshLocationUI(1)
  local LocationInfo = self.DisplayLocationList[1]
  if LocationInfo and LocationInfo.IsUnlocked then
    self._PendingInviteLocationRead = {
      CharacterID = self.CurCharacterID,
      LocationID = LocationInfo.LocationID
    }
  end
end

return c_UMG_AffinityUI_OutDoor_Main
