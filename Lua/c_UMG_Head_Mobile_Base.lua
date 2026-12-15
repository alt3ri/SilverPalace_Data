local c_UMG_Head_Mobile_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Head_Mobile_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_SkillBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_SkillBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_SkillBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_SkillBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_SkillBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SkillBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_HeadIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_HeadIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_HeadIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_HeadIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_HeadIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_HeadIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HealthBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HealthBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HealthBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HealthBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_BerRed_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_BerRed_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_BerRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_BerRed_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_BerRed_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_BerRed_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Health_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ProgressBar_Health_BorderPadding = _SP.CommonDefine.WidgetLuaBindingType.FVector2D,
    ProgressBar_Health_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Health_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Health_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ProgressBar_Health_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    BigSkill_Activate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BigSkill_Activate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    BigSkill_Activate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BigSkill_Activate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Skill_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Skill_Mobile_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Skill_Mobile_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Skill_Mobile_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Hilbert_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Hilbert_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Hilbert_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Hilbert_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_CornerTag_TempChar_Img_Tag_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_CornerTag_TempChar_Img_Tag_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_CornerTag_TempChar_Img_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CornerTag_TempChar_Img_Tag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_CornerTag_TempChar_Img_Tag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_Img_Tag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_CornerTag_TempChar_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CornerTag_TempChar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_CornerTag_TempChar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_HeadItem_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_HeadItem_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_HeadItem_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_HeadItem_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_Head_Mobile_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Head_Mobile_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Head_Mobile_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Head_Mobile_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Head_Mobile_Base:OnShow Please override this function on Controller")
end

function c_UMG_Head_Mobile_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Head_Mobile_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnClicked Please override this function on Controller")
end

function c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnPressed Please override this function on Controller")
end

function c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnReleased Please override this function on Controller")
end

function c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnHovered Please override this function on Controller")
end

function c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Head_Mobile_Base:BindEvent_Button_HeadItem_OnUnhovered Please override this function on Controller")
end

return c_UMG_Head_Mobile_Base
