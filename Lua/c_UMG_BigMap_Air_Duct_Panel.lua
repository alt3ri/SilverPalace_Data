local c_UMG_BigMap_Air_Duct_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Air_Duct_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Name_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_Name_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Name_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Name_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_Name_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_WidgetSwitcher_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_WidgetSwitcher_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_WidgetSwitcher_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Close_WidgetSwitcher_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Close_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Close_Btn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Close_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Close_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Close_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Back_btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Back_btn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Back_btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Back_btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Back_btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_AirDuct_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_AirDuct_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_AirDuct_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_AirDuct_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_L_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    List_Tab_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Tab_Key_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_L_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    List_Tab_Key_L_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_L_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    List_Tab_Key_L_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_L_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Tab_Key_L_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_L_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_L_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    List_Tab_Key_L_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_L_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_List_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_List_Tab_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_List_Tab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_List_Tab_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_R_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    List_Tab_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Tab_Key_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_R_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    List_Tab_Key_R_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_R_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    List_Tab_Key_R_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_R_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Tab_Key_R_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_R_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_R_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    List_Tab_Key_R_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_R_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SidePopup_R_Top_1_TextBlock_Name_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_SidePopup_R_Top_1_TextBlock_Name_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_TextBlock_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_TextBlock_Name_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_TextBlock_Name_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_TextBlock_Name_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Btn_Close_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_SidePopup_R_Top_1_Btn_Close_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SidePopup_R_Top_1_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_11_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_11_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_11_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_11_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.ChangeTimeInterval = 0.5
  self.LastChangeTime = os.clock()
  self.EntryBindTable = {}
  local MapModule = self:GetOtherSubModule("MapSubModule")
  self.MapSys = MapModule and MapModule.SubSystems and MapModule.SubSystems.Map or nil
  self.MapFilterType = _SP.DataManager.DataEnumTypeConfig.MapFilterType
  self.ListAirDuct = self.WidgetBP and self.WidgetBP.List_AirDuct or nil
  local list = self.ListAirDuct
  if list and list.BP_OnEntryInitialized then
    self.AirDuctEntryInitBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(list.BP_OnEntryInitialized, self, self.OnAirDuctEntryInitialized)
  end
  if list and list.BP_OnEntryReleased then
    self.AirDuctEntryReleaseBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(list.BP_OnEntryReleased, self, self.OnAirDuctEntryReleased)
  end
end

function c_UMG_BigMap_Air_Duct_Panel:OnUnInitialize()
  if self.AirDuctEntryInitBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.AirDuctEntryInitBindID)
    self.AirDuctEntryInitBindID = nil
  end
  if self.AirDuctEntryReleaseBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.AirDuctEntryReleaseBindID)
    self.AirDuctEntryReleaseBindID = nil
  end
  if self.EntryBindTable then
    for EntryWidget, _ in pairs(self.EntryBindTable) do
      self:ClearEntryBind(EntryWidget)
    end
    self.EntryBindTable = {}
  end
end

function c_UMG_BigMap_Air_Duct_Panel:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_SidePopup_R_Top_1_TextBlock_Name_Text", 1010500313)
  self:SetWidgetLuaBindingValue("List_Tab_Visibility", UE.ESlateVisibility.Collapsed)
  if self.ListAirDuct then
    self.ListAirDuct:SetEntryList({0, 1})
  end
  if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.RegionalExplorationDetail) then
    self.ViewModel:CloseWidget("UMG_RegionalExploration_BigMap_Tittle")
  end
end

function c_UMG_BigMap_Air_Duct_Panel:OnHidden()
  if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.RegionalExplorationDetail) then
    self.ViewModel:OpenWidget("UMG_RegionalExploration_BigMap_Tittle")
  end
end

function c_UMG_BigMap_Air_Duct_Panel:IsDuctFilterOpened()
  if not self.MapSys then
    return false
  end
  return self.MapSys:GetUserMapLayerFilter() == self.MapFilterType.Duct
end

function c_UMG_BigMap_Air_Duct_Panel:SetDuctFilterOpened(bOpen)
  if not self.MapSys then
    return
  end
  if bOpen then
    self.MapSys:SetUserMapLayerFilter(self.MapFilterType.Duct)
  else
    self.MapSys:ResetUserMapLayerFilter()
  end
end

function c_UMG_BigMap_Air_Duct_Panel:ClearEntryBind(EntryWidget)
  local BindInfo = self.EntryBindTable and self.EntryBindTable[EntryWidget]
  if not BindInfo then
    return
  end
  for _, BindID in pairs(BindInfo) do
    if BindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
    end
  end
  self.EntryBindTable[EntryWidget] = nil
end

