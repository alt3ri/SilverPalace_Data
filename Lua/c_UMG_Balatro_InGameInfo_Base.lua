local c_UMG_Balatro_InGameInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_InGameInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    JokerCombos_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    JokerCombos_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonHandTypes_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonHandTypes_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HighestScore_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HighestScore_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Bonus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bonus_Text_Points_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_RoleTitle_Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_RoleTitle_Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_RoleTitle_Text_Points_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_RoleTitle_Image_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Balatro_RoleTitle_Nightmare_Text_Nightmare_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_RoleTitle_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_InGameInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_InGameInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_InGameInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_InGameInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_InGameInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_InGameInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_InGameInfo_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Balatro_InGameInfo_Base
