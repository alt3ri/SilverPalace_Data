local c_UMG_BigMap_Side_Horde_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Side_Horde_Base:OnInitialize()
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
    Img_Position_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Position_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Position_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Position_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Position_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Position_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Position_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Position_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Position_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Position_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Position_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Position_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Position_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichTxt_describe_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_describe_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_describe_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_TopInfo_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_TopInfo_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_TopInfo_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_TopInfo_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_MidInfo_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_MidInfo_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_MidInfo_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_MidInfo_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_7_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_7_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_RewardTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_RewardTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_RewardTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_BottomInfo_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_BottomInfo_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_BottomInfo_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_BottomInfo_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Tip_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Tip_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Tip_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Tip_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Tip_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Tip_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Button_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Button_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Button_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Left_Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Button_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Button_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_ButtonText_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_ButtonText_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_ButtonText_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_ButtonText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_ButtonText_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_ButtonText_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_ButtonText_Enable_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_ButtonText_Enable_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_ButtonText_Enable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_ButtonText_Enable_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_ButtonText_Enable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_ButtonText_Enable_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_ButtonText_Enable_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_FrameFocus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_FrameFocus_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_FrameFocus_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_FrameFocus_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Button_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Button_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Button_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_ButtonText_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_ButtonText_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_ButtonText_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_ButtonText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_ButtonText_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_ButtonText_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_ButtonText_Enable_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_ButtonText_Enable_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_ButtonText_Enable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_ButtonText_Enable_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_ButtonText_Enable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_ButtonText_Enable_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_ButtonText_Enable_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_FrameFocus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_FrameFocus_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_FrameFocus_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_FrameFocus_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnPressed Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnReleased Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnHovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Close_Btn_OnUnhovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnClicked Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnPressed Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnReleased Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnHovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Close_Back_btn_OnUnhovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnClicked Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnPressed Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnReleased Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnHovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Left_Button_OnUnhovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnClicked Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnPressed Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnReleased Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnHovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_Horde_Base:BindEvent_Btn_Right_Button_OnUnhovered Please override this function on Controller")
end

return c_UMG_BigMap_Side_Horde_Base