function c_UMG_BigMap_Air_Duct_Panel:PlaySwitchAnim(BtnSwitchWidget, AnimName)
  if not BtnSwitchWidget then
    return
  end
  local Anim = BtnSwitchWidget[AnimName]
  if Anim then
    BtnSwitchWidget:PlayAnimation(Anim)
  end
end

function c_UMG_BigMap_Air_Duct_Panel:PlaySwitchAnimReverse(BtnSwitchWidget, AnimName)
  if not BtnSwitchWidget then
    return
  end
  local Anim = BtnSwitchWidget[AnimName]
  if Anim then
    BtnSwitchWidget:PlayAnimationReverse(Anim)
  end
end

function c_UMG_BigMap_Air_Duct_Panel:RefreshSwitchVisual(BtnSwitchWidget, bOpened)
  if not BtnSwitchWidget then
    return
  end
  if bOpened then
    self:PlaySwitchAnim(BtnSwitchWidget, "Anim_ClosedToOpend")
  else
    self:PlaySwitchAnim(BtnSwitchWidget, "Anim_OpendToClosed")
  end
end

function c_UMG_BigMap_Air_Duct_Panel:OnAirDuctEntryInitialized(DelegateID, Index, EntryWidget)
  if not EntryWidget then
    return
  end
  self:ClearEntryBind(EntryWidget)
  local entryClassIndex = self.ListAirDuct and self.ListAirDuct:GetEntryClassIndex(Index) or 0
  if 0 == entryClassIndex then
    EntryWidget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010500314))
    return
  end
  EntryWidget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010500315))
  local BtnSwitch = EntryWidget.Btn_Switch
  local Btn = BtnSwitch.Button_Click
  self:RefreshSwitchVisual(BtnSwitch, self:IsDuctFilterOpened())
  self.EntryBindTable[EntryWidget] = {}
  self.EntryBindTable[EntryWidget].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Btn.OnClicked, self, self.OnSwitchClicked, BtnSwitch)
  self.EntryBindTable[EntryWidget].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Btn.OnHovered, self, self.OnSwitchHovered, BtnSwitch)
  self.EntryBindTable[EntryWidget].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Btn.OnUnhovered, self, self.OnSwitchUnhovered, BtnSwitch)
  self.EntryBindTable[EntryWidget].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Btn.OnPressed, self, self.OnSwitchPressed, BtnSwitch)
  self.EntryBindTable[EntryWidget].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Btn.OnReleased, self, self.OnSwitchReleased, BtnSwitch)
end

function c_UMG_BigMap_Air_Duct_Panel:OnAirDuctEntryReleased(DelegateID, Index, EntryWidget)
  if not EntryWidget then
    return
  end
  self:ClearEntryBind(EntryWidget)
end

function c_UMG_BigMap_Air_Duct_Panel:OnSwitchClicked(DelegateID, BtnSwitchWidget)
  local CurTime = os.clock()
  if CurTime - self.LastChangeTime < self.ChangeTimeInterval then
    _SP.Logger.Log("c_UMG_BigMap_Air_Duct_Panel:OnSwitchClicked ChangeTimeInterval not reached")
    return
  end
  self.LastChangeTime = os.clock()
  local bOpened = self:IsDuctFilterOpened()
  self:SetDuctFilterOpened(not bOpened)
  self:RefreshSwitchVisual(BtnSwitchWidget, not bOpened)
end

function c_UMG_BigMap_Air_Duct_Panel:OnSwitchHovered(DelegateID, BtnSwitchWidget)
  self:PlaySwitchAnim(BtnSwitchWidget, "Hover")
end

function c_UMG_BigMap_Air_Duct_Panel:OnSwitchUnhovered(DelegateID, BtnSwitchWidget)
  self:PlaySwitchAnimReverse(BtnSwitchWidget, "Hover")
end

function c_UMG_BigMap_Air_Duct_Panel:OnSwitchPressed(DelegateID, BtnSwitchWidget)
  self:PlaySwitchAnim(BtnSwitchWidget, "Pressed")
end

function c_UMG_BigMap_Air_Duct_Panel:OnSwitchReleased(DelegateID, BtnSwitchWidget)
  self:PlaySwitchAnimReverse(BtnSwitchWidget, "Pressed")
end

function c_UMG_BigMap_Air_Duct_Panel:CloseSelf()
  if self.ViewModel and self.ViewModel.CloseWidget then
    self.ViewModel:CloseWidget("UMG_BigMap_Air_Duct_Panel")
  end
end

function c_UMG_BigMap_Air_Duct_Panel:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent()
  self:CloseSelf()
end

function c_UMG_BigMap_Air_Duct_Panel:BindEvent_Btn_Close_Back_btn_OnClicked()
  self:CloseSelf()
end

return c_UMG_BigMap_Air_Duct_Panel
