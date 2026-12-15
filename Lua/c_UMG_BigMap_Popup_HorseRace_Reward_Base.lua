local c_UMG_BigMap_Popup_HorseRace_Reward_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Popup_HorseRace_Reward_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RichTxt_UnlockTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichTxt_UnlockTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_UnlockTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_UnlockTitle_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_UnlockTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_UnlockTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_UnlockTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UniFallView_RewardList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_RewardList_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_RewardList_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_RewardList_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_LS_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_LS_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_LS_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    InputPrompt_LS_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    InputPrompt_LS_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_LS_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_LS_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    InputPrompt_LS_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_LS_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_UnlockTitle_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_UnlockTitle_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    HighlightFrame_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightFrame_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HighlightFrame_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HighlightFrame_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_Reward_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_Reward_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_Reward_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_Reward_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_Reward_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_Reward_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_Reward_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_Reward_Base:BindEvent_RichTxt_UnlockTitle_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_Reward_Base:BindEvent_RichTxt_UnlockTitle_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_Reward_Base:BindEvent_UniFallView_RewardList_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_Reward_Base:BindEvent_UniFallView_RewardList_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_Reward_Base:BindEvent_UniFallView_RewardList_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_Reward_Base:BindEvent_UniFallView_RewardList_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_Reward_Base:BindEvent_UniFallView_RewardList_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_Reward_Base:BindEvent_UniFallView_RewardList_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_BigMap_Popup_HorseRace_Reward_Base
