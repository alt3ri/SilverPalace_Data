local c_UMG_Air_Duct_UnLock = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
c_UMG_Air_Duct_UnLock.TextID_Open = 1820300062

function c_UMG_Air_Duct_UnLock:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Open_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Open_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Open_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Open_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Open_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Open_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Open_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Name_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Name_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Name_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Name_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Name_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Tips_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_SkipText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_SkipText_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_SkipText_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_SkipText_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_GamePad_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_GamePad_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_GamePad_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_InputPrompt_GamePad_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_GamePad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_GamePad_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_GamePad_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_GamePad_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_GamePad_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_GamePad_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_InputPrompt_GamePad_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_GamePad_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_GamePad_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_GamePad_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_InputPrompt_GamePad_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_GamePad_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_GamePad_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_GamePad_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_GamePad_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_GamePad_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_GamePad_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_GamePad_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_GamePad_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_GamePad_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_GamePad_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_InputPrompt_GamePad_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_GamePad_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_PC_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_PC_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_PC_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_InputPrompt_PC_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_PC_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_PC_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_PC_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_PC_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_PC_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_InputPrompt_PC_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_PC_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_PC_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_PC_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_InputPrompt_PC_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_PC_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_PC_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_PC_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_PC_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_PC_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_PC_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_InputPrompt_PC_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_PC_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_InputPrompt_PC_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_PC_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_InputPrompt_PC_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_InputPrompt_PC_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPRichText_OperateText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRichText_OperateText_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPRichText_OperateText_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPRichText_OperateText_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPRichText_OperateText_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPRichText_OperateText_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    SPRichText_OperateText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichText_OperateText_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPRichText_OperateText_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.BottomPopupSystem = self:GetSubModuleSystem("BottomPopup")
  self.DuctModule = self:GetOtherSubModule("Duct")
  self.bLoadFinished = false
  self:SetWidgetLuaBindingLocalizedText("Txt_Open_Text", c_UMG_Air_Duct_UnLock.TextID_Open)
end

function c_UMG_Air_Duct_UnLock:OnUnInitialize()
  self.DuctModule = nil
  self.BottomPopupSystem = nil
end

function c_UMG_Air_Duct_UnLock:OnShow()
  _SP.Logger.Log("c_UMG_Air_Duct_UnLock:OnShow")
  self:SetWidgetLuaBindingValue("Overlay_SkipText_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Air_Duct_UnLock:OnHidden()
end

function c_UMG_Air_Duct_UnLock:OnLoadData(TipsInfo)
  self.bLoadFinished = false
  local tipData = TipsInfo and TipsInfo.Data
  local ductID = tipData and tipData.DuctID
  local subRegionID = tipData and tipData.SubregionID
  if nil == ductID or nil == subRegionID then
    _SP.Logger.LogWarn("c_UMG_Air_Duct_UnLock:OnLoadData DuctID or SubregionID is nil")
    self:CloseCurWidget()
    return
  end
  local promptText
  if nil ~= self.DuctModule then
    local ductIconInfo = self.DuctModule:GetDuctIconInfo(ductID)
    promptText = self:_BuildPromptText(ductIconInfo, subRegionID)
  end
  if nil ~= promptText then
    self:SetWidgetLuaBindingValue("Txt_Name_Text", promptText)
  end
  self:NotifyLoadFinished()
end

function c_UMG_Air_Duct_UnLock:_BuildPromptText(ductIconInfo, subRegionID)
  if nil ~= ductIconInfo and nil ~= ductIconInfo.NameID then
    local ductName = _SP.MultiLanguageManager:GetLanguageTransData(ductIconInfo.NameID)
    if nil ~= ductName then
      return ductName
    end
  end
  local subRegionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, subRegionID)
  if nil == subRegionCfg or nil == subRegionCfg.NameID then
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(subRegionCfg.NameID)
end

function c_UMG_Air_Duct_UnLock:NotifyLoadFinished()
  if self.bLoadFinished then
    return
  end
  if self.BottomPopupSystem ~= nil then
    self.bLoadFinished = true
    self.BottomPopupSystem:OnLoadDataFinished()
  end
end

function c_UMG_Air_Duct_UnLock:CloseCurWidget()
  if self.BottomPopupSystem ~= nil then
    self.BottomPopupSystem:TryCloseWidget(self.ControllerID)
  end
end

return c_UMG_Air_Duct_UnLock
