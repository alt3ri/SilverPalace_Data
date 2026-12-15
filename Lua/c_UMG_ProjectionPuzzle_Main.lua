local c_UMG_ProjectionPuzzle_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ProjectionPuzzle_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Settlement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LevelName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_NewRecord_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Primary_Dark_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Btn_Next_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Primary_Light_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BindInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_Shadow.BP_OnEntryInitialized, self, self.OnShadowListInitialized)
  self.BindReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_Shadow.BP_OnEntryReleased, self, self.OnShadowListEntryReleased)
  self.BindItemAttached = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_Shadow.BP_OnItemAttached, self, self.OnShadowItemAttached)
  self.UniFallViewSwitchPointEntryHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SwitchPoint.BP_OnEntryInitialized, self, self.OnSwitchPointEntryInitialized)
  self.UniFallViewSwitchPointReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SwitchPoint.BP_OnEntryReleased, self, self.OnSwitchPointEntryReleased)
  self:InitLocalizedInfo()
  self.SelectLevel = nil
  self.ProjectionPuzzleMainUI = self:GetSubModuleSystem("ProjectionPuzzle_Main")
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self._OnInputDeviceChanged)
end

function c_UMG_ProjectionPuzzle_Main:OnUnInitialize()
end

function c_UMG_ProjectionPuzzle_Main:ClearData()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindInitialized)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindReleased)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindItemAttached)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewSwitchPointEntryHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewSwitchPointReleaseHandle)
  self.WidgetBP.CircleView_Shadow:ClearItems()
  self.WidgetBP.UniFallView_SwitchPoint:ClearItems()
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
end

function c_UMG_ProjectionPuzzle_Main:OnShow()
  self:OnProjectionStateSwitch(true)
end

function c_UMG_ProjectionPuzzle_Main:OnHidden()
  self:ClearData()
end

function c_UMG_ProjectionPuzzle_Main:OnShadowListInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
end

function c_UMG_ProjectionPuzzle_Main:OnShadowListEntryReleased(DelegateID, Index)
  local LuaIndex = Index + 1
end

function c_UMG_ProjectionPuzzle_Main:OnShadowItemAttached(DelegateID, Index, Widget)
  _SP.Logger.LogFormat("[c_UMG_ProjectionPuzzle_Main] OnShadowItemAttached - Index: %s", tostring(Index))
end

function c_UMG_ProjectionPuzzle_Main:OnSwitchPointEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
end

function c_UMG_ProjectionPuzzle_Main:OnSwitchPointEntryReleased(DelegateID, Index)
  local LuaIndex = Index + 1
end

function c_UMG_ProjectionPuzzle_Main:InitLocalizedInfo()
end

function c_UMG_ProjectionPuzzle_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Main] BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent")
  self.ProjectionPuzzleMainUI:TryExitSystem()
end

function c_UMG_ProjectionPuzzle_Main:BindEvent_UMG_Common_Btn_Primary_Dark_ButtonClickedEvent()
  _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Main] BindEvent_UMG_Common_Btn_Primary_Dark_ButtonClickedEvent")
  self:OnProjectionStateSwitch(false)
end

function c_UMG_ProjectionPuzzle_Main:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent()
  _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Main] BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent")
end

function c_UMG_ProjectionPuzzle_Main:_OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  end
end

function c_UMG_ProjectionPuzzle_Main:OnProjectionStateSwitch(IsSettlement)
  if IsSettlement then
    self.WidgetBinding.Panel_Level_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Panel_Settlement_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Btn_Reward_Visibility = UE.ESlateVisibility.Collapsed
    self:OnInitProjectionSettlement()
  else
    self.WidgetBinding.Panel_Level_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Panel_Settlement_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_Reward_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
end

function c_UMG_ProjectionPuzzle_Main:OnInitProjectionSettlement()
  local SettleInfo = self.ProjectionPuzzleMainUI:GetProjectionPuzzleSettlementData()
  if SettleInfo then
    self:SetWidgetLuaBindingLocalizedText("Text_LevelName_Text", 1010100026)
    local Time = self:TimeMSFormat(SettleInfo.CompletionTimeMS)
    local Content = _SP.MultiLanguageManager:GetLanguageTransData(1030100007)
    Content = _SP.LocalizeUtil.FormatText(Content, Time)
    self:SetWidgetLuaBindingLocalizedText("Text_Best_Text", 1010100026)
    self.WidgetBinding.Panel_NewRecord_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Panel_Btn_Next_Visibility = UE.ESlateVisibility.Collapsed
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Primary_Dark_Text_Info_Text", "")
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Primary_Light_Text_Info_Text", "")
  end
end

function c_UMG_ProjectionPuzzle_Main:TimeMSFormat(TotalMs)
  if not TotalMs or TotalMs <= 0 then
    return "00:00:00"
  end
  local TotalSeconds = math.floor(TotalMs / 1000)
  local Hours = math.floor(TotalSeconds / 3600)
  local Minutes = math.floor(TotalSeconds % 3600 / 60)
  local Seconds = TotalSeconds % 60
  return string.format("%02d:%02d:%02d", Hours, Minutes, Seconds)
end

return c_UMG_ProjectionPuzzle_Main
